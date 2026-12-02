import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import '../../core/widgets/guardado.dart';
import '../../core/widgets/adaptable.dart';
import '../acceso/acceso_providers.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import '../inventario/tipo_movimiento.dart';
import 'salidas_providers.dart';
import 'salidas_repository.dart';
import 'widgets_salidas.dart';

/// Color de cada tipo de salida.
Color _colorTipo(TipoMovimiento tipo) => switch (tipo) {
  TipoMovimiento.cortesia => const Color(0xFFB388FF),
  TipoMovimiento.rotura => const Color(0xFFFF8A65),
  TipoMovimiento.consumoPersonal => const Color(0xFF4FC3F7),
  TipoMovimiento.vencido => const Color(0xFFFFD54F),
  _ => const Color(0xFFFFB020),
};

String _descripcionTipo(TipoMovimiento tipo) => switch (tipo) {
  TipoMovimiento.cortesia => 'Regalada a un cliente',
  TipoMovimiento.rotura => 'Se rompió o se regó',
  TipoMovimiento.consumoPersonal => 'La tomó el personal',
  TipoMovimiento.vencido => 'Vencida o dañada',
  _ => '',
};

/// Respuestas rápidas para "para quién / responsable".
List<String> _sugerenciasResponsable(TipoMovimiento tipo) => switch (tipo) {
  TipoMovimiento.cortesia => [
    'Mesa VIP',
    'DJ',
    'Cumpleañero',
    'Invitado del dueño',
    'Cliente frecuente',
  ],
  TipoMovimiento.rotura => ['Barra principal', 'Barra VIP', 'Mesero', 'Cliente'],
  TipoMovimiento.consumoPersonal => [
    'Bartender',
    'Mesero',
    'Seguridad',
    'DJ',
  ],
  TipoMovimiento.vencido => ['Bodega', 'Nevera', 'Proveedor'],
  _ => const [],
};

/// Motivos rápidos.
List<String> _sugerenciasMotivo(TipoMovimiento tipo) => switch (tipo) {
  TipoMovimiento.cortesia => [
    'Cumpleaños',
    'Promoción',
    'Atención al cliente',
    'Autorizado por el dueño',
  ],
  TipoMovimiento.rotura => [
    'Se cayó en la barra',
    'Llegó rota',
    'Se regó al servir',
  ],
  TipoMovimiento.consumoPersonal => [
    'Hidratación del turno',
    'Acuerdo de pago',
    'Autorizado por el administrador',
  ],
  TipoMovimiento.vencido => [
    'Fecha vencida',
    'Tapa dañada',
    'Mal sabor',
  ],
  _ => const [],
};

class PantallaNuevaSalida extends ConsumerStatefulWidget {
  const PantallaNuevaSalida({super.key});

  @override
  ConsumerState<PantallaNuevaSalida> createState() =>
      _PantallaNuevaSalidaState();
}

class _PantallaNuevaSalidaState extends ConsumerState<PantallaNuevaSalida> {
  final _responsable = TextEditingController();
  final _motivo = TextEditingController();
  final _buscador = TextEditingController();
  String _busqueda = '';
  TipoMovimiento _tipo = TipoMovimiento.cortesia;

  /// id del producto -> unidades que salen.
  final _cantidades = <String, int>{};
  bool _guardando = false;

  @override
  void dispose() {
    _responsable.dispose();
    _motivo.dispose();
    _buscador.dispose();
    super.dispose();
  }

  void _elegirTipo(TipoMovimiento tipo) {
    if (tipo == _tipo) return;
    HapticFeedback.selectionClick();
    setState(() {
      _tipo = tipo;
      // Las sugerencias cambian con el tipo: se limpia lo que vino de ellas.
      _responsable.clear();
      _motivo.clear();
    });
  }

