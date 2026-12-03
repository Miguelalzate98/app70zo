import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/errores.dart';
import '../../core/providers.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/adaptable.dart';
import '../../core/widgets/campos.dart';
import '../../core/widgets/guardado.dart';
import '../../core/widgets/lector_codigo.dart';
import '../../core/theme/tema.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../avisos/servicio_avisos.dart';
import '../cuenta/cuenta_providers.dart';
import '../inventario/codigos_barras.dart';
import '../inventario/fotos_productos.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import '../inventario/widgets_inventario.dart' show iconoCategoria;
import 'calculos_cierre.dart';
import 'cierre_providers.dart';
import 'widgets_cierre.dart';

Color get _verde => Colores70zo.verde;
Color get _rojo => Colores70zo.rojo;

String _nombreProducto(ProductoConStock item) =>
    item.producto.presentacion.isEmpty
        ? item.producto.nombre
        : '${item.producto.nombre} · ${item.producto.presentacion}';

/// Cierre de la noche: se anota lo que se vendió de cada artículo.
class PantallaNuevoCierre extends ConsumerStatefulWidget {
  const PantallaNuevoCierre({super.key});

  @override
  ConsumerState<PantallaNuevoCierre> createState() =>
      _PantallaNuevoCierreState();
}

class _PantallaNuevoCierreState extends ConsumerState<PantallaNuevoCierre> {
  /// id del producto -> unidades vendidas.
  final _vendidas = <String, int>{};
  final _recaudos = <String, TextEditingController>{};
  final _nota = TextEditingController();
  final _buscador = TextEditingController();
  String _busqueda = '';
  DateTime? _jornada;
  bool _verDinero = false;

