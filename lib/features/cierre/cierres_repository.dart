import 'package:drift/drift.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../inventario/productos_repository.dart';
import '../inventario/tipo_movimiento.dart';
import 'calculos_cierre.dart';

/// Un cierre para la lista, con el nombre de quien lo hizo.
class CierreResumen {
  const CierreResumen(this.cierre, this.usuario);

  final Cierre cierre;
  final String? usuario;
}

class LineaConProductoCierre {
  const LineaConProductoCierre(this.linea, this.producto);

  final LineaCierre linea;
  final Producto producto;
}

class DetalleCierre {
  const DetalleCierre({
    required this.cierre,
    required this.usuario,
    required this.anuladoPor,
    required this.lineas,
    required this.recaudos,
  });

  final Cierre cierre;
  final String? usuario;
  final String? anuladoPor;
  final List<LineaConProductoCierre> lineas;
  final List<RecaudoCierre> recaudos;

  int get gananciaBruta => cierre.ventasEsperadas - cierre.costoVendido;
  EstadoCaja get estado => estadoCaja(cierre.diferencia);
  int get unidadesSobrantes =>
      lineas.fold(0, (total, l) => total + l.linea.sobrante);
}

class CierresRepository {
  CierresRepository(this._db, this._bitacora, {required this.usuarioActual});

  final AppDatabase _db;
  final Bitacora _bitacora;
  final String? Function() usuarioActual;

  Stream<List<CierreResumen>> observarTodos({int limite = 400}) {
    final cierres = _db.cierres;
    final usuarios = _db.usuarios;
    final consulta = _db.select(cierres).join([
      leftOuterJoin(usuarios, usuarios.id.equalsExp(cierres.usuarioId)),
    ])
      ..where(cierres.eliminadoEn.isNull())
      ..orderBy([
        OrderingTerm.desc(cierres.jornada),
        OrderingTerm.desc(cierres.fecha),
      ])
      ..limit(limite);

    return consulta.watch().map(
          (filas) => [
            for (final fila in filas)
              CierreResumen(
                fila.readTable(cierres),
                fila.readTableOrNull(usuarios)?.nombre,
              ),
          ],
        );
  }

  Stream<DetalleCierre?> observarDetalle(String cierreId) {
    final consulta = _db.select(_db.cierres)
      ..where((t) => t.id.equals(cierreId));

    return consulta.watchSingleOrNull().asyncMap((cierre) async {
      if (cierre == null) return null;

      final lineas = _db.lineasCierre;
      final productos = _db.productos;
      final filas = await (_db.select(lineas).join([
        innerJoin(productos, productos.id.equalsExp(lineas.productoId)),
      ])
            ..where(lineas.cierreId.equals(cierre.id))
            ..orderBy([
              OrderingTerm.desc(lineas.vendido),
              OrderingTerm.asc(productos.nombre),
            ]))
          .get();

      final recaudos = await (_db.select(_db.recaudosCierre)
            ..where((t) => t.cierreId.equals(cierre.id))
            ..orderBy([(t) => OrderingTerm.desc(t.valor)]))
          .get();

      return DetalleCierre(
        cierre: cierre,
        usuario: await _nombreUsuario(cierre.usuarioId),
        anuladoPor: await _nombreUsuario(cierre.anuladoPor),
        lineas: [
          for (final fila in filas)
            LineaConProductoCierre(
              fila.readTable(lineas),
              fila.readTable(productos),
            ),
        ],
        recaudos: recaudos,
      );
    });
  }

