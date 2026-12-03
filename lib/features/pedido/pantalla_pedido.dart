import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/widgets/adaptable.dart';
import '../../core/database/database.dart';
import '../../core/errores.dart';
import '../../core/providers.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/compartir.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/utils/whatsapp.dart';
import '../../core/widgets/campos.dart';
import '../ajustes/ajustes_providers.dart';
import '../compras/compras_providers.dart';
import '../compras/pantalla_nueva_compra.dart';
import '../compras/pantalla_proveedores.dart';
import '../inventario/calculos.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import 'calculos_pedido.dart';
import 'pedido_providers.dart';
import 'pedido_repository.dart';

/// Degradado de la tarjeta principal (azul = compras y proveedores).
// Naranja: es algo pendiente (lo que hay que comprar).
const _degradadoPedido = [Color(0xFFD9772B), Color(0xFF6B2E0C)];

/// Proveedor elegido a mano para cada producto del pedido (id del producto
/// -> id del proveedor). Se mantiene mientras la app está abierta; cuando
/// llega la compra y se registra, ese proveedor queda como el de siempre.
class _ProveedoresElegidos extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void elegir(Iterable<String> productos, String proveedorId) {
    state = {...state, for (final p in productos) p: proveedorId};
  }
}

final _proveedoresElegidosProvider =
    NotifierProvider<_ProveedoresElegidos, Map<String, String>>(
  _ProveedoresElegidos.new,
);

/// Qué comprar y cuánto, agrupado por proveedor. Solo administrador.
class PantallaPedido extends ConsumerStatefulWidget {
  const PantallaPedido({super.key});

  @override
  ConsumerState<PantallaPedido> createState() => _PantallaPedidoState();
}

class _PantallaPedidoState extends ConsumerState<PantallaPedido> {
  int _semanasHistorial = 4;
  int _semanasCobertura = 1;

  /// Cantidades cambiadas a mano (id del producto -> unidades).
  final _ajustes = <String, int>{};

  /// Productos quitados del pedido.
  final _quitados = <String>{};

  int _unidades(ItemPedido p) => _ajustes[p.item.producto.id] ?? p.unidades;

  bool _incluido(ItemPedido p) =>
      !_quitados.contains(p.item.producto.id) && _unidades(p) > 0;

  void _sumar(ItemPedido p, int signo) {
    HapticFeedback.selectionClick();
    final paso = p.item.producto.unidadesPorCaja > 1
        ? p.item.producto.unidadesPorCaja
        : 1;
    final suma = _unidades(p) + signo * paso;
    final nuevo = suma < 0 ? 0 : suma;
    setState(() {
      _ajustes[p.item.producto.id] = nuevo;
      if (nuevo > 0) _quitados.remove(p.item.producto.id);
    });
  }