  /// Se pone en true si se intentó cerrar con la caja descuadrada y sin nota.
  bool _faltaNota = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    // Trae lo que haya guardado otro dispositivo: si ya cerró una noche,
    // esa noche no aparece aquí como pendiente.
    Future.microtask(() => ref.read(nubeProvider.notifier).sincronizar());
  }

  @override
  void dispose() {
    for (final control in _recaudos.values) {
      control.dispose();
    }
    _nota.dispose();
    _buscador.dispose();
    super.dispose();
  }

  TextEditingController _controlRecaudo(String id) =>
      _recaudos.putIfAbsent(id, TextEditingController.new);

  /// Si se apagó "Anotar el dinero recibido", no se cuenta lo escrito.
  Map<String, int> _valoresRecaudo() => {
    if (_verDinero)
    for (final entrada in _recaudos.entries)
      if (entrada.value.text.isNotEmpty)
        entrada.key: leerEntero(entrada.value.text) ?? 0,
  };

  /// Tarjeta del dinero recibido con el cuadre en vivo, y la nota del cierre.
  /// Si la caja no cuadra, la nota se vuelve obligatoria.
  List<Widget> _seccionDinero(List<MetodoPago> metodosActivos, int venta) {
    final recaudos = _valoresRecaudo();
    final recibido = recaudos.values.fold<int>(0, (s, v) => s + v);
    final descuadre = recaudos.isNotEmpty && recibido != venta;
    final error = _faltaNota && descuadre && _nota.text.trim().isEmpty;
    return [
      Card(
        child: Column(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.payments_outlined),
              title: const Text('Anotar el dinero recibido'),
              subtitle: const Text('Para saber si la caja cuadra.'),
              value: _verDinero,
              onChanged: (v) => setState(() => _verDinero = v),
            ),
            if (_verDinero) ...[
              for (final metodo in metodosActivos)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: CampoPesos(
                    controlador: _controlRecaudo(metodo.id),
                    etiqueta: metodo.nombre,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              if (recaudos.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: CuadreCaja(esperado: venta, recibido: recibido),
                ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _nota,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: descuadre
              ? 'Nota obligatoria: ¿qué pasó?'
              : 'Nota del cierre (opcional)',
          prefixIcon: const Icon(Icons.notes),
          errorText: error ? 'Escribe qué pasó con la diferencia' : null,
        ),
        maxLength: 200,
        maxLines: 2,
      ),
    ];
  }

  /// Leyó un código con la cámara: suma 1 vendida a ese producto.
  void _sumarPorCodigo(String codigo, List<ProductoConStock> requeridos) {
    final codigos = ref.read(codigosBarrasProvider).value ?? const {};
    final id = productoConCodigo(codigos, codigo);
    ProductoConStock? item;
    for (final r in requeridos) {
      if (r.producto.id == id) item = r;
    }
    final mensajero = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (item == null) {
      HapticFeedback.heavyImpact();
      mensajero.showSnackBar(
        SnackBar(
          content: Text(
            'El código $codigo no es de ningún producto. Agrégalo en '
            'Inventario → Editar producto.',
          ),
        ),
      );
      return;
    }
    final antes = _vendidas[item.producto.id] ?? 0;
    _cambiar(item, 1);
    final ahora = _vendidas[item.producto.id] ?? 0;
    if (ahora > antes) {
      mensajero.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('+1 ${_nombreProducto(item)} · van $ahora'),
        ),
      );
    }
  }

  void _cambiar(ProductoConStock item, int delta) {
    final id = item.producto.id;
    final maximo = item.stock < 0 ? 0 : item.stock;
    final actual = _vendidas[id] ?? 0;
    final nuevo = (actual + delta).clamp(0, maximo);
    if (nuevo == actual) {
      HapticFeedback.heavyImpact();
      if (delta > 0) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Solo hay $maximo de ${item.producto.nombre} en el inventario.',
              ),
            ),
          );
      }
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      if (nuevo == 0) {
        _vendidas.remove(id);
      } else {
        _vendidas[id] = nuevo;
      }
    });
  }

  Future<void> _escribir(ProductoConStock item) async {
    final maximo = item.stock < 0 ? 0 : item.stock;
    final control = TextEditingController(
      text: '${_vendidas[item.producto.id] ?? ''}',
    );
    final valor = await showDialog<int>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(_nombreProducto(item)),
        content: CampoEntero(
          controlador: control,
          etiqueta: 'Unidades vendidas',
          ayuda: 'Hay $maximo en el inventario',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(contexto).pop(leerEntero(control.text) ?? 0),
            child: const Text('Listo'),
          ),
        ],
      ),
    );
    if (valor == null) return;
    setState(() {
      final limitado = valor.clamp(0, maximo);
      if (limitado == 0) {
        _vendidas.remove(item.producto.id);
      } else {
        _vendidas[item.producto.id] = limitado;
      }
    });
  }

  Future<void> _confirmar(List<ProductoConStock> requeridos) async {
    final esAdmin = ref.read(esAdminProvider);
    final jornada = _jornada!;
    final vendidos = requeridos
        .where((i) => (_vendidas[i.producto.id] ?? 0) > 0)
        .toList();
    var unidades = 0;
    var venta = 0;
    var costo = 0;
    for (final item in vendidos) {
      final n = _vendidas[item.producto.id]!;
      unidades += n;
      venta += n * item.producto.precioVenta;
      costo += n * item.producto.costoUnitario;
    }
    final recaudos = _valoresRecaudo();
    final recaudado = recaudos.values.fold<int>(0, (s, v) => s + v);
    final diferencia = diferenciaCaja(recaudado: recaudado, esperado: venta);
    final anotoDinero = recaudos.isNotEmpty;
    if (anotoDinero && diferencia != 0 && _nota.text.trim().isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() => _faltaNota = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'La caja no cuadra (${textoDiferencia(diferencia)}). '
              'Escribe en la nota qué pasó antes de cerrar.',
            ),
          ),
        );
      return;
    }

    final confirmar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (contexto) {
        final tema = Theme.of(contexto);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(contexto).height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '¿Cerramos la ${nombreJornada(jornada).toLowerCase()}?',
                    style: tema.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  if (vendidos.isEmpty)
                    const Text('No anotaste ninguna venta esta noche.')
                  else
                    for (final item in vendidos)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                '${_vendidas[item.producto.id]}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: tema.colorScheme.primary,
                                ),
                              ),
                            ),
                            Expanded(child: Text(_nombreProducto(item))),
                            Text(
                              formatoPesos(
                                _vendidas[item.producto.id]! *
                                    item.producto.precioVenta,
                              ),
                              style:
                              const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                  const Divider(height: 24),
                  FilaValor('Unidades vendidas', '$unidades'),
                  FilaValor(
                    'Total de venta',
                    formatoPesos(venta),
                    destacado: true,
                    color: _verde,
                  ),
                  if (anotoDinero) ...[
                    const SizedBox(height: 12),
                    CuadreCaja(esperado: venta, recibido: recaudado),
                    if (_nota.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Nota: ${_nota.text.trim()}',
                        style: TextStyle(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                  ],
                  if (esAdmin)
                    FilaValor('Ganancia', formatoPesos(venta - costo)),
                  const SizedBox(height: 12),
                  Text(
                    'Al confirmar, estas unidades se descuentan solas del '
                        'inventario.',
                    style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _verde,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () => Navigator.of(contexto).pop(true),
                    icon: const Icon(Icons.check),
                    label: const Padding(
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
          ),
        );
      },
    );
    if (confirmar != true || !mounted) return;

    // Lo que queda = lo que había - lo vendido. Así el inventario se
    // actualiza solo con el cierre.
    final contados = {
      for (final item in requeridos)
        item.producto.id: (item.stock < 0 ? 0 : item.stock) -
            (_vendidas[item.producto.id] ?? 0),
    };

    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    final nube = ref.read(nubeProvider.notifier);
    try {
      // Justo antes de guardar, mira si otro dispositivo (por ejemplo, el
      // iPad) ya cerró esta noche. Si fue así, el cierre no se repite.
      await nube.revisarAntesDeCerrar();
      // Si en ese momento llegaron compras o salidas de otro dispositivo,
      // el inventario cambió: mejor revisar antes de cerrar.
      final ahoraHay = await consultarStock(
        ref.read(baseDatosProvider),
        [for (final item in requeridos) item.producto.id],
      );
      final cambio = requeridos.any(
        (item) => (ahoraHay[item.producto.id] ?? 0) != item.stock,
      );
      if (cambio) {
        mensajero.showSnackBar(
          const SnackBar(
            content: Text(
              'Llegaron cambios de otro dispositivo y el inventario se '
              'actualizó. Revisa las cantidades y vuelve a tocar Cerrar.',
            ),
          ),
        );
        return;
      }
      final cierre = await ref.read(cierresRepositoryProvider).registrar(
        jornada: jornada,
        contados: contados,
        recaudos: recaudos,
        nota: _nota.text,
      );
      HapticFeedback.mediumImpact();
      if (mounted) celebrarGuardado(context);
      // Se guarda ya en el Drive para que los otros dispositivos lo vean.
      unawaited(nube.subir());
      mensajero.showSnackBar(
        SnackBar(
          content: Text('Noche cerrada. Venta total: ${formatoPesos(venta)}'),
        ),
      );
      // "recien": la pantalla del cierre ofrece mandar el resumen.
      if (mounted) context.go('/cierre/${cierre.id}?recien=1');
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

  bool _coincide(ProductoConStock item) {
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

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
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
    final anterior = jornadaAnterior(actual);
    final dias = ref.read(preferenciasAvisosProvider).value?.dias;
    // Todas las noches sin cerrar: la de ahora, la anterior y las que
    // quedaron atrasadas (de los días que abre). La más reciente primero.
    final pendientes = {
      actual,
      anterior,
      ...nochesAtrasadas(actual: actual, cerradas: cerradas, dias: dias),
    }.where((j) => !cerradas.contains(j)).toList()
      ..sort((a, b) => b.compareTo(a));
    if (_jornada == null || !pendientes.contains(_jornada)) {
      _jornada = nocheParaCerrar(
        ahora: ahora,
        actual: actual,
        cerradas: cerradas,
        dias: dias,
      ) ??
          (pendientes.isEmpty ? null : pendientes.first);
    }

    if (_jornada == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cerrar la noche')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _EstadoHorario(ahora: ahora),
            const SizedBox(height: 32),
            Icon(Icons.check_circle_outline, size: 56, color: _verde),
            const SizedBox(height: 12),
            const Text(
              'No hay noches pendientes por cerrar.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final requeridos = productos
        .where((item) => item.producto.activo && !item.sinConteoInicial)
        .toList();
    final metodosActivos = metodos.where((m) => m.activo).toList();

    var unidades = 0;
    var venta = 0;
    for (final item in requeridos) {
      final n = _vendidas[item.producto.id] ?? 0;
      unidades += n;
      venta += n * item.producto.precioVenta;
    }
    final sinPrecio =
        requeridos.where((i) => i.producto.precioVenta == 0).length;

    // Lista por categoría, filtrada por la búsqueda. Cada categoría es un
    // grupo: en el celular van uno debajo del otro y en pantallas grandes,
    // en dos columnas.
    final visibles = requeridos.where(_coincide).toList();
    final grupos = <Widget>[];
    var filasGrupo = <Widget>[];
    String? categoriaActual;
    void cerrarGrupo() {
      if (filasGrupo.isEmpty) return;
      grupos.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: filasGrupo,
        ),
      );
      filasGrupo = <Widget>[];
    }

    for (final item in visibles) {
      if (item.categoria.id != categoriaActual) {
        cerrarGrupo();
        categoriaActual = item.categoria.id;
        filasGrupo.add(_EncabezadoCategoria(nombre: item.categoria.nombre));
      }
      filasGrupo.add(
        _FilaVenta(
          item: item,
          vendidas: _vendidas[item.producto.id] ?? 0,
          onMenos: () => _cambiar(item, -1),
          onMas: () => _cambiar(item, 1),
          onEscribir: () => _escribir(item),
        ),
      );
    }
    cerrarGrupo();
    final productosPorCategoria = RejillaAdaptable(
      anchoMinimo: 380,
      maxColumnas: 2,
      espacio: 24,
      espacioVertical: 0,
      children: grupos,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Cerrar la noche')),
      bottomNavigationBar: requeridos.isEmpty
          ? null
          : _BarraVenta(
        unidades: unidades,
        venta: venta,
        guardando: _guardando,
        onCerrar: () => _confirmar(requeridos),
      ),
      body: requeridos.isEmpty
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Todavía no hay productos con unidades en el inventario. '
                'Crea los productos y registra cuántas hay.',
            textAlign: TextAlign.center,
          ),
        ),
      )
          : LayoutBuilder(
        builder: (context, limites) {
          // Computador o tableta: los artículos a la izquierda (en dos
          // columnas) y la noche, el dinero y la nota a la derecha.
          if (limites.maxWidth >= 820) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                DosColumnas(
                  anchoLateral: 380,
                  principal: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _buscador,
                        decoration: InputDecoration(
                          hintText: 'Buscar artículo',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: _busqueda.isEmpty
                              ? BotonLeerCodigo(
                                  onCodigo: (c) =>
                                      _sumarPorCodigo(c, requeridos),
                                )
                              : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _buscador.clear();
                              setState(() => _busqueda = '');
                            },
                          ),
                        ),
                        onChanged: (texto) => setState(() => _busqueda = texto),
                      ),
                      if (visibles.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No hay artículos con ese nombre.')),
                        ),
                      productosPorCategoria,
                    ],
                  ),
                  lateral: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _EstadoHorario(ahora: ahora),
                      const SizedBox(height: 16),
                      if (pendientes.length > 1) ...[
                        Text(
                          pendientes.length > 2
                              ? 'Tienes ${pendientes.length} noches sin cerrar. Elige '
                                  'cuál vas a cerrar:'
                              : 'Elige qué noche vas a cerrar:',
                          style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final j in pendientes)
                              ChoiceChip(
                                label: Text(formatoFechaCorta(j)),
                                selected: j == _jornada,
                                onSelected: (_) => setState(() => _jornada = j),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        nombreJornada(_jornada!),
                        style: tema.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Toca + en cada artículo que se vendió esta noche.',
                        style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                      ),
                      if (sinPrecio > 0) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: tema.colorScheme.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '$sinPrecio ${sinPrecio == 1 ? 'producto no tiene' : 'productos no tienen'} '
                                'precio de venta: no suman al total. Ponles precio en '
                                'Inventario → Editar producto.',
                            style: TextStyle(color: tema.colorScheme.error),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      ..._seccionDinero(metodosActivos, venta),
                    ],
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _EstadoHorario(ahora: ahora),
              const SizedBox(height: 16),
              if (pendientes.length > 1) ...[
                Text(
                  pendientes.length > 2
                      ? 'Tienes ${pendientes.length} noches sin cerrar. Elige '
                          'cuál vas a cerrar:'
                      : 'Elige qué noche vas a cerrar:',
                  style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final j in pendientes)
                      ChoiceChip(
                        label: Text(formatoFechaCorta(j)),
                        selected: j == _jornada,
                        onSelected: (_) => setState(() => _jornada = j),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Text(
                nombreJornada(_jornada!),
                style: tema.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                'Toca + en cada artículo que se vendió esta noche.',
                style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
              ),
              if (sinPrecio > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '$sinPrecio ${sinPrecio == 1 ? 'producto no tiene' : 'productos no tienen'} '
                        'precio de venta: no suman al total. Ponles precio en '
                        'Inventario → Editar producto.',
                    style: TextStyle(color: tema.colorScheme.error),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _buscador,
                decoration: InputDecoration(
                  hintText: 'Buscar artículo',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _busqueda.isEmpty
                      ? BotonLeerCodigo(
                          onCodigo: (c) => _sumarPorCodigo(c, requeridos),
                        )
                      : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _buscador.clear();
                      setState(() => _busqueda = '');
                    },
                  ),
                ),
                onChanged: (texto) => setState(() => _busqueda = texto),
              ),
              if (visibles.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No hay artículos con ese nombre.')),
                ),
              productosPorCategoria,
              const SizedBox(height: 20),

              ..._seccionDinero(metodosActivos, venta),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas
