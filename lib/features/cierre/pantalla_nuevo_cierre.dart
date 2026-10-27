import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errores.dart';
import '../../core/providers.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/campos.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../inventario/calculos.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import '../inventario/widgets_inventario.dart';
import 'calculos_cierre.dart';
import 'cierre_providers.dart';
import 'widgets_cierre.dart';

/// Cierre de la noche: conteo final y dinero recaudado.
class PantallaNuevoCierre extends ConsumerStatefulWidget {
  const PantallaNuevoCierre({super.key});

  @override
  ConsumerState<PantallaNuevoCierre> createState() =>
      _PantallaNuevoCierreState();
}

class _PantallaNuevoCierreState extends ConsumerState<PantallaNuevoCierre> {
  final _cajas = <String, TextEditingController>{};
  final _sueltas = <String, TextEditingController>{};
  final _recaudos = <String, TextEditingController>{};
  final _nota = TextEditingController();
  DateTime? _jornada;
  bool _verSistema = false;
  bool _guardando = false;

  @override
  void dispose() {
    for (final control in [
      ..._cajas.values,
      ..._sueltas.values,
      ..._recaudos.values,
    ]) {
      control.dispose();
    }
    _nota.dispose();
    super.dispose();
  }

  TextEditingController _control(
    Map<String, TextEditingController> mapa,
    String id,
  ) =>
      mapa.putIfAbsent(id, TextEditingController.new);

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

  Map<String, int> _valoresRecaudo() => {
        for (final entrada in _recaudos.entries)
          if (entrada.value.text.isNotEmpty)
            entrada.key: leerEntero(entrada.value.text) ?? 0,
      };

