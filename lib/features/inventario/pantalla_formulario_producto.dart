import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import '../../core/widgets/adaptable.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';

/// Colores de las categorías (los mismos de la pantalla de inventario).
const _coloresCategoria = [
  Color(0xFFFFB020),
  Color(0xFF4FC3F7),
  Color(0xFFB388FF),
  Color(0xFF4ADE80),
  Color(0xFFFF8A65),
  Color(0xFFF06292),
  Color(0xFFFFD54F),
  Color(0xFF80CBC4),
];

Color _colorDe(Categoria? categoria) => categoria == null
    ? const Color(0xFF9E9E9E)
    : _coloresCategoria[categoria.orden.abs() % _coloresCategoria.length];

/// Un ícono que se parece a lo que hay en la categoría.
IconData _iconoDe(String nombreCategoria) {
  final n = nombreCategoria.toLowerCase();
  if (n.contains('cerve')) return Icons.sports_bar;
  if (n.contains('vino') || n.contains('champ')) return Icons.wine_bar;
  if (n.contains('agua') ||
      n.contains('gaseosa') ||
      n.contains('jugo') ||
      n.contains('soda')) {
    return Icons.local_drink;
  }
  if (n.contains('energ')) return Icons.bolt;
  if (n.contains('cigar')) return Icons.smoking_rooms;
  if (n.contains('hielo')) return Icons.ac_unit;
  return Icons.liquor;
}

const _presentaciones = [
  '375 ml',
  '750 ml',
  '1000 ml',
  '1750 ml',
  'Lata 330 ml',
  'Botella 330 ml',
  '1.5 L',
];

const _tamanosCaja = [6, 12, 24, 30];

/// Crear un producto ([productoId] null) o editar uno existente.
class PantallaFormularioProducto extends ConsumerWidget {
  const PantallaFormularioProducto({super.key, this.productoId});

  final String? productoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = ref.watch(categoriasProvider);
    final productos = ref.watch(productosConStockProvider);
    final titulo = productoId == null ? 'Nuevo producto' : 'Editar producto';

