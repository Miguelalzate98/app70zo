import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/campos.dart';
import '../ajustes/ajustes_providers.dart';
import '../compras/pantalla_nueva_compra.dart';
import '../inventario/calculos.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import '../inventario/widgets_inventario.dart';
import 'calculos_pedido.dart';
import 'pedido_providers.dart';
import 'pedido_repository.dart';

/// Un producto dentro del pedido sugerido.
class ItemPedido {
  const ItemPedido({
    required this.item,
    required this.consumo,
    required this.sugerencia,
    required this.proveedor,
  });

  final ProductoConStock item;
  final int consumo;
  final Sugerencia sugerencia;
  final Proveedor? proveedor;
}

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

  int _unidades(ItemPedido p) =>
      _ajustes[p.item.producto.id] ?? p.sugerencia.unidades;

  List<ItemPedido> _armar(
    List<ProductoConStock> productos,
    DatosPedido datos,
  ) {
    final semanas = semanasConDatos(
      desde: datos.desde,
      hasta: datos.hasta,
      primerDato: datos.primerDato,
    );
    final items = <ItemPedido>[];
    for (final item in productos) {
      final producto = item.producto;
      if (!producto.activo || item.sinConteoInicial) continue;
      final consumo = datos.consumos[producto.id]?.total ?? 0;
      final sugerencia = sugerir(
        stock: item.stock,
        minimo: producto.stockMinimo,
        consumo: consumo,
        semanasHistorial: semanas,
        semanasCobertura: _semanasCobertura,
        unidadesPorCaja: producto.unidadesPorCaja,
      );
      final ajustado = _ajustes[producto.id];
      if (sugerencia.unidades == 0 && (ajustado ?? 0) == 0) continue;
      items.add(
        ItemPedido(
          item: item,
          consumo: consumo,
          sugerencia: sugerencia,
          proveedor: datos.proveedores[producto.id],
        ),
      );
    }
    return items;
  }

  Future<void> _ajustar(ItemPedido p) async {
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
          ayuda: 'Sugerido: ${describirUnidades(p.sugerencia.unidades, porCaja)}',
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

  String _textoPedido(
    String discoteca,
    Proveedor? proveedor,
    List<ItemPedido> items,
  ) {
    final texto = StringBuffer()
      ..writeln(
        proveedor == null ? 'Hola, este es el pedido de $discoteca:' : 'Hola ${proveedor.nombre}, este es el pedido de $discoteca:',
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
    final tema = Theme.of(context);
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final jornada = fechaDeJornada(
      ahora,
      horaCorte: configuracion?.horaCorteJornada ?? 6,
    );
    final productos = ref.watch(productosConStockProvider);
    final datos = ref.watch(
      datosPedidoProvider((hasta: jornada, semanas: _semanasHistorial)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Pedido sugerido')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              'La app suma lo vendido en los cierres y las salidas sin venta, '
              'calcula el consumo por semana y sugiere comprar lo necesario '
              'para cubrir ese consumo más el stock mínimo.',
              style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text('Comprar para', style: tema.textTheme.labelLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1 semana')),
                ButtonSegment(value: 2, label: Text('2 semanas')),
              ],
              selected: {_semanasCobertura},
              onSelectionChanged: (s) => setState(() {
                _semanasCobertura = s.first;
                _ajustes.clear();
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Según el consumo de las últimas',
              style: tema.textTheme.labelLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 2, label: Text('2 sem')),
                ButtonSegment(value: 4, label: Text('4 sem')),
                ButtonSegment(value: 8, label: Text('8 sem')),
              ],
              selected: {_semanasHistorial},
              onSelectionChanged: (s) => setState(() {
                _semanasHistorial = s.first;
                _ajustes.clear();
              }),
            ),
          ),
          if (productos.value == null || datos.isLoading)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (datos.hasError)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text('No se pudo calcular: ${datos.error}'),
            )
          else
            ..._contenido(
              context,
              _armar(productos.value!, datos.value!),
              datos.value!,
              configuracion?.nombreDiscoteca ?? 'la discoteca',
            ),
        ],
      ),
    );
  }

  List<Widget> _contenido(
    BuildContext context,
    List<ItemPedido> items,
    DatosPedido datos,
    String discoteca,
  ) {
    final tema = Theme.of(context);
    if (datos.primerDato == null) {
      return [
        const Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Todavía no hay noches cerradas en estas semanas. El pedido se '
            'basa en lo vendido: cierra algunas noches y vuelve aquí. '
            'Mientras tanto, revisa "Hay que comprar" en Inicio.',
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    if (items.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'No hace falta comprar nada: el stock alcanza para el consumo '
            'esperado.',
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }

    // Agrupar por último proveedor; los que nunca se compraron, al final.
    final grupos = <String, List<ItemPedido>>{};
    final proveedores = <String, Proveedor?>{};
    for (final p in items) {
      final clave = p.proveedor?.id ?? '';
      grupos.putIfAbsent(clave, () => []).add(p);
      proveedores[clave] = p.proveedor;
    }
    final claves = grupos.keys.toList()
      ..sort((a, b) {
        if (a.isEmpty) return 1;
        if (b.isEmpty) return -1;
        return proveedores[a]!.nombre.compareTo(proveedores[b]!.nombre);
      });

    int costoDe(Iterable<ItemPedido> lista) => lista
        .where((p) => !_quitados.contains(p.item.producto.id))
        .fold(0, (s, p) => s + _unidades(p) * p.item.producto.costoUnitario);
    final costoTotal = costoDe(items);

    return [
      Card(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 32,
            runSpacing: 12,
            children: [
              Cifra(
                valor: '${items.where((p) => !_quitados.contains(p.item.producto.id)).length}',
                etiqueta: 'Productos a pedir',
              ),
              Cifra(
                valor: formatoPesos(costoTotal),
                etiqueta: 'Costo estimado',
              ),
            ],
          ),
        ),
      ),
      for (final clave in claves) ...[
        _EncabezadoProveedor(
          proveedor: proveedores[clave],
          costo: costoDe(grupos[clave]!),
          onCompartir: () {
            final incluidos = grupos[clave]!
                .where((p) => !_quitados.contains(p.item.producto.id))
                .toList();
            if (incluidos.isEmpty) return;
            SharePlus.instance.share(
              ShareParams(
                text: _textoPedido(discoteca, proveedores[clave], incluidos),
              ),
            );
          },
          onComprar: () {
            final incluidos = grupos[clave]!
                .where(
                  (p) =>
                      !_quitados.contains(p.item.producto.id) &&
                      _unidades(p) > 0,
                )
                .toList();
            if (incluidos.isEmpty) return;
            context.go(
              '/inventario/compras/nueva',
              extra: PedidoInicial(
                proveedorId: proveedores[clave]?.id,
                lineas: [for (final p in incluidos) (p.item, _unidades(p))],
              ),
            );
          },
        ),
        for (final p in grupos[clave]!)
          _FilaPedido(
            pedido: p,
            unidades: _unidades(p),
            quitado: _quitados.contains(p.item.producto.id),
            onTap: () => _ajustar(p),
            onIncluir: (incluir) => setState(() {
              if (incluir) {
                _quitados.remove(p.item.producto.id);
              } else {
                _quitados.add(p.item.producto.id);
              }
            }),
          ),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Text(
          'Toca un producto para cambiar la cantidad. El proveedor es el de '
          'la última compra registrada de cada producto.',
          style: tema.textTheme.bodySmall
              ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
        ),
      ),
    ];
  }
}