  Future<void> _escribir(ItemPedido p) async {
    final producto = p.item.producto;
    final porCaja = producto.unidadesPorCaja;
    final control = TextEditingController(
      text: porCaja > 1 ? '${_unidades(p) ~/ porCaja}' : '${_unidades(p)}',
    );
    final valor = await showDialog<int>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(producto.nombre),
        content: CampoEntero(
          controlador: control,
          etiqueta: porCaja > 1 ? 'Cajas de $porCaja' : 'Unidades',
          ayuda: 'Sugerido: ${describirUnidades(p.unidades, porCaja)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final n = leerEntero(control.text) ?? 0;
              Navigator.of(contexto).pop(porCaja > 1 ? n * porCaja : n);
            },
            child: const Text('Listo'),
          ),
        ],
      ),
    );
    if (valor == null) return;
    setState(() {
      _ajustes[producto.id] = valor;
      if (valor > 0) _quitados.remove(producto.id);
    });
  }

  /// Elige a qué proveedor se le piden [lista] (uno o varios productos).
  /// También se puede crear un proveedor nuevo desde aquí.
  Future<void> _elegirProveedor(
    List<ItemPedido> lista,
    Proveedor? actual,
  ) async {
    final mensajero = ScaffoldMessenger.of(context);
    final todos = [
      for (final p in ref.read(proveedoresProvider).value ?? const <Proveedor>[])
        if (p.activo || p.id == actual?.id) p,
    ];
    final producto = lista.first.item.producto;
    final titulo = lista.length == 1
        ? '¿A quién le pides ${producto.nombre}?'
        : '¿A quién le pides estos ${lista.length} productos?';

    final elegido = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (contexto) {
        final tema = Theme.of(contexto);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(contexto).height * 0.75,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(titulo, style: tema.textTheme.titleMedium),
                ),
                if (todos.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      'Todavía no tienes proveedores. Crea el primero.',
                      style: TextStyle(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final p in todos)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colores70zo.azul.withValues(alpha: 0.18),
                      foregroundColor: Colores70zo.azul,
                      child: Text(
                        p.nombre.trim().isEmpty
                            ? '?'
                            : p.nombre.trim()[0].toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    title: Text(p.nombre),
                    subtitle: Text(p.telefono ?? 'Sin teléfono'),
                    trailing: p.id == actual?.id
                        ? Icon(
                            Icons.check_rounded,
                            color: tema.colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(contexto).pop(p),
                  ),
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.add_rounded)),
                  title: const Text('Nuevo proveedor'),
                  onTap: () => Navigator.of(contexto).pop('nuevo'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (elegido == null || !mounted) return;

    Proveedor? proveedor = elegido is Proveedor ? elegido : null;
    if (elegido == 'nuevo') {
      final datos = await pedirProveedor(context);
      if (datos == null || !mounted) return;
      try {
        proveedor = await ref.read(proveedoresRepositoryProvider).crear(datos);
      } on ErrorValidacion catch (error) {
        mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
        return;
      }
    }
    if (proveedor == null || !mounted) return;
    HapticFeedback.selectionClick();
    ref.read(_proveedoresElegidosProvider.notifier).elegir(
      [for (final p in lista) p.item.producto.id],
      proveedor.id,
    );
  }

  String _textoPedido(
      String discoteca,
      Proveedor? proveedor,
      List<ItemPedido> items,
      ) {
    final texto = StringBuffer()
      ..writeln(
        proveedor == null
            ? 'Hola, este es el pedido de $discoteca:'
            : 'Hola ${proveedor.nombre}, este es el pedido de $discoteca:',
      )
      ..writeln();
    for (final p in items) {
      final producto = p.item.producto;
      final nombre = producto.presentacion.isEmpty
          ? producto.nombre
          : '${producto.nombre} ${producto.presentacion}';
      texto.writeln(
        '- ${describirUnidades(_unidades(p), producto.unidadesPorCaja)} '
            '$nombre',
      );
    }
    texto
      ..writeln()
      ..write('Gracias.');
    return texto.toString();
  }

  @override
  Widget build(BuildContext context) {
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final jornada = fechaDeJornada(
      ahora,
      horaCorte: configuracion?.horaCorteJornada ?? 16,
    );
    final productos = ref.watch(productosConStockProvider);
    final datos = ref.watch(
      datosPedidoProvider((hasta: jornada, semanas: _semanasHistorial)),
    );

    final Widget cuerpo;
    if (productos.value == null || (datos.isLoading && !datos.hasValue)) {
      cuerpo = const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (datos.hasError) {
      cuerpo = Padding(
        padding: const EdgeInsets.all(32),
        child: Text('No se pudo calcular: ${datos.error}'),
      );
    } else {
      final items = armarPedido(
        productos: productos.value!,
        datos: datos.value!,
        semanasCobertura: _semanasCobertura,
      );
      cuerpo = _contenido(
        context,
        items,
        datos.value!,
        configuracion?.nombreDiscoteca ?? 'la discoteca',
      );
    }

    return Scaffold(
      appBar: AppBar(
        // En el computador "Qué pedir" está en el menú lateral: sin flecha.
        automaticallyImplyLeading:
            context.tamanoPantalla != TamanoPantalla.amplia,
        title: const Text('Qué pedir'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [cuerpo],
      ),
    );
  }

  Widget _contenido(
      BuildContext context,
      List<ItemPedido> items,
      DatosPedido datos,
      String discoteca,
      ) {
    final tema = Theme.of(context);
    final incluidos = items.where(_incluido).toList();
    int costoDe(Iterable<ItemPedido> lista) => lista
        .where(_incluido)
        .fold(0, (s, p) => s + _unidades(p) * p.item.producto.costoUnitario);

    // Agrupar por proveedor: el elegido aquí o, si no, el de la última
    // compra. Los que no tienen proveedor van al final.
    final elegidos = ref.watch(_proveedoresElegidosProvider);
    final porId = {
      for (final p in ref.watch(proveedoresProvider).value ?? const <Proveedor>[])
        p.id: p,
    };
    Proveedor? proveedorDe(ItemPedido p) {
      final elegido = elegidos[p.item.producto.id];
      return (elegido == null ? null : porId[elegido]) ?? p.proveedor;
    }

    final grupos = <String, List<ItemPedido>>{};
    final proveedores = <String, Proveedor?>{};
    for (final p in items) {
      final proveedor = proveedorDe(p);
      final clave = proveedor?.id ?? '';
      grupos.putIfAbsent(clave, () => []).add(p);
      proveedores[clave] = proveedor;
    }
    final claves = grupos.keys.toList()
      ..sort((a, b) {
        if (a.isEmpty) return 1;
        if (b.isEmpty) return -1;
        return proveedores[a]!.nombre.compareTo(proveedores[b]!.nombre);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // En pantallas grandes, el resumen y los ajustes van lado a lado.
        DosColumnas(
          anchoParaDividir: 760,
          anchoLateral: 400,
          espacio: 12,
          principal: _Resumen(
              productos: incluidos.length,
              costo: costoDe(items),
              agotados:
              items.where((p) => p.motivo == MotivoPedido.agotado).length,
              porAgotarse: items.where((p) => p.motivo == MotivoPedido.bajo).length,
              semanasCobertura: _semanasCobertura,
            ),
          lateral: _Ajustes(
              cobertura: _semanasCobertura,
              historial: _semanasHistorial,
              onCobertura: (v) => setState(() {
                _semanasCobertura = v;
                _ajustes.clear();
              }),
              onHistorial: (v) => setState(() {
                _semanasHistorial = v;
                _ajustes.clear();
              }),
            ),
        ),
        _MasVendidos(
          productos: ref.watch(productosConStockProvider).value ?? const [],
          datos: datos,
          semanasHistorial: _semanasHistorial,
          enPedido: {
            for (final p in items)
              if (_incluido(p)) p.item.producto.id,
          },
        ),
        if (datos.primerDato == null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _Nota(
              icono: Icons.info_outline_rounded,
              color: Colores70zo.azul,
              texto: 'Sin noches cerradas todavía: por ahora solo se sugiere '
                  'lo agotado o bajo el mínimo.',
            ),
          ),
        if (items.isEmpty)
          const _SinPedido()
        else
          // Un pedido por proveedor: en pantallas grandes, en dos columnas.
          RejillaAdaptable(
            anchoMinimo: 420,
            maxColumnas: 2,
            espacio: 16,
            espacioVertical: 0,
            children: [
          for (final clave in claves)
            _TarjetaProveedor(
              proveedor: proveedores[clave],
              items: grupos[clave]!,
              costo: costoDe(grupos[clave]!),
              unidades: _unidades,
              quitado: (p) => _quitados.contains(p.item.producto.id),
              onIncluir: (p, incluir) => setState(() {
                if (incluir) {
                  _quitados.remove(p.item.producto.id);
                } else {
                  _quitados.add(p.item.producto.id);
                }
              }),
              onSumar: _sumar,
              onEscribir: _escribir,
              onElegirProveedor: () =>
                  _elegirProveedor(grupos[clave]!, proveedores[clave]),
              onProveedorDeProducto: (p) =>
                  _elegirProveedor([p], proveedores[clave]),
              onWhatsApp: numeroWhatsApp(proveedores[clave]?.telefono) == null
                  ? null
                  : () async {
                final lista = grupos[clave]!.where(_incluido).toList();
                if (lista.isEmpty) return;
                final mensajero = ScaffoldMessenger.of(context);
                final abrio = await abrirWhatsApp(
                  numeroWhatsApp(proveedores[clave]?.telefono)!,
                  _textoPedido(discoteca, proveedores[clave], lista),
                );
                if (!abrio) {
                  mensajero.showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No se pudo abrir WhatsApp. Usa el botón de '
                        'compartir.',
                      ),
                    ),
                  );
                }
              },
              onEnviar: () {
                final lista = grupos[clave]!.where(_incluido).toList();
                if (lista.isEmpty) return;
                SharePlus.instance.share(
                  ShareParams(
                    text: _textoPedido(discoteca, proveedores[clave], lista),
                    sharePositionOrigin: origenCompartir(),
                  ),
                );
              },
              onComprar: () {
                final lista = grupos[clave]!.where(_incluido).toList();
                if (lista.isEmpty) return;
                context.go(
                  '/inventario/compras/nueva',
                  extra: PedidoInicial(
                    proveedorId: proveedores[clave]?.id,
                    lineas: [for (final p in lista) (p.item, _unidades(p))],
                  ),
                );
              },
            ),
            ],
          ),
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(
              'Toca el número para escribir la cantidad. Toca el proveedor '
                  'para cambiarlo en todo el grupo, o un producto para '
                  'cambiarlo solo a él.',
              style: tema.textTheme.bodySmall
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Resumen y ajustes
// ---------------------------------------------------------------------------

class _Resumen extends StatelessWidget {
  const _Resumen({
    required this.productos,
    required this.costo,
    required this.agotados,
    required this.porAgotarse,
    required this.semanasCobertura,
  });

  final int productos;
  final int costo;
  final int agotados;
  final int porAgotarse;
  final int semanasCobertura;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final blanco70 = Colors.white.withValues(alpha: 0.75);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radios70zo.grande),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _degradadoPedido,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shopping_basket_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                semanasCobertura == 1
                    ? 'Para cubrir 1 semana'
                    : 'Para cubrir $semanasCobertura semanas',
                style: TextStyle(color: blanco70, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            productos == 0
                ? 'Nada por pedir'
                : productos == 1
                ? '1 producto por pedir'
                : '$productos productos por pedir',
            style: tema.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (productos > 0)
            Text(
              'Costo estimado ${formatoPesos(costo)}',
              style: TextStyle(color: blanco70, fontWeight: FontWeight.w600),
            ),
          if (agotados > 0 || porAgotarse > 0) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (agotados > 0)
                  _ChipBlanco(
                    icono: Icons.remove_shopping_cart_rounded,
                    texto: agotados == 1 ? '1 agotado' : '$agotados agotados',
                  ),
                if (porAgotarse > 0)
                  _ChipBlanco(
                    icono: Icons.trending_down_rounded,
                    texto: '$porAgotarse por agotarse',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ChipBlanco extends StatelessWidget {
  const _ChipBlanco({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            texto,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Ajustes extends StatelessWidget {
  const _Ajustes({
    required this.cobertura,
    required this.historial,
    required this.onCobertura,
    required this.onHistorial,
  });

  final int cobertura;
  final int historial;
  final ValueChanged<int> onCobertura;
  final ValueChanged<int> onHistorial;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    Widget etiqueta(String texto) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: tema.textTheme.labelLarge?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colores70zo.superficieMedia,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          etiqueta('Comprar para'),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 1, label: Text('1 semana')),
              ButtonSegment(value: 2, label: Text('2 semanas')),
            ],
            selected: {cobertura},
            onSelectionChanged: (s) {
              HapticFeedback.selectionClick();
              onCobertura(s.first);
            },
          ),
          const SizedBox(height: 6),
          // El cálculo casi nunca se cambia: queda guardado en "Ajustar".
          Theme(
            data: tema.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: Text(
                'Calculado con lo vendido en las últimas $historial semanas',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: Text(
                'Ajustar',
                style: tema.textTheme.labelLarge?.copyWith(
                  color: tema.colorScheme.primary,
                ),
              ),
              children: [
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 2, label: Text('2 semanas')),
                    ButtonSegment(value: 4, label: Text('4 semanas')),
                    ButtonSegment(value: 8, label: Text('8 semanas')),
                  ],
                  selected: {historial},
                  onSelectionChanged: (s) {
                    HapticFeedback.selectionClick();
                    onHistorial(s.first);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota({
    required this.icono,
    required this.color,
    required this.texto,
  });

  final IconData icono;
  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}

class _SinPedido extends StatelessWidget {
  const _SinPedido();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colores70zo.verde.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_rounded,
              size: 40,
              color: Colores70zo.verde,
            ),
          ),
          const SizedBox(height: 14),
          Text('No hace falta pedir nada', style: tema.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'El stock alcanza para lo que se vende y nada está por debajo '
                'del mínimo.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Proveedor con sus productos
// ---------------------------------------------------------------------------

class _TarjetaProveedor extends StatelessWidget {
  const _TarjetaProveedor({
    required this.proveedor,
    required this.items,
    required this.costo,
    required this.unidades,
    required this.quitado,
    required this.onIncluir,
    required this.onSumar,
    required this.onEscribir,
    required this.onElegirProveedor,
    required this.onProveedorDeProducto,
    required this.onEnviar,
    required this.onWhatsApp,
    required this.onComprar,
  });

  final Proveedor? proveedor;
  final List<ItemPedido> items;
  final int costo;
  final int Function(ItemPedido) unidades;
  final bool Function(ItemPedido) quitado;
  final void Function(ItemPedido, bool) onIncluir;
  final void Function(ItemPedido, int) onSumar;
  final void Function(ItemPedido) onEscribir;
  final VoidCallback onElegirProveedor;
  final void Function(ItemPedido) onProveedorDeProducto;
  final VoidCallback onEnviar;

  /// Abre WhatsApp con el pedido escrito (null si no tiene teléfono).
  final VoidCallback? onWhatsApp;
  final VoidCallback onComprar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nombre = proveedor?.nombre ?? 'Sin proveedor';
    final inicial = proveedor == null || nombre.trim().isEmpty
        ? null
        : nombre.trim()[0].toUpperCase();
    final telefono = proveedor?.telefono;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colores70zo.superficieMedia,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            type: MaterialType.transparency,
            child: InkWell(
            onTap: onElegirProveedor,
            child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colores70zo.azul.withValues(alpha: 0.18),
                  foregroundColor: Colores70zo.azul,
                  child: inicial == null
                      ? const Icon(Icons.help_outline_rounded)
                      : Text(
                    inicial,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleMedium,
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            if (proveedor != null)
                              TextSpan(text: '${telefono ?? 'Sin teléfono'} · '),
                            TextSpan(
                              text: proveedor == null
                                  ? 'Toca para elegir el proveedor'
                                  : 'Cambiar',
                              style: TextStyle(
                                color: tema.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatoPesos(costo),
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      items.length == 1
                          ? '1 producto'
                          : '${items.length} productos',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          for (final p in items)
            _FilaPedido(
              onProveedor: () => onProveedorDeProducto(p),
              pedido: p,
              unidades: unidades(p),
              quitado: quitado(p),
              onIncluir: (v) => onIncluir(p, v),
              onMenos: () => onSumar(p, -1),
              onMas: () => onSumar(p, 1),
              onEscribir: () => onEscribir(p),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: onWhatsApp == null
                      ? FilledButton.tonalIcon(
                          onPressed: onEnviar,
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Enviar pedido'),
                        )
                      : FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.black,
                          ),
                          onPressed: onWhatsApp,
                          icon: const Icon(Icons.chat_rounded, size: 18),
                          label: const Text('WhatsApp'),
                        ),
                ),
                if (onWhatsApp != null)
                  IconButton(
                    tooltip: 'Compartir de otra forma',
                    onPressed: onEnviar,
                    icon: const Icon(Icons.share_rounded),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onComprar,
                    icon: const Icon(Icons.add_shopping_cart, size: 18),
                    label: const Text('Ya llegó'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaPedido extends StatelessWidget {
  const _FilaPedido({
    required this.pedido,
    required this.unidades,
    required this.quitado,
    required this.onIncluir,
    required this.onMenos,
    required this.onMas,
    required this.onEscribir,
    required this.onProveedor,
  });

  final ItemPedido pedido;
  final int unidades;
  final bool quitado;
  final ValueChanged<bool> onIncluir;
  final VoidCallback onMenos;
  final VoidCallback onMas;
  final VoidCallback onEscribir;

  /// Cambiar el proveedor solo de este producto.
  final VoidCallback onProveedor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final item = pedido.item;
    final producto = item.producto;
    final porCaja = producto.unidadesPorCaja;
    final apagado = quitado || unidades == 0;
    final colorTexto = apagado ? tema.disabledColor : null;

    final (textoMotivo, colorMotivo) = switch (pedido.motivo) {
      MotivoPedido.agotado => ('Agotado', Colores70zo.rojo),
      MotivoPedido.bajo => ('Por agotarse', Colores70zo.naranja),
      MotivoPedido.noAlcanza => ('No alcanza', Colores70zo.azul),
    };

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: apagado ? 0.55 : 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
        child: Row(
          children: [
            Checkbox(
              value: !quitado,
              onChanged: (v) => onIncluir(v ?? false),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: onProveedor,
                    borderRadius: BorderRadius.circular(6),
                    child: Text(
                      producto.presentacion.isEmpty
                          ? producto.nombre
                          : '${producto.nombre} · ${producto.presentacion}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: colorTexto,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorMotivo.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          textoMotivo,
                          style: TextStyle(
                            color: colorMotivo,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        'Hay ${item.stock} · se usan '
                            '${formatoPromedio(pedido.sugerencia.promedioSemanal)}'
                            '/sem'
                            '${_alcance(item.stock, pedido.sugerencia.promedioSemanal)}',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BotonRedondo(
                      icono: Icons.remove_rounded,
                      onTap: unidades > 0 ? onMenos : null,
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onEscribir,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 64),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 6,
                          ),
                          child: Text(
                            describirUnidades(unidades, porCaja),
                            textAlign: TextAlign.center,
                            style: tema.textTheme.labelLarge?.copyWith(
                              color: apagado
                                  ? tema.disabledColor
                                  : Colores70zo.acento,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _BotonRedondo(icono: Icons.add_rounded, onTap: onMas),
                  ],
                ),
                Text(
                  formatoPesos(unidades * producto.costoUnitario),
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BotonRedondo extends StatelessWidget {
  const _BotonRedondo({required this.icono, required this.onTap});

  final IconData icono;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final activo = onTap != null;
    return Material(
      color: activo
          ? Colores70zo.superficieAlta
          : Colores70zo.superficieAlta.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icono,
            size: 18,
            color: activo
                ? Colores70zo.texto
                : Colores70zo.textoSecundario.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

/// Los 5 productos que más se vendieron en las semanas elegidas.
class _MasVendidos extends StatelessWidget {
  const _MasVendidos({
    required this.productos,
    required this.datos,
    required this.semanasHistorial,
    required this.enPedido,
  });

  final List<ProductoConStock> productos;
  final DatosPedido datos;
  final int semanasHistorial;

  /// Productos que ya van en el pedido.
  final Set<String> enPedido;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final porId = {for (final p in productos) p.producto.id: p};
    final ranking = datos.consumos.entries
        .where((e) => e.value.vendido > 0 && porId.containsKey(e.key))
        .toList()
      ..sort((a, b) => b.value.vendido.compareTo(a.value.vendido));
    if (ranking.isEmpty) return const SizedBox.shrink();

    final semanas = semanasConDatos(
      desde: datos.desde,
      hasta: datos.hasta,
      primerDato: datos.primerDato,
    );
    final top = ranking.take(5).toList();
    final maximo = top.first.value.vendido;
    const medallas = [
      Color(0xFFFFC94D),
      Color(0xFFC9CED6),
      Color(0xFFD08A4E),
    ];

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colores70zo.superficieMedia,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: Colores70zo.acentoTexto,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Lo más vendido', style: tema.textTheme.titleMedium),
              ),
              Text(
                'Últimas $semanasHistorial sem',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < top.length; i++)
            Builder(
              builder: (context) {
                final item = porId[top[i].key]!;
                final producto = item.producto;
                final vendido = top[i].value.vendido;
                final colorStock = switch (item.estado) {
                  EstadoStock.agotado => Colores70zo.rojo,
                  EstadoStock.bajo => Colores70zo.naranja,
                  EstadoStock.normal => Colores70zo.verde,
                };
                final pedido = enPedido.contains(producto.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < 3
                              ? medallas[i].withValues(alpha: 0.2)
                              : Colores70zo.superficieAlta,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: i < 3
                                ? medallas[i]
                                : Colores70zo.textoSecundario,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    producto.presentacion.isEmpty
                                        ? producto.nombre
                                        : '${producto.nombre} · '
                                        '${producto.presentacion}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$vendido und',
                                  style: TextStyle(
                                    color: Colores70zo.acentoTexto,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: vendido / maximo,
                                minHeight: 5,
                                color: i < 3 ? medallas[i] : Colores70zo.acento,
                                backgroundColor: Colores70zo.superficieAlta,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${formatoPromedio(vendido / semanas)}/sem',
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: tema.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  'Hay ${item.stock}',
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: colorStock,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (pedido)
                                  Text(
                                    '· En el pedido',
                                    style: tema.textTheme.bodySmall?.copyWith(
                                      color: Colores70zo.azul,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// " · alcanza para ~N días" (vacío si no hay ventas para calcularlo).
String _alcance(int stock, double promedioSemanal) {
  final texto = textoAlcance(stock: stock, promedioSemanal: promedioSemanal);
  return texto == null ? '' : ' · $texto';
}