    if (!categorias.hasValue || !productos.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(titulo)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    Producto? existente;
    if (productoId != null) {
      for (final item in productos.value ?? const <ProductoConStock>[]) {
        if (item.producto.id == productoId) existente = item.producto;
      }
      if (existente == null) {
        return Scaffold(
          appBar: AppBar(title: Text(titulo)),
          body: const Center(child: Text('Este producto no existe.')),
        );
      }
    }

    return _Formulario(
      key: ValueKey(productoId ?? 'nuevo'),
      titulo: titulo,
      existente: existente,
      categorias: categorias.value ?? const <Categoria>[],
    );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({
    super.key,
    required this.titulo,
    required this.existente,
    required this.categorias,
  });

  final String titulo;
  final Producto? existente;
  final List<Categoria> categorias;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  late final TextEditingController _nombre;
  late final TextEditingController _presentacion;
  late final TextEditingController _costo;
  late final TextEditingController _precio;

  String? _categoriaId;

  /// Nombre de una categoría recién creada aquí, para elegirla sola
  /// cuando aparezca en la lista.
  String? _categoriaNueva;

  bool _porCaja = false;
  int _unidadesPorCaja = 24;

  /// true: el costo escrito es el de la caja completa.
  bool _costoDeCaja = false;

  int _minimo = 0;

  /// Solo al crear: cuántas hay ahora mismo (null = no lo dice).
  int? _inicial;

  bool _intentado = false;
  bool _guardando = false;

  bool get _esNuevo => widget.existente == null;

  @override
  void initState() {
    super.initState();
    final p = widget.existente;
    _nombre = TextEditingController(text: p?.nombre ?? '');
    _presentacion = TextEditingController(text: p?.presentacion ?? '');
    _costo = TextEditingController(
      text: p == null || p.costoUnitario == 0
          ? ''
          : separarMiles(p.costoUnitario),
    );
    _precio = TextEditingController(
      text: p == null || p.precioVenta == 0 ? '' : separarMiles(p.precioVenta),
    );
    _categoriaId = p?.categoriaId;
    if (p != null && p.unidadesPorCaja > 1) {
      _porCaja = true;
      _unidadesPorCaja = p.unidadesPorCaja;
    }
    _minimo = p?.stockMinimo ?? 0;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _presentacion.dispose();
    _costo.dispose();
    _precio.dispose();
    super.dispose();
  }

  /// Categorías que se pueden elegir: las activas y la actual del producto.
  List<Categoria> get _opciones => widget.categorias
      .where((c) => c.activo || c.id == _categoriaId)
      .toList();

  Categoria? get _categoria {
    for (final c in widget.categorias) {
      if (_categoriaId != null && c.id == _categoriaId) return c;
    }
    if (_categoriaNueva != null) {
      for (final c in widget.categorias) {
        if (c.nombre.toLowerCase() == _categoriaNueva!.toLowerCase()) {
          return c;
        }
      }
    }
    return null;
  }

  int get _cajaReal => _porCaja ? _unidadesPorCaja : 1;

  /// Costo de una unidad, según lo que se escribió.
  int get _costoUnidad {
    final escrito = leerEntero(_costo.text) ?? 0;
    if (_porCaja && _costoDeCaja) return (escrito / _cajaReal).round();
    return escrito;
  }

  int get _precioVenta => leerEntero(_precio.text) ?? 0;

  void _toque() => HapticFeedback.selectionClick();

  Future<void> _nuevaCategoria() async {
    final control = TextEditingController();
    final nombre = await showDialog<String>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Nueva categoría'),
        content: TextField(
          controller: control,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Ej: Tequila, Whisky'),
          onSubmitted: (v) => Navigator.of(contexto).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(control.text),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (nombre == null || nombre.trim().isEmpty || !mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await ref.read(categoriasRepositoryProvider).crear(nombre);
      setState(() {
        _categoriaId = null;
        _categoriaNueva = nombre.trim();
      });
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    }
  }

  Future<void> _escribirNumero({
    required String titulo,
    required int? actual,
    required ValueChanged<int> onListo,
  }) async {
    final control = TextEditingController(text: actual?.toString() ?? '');
    final valor = await showDialog<int>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(titulo),
        content: CampoEntero(controlador: control, etiqueta: 'Unidades'),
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
    if (valor != null) setState(() => onListo(valor));
  }

  /// Deja el formulario listo para crear otro producto: conserva la
  /// categoría y cómo se compra (caja o unidad), borra lo demás.
  void _limpiarParaOtro() {
    _nombre.clear();
    _presentacion.clear();
    _costo.clear();
    _precio.clear();
    setState(() {
      _minimo = 0;
      _inicial = null;
      _intentado = false;
    });
  }

  /// [otro] = true: después de crear, queda el formulario vacío para
  /// crear el siguiente producto sin salir.
  Future<void> _guardar({bool otro = false}) async {
    setState(() => _intentado = true);
    final categoria = _categoria;
    final String? falta;
    if (_nombre.text.trim().isEmpty) {
      falta = 'Escribe el nombre del producto.';
    } else if (categoria == null) {
      falta = 'Elige una categoría.';
    } else if (_precioVenta == 0) {
      falta = 'Escribe a cómo lo vendes.';
    } else {
      falta = null;
    }
    if (falta != null || categoria == null) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(falta ?? 'Elige una categoría.')),
      );
      return;
    }

