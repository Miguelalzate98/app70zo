import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import 'calculos.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';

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
    final listaCategorias = categorias.value ?? const <Categoria>[];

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
      categorias: listaCategorias,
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
  final _formulario = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _presentacion;
  late final TextEditingController _porCaja;
  late final TextEditingController _costo;
  late final TextEditingController _precio;
  late final TextEditingController _minimo;
  String? _categoriaId;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existente;
    _nombre = TextEditingController(text: p?.nombre ?? '');
    _presentacion = TextEditingController(text: p?.presentacion ?? '');
    _porCaja = TextEditingController(text: '${p?.unidadesPorCaja ?? 1}');
    _costo = TextEditingController(
      text: p == null || p.costoUnitario == 0
          ? ''
          : separarMiles(p.costoUnitario),
    );
    _precio = TextEditingController(
      text:
          p == null || p.precioVenta == 0 ? '' : separarMiles(p.precioVenta),
    );
    _minimo = TextEditingController(text: '${p?.stockMinimo ?? 0}');
    _categoriaId = p?.categoriaId;
  }

  @override
  void dispose() {
    for (final control in [
      _nombre,
      _presentacion,
      _porCaja,
      _costo,
      _precio,
      _minimo,
    ]) {
      control.dispose();
    }
    super.dispose();
  }

  /// Categorías que se pueden elegir: las activas y la actual del producto.
  List<Categoria> get _opcionesCategoria => widget.categorias
      .where((c) => c.activo || c.id == _categoriaId)
      .toList();

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;

    final datos = DatosProducto(
      nombre: _nombre.text,
      categoriaId: _categoriaId ?? '',
      presentacion: _presentacion.text,
      unidadesPorCaja: leerEntero(_porCaja.text) ?? 1,
      costoUnitario: leerEntero(_costo.text) ?? 0,
      precioVenta: leerEntero(_precio.text) ?? 0,
      stockMinimo: leerEntero(_minimo.text) ?? 0,
    );

    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final repositorio = ref.read(productosRepositoryProvider);
      final existente = widget.existente;
      if (existente == null) {
        await repositorio.crear(datos);
        mensajero.showSnackBar(
          const SnackBar(
            content: Text(
              'Producto creado. Registra su cantidad en Conteo de inventario.',
            ),
          ),
        );
      } else {
        await repositorio.actualizar(existente, datos);
        mensajero.showSnackBar(
          const SnackBar(content: Text('Producto actualizado')),
        );
      }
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

  String? _requerido(String? valor, String mensaje) =>
      (valor ?? '').trim().isEmpty ? mensaje : null;

  @override
  Widget build(BuildContext context) {
    final costo = leerEntero(_costo.text) ?? 0;
    final precio = leerEntero(_precio.text) ?? 0;
    final margenVenta = margen(costo: costo, precio: precio);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: Form(
        key: _formulario,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Aguardiente Antioqueño Tapa Azul',
              ),
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              validator: (v) => _requerido(v, 'Escribe el nombre.'),
            ),
            TextFormField(
              controller: _presentacion,
              decoration: const InputDecoration(
                labelText: 'Presentación',
                hintText: '750 ml, Botella 375 ml, Lata 330 ml',
              ),
              maxLength: 30,
            ),
            DropdownButtonFormField<String>(
              initialValue: _categoriaId,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: [
                for (final categoria in _opcionesCategoria)
                  DropdownMenuItem(
                    value: categoria.id,
                    child: Text(categoria.nombre),
                  ),
              ],
              onChanged: (valor) => setState(() => _categoriaId = valor),
              validator: (valor) => valor == null ? 'Elige una categoría.' : null,
            ),
            const SizedBox(height: 16),
            CampoEntero(
              controlador: _porCaja,
              etiqueta: 'Unidades por caja o paca',
              ayuda: 'Por ejemplo, 24 para una paca de cerveza. '
                  'Pon 1 si se compra por unidad.',
              validador: (v) => (leerEntero(v ?? '') ?? 0) < 1
                  ? 'Debe ser 1 o más.'
                  : null,
            ),
            const SizedBox(height: 16),
            CampoPesos(
              controlador: _precio,
              etiqueta: 'Precio de venta por unidad',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            CampoPesos(
              controlador: _costo,
              etiqueta: 'Costo por unidad',
              ayuda: 'Lo que le cuesta a la discoteca. Desde el módulo de '
                  'compras se actualiza solo.',
              onChanged: (_) => setState(() {}),
            ),
            if (margenVenta != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Margen: ${formatoPorcentaje(margenVenta)} · '
                  'Ganancia por unidad: ${formatoPesos(precio - costo)}',
                  style: TextStyle(
                    color: margenVenta < 0
                        ? tema.colorScheme.error
                        : tema.colorScheme.primary,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            CampoEntero(
              controlador: _minimo,
              etiqueta: 'Mínimo antes de comprar',
              sufijo: 'und',
              ayuda: 'Cuando quede esta cantidad o menos, aparece como '
                  '"por agotarse".',
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
