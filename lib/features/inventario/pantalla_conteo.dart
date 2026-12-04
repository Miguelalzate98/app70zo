import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../../core/theme/tema.dart';
import '../../core/widgets/adaptable.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import '../../core/widgets/guardado.dart';
import 'calculos.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';
import 'tipo_movimiento.dart';
import 'widgets_inventario.dart';

/// Ámbar de lo que sobra (más oscuro en el modo claro para que se lea).
Color get _colorSobra =>
    Colores70zo.claro ? const Color(0xFFB45309) : const Color(0xFFFFB74D);

/// Lo que dejó un conteo anterior: cuándo, cuántos productos cambiaron y
/// cuánta plata (a precio de costo) faltó o sobró.
class ResumenConteo {
  const ResumenConteo({
    required this.fecha,
    required this.productos,
    required this.unidades,
    required this.valor,
  });

  final DateTime fecha;
  final int productos;

  /// Negativo: faltó. Positivo: sobró.
  final int unidades;
  final int valor;
}

/// Los últimos ajustes por conteo, del más nuevo al más viejo.
final conteosAnterioresProvider = StreamProvider<List<ResumenConteo>>((ref) {
  final db = ref.watch(baseDatosProvider);
  final consulta = db.select(db.movimientos)
    ..where(
      (t) =>
          t.tipo.equals(TipoMovimiento.ajuste.codigo) & t.eliminadoEn.isNull(),
    )
    ..orderBy([(t) => OrderingTerm.desc(t.fecha)])
    ..limit(500);
  return consulta.watch().map((filas) {
    // Un conteo guarda todos sus ajustes con la misma hora.
    final grupos = <DateTime, List<Movimiento>>{};
    for (final m in filas) {
      grupos.putIfAbsent(m.fecha, () => []).add(m);
    }
    return [
      for (final e in grupos.entries)
        ResumenConteo(
          fecha: e.key,
          productos: e.value.length,
          unidades: e.value.fold(0, (s, m) => s + m.cantidad),
          valor: e.value
              .fold(0, (s, m) => s + m.cantidad * (m.costoUnitario ?? 0)),
        ),
    ];
  });
});

/// Conteo físico: se escribe lo que hay realmente y la app registra las
/// diferencias. La primera vez es el inventario inicial.
class PantallaConteo extends ConsumerStatefulWidget {
  const PantallaConteo({super.key});

  @override
  ConsumerState<PantallaConteo> createState() => _PantallaConteoState();
}

class _PantallaConteoState extends ConsumerState<PantallaConteo> {
  final _cajas = <String, TextEditingController>{};
  final _sueltas = <String, TextEditingController>{};
  final _buscador = TextEditingController();
  String _busqueda = '';
  bool _soloSinConteo = false;
  bool _guardando = false;

  /// Conteo a ciegas: no se muestra cuánto dice la app mientras se cuenta,
  /// para que el conteo no se acomode a lo esperado.
  bool _aCiegas = false;

  /// Categoría que se está contando (null = todas). Se puede contar por
  /// partes: lo que no se escribe no cambia.
  String? _categoria;

  @override
  void dispose() {
    for (final control in [..._cajas.values, ..._sueltas.values]) {
      control.dispose();
    }
    _buscador.dispose();
    super.dispose();
  }

  TextEditingController _control(
    Map<String, TextEditingController> mapa,
    String id,
  ) {
    return mapa.putIfAbsent(id, TextEditingController.new);
  }

  /// Lo contado de un producto, o null si no se escribió nada.
  int? _contado(ProductoConStock item) {
    final id = item.producto.id;
    final textoCajas = _cajas[id]?.text ?? '';
    final textoSueltas = _sueltas[id]?.text ?? '';
    if (textoCajas.isEmpty && textoSueltas.isEmpty) return null;
    return totalContado(
      cajas: leerEntero(textoCajas) ?? 0,
      sueltas: leerEntero(textoSueltas) ?? 0,
      unidadesPorCaja: item.producto.unidadesPorCaja,
    );
  }

