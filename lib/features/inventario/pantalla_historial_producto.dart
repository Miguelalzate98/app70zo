import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/estado_vacio.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';
import 'tipo_movimiento.dart';

/// Cuántas unidades quedaron después de cada movimiento.
///
/// [cantidades] va del movimiento más nuevo al más viejo (como se muestra
/// en pantalla). El primero deja exactamente el stock actual; cada uno de
/// los anteriores deja lo que había antes del siguiente.
List<int> saldosDelHistorial(int stockActual, List<int> cantidades) {
  final saldos = <int>[];
  var saldo = stockActual;
  for (final cantidad in cantidades) {
    saldos.add(saldo);
    saldo -= cantidad;
  }
  return saldos;
}

/// Totales de un grupo de movimientos, para el resumen de arriba.
class ResumenHistorial {
  const ResumenHistorial({
    required this.entraron,
    required this.vendidas,
    required this.perdidas,
    required this.ajustes,
  });

  /// Compras (y conteo inicial), en positivo.
  final int entraron;

  /// Vendidas en las noches, en positivo.
  final int vendidas;

  /// Cortesías, roturas, consumo del personal, vencidos y devoluciones al
  /// proveedor, en positivo.
  final int perdidas;

  /// Suma de los ajustes por conteo (positiva si sobró, negativa si faltó).
  final int ajustes;
}

ResumenHistorial resumirHistorial(Iterable<({String tipo, int cantidad})> m) {
  var entraron = 0;
  var vendidas = 0;
  var perdidas = 0;
  var ajustes = 0;
  for (final mov in m) {
    final tipo = TipoMovimiento.desdeCodigo(mov.tipo);
    switch (tipo) {
      case TipoMovimiento.compra:
      case TipoMovimiento.inicial:
        entraron += mov.cantidad;
      case TipoMovimiento.venta:
        vendidas += -mov.cantidad;
      case TipoMovimiento.ajuste:
        ajustes += mov.cantidad;
      case TipoMovimiento.devolucionProveedor:
      case TipoMovimiento.cortesia:
      case TipoMovimiento.rotura:
      case TipoMovimiento.consumoPersonal:
      case TipoMovimiento.vencido:
        perdidas += -mov.cantidad;
      case null:
        break;
    }
  }
  return ResumenHistorial(
    entraron: entraron,
    vendidas: vendidas,
    perdidas: perdidas,
    ajustes: ajustes,
  );
}

ProductoConStock? _buscar(List<ProductoConStock>? productos, String id) {
  for (final p in productos ?? const <ProductoConStock>[]) {
    if (p.producto.id == id) return p;
  }
  return null;
}

/// Qué movimientos se ven en el historial.
enum FiltroHistorial {
  todo('Todo'),
  entradas('Entradas'),
  ventas('Ventas'),
  perdidas('Pérdidas'),
  conteos('Conteos');

  const FiltroHistorial(this.etiqueta);

  final String etiqueta;

  bool deja(String codigo) {
    final tipo = TipoMovimiento.desdeCodigo(codigo);
    return switch (this) {
      FiltroHistorial.todo => true,
      FiltroHistorial.entradas =>
        tipo == TipoMovimiento.compra || tipo == TipoMovimiento.inicial,
      FiltroHistorial.ventas => tipo == TipoMovimiento.venta,
      FiltroHistorial.perdidas => tipo != null &&
          (tipo.esSalida || tipo == TipoMovimiento.devolucionProveedor),
      FiltroHistorial.conteos => tipo == TipoMovimiento.ajuste,
    };
  }
}

/// Movimientos que se traen de a cada vez.
const _porPagina = 100;

/// Historial de un producto: cada vez que entró o salió una unidad, por
/// qué, quién lo hizo y cuántas quedaron.
class PantallaHistorialProducto extends ConsumerStatefulWidget {
  const PantallaHistorialProducto({super.key, required this.productoId});

  final String productoId;

  @override
  ConsumerState<PantallaHistorialProducto> createState() =>
      _PantallaHistorialProductoState();
}

