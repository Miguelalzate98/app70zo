import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_datos;
import 'package:timezone/timezone.dart' as tz;

import '../../core/plataforma/almacen_texto.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../ajustes/ajustes_providers.dart';
import '../cierre/calculos_cierre.dart';
import '../cierre/cierre_providers.dart';
import '../compras/compras_providers.dart';
import '../compras/pantalla_deudas.dart';
import '../inventario/inventario_providers.dart';

/// Hora del aviso: cuando la discoteca cierra (4:00 a. m.).
const _horaAviso = horaCierreLocal;

/// Segundo aviso, si la noche sigue sin cerrar (10:00 a. m.).
const _horaSegundoAviso = 10;

/// Noches hacia adelante que quedan programadas. Si la app no se abre en
/// todo ese tiempo, los avisos se acaban hasta que se vuelva a abrir.
const _nochesProgramadas = 14;

/// Hora del recordatorio de noches atrasadas (3:00 p. m., antes de abrir).
const _horaRecordatorio = 15;

/// Días seguidos en que se recuerda si siguen noches atrasadas.
const _diasRecordatorio = 3;

/// Números de los avisos especiales (los de cada noche van del 1 en
/// adelante).
const _idRecordatorio = 900;
const _idDeuda = 920;
const _idDeudasViejas = 960;
const _idStock = 980;
const _idPrueba = 990;

/// Facturas sin pagar que se avisan una por una (las más próximas a
/// volverse viejas).
const _maxAvisosDeuda = 20;

/// Preferencias de los avisos de este celular.
class PreferenciasAvisos {
  const PreferenciasAvisos({
    required this.activos,
    required this.dias,
    this.stock = true,
  });

  /// Por defecto: activos todos los días.
  static const porDefecto = PreferenciasAvisos(
    activos: true,
    dias: {1, 2, 3, 4, 5, 6, 7},
  );

  final bool activos;

  /// Días que abre la discoteca (1 = lunes ... 7 = domingo). Solo se
  /// avisa de las noches de esos días.
  final Set<int> dias;

  /// Avisar en este equipo cuando un producto llega al mínimo. Se guarda
  /// solo en este equipo: se puede dejar prendido en el celular del dueño
  /// y apagado en los demás.
  final bool stock;

  PreferenciasAvisos copiar({bool? activos, Set<int>? dias, bool? stock}) =>
      PreferenciasAvisos(
        activos: activos ?? this.activos,
        dias: dias ?? this.dias,
        stock: stock ?? this.stock,
      );

  Map<String, Object> aJson() => {
        'activos': activos,
        'dias': (dias.toList()..sort()),
        'stock': stock,
      };

  static PreferenciasAvisos desdeJson(Map<String, dynamic> json) {
    final dias = json['dias'];
    return PreferenciasAvisos(
      activos: json['activos'] != false,
      stock: json['stock'] != false,
      dias: dias is List
          ? {for (final d in dias) if (d is int && d >= 1 && d <= 7) d}
          : porDefecto.dias,
    );
  }
}

/// Noches que todavía no se han cerrado y de las que hay que avisar, con
/// la hora de cada aviso. Sin base de datos (fácil de probar).
List<({DateTime noche, DateTime hora, bool segundo})> avisosPendientes({
  required DateTime ahora,
  required DateTime nocheActual,
  required Set<DateTime> cerradas,
  required Set<int> dias,
  int noches = _nochesProgramadas,
}) {
  final resultado = <({DateTime noche, DateTime hora, bool segundo})>[];
  // Desde la noche anterior (por si quedó sin cerrar) hacia adelante.
  for (var i = -1; i < noches; i++) {
    final noche = DateTime(
      nocheActual.year,
      nocheActual.month,
      nocheActual.day + i,
    );
    if (cerradas.contains(noche) || !dias.contains(noche.weekday)) continue;
    for (final (hora, segundo) in [
      (_horaAviso, false),
      (_horaSegundoAviso, true),
    ]) {
      final momento = DateTime(noche.year, noche.month, noche.day + 1, hora);
      if (momento.isAfter(ahora)) {
        resultado.add((noche: noche, hora: momento, segundo: segundo));
      }
    }
  }
  return resultado;
}