// ---------------------------------------------------------------------------

/// Verde si la discoteca está abierta (4 p. m. a 4 a. m.), rojo si no.
class _EstadoHorario extends StatelessWidget {
  const _EstadoHorario({required this.ahora});

  final DateTime ahora;

  @override
  Widget build(BuildContext context) {
    final abierta = discotecaAbierta(ahora);
    // De madrugada o de día, con la discoteca cerrada, la noche ya terminó:
    // es justo el momento de cerrarla.
    final termino = !abierta && ahora.hour < horaApertura;
    final color = abierta
        ? _verde
        : termino
            ? const Color(0xFFFF8A4C)
            : _rojo;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          _Punto(color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  abierta
                      ? 'ABIERTA AHORA'
                      : termino
                          ? 'LA NOCHE YA TERMINÓ'
                          : 'CERRADA AHORA',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 16,
                  ),
                ),
                Text(
                  termino
                      ? 'Es buen momento para cerrarla: anota lo que se vendió.'
                      : 'Horario: 4:00 p. m. a 4:00 a. m. · '
                          '${textoProximoCambio(ahora)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Punto que late.
class _Punto extends StatefulWidget {
  const _Punto({required this.color});

  final Color color;

  @override
  State<_Punto> createState() => _PuntoState();
}

class _PuntoState extends State<_Punto> with SingleTickerProviderStateMixin {
  late final AnimationController _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_animacion),
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.6),
              blurRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}