  Future<void> _revisar(List<ProductoConStock> requeridos) async {
    final esAdmin = ref.read(esAdminProvider);
    var unidades = 0;
    var ventas = 0;
    var costo = 0;
    var conSobrante = 0;
    final contados = <String, int>{};
    for (final item in requeridos) {
      final contado = _contado(item)!;
      contados[item.producto.id] = contado;
      final r = calcularVendido(stockSistema: item.stock, contado: contado);
      unidades += r.vendido;
      ventas += r.vendido * item.producto.precioVenta;
      costo += r.vendido * item.producto.costoUnitario;
      if (r.sobrante > 0) conSobrante++;
    }
    final recaudos = _valoresRecaudo();
    final recaudado = recaudos.values.fold<int>(0, (s, v) => s + v);
    final diferencia = diferenciaCaja(recaudado: recaudado, esperado: ventas);
    final jornada = _jornada!;

    final confirmar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (contexto) {
        final tema = Theme.of(contexto);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Cierre de la ${nombreJornada(jornada).toLowerCase()}',
                  style: tema.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                FilaValor('Unidades vendidas', '$unidades'),
                if (conSobrante > 0)
                  FilaValor(
                    'Productos con más de lo esperado',
                    '$conSobrante',
                    color: colorCaja(contexto, EstadoCaja.sobrante),
                  ),
                FilaValor('Dinero recaudado', formatoPesos(recaudado)),
                if (esAdmin) ...[
                  FilaValor('Ventas según el conteo', formatoPesos(ventas)),
                  FilaValor(
                    'Diferencia',
                    textoDiferencia(diferencia),
                    color: colorCaja(contexto, estadoCaja(diferencia)),
                    destacado: true,
                  ),
                  FilaValor('Ganancia bruta', formatoPesos(ventas - costo)),
                ],
                const SizedBox(height: 8),
                const Text(
                  'Al confirmar se descuenta lo vendido del inventario. Si '
                  'hay un error, el administrador puede corregir el cierre.',
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(contexto).pop(true),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Confirmar cierre'),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(contexto).pop(false),
                  child: const Text('Revisar de nuevo'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (confirmar != true || !mounted) return;

    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final cierre = await ref.read(cierresRepositoryProvider).registrar(
            jornada: jornada,
            contados: contados,
            recaudos: recaudos,
            nota: _nota.text,
          );
      mensajero.showSnackBar(
        const SnackBar(content: Text('Noche cerrada.')),
      );
      if (mounted) context.go('/cierre/${cierre.id}');
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo cerrar: $error')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esAdmin = ref.watch(esAdminProvider);
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final cierres = ref.watch(cierresProvider).value;
    final productos = ref.watch(productosConStockProvider).value;
    final metodos = ref.watch(metodosPagoProvider).value;

    if (configuracion == null ||
        cierres == null ||
        productos == null ||
        metodos == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cerrar la noche')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final actual =
        fechaDeJornada(ahora, horaCorte: configuracion.horaCorteJornada);
    final cerradas = {
      for (final r in cierres)
        if (!r.cierre.anulado) r.cierre.jornada,
    };
    final pendientes = [actual, jornadaAnterior(actual)]
        .where((j) => !cerradas.contains(j))
        .toList();
    if (_jornada == null || !pendientes.contains(_jornada)) {
      _jornada = pendientes.isEmpty ? null : pendientes.first;
    }

    if (_jornada == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cerrar la noche')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Esta noche y la anterior ya están cerradas.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final requeridos = productos
        .where((item) => item.producto.activo && !item.sinConteoInicial)
        .toList();
    final metodosActivos = metodos.where((m) => m.activo).toList();
    final contados =
        requeridos.where((item) => _contado(item) != null).length;
    final completo = requeridos.isNotEmpty && contados == requeridos.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Cerrar la noche')),
      body: requeridos.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No hay productos con conteo inicial. Primero crea los '
                  'productos y haz el conteo de inventario.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      if (pendientes.length > 1)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              for (final j in pendientes)
                                ChoiceChip(
                                  label: Text(formatoFechaCorta(j)),
                                  selected: j == _jornada,
                                  onSelected: (_) =>
                                      setState(() => _jornada = j),
                                ),
                            ],
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Text(
                          nombreJornada(_jornada!),
                          style: tema.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: Text(
                          '1. Cuenta lo que quedó de cada producto. '
                          '2. Escribe el dinero recaudado por cada medio de '
                          'pago. La app calcula lo vendido.',
                        ),
                      ),
                      if (esAdmin)
                        SwitchListTile(
                          title: const Text('Mostrar lo que dice la app'),
                          subtitle: const Text(
                            'Apágalo para contar a ciegas. Los empleados '
                            'siempre cuentan a ciegas.',
                          ),
                          value: _verSistema,
                          onChanged: (v) => setState(() => _verSistema = v),
                        ),
                      ..._filasConteo(requeridos, esAdmin && _verSistema),
                      const EncabezadoGrupo('Dinero recaudado'),
                      for (final metodo in metodosActivos)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: CampoPesos(
                            controlador: _control(_recaudos, metodo.id),
                            etiqueta: metodo.nombre,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                        child: TextField(
                          controller: _nota,
                          decoration: const InputDecoration(
                            labelText: 'Nota del cierre (opcional)',
                            hintText: 'Algo que deba saber el administrador',
                          ),
                          maxLength: 200,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LinearProgressIndicator(
                          value: contados / requeridos.length,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Contados $contados de ${requeridos.length}',
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: completo && !_guardando
                                ? () => _revisar(requeridos)
                                : null,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              child: Text(
                                completo
                                    ? 'Revisar y cerrar'
                                    : 'Faltan ${requeridos.length - contados} '
                                        'por contar',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _filasConteo(List<ProductoConStock> items, bool verSistema) {
    final filas = <Widget>[];
    String? categoriaActual;
    for (final item in items) {
      if (item.categoria.id != categoriaActual) {
        categoriaActual = item.categoria.id;
        filas.add(EncabezadoGrupo(item.categoria.nombre));
      }
      filas.add(_filaProducto(item, verSistema));
    }
    return filas;
  }

  Widget _filaProducto(ProductoConStock item, bool verSistema) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final porCaja = producto.unidadesPorCaja;
    final contado = _contado(item);
    void alCambiar(String _) => setState(() {});

    String? estado;
    Color? color;
    if (contado != null) {
      if (verSistema) {
        final r = calcularVendido(stockSistema: item.stock, contado: contado);
        estado = r.sobrante > 0
            ? 'Contado $contado · hay ${r.sobrante} más de lo esperado'
            : 'Contado $contado · vendido ${r.vendido}';
        color = r.sobrante > 0
            ? colorCaja(context, EstadoCaja.sobrante)
            : tema.colorScheme.primary;
      } else {
        estado = 'Contado: ${describirUnidades(contado, porCaja)}';
        color = tema.colorScheme.primary;
      }
    } else if (verSistema) {
      estado = 'En la app: ${item.stock}';
    }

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
          if (estado != null) ...[
            const SizedBox(height: 4),
            Text(estado, style: TextStyle(color: color)),
          ],
        ],
      ),
    );
  }
}