/// Próximas horas del recordatorio de noches atrasadas (a las 3:00 p. m.
/// de los próximos días). Sin base de datos (fácil de probar).
List<DateTime> horasRecordatorio({
  required DateTime ahora,
  int dias = _diasRecordatorio,
}) {
  final resultado = <DateTime>[];
  var dia = DateTime(ahora.year, ahora.month, ahora.day, _horaRecordatorio);
  if (!dia.isAfter(ahora)) {
    dia = DateTime(ahora.year, ahora.month, ahora.day + 1, _horaRecordatorio);
  }
  for (var i = 0; i < dias; i++) {
    resultado.add(DateTime(dia.year, dia.month, dia.day + i, dia.hour));
  }
  return resultado;
}

/// Una factura sin pagar, para los recordatorios de deudas.
typedef DeudaParaAviso = ({
  DateTime fecha,
  int debe,
  String proveedor,
});

/// Recordatorios de deudas a proveedores. Sin base de datos (fácil de
/// probar):
/// - Cada factura que todavía no cumple [diasDeudaVieja] días sin pagar
///   avisa el día que los cumple, a las 3:00 p. m.
/// - Si ya hay facturas viejas, un resumen a las 3:05 p. m. de los
///   próximos días.
({
  List<({DateTime hora, DeudaParaAviso deuda})> individuales,
  List<DateTime> resumen,
  int viejas,
  int totalViejas,
}) avisosDeudas({
  required DateTime ahora,
  required List<DeudaParaAviso> deudas,
}) {
  final individuales = <({DateTime hora, DeudaParaAviso deuda})>[];
  var viejas = 0;
  var totalViejas = 0;
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  for (final d in deudas) {
    if (d.debe <= 0) continue;
    final dia = DateTime(d.fecha.year, d.fecha.month, d.fecha.day);
    final dias = hoy.difference(dia).inDays;
    if (dias >= diasDeudaVieja) {
      viejas++;
      totalViejas += d.debe;
      continue;
    }
    final hora = DateTime(
      dia.year,
      dia.month,
      dia.day + diasDeudaVieja,
      _horaRecordatorio,
    );
    if (hora.isAfter(ahora)) individuales.add((hora: hora, deuda: d));
  }
  individuales.sort((a, b) => a.hora.compareTo(b.hora));
  return (
    individuales: individuales.take(_maxAvisosDeuda).toList(),
    resumen: viejas == 0
        ? const []
        : [
            for (final h in horasRecordatorio(ahora: ahora))
              h.add(const Duration(minutes: 5)),
          ],
    viejas: viejas,
    totalViejas: totalViejas,
  );
}

/// Un producto, para el aviso de "se está acabando".
typedef ProductoParaAviso = ({
  String id,
  String nombre,
  int stock,
  int minimo,
});

/// Qué productos están en el mínimo o por debajo ([bajos]) y cuáles de
/// ellos no se habían avisado todavía ([nuevos]). Un producto que se
/// recupera sale de [bajos] y, si vuelve a bajar, se avisa otra vez.
({List<ProductoParaAviso> nuevos, Set<String> bajos}) productosPorAvisar({
  required List<ProductoParaAviso> productos,
  required Set<String> yaAvisados,
}) {
  final bajos = <String>{};
  final nuevos = <ProductoParaAviso>[];
  for (final p in productos) {
    if (p.stock > p.minimo && p.stock > 0) continue;
    bajos.add(p.id);
    if (!yaAvisados.contains(p.id)) nuevos.add(p);
  }
  nuevos.sort((a, b) => a.stock.compareTo(b.stock));
  return (nuevos: nuevos, bajos: bajos);
}