class _EncabezadoCategoria extends StatelessWidget {
  const _EncabezadoCategoria({required this.nombre});

  final String nombre;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
      child: Text(
        nombre.toUpperCase(),
        style: tema.textTheme.labelLarge?.copyWith(
          color: tema.colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _FilaVenta extends StatelessWidget {
  const _FilaVenta({
    required this.item,
    required this.vendidas,
    required this.onMenos,
    required this.onMas,
    required this.onEscribir,
  });

  final ProductoConStock item;
  final int vendidas;
  final VoidCallback onMenos;
  final VoidCallback onMas;
  final VoidCallback onEscribir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final elegido = vendidas > 0;
    final sinPrecio = producto.precioVenta == 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: elegido
            ? _verde.withValues(alpha: 0.10)
            : tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: elegido ? _verde.withValues(alpha: 0.6) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          FotoProducto(
            productoId: producto.id,
            lado: 52,
            sinFoto: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: tema.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                iconoCategoria(item.categoria.nombre),
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nombreProducto(item),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    sinPrecio
                        ? 'Sin precio'
                        : '${formatoPesos(producto.precioVenta)} c/u',
                    'hay ${item.stock}',
                  ].join(' · '),
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: sinPrecio
                        ? tema.colorScheme.error
                        : tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (elegido && !sinPrecio)
                  Text(
                    formatoPesos(vendidas * producto.precioVenta),
                    style: TextStyle(
                      color: _verde,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
              ],
            ),
          ),
          // Botones grandes: se usan de noche, rápido y con poca luz.
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton.outlined(
              onPressed: elegido ? onMenos : null,
              tooltip: 'Una menos',
              icon: const Icon(Icons.remove_rounded, size: 26),
            ),
          ),
          GestureDetector(
            onTap: onEscribir,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              transitionBuilder: (hijo, animacion) =>
                  ScaleTransition(scale: animacion, child: hijo),
              child: SizedBox(
                key: ValueKey(vendidas),
                width: 56,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$vendidas',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color:
                          elegido ? _verde : tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 56,
            height: 56,
            child: IconButton.filled(
              onPressed: onMas,
              tooltip: 'Una más',
              style: IconButton.styleFrom(
                backgroundColor: _verde,
                foregroundColor: Colors.black,
              ),
              icon: const Icon(Icons.add_rounded, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra fija abajo: total de venta de la noche y botón para cerrar.
class _BarraVenta extends StatelessWidget {
  const _BarraVenta({
    required this.unidades,
    required this.venta,
    required this.guardando,
    required this.onCerrar,
  });

  final int unidades;
  final int venta;
  final bool guardando;
  final VoidCallback onCerrar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Material(
      color: tema.colorScheme.surfaceContainer,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total de venta',
                          style: tema.textTheme.labelLarge?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '$unidades '
                              '${unidades == 1 ? 'artículo vendido' : 'artículos vendidos'}',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      formatoPesos(venta),
                      key: ValueKey(venta),
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: _verde,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: tema.colorScheme.primary,
                  ),
                  onPressed: guardando ? null : onCerrar,
                  icon: guardando
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.nightlife),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Cerrar la noche'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
