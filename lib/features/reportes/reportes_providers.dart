import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'quietos.dart';
import 'reporte.dart';
import 'reportes_repository.dart';

final reportesRepositoryProvider = Provider<ReportesRepository>((ref) {
  return ReportesRepository(ref.watch(baseDatosProvider));
});

/// El reporte de un periodo. Se recalcula al volver a abrir la pantalla o
/// al deslizar hacia abajo para actualizar.
final reporteProvider =
    FutureProvider.autoDispose.family<Reporte, Periodo>((ref, periodo) {
  return ref.watch(reportesRepositoryProvider).generar(periodo);
});

/// Productos que casi no se venden en los últimos días. La llave es
/// (días a revisar, noche actual).
final quietosProvider = FutureProvider.autoDispose
    .family<ReporteQuietos, ({int dias, DateTime hoy})>((ref, pedido) {
  return ref
      .watch(reportesRepositoryProvider)
      .quietos(dias: pedido.dias, hoy: pedido.hoy);
});
