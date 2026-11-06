import 'dart:convert';

import 'package:app70zo/core/errores.dart';
import 'package:app70zo/features/respaldo/formato_respaldo.dart';
import 'package:flutter_test/flutter_test.dart';

Respaldo _ejemplo() => Respaldo(
      creado: DateTime(2026, 10, 26, 23, 50),
      esquema: 7,
      discoteca: 'Mi discoteca',
      tablas: {
        'productos': [
          {
            'id': 'p1',
            'nombre': 'Aguardiente',
            'precio_venta': 120000,
            'activo': 1,
            'eliminado_en': null,
          },
        ],
        'movimientos': [
          {'id': 'm1', 'producto_id': 'p1', 'cantidad': 12},
          {'id': 'm2', 'producto_id': 'p1', 'cantidad': -3},
        ],
      },
    );

void main() {
  test('un respaldo se lee igual a como se guardó', () {
    final bytes = codificarRespaldo(_ejemplo());
    final leido = decodificarRespaldo(bytes, esquemaApp: 7);

    expect(leido.discoteca, 'Mi discoteca');
    expect(leido.esquema, 7);
    expect(leido.creado, DateTime(2026, 10, 26, 23, 50));
    expect(leido.filas('productos'), 1);
    expect(leido.filas('movimientos'), 2);
    expect(leido.filas('cierres'), 0);
    expect(leido.registros, 3);
    expect(leido.tablas['productos']!.first['precio_venta'], 120000);
    expect(leido.tablas['productos']!.first['eliminado_en'], isNull);
  });

  test('el archivo va comprimido', () {
    final bytes = codificarRespaldo(_ejemplo());
    expect(bytes[0], 0x1f);
    expect(bytes[1], 0x8b);
  });

  test('también acepta el JSON sin comprimir', () {
    final json = utf8.encode(
      jsonEncode({
        'app': '70zo',
        'formato': 1,
        'esquema': 5,
        'creado': '2026-10-01T10:00:00.000',
        'discoteca': 'X',
        'tablas': {'usuarios': []},
      }),
    );
    final leido = decodificarRespaldo(json, esquemaApp: 7);
    expect(leido.esquema, 5);
    expect(leido.registros, 0);
  });

  test('rechaza archivos que no son de 70zo', () {
    expect(
      () => decodificarRespaldo(utf8.encode('hola'), esquemaApp: 7),
      throwsA(isA<ErrorValidacion>()),
    );
    expect(
      () => decodificarRespaldo(
        utf8.encode(jsonEncode({'app': 'otra'})),
        esquemaApp: 7,
      ),
      throwsA(isA<ErrorValidacion>()),
    );
  });

  test('rechaza respaldos de una versión más nueva de la app', () {
    final bytes = codificarRespaldo(
      Respaldo(
        creado: DateTime(2027),
        esquema: 9,
        discoteca: '',
        tablas: const {},
      ),
    );
    expect(
      () => decodificarRespaldo(bytes, esquemaApp: 7),
      throwsA(isA<ErrorValidacion>()),
    );
  });

  test('nombres de archivo', () {
    final fecha = DateTime(2026, 3, 5, 4, 7);
    expect(
      nombreArchivoRespaldo(fecha, automatico: false),
      'respaldo_2026-03-05_0407.70zo',
    );
    final auto = nombreArchivoRespaldo(fecha, automatico: true);
    expect(auto, 'respaldo_2026-03-05_0407_auto.70zo');
    expect(esRespaldoAutomatico(auto), isTrue);
    expect(esRespaldoAutomatico('respaldo_2026-03-05_0407.70zo'), isFalse);
  });
}
