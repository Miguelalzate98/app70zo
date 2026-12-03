import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../../core/utils/jornada.dart';
import '../ajustes/ajustes_providers.dart';
import '../cierre/cierre_providers.dart';
import '../compras/compras_providers.dart';
import '../inventario/calculos.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import 'calculos_pedido.dart';
import 'pedido_repository.dart';

final pedidoRepositoryProvider = Provider<PedidoRepository>((ref) {
  return PedidoRepository(ref.watch(baseDatosProvider));
});

/// Datos de consumo para la noche actual y una ventana de semanas. Se
/// recalcula solo cuando se cierra una noche o se registra una compra.
final datosPedidoProvider = FutureProvider.autoDispose
    .family<DatosPedido, ({DateTime hasta, int semanas})>((ref, parametros) {
  ref.watch(cierresProvider);
  ref.watch(comprasProvider);
  return ref
      .watch(pedidoRepositoryProvider)
      .consultar(hasta: parametros.hasta, semanas: parametros.semanas);
});

/// Por qué aparece un producto en el pedido.
enum MotivoPedido {
  /// No queda nada.
  agotado,

  /// Está en el mínimo o por debajo.
  bajo,

  /// Todavía hay, pero no alcanza para lo que se vende.
  noAlcanza,
}

/// Un producto dentro del pedido sugerido.
class ItemPedido {
  const ItemPedido({
    required this.item,
    required this.consumo,
    required this.sugerencia,
    required this.unidades,
    required this.proveedor,
    required this.motivo,
  });

  final ProductoConStock item;

  /// Lo que se consumió en la ventana de historial.
  final int consumo;
  final Sugerencia sugerencia;

  /// Unidades sugeridas (ya en cajas completas si aplica).
  final int unidades;
  final Proveedor? proveedor;
  final MotivoPedido motivo;
}

/// Qué pedir y cuánto. Incluye lo que no alcanza para el consumo esperado
/// y, aunque no haya historial, todo lo agotado o por debajo del mínimo.
/// Ordenado: agotados, por agotarse y luego el resto.
List<ItemPedido> armarPedido({
  required List<ProductoConStock> productos,
  required DatosPedido datos,
  required int semanasCobertura,
}) {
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
      semanasCobertura: semanasCobertura,
      unidadesPorCaja: producto.unidadesPorCaja,
    );

    final motivo = switch (item.estado) {
      EstadoStock.agotado => MotivoPedido.agotado,
      EstadoStock.bajo => MotivoPedido.bajo,
      EstadoStock.normal => MotivoPedido.noAlcanza,
    };

    var unidades = sugerencia.unidades;
    if (unidades == 0 && motivo != MotivoPedido.noAlcanza) {
      // Sin historial de ventas: al menos quedar por encima del mínimo.
      final faltan = producto.stockMinimo - (item.stock > 0 ? item.stock : 0);
      unidades = faltan > 0 ? faltan + 1 : 1;
      final porCaja = producto.unidadesPorCaja;
      if (porCaja > 1) unidades = (unidades / porCaja).ceil() * porCaja;
    }
    if (unidades == 0) continue;

    items.add(
      ItemPedido(
        item: item,
        consumo: consumo,
        sugerencia: sugerencia,
        unidades: unidades,
        proveedor: datos.proveedores[producto.id],
        motivo: motivo,
      ),
    );
  }
  items.sort((a, b) {
    final porMotivo = a.motivo.index.compareTo(b.motivo.index);
    if (porMotivo != 0) return porMotivo;
    return a.item.producto.nombre
        .toLowerCase()
        .compareTo(b.item.producto.nombre.toLowerCase());
  });
  return items;
}

/// Pedido sugerido con los valores de siempre (consumo de las últimas 4
/// semanas, para cubrir 1 semana). Lo usa Inicio.
final pedidoSugeridoProvider =
Provider.autoDispose<AsyncValue<List<ItemPedido>>>((ref) {
  final configuracion = ref.watch(configuracionProvider).value;
  final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
  final productos = ref.watch(productosConStockProvider);
  if (configuracion == null || !productos.hasValue) {
    return const AsyncLoading();
  }
  final jornada =
  fechaDeJornada(ahora, horaCorte: configuracion.horaCorteJornada);
  final datos = ref.watch(datosPedidoProvider((hasta: jornada, semanas: 4)));
  return datos.whenData(
        (d) => armarPedido(
      productos: productos.value!,
      datos: d,
      semanasCobertura: 1,
    ),
  );
});

/// Cuántas unidades de cada producto se venden por semana (promedio de las
/// últimas 4 semanas). null mientras carga.
final consumoSemanalProvider =
    Provider.autoDispose<Map<String, double>?>((ref) {
  final configuracion = ref.watch(configuracionProvider).value;
  final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
  if (configuracion == null) return null;
  final jornada =
      fechaDeJornada(ahora, horaCorte: configuracion.horaCorteJornada);
  final datos =
      ref.watch(datosPedidoProvider((hasta: jornada, semanas: 4))).value;
  if (datos == null) return null;
  final semanas = semanasConDatos(
    desde: datos.desde,
    hasta: datos.hasta,
    primerDato: datos.primerDato,
  );
  return {
    for (final entrada in datos.consumos.entries)
      entrada.key: entrada.value.total / semanas,
  };
});