  void _cambiar(ProductoConStock item, int delta) {
    final id = item.producto.id;
    final actual = _cantidades[id] ?? 0;
    final nuevo = (actual + delta).clamp(0, item.stock);
    if (nuevo == actual) {
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      if (nuevo == 0) {
        _cantidades.remove(id);
      } else {
        _cantidades[id] = nuevo;
      }
    });
  }

  Future<void> _escribir(ProductoConStock item) async {
    final control = TextEditingController(
      text: '${_cantidades[item.producto.id] ?? ''}',
    );
    final valor = await showDialog<int>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(item.producto.nombre),
        content: CampoEntero(
          controlador: control,
          etiqueta: 'Unidades',
          ayuda: 'Hay ${item.stock} en el inventario',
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
      final limitado = valor.clamp(0, item.stock);
      if (limitado == 0) {
        _cantidades.remove(item.producto.id);
      } else {
        _cantidades[item.producto.id] = limitado;
      }
    });
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await ref.read(salidasRepositoryProvider).registrar(
        tipo: _tipo,
        motivo: _motivo.text,
        responsable: _responsable.text,
        lineas: [
          for (final e in _cantidades.entries)
            LineaSalida(productoId: e.key, unidades: e.value),
        ],
      );
      HapticFeedback.mediumImpact();
      if (mounted) celebrarGuardado(context);
      mensajero.showSnackBar(
        SnackBar(content: Text('${_tipo.etiqueta} registrada.')),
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
    final esAdmin = ref.watch(esAdminProvider);
    final todos = ref.watch(productosConStockProvider).value ?? const [];
    final disponibles = todos
        .where(
          (i) => i.producto.activo && !i.sinConteoInicial && i.stock > 0,
    )
        .toList();
    final porId = {for (final i in disponibles) i.producto.id: i};

    // Los elegidos van primero; luego el resto según la búsqueda.
    final elegidos =
    disponibles.where((i) => _cantidades.containsKey(i.producto.id));
    final resto = disponibles
        .where((i) => !_cantidades.containsKey(i.producto.id))
        .where(_coincide);
    final lista = [...elegidos, ...resto];

    var unidades = 0;
    var costo = 0;
    for (final e in _cantidades.entries) {
      final item = porId[e.key];
      if (item == null) continue;
      unidades += e.value;
      costo += e.value * item.producto.costoUnitario;
    }
    final color = _colorTipo(_tipo);
    final listo = unidades > 0 && _motivo.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Cortesía o pérdida')),
      bottomNavigationBar: _BarraResumen(
        unidades: unidades,
        costo: costo,
        esAdmin: esAdmin,
        color: color,
        listo: listo,
        guardando: _guardando,
        faltaMotivo: unidades > 0 && _motivo.text.trim().isEmpty,
        onGuardar: _guardar,
      ),
      body: ListaPorSecciones(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        secciones: [
          Seccion([
            const _Paso(numero: 1, titulo: '¿Qué pasó?'),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                // Alto fijo: así no se corta con letra grande.
                mainAxisExtent: 112,
              ),
              children: [
                for (final tipo in TipoMovimiento.salidas)
                  _TarjetaTipo(
                    tipo: tipo,
                    seleccionado: tipo == _tipo,
                    onTap: () => _elegirTipo(tipo),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ]),
          Seccion([
            _Paso(
              numero: 2,
              titulo: '¿Qué salió?',
              detalle: unidades == 0 ? null : '$unidades und',
            ),
            TextField(
              controller: _buscador,
              decoration: InputDecoration(
                hintText: 'Buscar producto',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: _busqueda.isEmpty
                    ? null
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
            const SizedBox(height: 8),
            if (disponibles.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay productos con stock. Primero haz el conteo de '
                      'inventario o registra una compra.',
                  textAlign: TextAlign.center,
                ),
              )
            else if (lista.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No hay productos con ese nombre.')),
              ),
            for (final item in lista)
              _FilaProducto(
                item: item,
                cantidad: _cantidades[item.producto.id] ?? 0,
                color: color,
                onMenos: () => _cambiar(item, -1),
                onMas: () => _cambiar(item, 1),
                onEscribir: () => _escribir(item),
              ),
            const SizedBox(height: 24),
          ]),
          Seccion([
            const _Paso(numero: 3, titulo: 'Detalles'),
            TextField(
              controller: _responsable,
              decoration: InputDecoration(
                labelText: _tipo == TipoMovimiento.cortesia
                    ? 'Para quién (opcional)'
                    : 'Responsable (opcional)',
                prefixIcon: const Icon(Icons.person_outline),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
            ),
            _Sugerencias(
              opciones: _sugerenciasResponsable(_tipo),
              actual: _responsable.text,
              color: color,
              onElegir: (texto) => setState(() => _responsable.text = texto),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _motivo,
              decoration: const InputDecoration(
                labelText: 'Motivo (obligatorio)',
                prefixIcon: Icon(Icons.notes),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLength: 150,
              onChanged: (_) => setState(() {}),
            ),
            _Sugerencias(
              opciones: _sugerenciasMotivo(_tipo),
              actual: _motivo.text,
              color: color,
              onElegir: (texto) => setState(() => _motivo.text = texto),
            ),
          ]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas
// ---------------------------------------------------------------------------

class _Paso extends StatelessWidget {
  const _Paso({required this.numero, required this.titulo, this.detalle});

  final int numero;
  final String titulo;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: tema.colorScheme.primary,
            foregroundColor: tema.colorScheme.onPrimary,
            child: Text(
              '$numero',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              titulo,
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (detalle != null)
            Text(
              detalle!,
              style: TextStyle(
                color: tema.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

class _TarjetaTipo extends StatelessWidget {
  const _TarjetaTipo({
    required this.tipo,
    required this.seleccionado,
    required this.onTap,
  });

  final TipoMovimiento tipo;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = _colorTipo(tipo);
    return AnimatedScale(
      scale: seleccionado ? 1.0 : 0.95,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.2)
              : tema.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: seleccionado ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(iconoSalida(tipo), color: color),
                      const Spacer(),
                      AnimatedOpacity(
                        opacity: seleccionado ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(Icons.check_circle, color: color, size: 20),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    tipo.etiqueta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    _descripcionTipo(tipo),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilaProducto extends StatelessWidget {
  const _FilaProducto({
    required this.item,
    required this.cantidad,
    required this.color,
    required this.onMenos,
    required this.onMas,
    required this.onEscribir,
  });

  final ProductoConStock item;
  final int cantidad;
  final Color color;
  final VoidCallback onMenos;
  final VoidCallback onMas;
  final VoidCallback onEscribir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final elegido = cantidad > 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      decoration: BoxDecoration(
        color: elegido
            ? color.withValues(alpha: 0.12)
            : tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: elegido ? color.withValues(alpha: 0.7) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  [
                    if (producto.presentacion.isNotEmpty) producto.presentacion,
                    'hay ${item.stock}',
                  ].join(' · '),
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (elegido)
            IconButton(
              onPressed: onMenos,
              icon: const Icon(Icons.remove_circle_outline),
            ),
          GestureDetector(
            onLongPress: onEscribir,
            onTap: elegido ? onEscribir : onMas,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              transitionBuilder: (hijo, animacion) =>
                  ScaleTransition(scale: animacion, child: hijo),
              child: elegido
                  ? SizedBox(
                key: ValueKey(cantidad),
                width: 36,
                child: Text(
                  '$cantidad',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              )
                  : const SizedBox(key: ValueKey('vacio'), width: 0),
            ),
          ),
          IconButton.filledTonal(
            onPressed: cantidad < item.stock ? onMas : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _Sugerencias extends StatelessWidget {
  const _Sugerencias({
    required this.opciones,
    required this.actual,
    required this.color,
    required this.onElegir,
  });

  final List<String> opciones;
  final String actual;
  final Color color;
  final ValueChanged<String> onElegir;

  @override
  Widget build(BuildContext context) {
    if (opciones.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final opcion in opciones)
          ChoiceChip(
            label: Text(opcion),
            selected: actual == opcion,
            selectedColor: color.withValues(alpha: 0.25),
            onSelected: (_) {
              HapticFeedback.selectionClick();
              onElegir(opcion);
            },
          ),
      ],
    );
  }
}

class _BarraResumen extends StatelessWidget {
  const _BarraResumen({
    required this.unidades,
    required this.costo,
    required this.esAdmin,
    required this.color,
    required this.listo,
    required this.guardando,
    required this.faltaMotivo,
    required this.onGuardar,
  });

  final int unidades;
  final int costo;
  final bool esAdmin;
  final Color color;
  final bool listo;
  final bool guardando;
  final bool faltaMotivo;
  final VoidCallback onGuardar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final String resumen;
    if (unidades == 0) {
      resumen = 'Elige al menos un producto';
    } else if (faltaMotivo) {
      resumen = 'Falta escribir el motivo';
    } else {
      resumen = [
        '$unidades ${unidades == 1 ? 'unidad' : 'unidades'}',
        if (esAdmin) 'costo ${formatoPesos(costo)}',
      ].join(' · ');
    }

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
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  resumen,
                  key: ValueKey(resumen),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: faltaMotivo
                        ? tema.colorScheme.error
                        : tema.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: listo && !guardando ? onGuardar : null,
                  icon: guardando
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.check),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Registrar salida'),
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