  Future<String?> _nombreUsuario(String? id) async {
    if (id == null) return null;
    final usuario = await (_db.select(_db.usuarios)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return usuario?.nombre;
  }

  /// Cierra una noche.
  ///
  /// [contados]: id del producto -> unidades contadas al cerrar. Deben
  /// estar todos los productos activos que ya tienen conteo inicial.
  /// [recaudos]: id del método de pago -> dinero recaudado.
  Future<Cierre> registrar({
    required DateTime jornada,
    required Map<String, int> contados,
    required Map<String, int> recaudos,
    String nota = '',
  }) async {
    if (contados.values.any((c) => c < 0)) {
      throw const ErrorValidacion('Las cantidades no pueden ser negativas.');
    }
    if (recaudos.values.any((v) => v < 0)) {
      throw const ErrorValidacion('Los valores no pueden ser negativos.');
    }

    return _db.transaction(() async {
      final yaCerrada = await (_db.select(_db.cierres)
            ..where(
              (t) =>
                  t.jornada.equals(jornada) &
                  t.anulado.equals(false) &
                  t.eliminadoEn.isNull(),
            ))
          .get();
      if (yaCerrada.isNotEmpty) {
        throw ErrorValidacion(
          'La ${nombreJornada(jornada).toLowerCase()} ya está cerrada.',
        );
      }

      // Productos que deben contarse: activos y con conteo inicial.
      final activos = await (_db.select(_db.productos)
            ..where((t) => t.activo.equals(true) & t.eliminadoEn.isNull()))
          .get();
      final stocks = await consultarStock(
        _db,
        activos.map((p) => p.id).toList(),
      );
      final requeridos =
          activos.where((p) => stocks.containsKey(p.id)).toList();
      if (requeridos.isEmpty) {
        throw const ErrorValidacion(
          'No hay productos con conteo inicial. Haz el conteo de inventario '
          'antes del primer cierre.',
        );
      }
      final faltan =
          requeridos.where((p) => !contados.containsKey(p.id)).toList();
      if (faltan.isNotEmpty) {
        final nombres = faltan.take(5).map((p) => p.nombre).join(', ');
        throw ErrorValidacion(
          'Faltan por contar ${faltan.length} productos: $nombres'
          '${faltan.length > 5 ? '...' : ''}',
        );
      }

      final movimientosNoche = await _movimientosDeLaNoche(jornada);

      final metodos = {
        for (final m in await (_db.select(_db.metodosPago)
              ..where((t) => t.id.isIn(recaudos.keys.toList())))
            .get())
          m.id: m,
      };

      final ahora = DateTime.now();
      final usuarioId = usuarioActual();

      final lineas = <LineasCierreCompanion>[];
      var unidadesVendidas = 0;
      var ventas = 0;
      var costo = 0;
      for (final producto in requeridos) {
        final sistema = stocks[producto.id] ?? 0;
        final contado = contados[producto.id]!;
        final porTipo = movimientosNoche[producto.id] ?? const {};
        final entradas = _sumar(porTipo, const [
          TipoMovimiento.compra,
          TipoMovimiento.devolucionProveedor,
        ]);
        final salidas = -_sumar(porTipo, TipoMovimiento.salidas);
        final ajustes = _sumar(porTipo, const [
          TipoMovimiento.inicial,
          TipoMovimiento.ajuste,
        ]);
        final resultado =
            calcularVendido(stockSistema: sistema, contado: contado);

        unidadesVendidas += resultado.vendido;
        ventas += resultado.vendido * producto.precioVenta;
        costo += resultado.vendido * producto.costoUnitario;

        lineas.add(
          LineasCierreCompanion.insert(
            cierreId: '', // Se completa al tener el id del cierre.
            productoId: producto.id,
            stockInicial: stockInicial(
              stockSistema: sistema,
              entradas: entradas,
              salidas: salidas,
              ajustes: ajustes,
            ),
            entradas: entradas,
            salidas: salidas,
            ajustes: ajustes,
            stockSistema: sistema,
            contado: contado,
            vendido: resultado.vendido,
            sobrante: resultado.sobrante,
            precioVenta: producto.precioVenta,
            costoUnitario: producto.costoUnitario,
          ),
        );
      }

      final recaudado = recaudos.values.fold<int>(0, (s, v) => s + v);
      final diferencia =
          diferenciaCaja(recaudado: recaudado, esperado: ventas);

      final cierre = await _db.into(_db.cierres).insertReturning(
            CierresCompanion.insert(
              jornada: jornada,
              fecha: Value(ahora),
              usuarioId: Value(usuarioId),
              unidadesVendidas: unidadesVendidas,
              ventasEsperadas: ventas,
              costoVendido: costo,
              recaudado: recaudado,
              diferencia: diferencia,
              nota: Value(nota.trim().isEmpty ? null : nota.trim()),
            ),
          );

      for (final linea in lineas) {
        await _db
            .into(_db.lineasCierre)
            .insert(linea.copyWith(cierreId: Value(cierre.id)));

        final productoId = linea.productoId.value;
        final vendido = linea.vendido.value;
        final sobrante = linea.sobrante.value;
        if (vendido > 0) {
          await _insertarMovimiento(
            productoId: productoId,
            tipo: TipoMovimiento.venta,
            cantidad: -vendido,
            jornada: jornada,
            fecha: ahora,
            usuarioId: usuarioId,
            costo: linea.costoUnitario.value,
            cierreId: cierre.id,
            nota: null,
          );
        }
        if (sobrante > 0) {
          await _insertarMovimiento(
            productoId: productoId,
            tipo: TipoMovimiento.ajuste,
            cantidad: sobrante,
            jornada: jornada,
            fecha: ahora,
            usuarioId: usuarioId,
            costo: linea.costoUnitario.value,
            cierreId: cierre.id,
            nota: 'Sobrante en el cierre',
          );
        }
      }

      for (final entrada in recaudos.entries) {
        final metodo = metodos[entrada.key];
        if (metodo == null) continue;
        await _db.into(_db.recaudosCierre).insert(
              RecaudosCierreCompanion.insert(
                cierreId: cierre.id,
                metodoPagoId: metodo.id,
                nombreMetodo: metodo.nombre,
                valor: entrada.value,
              ),
            );
      }

      final estado = estadoCaja(diferencia);
      await _bitacora.registrar(
        entidad: 'cierre',
        entidadId: cierre.id,
        accion: 'crear',
        descripcion: 'Cerró la ${nombreJornada(jornada).toLowerCase()}: '
            '$unidadesVendidas und vendidas, ventas ${formatoPesos(ventas)}, '
            'recaudado ${formatoPesos(recaudado)}'
            '${estado == EstadoCaja.cuadra ? ', cuadra' : ', ${etiquetaCaja(estado).toLowerCase()} de ${formatoPesos(diferencia.abs())}'}',
        detalle: {
          'unidadesVendidas': unidadesVendidas,
          'ventasEsperadas': ventas,
          'recaudado': recaudado,
          'diferencia': diferencia,
        },
      );
      return cierre;
    });
  }

  /// Suma de movimientos de la noche por producto y por tipo.
  Future<Map<String, Map<String, int>>> _movimientosDeLaNoche(
    DateTime jornada,
  ) async {
    final m = _db.movimientos;
    final suma = m.cantidad.sum();
    final filas = await (_db.selectOnly(m)
          ..addColumns([m.productoId, m.tipo, suma])
          ..where(m.jornada.equals(jornada) & m.eliminadoEn.isNull())
          ..groupBy([m.productoId, m.tipo]))
        .get();

    final resultado = <String, Map<String, int>>{};
    for (final fila in filas) {
      final producto = fila.read(m.productoId)!;
      final tipo = fila.read(m.tipo)!;
      resultado.putIfAbsent(producto, () => {})[tipo] = fila.read(suma) ?? 0;
    }
    return resultado;
  }

  int _sumar(Map<String, int> porTipo, List<TipoMovimiento> tipos) {
    var total = 0;
    for (final tipo in tipos) {
      total += porTipo[tipo.codigo] ?? 0;
    }
    return total;
  }

  Future<void> _insertarMovimiento({
    required String productoId,
    required TipoMovimiento tipo,
    required int cantidad,
    required DateTime jornada,
    required DateTime fecha,
    required String? usuarioId,
    required int costo,
    required String cierreId,
    required String? nota,
  }) {
    return _db.into(_db.movimientos).insert(
          MovimientosCompanion.insert(
            productoId: productoId,
            tipo: tipo.codigo,
            cantidad: cantidad,
            fecha: Value(fecha),
            jornada: jornada,
            usuarioId: Value(usuarioId),
            costoUnitario: Value(costo),
            nota: Value(nota),
            referenciaId: Value(cierreId),
          ),
        );
  }

  /// Anula un cierre para poder hacerlo de nuevo (corrección).
  ///
  /// Solo se puede anular el último cierre vigente: si ya se cerraron
  /// noches posteriores, sus cálculos dependen de este.
  Future<void> anular(Cierre cierre, String motivo) async {
    final motivoLimpio = motivo.trim();
    if (motivoLimpio.isEmpty) {
      throw const ErrorValidacion('Escribe el motivo de la corrección.');
    }

    await _db.transaction(() async {
      final ultimo = await (_db.select(_db.cierres)
            ..where((t) => t.anulado.equals(false) & t.eliminadoEn.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.jornada),
              (t) => OrderingTerm.desc(t.fecha),
            ])
            ..limit(1))
          .getSingleOrNull();
      if (ultimo == null || ultimo.id != cierre.id) {
        throw const ErrorValidacion(
          'Solo se puede corregir el último cierre. Ya hay noches cerradas '
          'después de esta.',
        );
      }

      final ahora = DateTime.now();
      await (_db.update(_db.movimientos)
            ..where((t) => t.referenciaId.equals(cierre.id)))
          .write(
        MovimientosCompanion(
          eliminadoEn: Value(ahora),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );
      await (_db.update(_db.cierres)..where((t) => t.id.equals(cierre.id)))
          .write(
        CierresCompanion(
          anulado: const Value(true),
          motivoAnulacion: Value(motivoLimpio),
          anuladoPor: Value(usuarioActual()),
          anuladoEn: Value(ahora),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );

      await _bitacora.registrar(
        entidad: 'cierre',
        entidadId: cierre.id,
        accion: 'anular',
        descripcion: 'Anuló el cierre de la '
            '${nombreJornada(cierre.jornada).toLowerCase()} para corregirlo: '
            '$motivoLimpio',
        detalle: {
          'ventasEsperadas': cierre.ventasEsperadas,
          'recaudado': cierre.recaudado,
          'diferencia': cierre.diferencia,
        },
      );
    });
  }
}
