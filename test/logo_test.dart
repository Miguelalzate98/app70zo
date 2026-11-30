import 'dart:convert';
import 'dart:typed_data';

import 'package:app70zo/core/logo_app.dart';
import 'package:app70zo/features/respaldo/formato_respaldo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el logo viaja dentro de los datos y de las copias', () {
    final imagen = Uint8List.fromList([137, 80, 78, 71, 1, 2, 3]);
    final cambiado = DateTime.utc(2026, 11, 29, 18, 40, 12, 345);
    final bytes = codificarRespaldo(
      Respaldo(
        creado: DateTime(2026, 11, 29),
        esquema: 7,
        discoteca: 'Mi discoteca',
        tablas: const {},
        logo: LogoGuardado(imagen: base64Encode(imagen), cambiado: cambiado),
      ),
    );
    final leido = decodificarRespaldo(bytes, esquemaApp: 7);
    expect(leido.logo, isNotNull);
    expect(leido.logo!.bytes, imagen);
    expect(leido.logo!.cambiado, cambiado);
  });

  test('un respaldo viejo (sin logo) se sigue leyendo', () {
    final bytes = codificarRespaldo(
      Respaldo(
        creado: DateTime(2026, 11, 29),
        esquema: 7,
        discoteca: '',
        tablas: const {},
      ),
    );
    expect(decodificarRespaldo(bytes, esquemaApp: 7).logo, isNull);
  });

  test('volver al logo de siempre también se guarda', () {
    final cambiado = DateTime.utc(2026, 11, 29, 19);
    final json = LogoGuardado(imagen: null, cambiado: cambiado).aJson();
    final leido = LogoGuardado.desdeJson(json)!;
    expect(leido.imagen, isNull);
    expect(leido.bytes, isNull);
    expect(leido.cambiado, cambiado);
    expect(LogoGuardado.desdeJson({'imagen': 'x'}), isNull);
    expect(LogoGuardado.desdeJson('nada'), isNull);
  });
}