class _EncabezadoProveedor extends StatelessWidget {
  const _EncabezadoProveedor({
    required this.proveedor,
    required this.costo,
    required this.onCompartir,
    required this.onComprar,
  });

  final Proveedor? proveedor;
  final int costo;
  final VoidCallback onCompartir;
  final VoidCallback onComprar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 8, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (proveedor?.nombre ?? 'Sin proveedor registrado')
                      .toUpperCase(),
                  style: tema.textTheme.labelLarge?.copyWith(
                    color: tema.colorScheme.primary,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Text(formatoPesos(costo), style: tema.textTheme.labelLarge),
            ],
          ),
          if (proveedor?.telefono != null)
            Text(
              proveedor!.telefono!,
              style: tema.textTheme.bodySmall,
            ),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: onCompartir,
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: const Text('Enviar pedido'),
              ),
              TextButton.icon(
                onPressed: onComprar,
                icon: const Icon(Icons.add_shopping_cart, size: 18),
                label: const Text('Registrar como compra'),
              ),
            ],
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
    required this.onTap,
    required this.onIncluir,
  });

  final ItemPedido pedido;
  final int unidades;
  final bool quitado;
  final VoidCallback onTap;
  final ValueChanged<bool> onIncluir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final item = pedido.item;
    final producto = item.producto;
    final porCaja = producto.unidadesPorCaja;
    final apagado = quitado ? tema.disabledColor : null;

    return ListTile(
      onTap: onTap,
      leading: Checkbox(
        value: !quitado,
        onChanged: (v) => onIncluir(v ?? false),
      ),
      title: Text(
        producto.presentacion.isEmpty
            ? producto.nombre
            : '${producto.nombre} · ${producto.presentacion}',
        style: TextStyle(color: apagado),
      ),
      subtitle: Text(
        'Stock ${item.stock} · consumo '
        '${formatoPromedio(pedido.sugerencia.promedioSemanal)}/sem · '
        'mín ${producto.stockMinimo}',
        style: TextStyle(color: apagado),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            describirUnidades(unidades, porCaja),
            style: tema.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: apagado ?? tema.colorScheme.primary,
            ),
          ),
          Text(
            formatoPesos(unidades * producto.costoUnitario),
            style: tema.textTheme.bodySmall?.copyWith(color: apagado),
          ),
        ],
      ),
    );
  }
}