  /// Faltantes y sobrantes de lo que se lleva contado (sin contar los
  /// productos que se cuentan por primera vez).
  ({int faltan, int sobran, int valorFalta, int valorSobra}) _diferencias(
    List<ProductoConStock> productos,
  ) {
    var faltan = 0, sobran = 0, valorFalta = 0, valorSobra = 0;
    for (final item in productos) {
      final contado = _contado(item);
      if (contado == null || item.sinConteoInicial) continue;
      final dif = contado - item.stock;
      final costo = item.producto.costoUnitario;
      if (dif < 0) {
        faltan += -dif;
        valorFalta += -dif * costo;
      } else if (dif > 0) {
        sobran += dif;
        valorSobra += dif * costo;
      }
    }
    return (
      faltan: faltan,
      sobran: sobran,
      valorFalta: valorFalta,
      valorSobra: valorSobra,
    );
  }

  bool _coincide(ProductoConStock item) {
    if (_soloSinConteo && !item.sinConteoInicial) return false;
    if (_categoria != null && item.categoria.id != _categoria) return false;
    if (_busqueda.isEmpty) return true;
    final texto = '${item.producto.nombre} ${item.producto.presentacion} '
            '${item.categoria.nombre}'
        .toLowerCase();
    return _busqueda
        .toLowerCase()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .every(texto.contains);
  }

