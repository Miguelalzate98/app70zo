import 'package:app70zo/features/cuenta/servicio_drive.dart';
import 'package:app70zo/features/respaldo/formato_respaldo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nombre de la copia del Drive se puede volver a leer', () {
    final fecha = DateTime(2026, 11, 29, 13, 8);
    final auto = nombreRespaldoDrive(fecha, automatico: true);
    final manual = nombreRespaldoDrive(fecha, automatico: false);
    expect(auto, '70zo-respaldo-2026-11-29-1308-auto.70zo');
    expect(manual, '70zo-respaldo-2026-11-29-1308-manual.70zo');

    final leida = RespaldoEnDrive.desdeNombre('x', auto, bytes: 2048)!;
    expect(leida.fecha, fecha);
    expect(leida.automatico, isTrue);
    expect(leida.bytes, 2048);
    expect(RespaldoEnDrive.desdeNombre('y', manual)!.automatico, isFalse);

    // Otros archivos de la app no son copias de seguridad.
    expect(RespaldoEnDrive.desdeNombre('z', '70zo-datos.70zo'), isNull);
    expect(
      RespaldoEnDrive.desdeNombre('z', '70zo-noche-2026-11-28.70zo'),
      isNull,
    );
  });

  test('dos turnos al día: mañana y tarde', () {
    final manana = turnoDeRespaldo(DateTime(2026, 11, 29, 2, 30));
    expect(manana, DateTime(2026, 11, 29));
    expect(turnoDeRespaldo(DateTime(2026, 11, 29, 11, 59)), manana);

    final tarde = turnoDeRespaldo(DateTime(2026, 11, 29, 12));
    expect(tarde, DateTime(2026, 11, 29, 12));
    expect(turnoDeRespaldo(DateTime(2026, 11, 29, 23, 59)), tarde);
    expect(tarde, isNot(manana));
  });

  test('se conservan las copias más nuevas de cada tipo', () {
    final inicio = DateTime(2026, 1, 1);
    final copias = [
      for (var i = 0; i < 65; i++)
        RespaldoEnDrive(
          id: 'a$i',
          fecha: inicio.add(Duration(hours: 12 * i)),
          automatico: true,
        ),
      for (var i = 0; i < 32; i++)
        RespaldoEnDrive(
          id: 'm$i',
          fecha: inicio.add(Duration(hours: 5 * i)),
          automatico: false,
        ),
    ];
    final sobran = respaldosQueSobran(copias);
    expect(sobran.where((r) => r.automatico).map((r) => r.id).toSet(), {
      'a0',
      'a1',
      'a2',
      'a3',
      'a4',
    });
    expect(sobran.where((r) => !r.automatico).map((r) => r.id).toSet(), {
      'm0',
      'm1',
    });
    expect(respaldosQueSobran(copias.take(10).toList()), isEmpty);
  });

  test('la copia de antes de restaurar se distingue de las demás', () {
    final fecha = DateTime(2026, 11, 29, 13, 8);
    final antes = nombreArchivoRespaldo(
      fecha,
      automatico: false,
      antesDeRestaurar: true,
    );
    expect(antes, 'respaldo_2026-11-29_1308_antes.70zo');
    expect(esRespaldoAntesDeRestaurar(antes), isTrue);
    expect(esRespaldoAutomatico(antes), isFalse);
    expect(
      esRespaldoAntesDeRestaurar(
        nombreArchivoRespaldo(fecha, automatico: false),
      ),
      isFalse,
    );
  });
}
