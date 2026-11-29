import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/adaptable.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import 'calculos.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';
import 'widgets_inventario.dart';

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

  bool _coincide(ProductoConStock item) {
    if (_soloSinConteo && !item.sinConteoInicial) return false;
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
          'Contaste ${contados.length} productos. $conDiferencia cambian '
          'el inventario de la app. Los demás quedan igual.\n\n'
          'Queda registrado con tu nombre en la bitácora.',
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
      appBar: AppBar(title: const Text('Conteo de inventario')),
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
              SwitchListTile(
                title: const Text('Solo productos sin conteo inicial'),
                value: _soloSinConteo,
                onChanged: (valor) => setState(() => _soloSinConteo = valor),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Escribe lo que hay físicamente. Deja vacío lo que no '
                  'contaste: no cambia.',
                ),
              ),
              Expanded(
                child: ListaPorSecciones(
                  padding: const EdgeInsets.only(bottom: 24),
                  secciones: [Seccion.rejilla(_filas(visibles))],
                ),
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
                              : 'Guardar conteo ($escritos productos)',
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
          : 'En la app: ${item.stock}';
    } else if (item.sinConteoInicial) {
      estadoTexto = 'Inicial: $contado';
      estadoColor = tema.colorScheme.primary;
    } else if (diferencia == 0) {
      estadoTexto = 'Cuadra ($contado)';
      estadoColor = const Color(0xFF4ADE80);
    } else {
      estadoTexto = 'Total $contado · diferencia ${conSigno(diferencia!)}';
      estadoColor = tema.colorScheme.error;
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