class _PantallaHistorialProductoState
    extends ConsumerState<PantallaHistorialProducto> {
  int _limite = _porPagina;
  FiltroHistorial _filtro = FiltroHistorial.todo;

  @override
  Widget build(BuildContext context) {
    final productoId = widget.productoId;
    final productos = ref.watch(productosConStockProvider).value;
    final movimientos = ref.watch(
      movimientosProductoProvider((productoId: productoId, limite: _limite)),
    );

    final item = _buscar(productos, productoId);

    return Scaffold(
      appBar: AppBar(
        title: Text(item?.producto.nombre ?? 'Historial'),
      ),
      body: movimientos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('No se pudo cargar el historial: $error')),
        data: (lista) {
          if (item == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (lista.isEmpty) {
            return const EstadoVacio(
              icono: Icons.history_rounded,
              titulo: 'Todavía no hay movimientos',
              texto: 'Aquí verás cada vez que este producto entre o salga: '
                  'compras, ventas de la noche, cortesías, roturas y '
                  'conteos.',
            );
          }
          return _Contenido(
            item: item,
            lista: lista,
            filtro: _filtro,
            hayMas: lista.length >= _limite,
            onFiltro: (f) => setState(() => _filtro = f),
            onMas: () => setState(() => _limite += _porPagina * 2),
          );
        },
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.item,
    required this.lista,
    required this.filtro,
    required this.hayMas,
    required this.onFiltro,
    required this.onMas,
  });

  final ProductoConStock item;
  final List<MovimientoConUsuario> lista;
  final FiltroHistorial filtro;
  final bool hayMas;
  final ValueChanged<FiltroHistorial> onFiltro;
  final VoidCallback onMas;

  @override
  Widget build(BuildContext context) {
    final saldos = saldosDelHistorial(
      item.stock,
      [for (final m in lista) m.movimiento.cantidad],
    );
    final hace30 = DateTime.now().subtract(const Duration(days: 30));
    final resumen = resumirHistorial([
      for (final m in lista)
        if (m.movimiento.fecha.isAfter(hace30))
          (tipo: m.movimiento.tipo, cantidad: m.movimiento.cantidad),
    ]);

    // Filas con un encabezado por día.
    final filas = <Widget>[];
    DateTime? diaAnterior;
    for (var i = 0; i < lista.length; i++) {
      if (!filtro.deja(lista[i].movimiento.tipo)) continue;
      final fecha = lista[i].movimiento.fecha;
      final dia = DateTime(fecha.year, fecha.month, fecha.day);
      if (dia != diaAnterior) {
        filas.add(_EncabezadoDia(dia));
        diaAnterior = dia;
      }
      filas.add(_FilaMovimiento(dato: lista[i], quedaron: saldos[i]));
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Resumen(item: item, resumen: resumen),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in FiltroHistorial.values) ...[
                    if (f != FiltroHistorial.todo) const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(f.etiqueta),
                      selected: filtro == f,
                      onSelected: (_) => onFiltro(f),
                    ),
                  ],
                ],
              ),
            ),
            if (filas.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  'No hay movimientos de este tipo en lo que se cargó.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ...filas,
            if (hayMas)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: TextButton.icon(
                    onPressed: onMas,
                    icon: const Icon(Icons.expand_more_rounded),
                    label: const Text('Ver movimientos más viejos'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Lo que hay ahora y lo que pasó en los últimos 30 días.
class _Resumen extends StatelessWidget {
  const _Resumen({required this.item, required this.resumen});

  final ProductoConStock item;
  final ResumenHistorial resumen;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gris = tema.colorScheme.onSurfaceVariant;
    final producto = item.producto;

    Widget dato(String titulo, String valor, Color color) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.labelSmall?.copyWith(color: gris),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: tema.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              if (producto.presentacion.isNotEmpty) producto.presentacion,
              item.categoria.nombre,
            ].join(' · '),
            style: tema.textTheme.bodySmall?.copyWith(color: gris),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.stock}',
                style: tema.textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  item.stock == 1 ? 'unidad hoy' : 'unidades hoy',
                  style: TextStyle(color: gris),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Últimos 30 días',
            style: tema.textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              dato('Entraron', '+${resumen.entraron}', Colores70zo.verde),
              dato('Vendidas', '${resumen.vendidas}', tema.colorScheme.primary),
              dato('Pérdidas', '${resumen.perdidas}', Colores70zo.naranja),
              dato(
                'Conteos',
                conSigno(resumen.ajustes),
                resumen.ajustes < 0
                    ? Colores70zo.rojo
                    : tema.colorScheme.onSurface,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EncabezadoDia extends StatelessWidget {
  const _EncabezadoDia(this.dia);

  final DateTime dia;

  @override
  Widget build(BuildContext context) {
    final texto = DateFormat("EEEE d 'de' MMMM", 'es').format(dia);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
      child: Text(
        texto[0].toUpperCase() + texto.substring(1),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _FilaMovimiento extends StatelessWidget {
  const _FilaMovimiento({required this.dato, required this.quedaron});

  final MovimientoConUsuario dato;
  final int quedaron;

  static (IconData, Color) _estilo(TipoMovimiento? tipo, BuildContext c) =>
      switch (tipo) {
        TipoMovimiento.inicial => (Icons.flag_rounded, Colores70zo.azul),
        TipoMovimiento.compra => (
            Icons.local_shipping_rounded,
            Colores70zo.verde,
          ),
        TipoMovimiento.devolucionProveedor => (
            Icons.undo_rounded,
            Colores70zo.naranja,
          ),
        TipoMovimiento.venta => (
            Icons.nightlife_rounded,
            Theme.of(c).colorScheme.primary,
          ),
        TipoMovimiento.ajuste => (
            Icons.fact_check_rounded,
            Colores70zo.morado,
          ),
        TipoMovimiento.cortesia => (
            Icons.card_giftcard_rounded,
            Colores70zo.naranja,
          ),
        TipoMovimiento.rotura => (
            Icons.heart_broken_rounded,
            Colores70zo.rojo,
          ),
        TipoMovimiento.consumoPersonal => (
            Icons.person_rounded,
            Colores70zo.naranja,
          ),
        TipoMovimiento.vencido => (
            Icons.event_busy_rounded,
            Colores70zo.rojo,
          ),
        null => (Icons.swap_vert_rounded, Colores70zo.textoSecundario),
      };

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final m = dato.movimiento;
    final tipo = TipoMovimiento.desdeCodigo(m.tipo);
    final (icono, color) = _estilo(tipo, context);
    final hora = DateFormat('h:mm a', 'es').format(m.fecha);
    final detalle = [
      hora,
      if (dato.nombreUsuario != null) dato.nombreUsuario!,
      if (m.nota != null && m.nota!.trim().isNotEmpty) m.nota!.trim(),
    ].join(' · ');
    final entra = m.cantidad > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TipoMovimiento.etiquetaDe(m.tipo),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  detalle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall
                      ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                conSigno(m.cantidad),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: entra ? Colores70zo.verde : tema.colorScheme.onSurface,
                ),
              ),
              Text(
                'quedaron $quedaron',
                style: tema.textTheme.bodySmall
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
