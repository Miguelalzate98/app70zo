import 'dart:convert';

import 'package:app70zo/core/plataforma/comprimir_io.dart' as celular;
import 'package:app70zo/core/plataforma/comprimir_web.dart' as web;
import 'package:flutter_test/flutter_test.dart';

/// Un respaldo hecho en el celular se tiene que poder abrir en la versión
/// web y al revés: los dos comprimen con gzip, cada uno a su manera.
void main() {
  final texto = jsonEncode({
    'app': '70zo',
    'tablas': {
      'productos': [
        for (var i = 0; i < 200; i++)
          {'id': 'p$i', 'nombre': 'Aguardiente $i', 'precio_venta': 120000},
      ],
    },
  });
  final original = utf8.encode(texto);

  test('lo comprimido en el celular se abre en la web', () {
    final comprimido = celular.comprimirGzip(original);
    expect(utf8.decode(web.descomprimirGzip(comprimido)), texto);
  });

  test('lo comprimido en la web se abre en el celular', () {
    final comprimido = web.comprimirGzip(original);
    expect(comprimido[0], 0x1f);
    expect(comprimido[1], 0x8b);
    expect(utf8.decode(celular.descomprimirGzip(comprimido)), texto);
  });
}