    final datos = DatosProducto(
      nombre: _nombre.text,
      categoriaId: categoria.id,
      presentacion: _presentacion.text,
      unidadesPorCaja: _cajaReal,
      costoUnitario: _costoUnidad,
      precioVenta: _precioVenta,
      stockMinimo: _minimo,
    );

    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final repositorio = ref.read(productosRepositoryProvider);
      final existente = widget.existente;
      if (existente == null) {
        final producto = await repositorio.crear(datos);
        final inicial = _inicial;
        if (inicial != null) {
          await ref
              .read(inventarioRepositoryProvider)
              .registrarConteo({producto.id: inicial});
        }
        HapticFeedback.mediumImpact();
        mensajero.showSnackBar(
          SnackBar(
            content: Text(
              inicial == null
                  ? '${producto.nombre} creado. Falta contar cuántas hay.'
                  : '${producto.nombre} creado con $inicial unidades.',
            ),
          ),
        );
      } else {
        await repositorio.actualizar(existente, datos);
        HapticFeedback.mediumImpact();
        mensajero.showSnackBar(
          const SnackBar(content: Text('Producto actualizado')),
        );
      }
      if (!mounted) return;
      if (otro && existente == null) {
        _limpiarParaOtro();
      } else {
        context.pop();
      }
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
    final tema = Theme.of(context);
    final categoria = _categoria;
    final color = _colorDe(categoria);
    final faltaNombre = _intentado && _nombre.text.trim().isEmpty;
    final faltaCategoria = _intentado && categoria == null;
    final faltaPrecio = _intentado && _precioVenta == 0;
    final ganancia = _precioVenta - _costoUnidad;

    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      bottomNavigationBar: Material(
        color: tema.colorScheme.surfaceContainer,
        elevation: 8,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                if (_esNuevo) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          _guardando ? null : () => _guardar(otro: true),
                      icon: const Icon(Icons.playlist_add),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'Crear y otro',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _guardando ? null : _guardar,
                    icon: _guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(_esNuevo ? Icons.add : Icons.check),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        _esNuevo ? 'Crear producto' : 'Guardar cambios',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListaPorSecciones(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        secciones: [
          Seccion.ancha([
            _Vista(
              nombre: _nombre.text.trim(),
              presentacion: _presentacion.text.trim(),
              categoria: categoria?.nombre,
              color: color,
              costo: _costoUnidad,
              precio: _precioVenta,
              porCaja: _cajaReal,
            ),
            const SizedBox(height: 24),
          ]),
          Seccion([
            // 1. Nombre y presentación
            const _Titulo(icono: Icons.edit_outlined, texto: '¿Cómo se llama?'),
            TextField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              style: tema.textTheme.titleMedium,
              decoration: InputDecoration(
                hintText: 'Ej: Aguardiente Antioqueño Tapa Azul',
                errorText: faltaNombre ? 'Escribe el nombre.' : null,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 4),
            Text('Tamaño o presentación', style: tema.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in _presentaciones)
                  ChoiceChip(
                    label: Text(p),
                    selected: _presentacion.text == p,
                    onSelected: (sel) {
                      _toque();
                      setState(() => _presentacion.text = sel ? p : '');
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _presentacion,
              maxLength: 30,
              decoration: const InputDecoration(
                hintText: 'Otra (escríbela)',
                prefixIcon: Icon(Icons.straighten),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            // 2. Categoría
            _Titulo(
              icono: Icons.category_outlined,
              texto: '¿Qué es?',
              error: faltaCategoria ? 'Elige una' : null,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _opciones)
                  _ChipCategoria(
                    nombre: c.nombre,
                    color: _colorDe(c),
                    icono: _iconoDe(c.nombre),
                    seleccionado: categoria?.id == c.id,
                    onTap: () {
                      _toque();
                      setState(() {
                        _categoriaId = c.id;
                        _categoriaNueva = null;
                      });
                    },
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Nueva'),
                  onPressed: _nuevaCategoria,
                ),
              ],
            ),
            const SizedBox(height: 28),
          ]),
          Seccion([
            // 3. Cómo se compra
            const _Titulo(
              icono: Icons.local_shipping_outlined,
              texto: '¿Cómo lo compras?',
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.liquor_outlined),
                  label: Text('Por unidad'),
                ),
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.inventory_2_outlined),
                  label: Text('Caja o paca'),
                ),
              ],
              selected: {_porCaja},
              onSelectionChanged: (s) {
                _toque();
                setState(() {
                  _porCaja = s.first;
                  if (!_porCaja) _costoDeCaja = false;
                });
              },
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: !_porCaja
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Cuántas trae cada caja?',
                      style: tema.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            children: [
                              for (final t in _tamanosCaja)
                                ChoiceChip(
                                  label: Text('$t'),
                                  selected: _unidadesPorCaja == t,
                                  onSelected: (_) {
                                    _toque();
                                    setState(() => _unidadesPorCaja = t);
                                  },
                                ),
                            ],
                          ),
                        ),
                        _Contador(
                          valor: _unidadesPorCaja,
                          minimo: 2,
                          onCambio: (v) =>
                              setState(() => _unidadesPorCaja = v),
                          onEscribir: () => _escribirNumero(
                            titulo: 'Unidades por caja',
                            actual: _unidadesPorCaja,
                            onListo: (v) =>
                            _unidadesPorCaja = v < 2 ? 2 : v,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ]),
          Seccion([
            // 4. Costo
            const _Titulo(
              icono: Icons.payments_outlined,
              texto: '¿A cómo lo compras?',
            ),
            if (_porCaja) ...[
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Precio por unidad')),
                  ButtonSegment(value: true, label: Text('Precio por caja')),
                ],
                selected: {_costoDeCaja},
                onSelectionChanged: (s) {
                  _toque();
                  setState(() => _costoDeCaja = s.first);
                },
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _costo,
              keyboardType: TextInputType.number,
              inputFormatters: [FormateadorMiles()],
              style: tema.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
              decoration: InputDecoration(
                prefixText: r'$ ',
                hintText: '0',
                helperText: _costoDeCaja && _porCaja
                    ? 'Cada unidad te sale a ${formatoPesos(_costoUnidad)}'
                    : 'Al registrar compras se actualiza solo.',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 28),
            // 5. Precio de venta
            _Titulo(
              icono: Icons.sell_outlined,
              texto: '¿A cómo lo vendes?',
              error: faltaPrecio ? 'Falta' : null,
            ),
            TextField(
              controller: _precio,
              keyboardType: TextInputType.number,
              inputFormatters: [FormateadorMiles()],
              style: tema.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
              decoration: InputDecoration(
                prefixText: r'$ ',
                hintText: '0',
                helperText: 'Precio de una unidad en la discoteca.',
                errorText: faltaPrecio ? 'Escribe a cómo lo vendes' : null,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (_precioVenta > 0 && _costoUnidad > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (ganancia < 0
                        ? tema.colorScheme.error
                        : const Color(0xFF4ADE80))
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        ganancia < 0 ? Icons.trending_down : Icons.trending_up,
                        color: ganancia < 0
                            ? tema.colorScheme.error
                            : const Color(0xFF4ADE80),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ganancia < 0
                              ? 'Lo vendes por debajo de lo que te cuesta: '
                              'pierdes ${formatoPesos(-ganancia)} por unidad.'
                              : 'Ganas ${formatoPesos(ganancia)} por unidad '
                              '(${(ganancia * 100 / _precioVenta).round()} %).',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 28),
          ]),
          Seccion([
            // 6. Mínimo
            const _Titulo(
              icono: Icons.notifications_active_outlined,
              texto: 'Avísame cuando queden',
            ),
            _FilaContador(
              texto: _minimo == 0
                  ? 'Sin aviso'
                  : '$_minimo ${_minimo == 1 ? 'unidad' : 'unidades'} o menos',
              ayuda: 'Aparece como "por agotarse" en el inventario.',
              contador: _Contador(
                valor: _minimo,
                minimo: 0,
                onCambio: (v) => setState(() => _minimo = v),
                onEscribir: () => _escribirNumero(
                  titulo: 'Mínimo antes de comprar',
                  actual: _minimo,
                  onListo: (v) => _minimo = v,
                ),
              ),
            ),
            // 7. Cantidad inicial (solo al crear)
            if (_esNuevo) ...[
              const SizedBox(height: 28),
              const _Titulo(
                icono: Icons.fact_check_outlined,
                texto: '¿Cuántas tienes ahora?',
              ),
              _FilaContador(
                texto: _inicial == null
                    ? 'Lo cuento después'
                    : '$_inicial ${_inicial == 1 ? 'unidad' : 'unidades'}',
                ayuda: _inicial == null
                    ? 'Toca + para registrar lo que hay en la discoteca.'
                    : 'Queda como inventario inicial.',
                contador: _Contador(
                  valor: _inicial ?? 0,
                  minimo: 0,
                  pasoGrande: _porCaja ? _unidadesPorCaja : null,
                  onCambio: (v) => setState(() => _inicial = v),
                  onEscribir: () => _escribirNumero(
                    titulo: '¿Cuántas hay ahora?',
                    actual: _inicial,
                    onListo: (v) => _inicial = v,
                  ),
                ),
              ),
              if (_inicial != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => setState(() => _inicial = null),
                    child: const Text('Mejor lo cuento después'),
                  ),
                ),
            ],
          ]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas
// ---------------------------------------------------------------------------

/// Tarjeta que muestra cómo va quedando el producto.
class _Vista extends StatelessWidget {
  const _Vista({
    required this.nombre,
    required this.presentacion,
    required this.categoria,
    required this.color,
    required this.costo,
    required this.precio,
    required this.porCaja,
  });

  final String nombre;
  final String presentacion;
  final String? categoria;
  final Color color;
  final int costo;
  final int precio;
  final int porCaja;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final detalle = [
      if (presentacion.isNotEmpty) presentacion,
      categoria ?? 'Sin categoría',
      if (porCaja > 1) 'caja x$porCaja',
    ].join(' · ');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.35),
            color.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(18),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Icon(
                _iconoDe(categoria ?? ''),
                key: ValueKey(categoria),
                color: color,
                size: 32,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre.isEmpty ? 'Nombre del producto' : nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: nombre.isEmpty
                        ? tema.colorScheme.onSurfaceVariant
                        : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detalle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Etiqueta(
                      color: color,
                      texto: costo == 0
                          ? 'Sin costo'
                          : 'Compra ${formatoPesos(costo)}',
                    ),
                    _Etiqueta(
                      color: const Color(0xFF4ADE80),
                      texto: precio == 0
                          ? 'Sin precio de venta'
                          : 'Venta ${formatoPesos(precio)}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.color, required this.texto});

  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo({required this.icono, required this.texto, this.error});

  final IconData icono;
  final String texto;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icono, size: 20, color: tema.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(
                color: tema.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChipCategoria extends StatelessWidget {
  const _ChipCategoria({
    required this.nombre,
    required this.color,
    required this.icono,
    required this.seleccionado,
    required this.onTap,
  });

  final String nombre;
  final Color color;
  final IconData icono;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return AnimatedScale(
      scale: seleccionado ? 1.05 : 1,
      duration: const Duration(milliseconds: 180),
      child: Material(
        color: seleccionado
            ? color.withValues(alpha: 0.25)
            : tema.colorScheme.surfaceContainer,
        shape: StadiumBorder(
          side: BorderSide(
            color: seleccionado ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icono, size: 18, color: color),
                const SizedBox(width: 6),
                Text(
                  nombre,
                  style: TextStyle(
                    fontWeight:
                    seleccionado ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila con un texto a la izquierda y un contador − n + a la derecha.
class _FilaContador extends StatelessWidget {
  const _FilaContador({
    required this.texto,
    required this.ayuda,
    required this.contador,
  });

  final String texto;
  final String ayuda;
  final Widget contador;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: Text(
                    texto,
                    key: ValueKey(texto),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  ayuda,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          contador,
        ],
      ),
    );
  }
}

class _Contador extends StatelessWidget {
  const _Contador({
    required this.valor,
    required this.minimo,
    required this.onCambio,
    required this.onEscribir,
    this.pasoGrande,
  });

  final int valor;
  final int minimo;
  final ValueChanged<int> onCambio;
  final VoidCallback onEscribir;

  /// Si se da, mantener presionado + suma este número (una caja).
  final int? pasoGrande;

  void _cambiar(int delta) {
    final nuevo = valor + delta;
    if (nuevo < minimo) {
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.selectionClick();
    onCambio(nuevo);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: valor > minimo ? () => _cambiar(-1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        GestureDetector(
          onTap: onEscribir,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (hijo, animacion) =>
                ScaleTransition(scale: animacion, child: hijo),
            child: SizedBox(
              key: ValueKey(valor),
              width: 44,
              child: Text(
                '$valor',
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
        GestureDetector(
          onLongPress: pasoGrande == null ? null : () => _cambiar(pasoGrande!),
          child: IconButton.filledTonal(
            onPressed: () => _cambiar(1),
            icon: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