/// Título y texto del aviso de productos que se están acabando.
({String titulo, String texto}) textoAvisoStock(List<ProductoParaAviso> p) {
  if (p.length == 1) {
    final u = p.first;
    return (
      titulo: u.stock <= 0
          ? 'Se acabó ${u.nombre}'
          : 'Se está acabando ${u.nombre}',
      texto: u.stock <= 0
          ? 'Ya no queda nada. Revisa Qué pedir.'
          : 'Quedan ${u.stock} (el mínimo es ${u.minimo}). Revisa Qué pedir.',
    );
  }
  final nombres = [for (final u in p.take(3)) '${u.nombre} (${u.stock})'];
  final resto = p.length - nombres.length;
  return (
    titulo: 'Se están acabando ${p.length} productos',
    texto: '${nombres.join(', ')}${resto > 0 ? ' y $resto más' : ''}. '
        'Revisa Qué pedir.',
  );
}

/// Cómo se ve el aviso en el celular o la tableta.
const _detalles = NotificationDetails(
  android: AndroidNotificationDetails(
    'cierre_noche',
    'Cierre de la noche',
    channelDescription:
        'Avisa cuando la noche no se ha cerrado y el inventario no se '
        'ha actualizado.',
    importance: Importance.high,
    priority: Priority.high,
    color: Color(0xFFFFB020),
  ),
  iOS: DarwinNotificationDetails(
    presentAlert: true,
    presentBanner: true,
    presentList: true,
    presentSound: true,
  ),
);

