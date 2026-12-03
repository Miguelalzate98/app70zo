import 'package:app70zo/features/avisos/servicio_avisos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const todos = {1, 2, 3, 4, 5, 6, 7};

  test('avisa a las 4 a. m. y a las 10 a. m. si la noche no se cerró', () {
    // Martes 27 de octubre de 2026, 11:00 p. m.: la noche del martes sigue.
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 27, 23),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {},
      dias: todos,
      noches: 1,
    );
    expect(avisos.map((a) => a.hora), [
      DateTime(2026, 10, 28, 4),
      DateTime(2026, 10, 28, 10),
    ]);
    expect(avisos.first.noche, DateTime(2026, 10, 27));
  });

  test('no avisa de una noche ya cerrada', () {
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 27, 23),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {DateTime(2026, 10, 27)},
      dias: todos,
      noches: 1,
    );
    expect(avisos, isEmpty);
  });

  test('a las 6 a. m. sin cerrar queda solo el aviso de las 10', () {
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 28, 6),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {},
      dias: todos,
      noches: 1,
    );
    expect(avisos.map((a) => a.hora), [DateTime(2026, 10, 28, 10)]);
  });

  test('no avisa de los días que no abre la discoteca', () {
    // El martes (2) no está marcado.
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 27, 23),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {},
      dias: {5, 6},
      noches: 1,
    );
    expect(avisos, isEmpty);
  });

  test('preferencias se guardan y se leen', () {
    const preferencias = PreferenciasAvisos(activos: false, dias: {5, 6});
    final leidas = PreferenciasAvisos.desdeJson(
      Map<String, dynamic>.from(preferencias.aJson()),
    );
    expect(leidas.activos, isFalse);
    expect(leidas.dias, {5, 6});
  });

  test('el recordatorio de noches atrasadas llega a las 3 p. m.', () {
    // A las 10 a. m.: hoy, mañana y pasado a las 3 p. m.
    expect(horasRecordatorio(ahora: DateTime(2026, 11, 6, 10)), [
      DateTime(2026, 11, 6, 15),
      DateTime(2026, 11, 7, 15),
      DateTime(2026, 11, 8, 15),
    ]);
    // A las 8 p. m. ya pasó: empieza mañana.
    expect(
      horasRecordatorio(ahora: DateTime(2026, 11, 6, 20)).first,
      DateTime(2026, 11, 7, 15),
    );
  });

  group('avisosDeudas', () {
    test('avisa el día que la factura cumple 15 días, a las 3 p. m.', () {
      final r = avisosDeudas(
        ahora: DateTime(2026, 12, 3, 10),
        deudas: [
          (fecha: DateTime(2026, 12, 1), debe: 50000, proveedor: 'Postobón'),
        ],
      );
      expect(r.individuales.single.hora, DateTime(2026, 12, 16, 15));
      expect(r.viejas, 0);
      expect(r.resumen, isEmpty);
    });

    test('las facturas pagadas no avisan', () {
      final r = avisosDeudas(
        ahora: DateTime(2026, 12, 3, 10),
        deudas: [(fecha: DateTime(2026, 12, 1), debe: 0, proveedor: 'X')],
      );
      expect(r.individuales, isEmpty);
    });

    test('las que ya pasaron de 15 días van en un resumen', () {
      final r = avisosDeudas(
        ahora: DateTime(2026, 12, 3, 10),
        deudas: [
          (fecha: DateTime(2026, 11, 1), debe: 30000, proveedor: 'A'),
          (fecha: DateTime(2026, 11, 10), debe: 20000, proveedor: 'B'),
        ],
      );
      expect(r.individuales, isEmpty);
      expect(r.viejas, 2);
      expect(r.totalViejas, 50000);
      expect(r.resumen, isNotEmpty);
    });
  });

  group('stock bajo', () {
    test('avisa solo los que acaban de llegar al mínimo', () {
      final r = productosPorAvisar(
        productos: const [
          (id: 'a', nombre: 'Aguardiente', stock: 2, minimo: 5),
          (id: 'b', nombre: 'Cerveza', stock: 40, minimo: 24),
          (id: 'c', nombre: 'Ron', stock: 0, minimo: 2),
        ],
        yaAvisados: const {'c'},
      );
      expect(r.bajos, {'a', 'c'});
      expect(r.nuevos.map((p) => p.id), ['a']);
    });

    test('un producto que se recupera sale de la lista', () {
      final r = productosPorAvisar(
        productos: const [
          (id: 'a', nombre: 'Aguardiente', stock: 20, minimo: 5),
        ],
        yaAvisados: const {'a'},
      );
      expect(r.bajos, isEmpty);
      expect(r.nuevos, isEmpty);
    });

    test('texto del aviso para uno y para varios', () {
      final uno = textoAvisoStock(const [
        (id: 'a', nombre: 'Aguardiente', stock: 2, minimo: 5),
      ]);
      expect(uno.titulo, 'Se está acabando Aguardiente');
      expect(uno.texto, contains('Quedan 2'));
      final varios = textoAvisoStock(const [
        (id: 'a', nombre: 'A', stock: 0, minimo: 5),
        (id: 'b', nombre: 'B', stock: 1, minimo: 5),
        (id: 'c', nombre: 'C', stock: 2, minimo: 5),
        (id: 'd', nombre: 'D', stock: 3, minimo: 5),
      ]);
      expect(varios.titulo, 'Se están acabando 4 productos');
      expect(varios.texto, contains('y 1 más'));
    });
  });
}
