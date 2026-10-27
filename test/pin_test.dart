import 'package:app70zo/features/acceso/pin.dart';
import 'package:app70zo/features/acceso/rol.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validarPin', () {
    test('acepta un PIN de 4 números', () {
      expect(validarPin('4827'), isNull);
      expect(validarPin('0519'), isNull);
    });

    test('rechaza largos distintos de 4', () {
      expect(validarPin(''), isNotNull);
      expect(validarPin('482'), isNotNull);
      expect(validarPin('48271'), isNotNull);
    });

    test('rechaza letras y símbolos', () {
      expect(validarPin('48a7'), isNotNull);
      expect(validarPin('48 7'), isNotNull);
    });

    test('rechaza números repetidos', () {
      expect(validarPin('0000'), isNotNull);
      expect(validarPin('7777'), isNotNull);
    });

    test('rechaza secuencias', () {
      expect(validarPin('1234'), isNotNull);
      expect(validarPin('6789'), isNotNull);
      expect(validarPin('4321'), isNotNull);
    });
  });

  group('huella del PIN', () {
    test('el PIN correcto se verifica', () {
      final sal = generarSal();
      final hash = hashPin('4827', sal);
      expect(verificarPin('4827', sal: sal, hash: hash), isTrue);
    });

    test('un PIN incorrecto no se verifica', () {
      final sal = generarSal();
      final hash = hashPin('4827', sal);
      expect(verificarPin('4828', sal: sal, hash: hash), isFalse);
    });

    test('nunca se guarda el PIN tal cual', () {
      final sal = generarSal();
      expect(hashPin('4827', sal).contains('4827'), isFalse);
    });

    test('el mismo PIN con distinta sal da huellas distintas', () {
      expect(hashPin('4827', generarSal()), isNot(hashPin('4827', generarSal())));
    });
  });

  test('Rol se lee desde la base de datos', () {
    expect(Rol.desdeCodigo('admin'), Rol.admin);
    expect(Rol.desdeCodigo('empleado'), Rol.empleado);
    expect(Rol.desdeCodigo('otro'), Rol.empleado);
  });
}