InitializationSettings _ajustesIniciales(String icono) =>
    InitializationSettings(
      android: AndroidInitializationSettings(icono),
      iOS: const DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

/// Avisos en el celular: "No se ha cerrado la noche".
class ServicioAvisos {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _iniciado = false;

  /// Hora del aviso programado de prueba (para no borrarlo al reprogramar).
  tz.TZDateTime? _horaPrueba;

  /// Solo funciona en Android y iPhone.
  bool get disponible =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// En el celular es el archivo avisos.json de siempre; en la web, el
  /// almacenamiento del navegador.
  static const _nombre = 'avisos.json';

  Future<PreferenciasAvisos> leerPreferencias() async {
    try {
      final texto = await leerTextoGuardado(_nombre);
      if (texto == null) return PreferenciasAvisos.porDefecto;
      final datos = jsonDecode(texto);
      if (datos is Map<String, dynamic>) {
        return PreferenciasAvisos.desdeJson(datos);
      }
    } catch (_) {}
    return PreferenciasAvisos.porDefecto;
  }

  Future<void> guardarPreferencias(PreferenciasAvisos preferencias) async {
    await guardarTexto(_nombre, jsonEncode(preferencias.aJson()));
  }

  Future<void> _iniciar() async {
    if (_iniciado) return;
    tz_datos.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Bogota'));
    try {
      await _plugin.initialize(
        settings: _ajustesIniciales('@drawable/ic_notificacion'),
      );
    } catch (error) {
      // Si falta el ícono de 70zo, los avisos salen igual con el ícono de
      // la app (antes, sin el ícono no salía ningún aviso).
      debugPrint('Avisos con el ícono de la app: $error');
      await _plugin.initialize(
        settings: _ajustesIniciales('@mipmap/ic_launcher'),
      );
    }
    _iniciado = true;
  }

  /// Pide permiso para mostrar avisos (Android 13+ y iPhone lo piden una
  /// sola vez). Devuelve false si la persona no lo dio.
  Future<bool> pedirPermiso() async {
    if (!disponible) return false;
    await _iniciar();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return false;
  }

  /// Borra los avisos programados y vuelve a programar los de las noches
  /// que siguen sin cerrar.
  Future<int> reprogramar({
    required DateTime nocheActual,
    required Set<DateTime> cerradas,
    List<DeudaParaAviso> deudas = const [],
  }) async {
    if (!disponible) return 0;
    await _iniciar();
    await _plugin.cancelAll();
    await _programarPrueba();

    final preferencias = await leerPreferencias();
    if (!preferencias.activos) return 0;

    final pendientes = avisosPendientes(
      ahora: DateTime.now(),
      nocheActual: nocheActual,
      cerradas: cerradas,
      dias: preferencias.dias,
    );

    for (var i = 0; i < pendientes.length; i++) {
      final aviso = pendientes[i];
      final nombre = nombreJornada(aviso.noche).toLowerCase();
      await _plugin.zonedSchedule(
        id: i + 1,
        title: aviso.segundo
            ? 'Todavía no has cerrado la noche'
            : 'La noche no se ha cerrado',
        body: 'Cierra la $nombre para actualizar el inventario y ver lo '
            'que se vendió.',
        scheduledDate: tz.TZDateTime.from(aviso.hora, tz.local),
        notificationDetails: _detalles,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '/cierre/nuevo',
      );
    }

    // Noches anteriores que quedaron sin cerrar: un recordatorio a las
    // 3:00 p. m. de los próximos días, mientras sigan pendientes.
    final atrasadas = nochesAtrasadas(
      actual: nocheActual,
      cerradas: cerradas,
      dias: preferencias.dias,
    );
    if (atrasadas.isNotEmpty) {
      final horas = horasRecordatorio(ahora: DateTime.now());
      for (var i = 0; i < horas.length; i++) {
        await _plugin.zonedSchedule(
          id: _idRecordatorio + i,
          title: atrasadas.length == 1
              ? 'Tienes 1 noche sin cerrar'
              : 'Tienes ${atrasadas.length} noches sin cerrar',
          body: '${listaDeNoches(atrasadas)}. Ciérralas para que el '
              'inventario quede al día.',
          scheduledDate: tz.TZDateTime.from(horas[i], tz.local),
          notificationDetails: _detalles,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: '/cierre/nuevo',
        );
      }
    }

    // Deudas a proveedores que se van volviendo viejas.
    final porDeudas = avisosDeudas(ahora: DateTime.now(), deudas: deudas);
    for (var i = 0; i < porDeudas.individuales.length; i++) {
      final aviso = porDeudas.individuales[i];
      await _plugin.zonedSchedule(
        id: _idDeuda + i,
        title: 'Factura de ${aviso.deuda.proveedor} sin pagar',
        body: 'Ya cumple $diasDeudaVieja días. Le debes '
            '${formatoPesos(aviso.deuda.debe)}.',
        scheduledDate: tz.TZDateTime.from(aviso.hora, tz.local),
        notificationDetails: _detalles,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '/inventario/compras/deudas',
      );
    }
    for (var i = 0; i < porDeudas.resumen.length; i++) {
      await _plugin.zonedSchedule(
        id: _idDeudasViejas + i,
        title: porDeudas.viejas == 1
            ? 'Tienes 1 factura vieja sin pagar'
            : 'Tienes ${porDeudas.viejas} facturas viejas sin pagar',
        body: 'Suman ${formatoPesos(porDeudas.totalViejas)} y llevan más de '
            '$diasDeudaVieja días. Revisa "Lo que debes".',
        scheduledDate: tz.TZDateTime.from(porDeudas.resumen[i], tz.local),
        notificationDetails: _detalles,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '/inventario/compras/deudas',
      );
    }
    return pendientes.length;
  }

  /// Aviso de prueba: llega uno enseguida y otro en un minuto (así se
  /// comprueba también que llegan los avisos programados).
  Future<bool> probar() async {
    if (!disponible) return false;
    final permiso = await pedirPermiso();
    if (!permiso) return false;
    await _plugin.show(
      id: _idPrueba,
      title: '70zo: aviso de prueba',
      body: 'Así te avisa 70zo cuando la noche no se ha cerrado.',
      notificationDetails: _detalles,
    );
    _horaPrueba = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 1));
    await _programarPrueba();
    return true;
  }

  static const _nombreStock = 'avisos_stock.json';

  /// Avisa enseguida si algún producto acaba de llegar al mínimo. La
  /// primera vez solo anota cómo está todo (no avisa de golpe de lo que ya
  /// estaba bajo).
  Future<void> revisarStock(List<ProductoParaAviso> productos) async {
    if (!disponible) return;
    Set<String>? yaAvisados;
    try {
      final texto = await leerTextoGuardado(_nombreStock);
      if (texto != null) {
        final datos = jsonDecode(texto);
        if (datos is List) yaAvisados = {for (final d in datos) '$d'};
      }
    } catch (_) {}
    final resultado = productosPorAvisar(
      productos: productos,
      yaAvisados: yaAvisados ?? const {},
    );
    await guardarTexto(_nombreStock, jsonEncode(resultado.bajos.toList()));
    if (yaAvisados == null || resultado.nuevos.isEmpty) return;

    final preferencias = await leerPreferencias();
    if (!preferencias.activos || !preferencias.stock) return;
    await _iniciar();
    final aviso = textoAvisoStock(resultado.nuevos);
    await _plugin.show(
      id: _idStock,
      title: aviso.titulo,
      body: aviso.texto,
      notificationDetails: _detalles,
      payload: '/inventario/pedido',
    );
  }

  Future<void> _programarPrueba() async {
    final hora = _horaPrueba;
    if (hora == null || !hora.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _plugin.zonedSchedule(
      id: _idPrueba + 1,
      title: '70zo: aviso programado de prueba',
      body: 'Los avisos de las 4:00 a. m. y 10:00 a. m. llegan así.',
      scheduledDate: hora,
      notificationDetails: _detalles,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}

final servicioAvisosProvider = Provider<ServicioAvisos>((ref) {
  return ServicioAvisos();
});

final preferenciasAvisosProvider = FutureProvider<PreferenciasAvisos>((ref) {
  return ref.watch(servicioAvisosProvider).leerPreferencias();
});

/// Mantiene los avisos al día: cada vez que se cierra (o se corrige) una
/// noche, o cambian las preferencias, vuelve a programarlos. Se activa
/// desde App70zo.
final programadorAvisosProvider = Provider<void>((ref) {
  final servicio = ref.watch(servicioAvisosProvider);
  if (!servicio.disponible) return;
  final configuracion = ref.watch(configuracionProvider).value;
  final cierres = ref.watch(cierresProvider).value;
  final compras = ref.watch(comprasProvider).value ?? const [];
  ref.watch(preferenciasAvisosProvider);
  if (configuracion == null || cierres == null) return;
  final deudas = <DeudaParaAviso>[
    for (final r in compras)
      if (r.debe > 0)
        (fecha: r.compra.fecha, debe: r.debe, proveedor: r.proveedor),
  ];

  final nocheActual = fechaDeJornada(
    DateTime.now(),
    horaCorte: configuracion.horaCorteJornada,
  );
  final cerradas = {
    for (final r in cierres)
      if (!r.cierre.anulado) r.cierre.jornada,
  };
  Future(() async {
    try {
      await servicio.reprogramar(
        nocheActual: nocheActual,
        cerradas: cerradas,
        deudas: deudas,
      );
    } catch (error) {
      debugPrint('No se pudieron programar los avisos: $error');
    }
  });
});

/// Vigila el inventario: cuando un producto llega al mínimo, avisa en el
/// celular. Se activa desde App70zo.
final vigilanteStockProvider = Provider<void>((ref) {
  final servicio = ref.watch(servicioAvisosProvider);
  if (!servicio.disponible) return;
  final productos = ref.watch(productosConStockProvider).value;
  if (productos == null) return;
  final lista = <ProductoParaAviso>[
    for (final p in productos)
      if (p.producto.activo && !p.sinConteoInicial)
        (
          id: p.producto.id,
          nombre: p.producto.nombre,
          stock: p.stock,
          minimo: p.producto.stockMinimo,
        ),
  ];
  Future(() async {
    try {
      await servicio.revisarStock(lista);
    } catch (error) {
      debugPrint('No se pudo revisar el stock: $error');
    }
  });
});

/// Sección de Ajustes: activar los avisos y elegir los días que abre.
class SeccionAvisos extends ConsumerWidget {
  const SeccionAvisos({super.key});

  // Tres letras: con una sola, martes y miércoles quedaban iguales (M).
  static const _letras = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
  static const _nombres = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  Future<void> _guardar(
    BuildContext context,
    WidgetRef ref,
    PreferenciasAvisos nuevas,
  ) async {
    HapticFeedback.selectionClick();
    final servicio = ref.read(servicioAvisosProvider);
    final mensajero = ScaffoldMessenger.of(context);
    if (nuevas.activos && servicio.disponible) {
      final permiso = await servicio.pedirPermiso();
      if (!permiso) {
        mensajero.showSnackBar(
          const SnackBar(
            content: Text(
              'El dispositivo no deja mostrar avisos. Actívalos en los '
              'ajustes del dispositivo, en Notificaciones de 70zo.',
            ),
          ),
        );
      }
    }
    await servicio.guardarPreferencias(nuevas);
    ref.invalidate(preferenciasAvisosProvider);
  }

  Future<void> _probar(BuildContext context, WidgetRef ref) async {
    HapticFeedback.selectionClick();
    final mensajero = ScaffoldMessenger.of(context);
    String texto;
    try {
      final ok = await ref.read(servicioAvisosProvider).probar();
      texto = ok
          ? 'Listo: llegó un aviso ahora y llegará otro en 1 minuto. Si no '
              'los ves, revisa las notificaciones de 70zo en los ajustes '
              'del dispositivo.'
          : 'El dispositivo no deja mostrar avisos. Actívalos en los '
              'ajustes del dispositivo, en Notificaciones de 70zo.';
    } catch (error) {
      texto = 'No se pudo enviar el aviso: $error';
    }
    mensajero.showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final servicio = ref.watch(servicioAvisosProvider);
    final preferencias = ref.watch(preferenciasAvisosProvider).value;

    if (!servicio.disponible && !kIsWeb) {
      return const ListTile(
        leading: Icon(Icons.notifications_off_outlined),
        title: Text('Avisos'),
        subtitle: Text('Solo funcionan en celulares y tabletas.'),
      );
    }
    if (preferencias == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final selectorDias = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var d = 1; d <= 7; d++)
          Tooltip(
            message: _nombres[d - 1],
            child: ChoiceChip(
              label: Text(_letras[d - 1]),
              // Más grande para tocarlo fácil con el dedo.
              materialTapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              showCheckmark: true,
              selected: preferencias.dias.contains(d),
              onSelected: (marcado) {
                final dias = {...preferencias.dias};
                marcado ? dias.add(d) : dias.remove(d);
                _guardar(
                  context,
                  ref,
                  preferencias.copiar(dias: dias),
                );
              },
            ),
          ),
      ],
    );

    // En el navegador no llegan avisos programados, pero los días que abre
    // la discoteca sí se usan (para saber qué noches quedaron sin cerrar).
    if (!servicio.disponible) {
      // Igual que las demás filas de Ajustes (ícono, título y debajo los
      // días), alineado con ellas.
      return ListTile(
        leading: const Icon(Icons.event_available_outlined),
        title: const Text('Días que abre la discoteca'),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Align(alignment: Alignment.centerLeft, child: selectorDias),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          secondary: Icon(
            preferencias.activos
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            color: preferencias.activos ? tema.colorScheme.primary : null,
          ),
          title: const Text('Avisos en el celular'),
          subtitle: const Text(
            'Si la noche no se ha cerrado: a las 4:00 a. m. y, si sigue '
            'sin cerrar, a las 10:00 a. m. También cuando un producto llega '
            'al mínimo y cuando una factura de un proveedor cumple '
            '$diasDeudaVieja días sin pagar.',
          ),
          value: preferencias.activos,
          onChanged: (activos) =>
              _guardar(context, ref, preferencias.copiar(activos: activos)),
        ),
        if (preferencias.activos) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Días que abre la discoteca',
              style: tema.textTheme.labelLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: selectorDias,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Solo se avisa de las noches de los días marcados. Si quedan '
              'noches sin cerrar, también llega un recordatorio a las '
              '3:00 p. m.',
              style: tema.textTheme.bodySmall
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.inventory_2_outlined),
            title: const Text('Avisar cuando un producto llega al mínimo'),
            subtitle: const Text(
              'Solo en este equipo. Apágalo en los celulares que no son '
              'del dueño.',
            ),
            value: preferencias.stock,
            onChanged: (stock) =>
                _guardar(context, ref, preferencias.copiar(stock: stock)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
            child: TextButton.icon(
              onPressed: () => _probar(context, ref),
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Enviar un aviso de prueba'),
            ),
          ),
        ],
      ],
    );
  }
}
