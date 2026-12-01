import 'package:flutter_test/flutter_test.dart';
import 'package:app70zo/core/database/database.dart';
import 'package:app70zo/features/ajustes/ajustes_en_equipo.dart';

Configuracion _configuracion({
  required String nombre,
  required DateTime actualizado,
  int hora = 16,
}) =>
    Configuracion(
      id: 'principal',
      creadoEn: DateTime(2026),
      actualizadoEn: actualizado,
      pendienteSync: false,
      nombreDiscoteca: nombre,
      horaCorteJornada: hora,
      moneda: 'COP',
    );

void main() {
  final antes = DateTime(2026, 11, 30, 18);
  final despues = DateTime(2026, 11, 30, 19);

  AjustesDelEquipo guardados({
    String nombre = '70zo Nuevo',
    DateTime? cambiado,
    String? correo = 'a@gmail.com',
  }) =>
      AjustesDelEquipo(
        nombre: nombre,
        hora: 16,
        cambiado: cambiado ?? despues,
        correo: correo,
      );

  test('repone el nombre si la base quedó con uno más viejo', () {
    expect(
      hayQueReponerAjustes(
        guardados(),
        _configuracion(nombre: '70zo', actualizado: antes),
        correo: 'A@gmail.com',
      ),
      isTrue,
    );
  });

  test('no repone si la base tiene un cambio más nuevo', () {
    expect(
      hayQueReponerAjustes(
        guardados(cambiado: antes),
        _configuracion(nombre: 'Otro', actualizado: despues),
        correo: 'a@gmail.com',
      ),
      isFalse,
    );
  });

  test('no repone ajustes de otra cuenta ni si son iguales', () {
    expect(
      hayQueReponerAjustes(
        guardados(correo: 'b@gmail.com'),
        _configuracion(nombre: '70zo', actualizado: antes),
        correo: 'a@gmail.com',
      ),
      isFalse,
    );
    expect(
      hayQueReponerAjustes(
        guardados(nombre: '70zo'),
        _configuracion(nombre: '70zo', actualizado: antes),
        correo: 'a@gmail.com',
      ),
      isFalse,
    );
    expect(
      hayQueReponerAjustes(
        null,
        _configuracion(nombre: '70zo', actualizado: antes),
        correo: 'a@gmail.com',
      ),
      isFalse,
    );
  });

  test('se guarda y se lee igual', () {
    final original = guardados();
    final leido = AjustesDelEquipo.desdeJson(original.aJson());
    expect(leido?.nombre, original.nombre);
    expect(leido?.hora, original.hora);
    expect(leido?.correo, original.correo);
    expect(leido?.cambiado.isAtSameMomentAs(original.cambiado), isTrue);
  });
}