  Future<void> _guardar(List<ProductoConStock> productos) async {
    final contados = <String, int>{};
    var conDiferencia = 0;
    for (final item in productos) {
      final contado = _contado(item);
      if (contado == null) continue;
      contados[item.producto.id] = contado;
      if (item.sinConteoInicial || contado != item.stock) conDiferencia++;
    }

    final mensajero = ScaffoldMessenger.of(context);
    if (contados.isEmpty) {
      mensajero.showSnackBar(
        const SnackBar(content: Text('Escribe al menos una cantidad.')),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Guardar el conteo?'),
        content: Text(
          [
            'Contaste ${contados.length} productos. $conDiferencia cambian '
                'el inventario de la app. Los demás quedan igual.',
            if (_diferencias(productos).faltan > 0)
              'Faltan ${_diferencias(productos).faltan} unidades: una '
                  'pérdida de ${formatoPesos(_diferencias(productos).valorFalta)} '
                  'a precio de costo.',
            if (_diferencias(productos).sobran > 0)
              'Sobran ${_diferencias(productos).sobran} unidades '
                  '(${formatoPesos(_diferencias(productos).valorSobra)}).',
            'Queda registrado con tu nombre en la bitácora.',
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Revisar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _guardando = true);
    try {
      final cambios =
          await ref.read(inventarioRepositoryProvider).registrarConteo(contados);
      HapticFeedback.mediumImpact();
      if (mounted) celebrarGuardado(context);
      mensajero.showSnackBar(
        SnackBar(
          content: Text(
            cambios == 0
                ? 'Conteo guardado. Todo cuadra con la app.'
                : 'Conteo guardado. Se actualizaron $cambios productos.',
          ),
        ),
      );
      if (mounted) context.pop();
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $error')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productos = ref.watch(productosConStockProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Contar inventario')),
      body: productos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          final activos =
              lista.where((item) => item.producto.activo).toList();
          if (activos.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No hay productos activos. Crea los productos primero.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final visibles = activos.where(_coincide).toList();
          final escritos =
              activos.where((item) => _contado(item) != null).length;
          final dif = _diferencias(activos);
          final anteriores = ref.watch(conteosAnterioresProvider).value;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  controller: _buscador,
                  decoration: const InputDecoration(
                    hintText: 'Buscar producto',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (texto) => setState(() => _busqueda = texto),
                ),
              ),
              _Filtros(
                aCiegas: _aCiegas,
                soloSinConteo: _soloSinConteo,
                categoria: _categoria,
                categorias: {
                  for (final item in activos)
                    item.categoria.id: item.categoria.nombre,
                },
                onCiegas: (v) => setState(() => _aCiegas = v),
                onSinConteo: (v) => setState(() => _soloSinConteo = v),
                onCategoria: (v) => setState(() => _categoria = v),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _aCiegas
                      ? 'Escribe lo que hay físicamente. Las diferencias se '
                          'ven al guardar.'
                      : 'Escribe lo que hay físicamente. Deja vacío lo que '
                          'no contaste: no cambia.',
                ),
              ),
              if (anteriores != null && anteriores.isNotEmpty)
                _UltimoConteo(conteos: anteriores),
              Expanded(
                child: ListaPorSecciones(
                  padding: const EdgeInsets.only(bottom: 24),
                  secciones: [Seccion.rejilla(_filas(visibles))],
                ),
              ),
              if (!_aCiegas && (dif.faltan > 0 || dif.sobran > 0))
                _BarraDiferencias(
                  faltan: dif.faltan,
                  sobran: dif.sobran,
                  valorFalta: dif.valorFalta,
                  valorSobra: dif.valorSobra,
                ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed:
                          _guardando || escritos == 0 ? null : () => _guardar(activos),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          escritos == 0
                              ? 'Escribe las cantidades'
                              : 'Guardar conteo ($escritos '
                                  '${escritos == 1 ? 'producto' : 'productos'})',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Un bloque por categoría (en pantallas grandes van en columnas).
  List<Widget> _filas(List<ProductoConStock> items) {
    final grupos = <Widget>[];
    var filas = <Widget>[];
    void cerrarGrupo() {
      if (filas.isEmpty) return;
      grupos.add(
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: filas),
      );
      filas = <Widget>[];
    }

    String? categoriaActual;
    for (final item in items) {
      if (item.categoria.id != categoriaActual) {
        cerrarGrupo();
        categoriaActual = item.categoria.id;
        filas.add(EncabezadoGrupo(item.categoria.nombre));
      }
      filas.add(_filaProducto(item));
    }
    cerrarGrupo();
    return grupos;
  }

  Widget _filaProducto(ProductoConStock item) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final porCaja = producto.unidadesPorCaja;
    final contado = _contado(item);
    final diferencia = contado == null ? null : contado - item.stock;

    String estadoTexto;
    Color? estadoColor;
    if (contado == null) {
      estadoTexto = item.sinConteoInicial
          ? 'Sin conteo inicial'
          : _aCiegas
              ? 'Sin contar'
              : 'En la app: ${item.stock}';
    } else if (_aCiegas && !item.sinConteoInicial) {
      estadoTexto = 'Contado: $contado';
      estadoColor = tema.colorScheme.primary;
    } else if (item.sinConteoInicial) {
      estadoTexto = 'Inicial: $contado';
      estadoColor = tema.colorScheme.primary;
    } else if (diferencia == 0) {
      estadoTexto = 'Cuadra ($contado)';
      estadoColor = const Color(0xFF4ADE80);
    } else {
      final valor = diferencia!.abs() * producto.costoUnitario;
      estadoTexto = diferencia < 0
          ? 'Faltan ${-diferencia} (en la app hay ${item.stock}) · '
              'pérdida ${formatoPesos(valor)}'
          : 'Sobran $diferencia (en la app hay ${item.stock}) · '
              '${formatoPesos(valor)}';
      estadoColor =
          diferencia < 0 ? tema.colorScheme.error : _colorSobra;
    }

    void alCambiar(String _) => setState(() {});

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            producto.presentacion.isEmpty
                ? producto.nombre
                : '${producto.nombre} · ${producto.presentacion}',
            style: tema.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (porCaja > 1) ...[
                Expanded(
                  child: CampoEntero(
                    controlador: _control(_cajas, producto.id),
                    etiqueta: 'Cajas de $porCaja',
                    onChanged: alCambiar,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: CampoEntero(
                  controlador: _control(_sueltas, producto.id),
                  etiqueta: porCaja > 1 ? 'Unidades sueltas' : 'Unidades',
                  onChanged: alCambiar,
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(estadoTexto, style: TextStyle(color: estadoColor)),
        ],
      ),
    );
  }
}

/// Filtros del conteo: a ciegas, solo sin conteo inicial y por categoría.
class _Filtros extends StatelessWidget {
  const _Filtros({
    required this.aCiegas,
    required this.soloSinConteo,
    required this.categoria,
    required this.categorias,
    required this.onCiegas,
    required this.onSinConteo,
    required this.onCategoria,
  });

  final bool aCiegas;
  final bool soloSinConteo;
  final String? categoria;
  final Map<String, String> categorias;
  final ValueChanged<bool> onCiegas;
  final ValueChanged<bool> onSinConteo;
  final ValueChanged<String?> onCategoria;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          FilterChip(
            avatar: Icon(
              aCiegas ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              size: 18,
            ),
            label: const Text('A ciegas'),
            tooltip: 'No mostrar cuánto dice la app mientras se cuenta',
            selected: aCiegas,
            showCheckmark: false,
            onSelected: onCiegas,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Sin conteo inicial'),
            selected: soloSinConteo,
            onSelected: onSinConteo,
          ),
          const SizedBox(width: 16),
          ChoiceChip(
            label: const Text('Todas'),
            selected: categoria == null,
            onSelected: (_) => onCategoria(null),
          ),
          for (final entrada in categorias.entries) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(entrada.value),
              selected: categoria == entrada.key,
              onSelected: (_) => onCategoria(entrada.key),
            ),
          ],
        ],
      ),
    );
  }
}

/// Resumen en vivo: lo que falta y lo que sobra en lo que se lleva contado.
class _BarraDiferencias extends StatelessWidget {
  const _BarraDiferencias({
    required this.faltan,
    required this.sobran,
    required this.valorFalta,
    required this.valorSobra,
  });

  final int faltan;
  final int sobran;
  final int valorFalta;
  final int valorSobra;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    Widget dato(String titulo, String valor, String detalle, Color color) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: tema.textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    valor,
                    style: tema.textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(detalle, style: tema.textTheme.bodySmall),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          dato(
            'FALTA (PÉRDIDA)',
            formatoPesos(valorFalta),
            '$faltan ${faltan == 1 ? 'unidad' : 'unidades'} a precio de costo',
            tema.colorScheme.error,
          ),
          const SizedBox(width: 10),
          dato(
            'SOBRA',
            formatoPesos(valorSobra),
            '$sobran ${sobran == 1 ? 'unidad' : 'unidades'}',
            _colorSobra,
          ),
        ],
      ),
    );
  }
}

/// El último conteo y lo que faltó o sobró en él.
class _UltimoConteo extends StatelessWidget {
  const _UltimoConteo({required this.conteos});

  final List<ResumenConteo> conteos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ultimo = conteos.first;
    final perdidaTotal = conteos
        .where((c) => c.valor < 0)
        .fold<int>(0, (s, c) => s + c.valor);
    final texto = ultimo.valor < 0
        ? 'faltaron ${formatoPesos(-ultimo.valor)}'
        : ultimo.valor > 0
            ? 'sobraron ${formatoPesos(ultimo.valor)}'
            : 'todo cuadró';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.history_rounded),
          title: Text(
            'Último conteo: ${formatoFechaHora(ultimo.fecha)}',
          ),
          subtitle: Text(
            '${ultimo.productos} '
            '${ultimo.productos == 1 ? 'producto cambió' : 'productos cambiaron'}'
            ' y $texto.'
            '${conteos.length > 1 && perdidaTotal < 0 ? ' En los últimos ${conteos.length} conteos la pérdida suma ${formatoPesos(-perdidaTotal)}.' : ''}',
            style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
