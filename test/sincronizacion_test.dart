import 'dart:io';

import 'package:app70zo/features/sincronizacion/servicio_sincronizacion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cada tabla sincronizada existe en el esquema de Supabase', () {
    final esquema = File('supabase/esquema.sql').readAsStringSync();
    for (final tabla in tablasSincronizadas) {
      expect(
        esquema.contains('create table if not exists public.$tabla ('),
        isTrue,
        reason: 'Falta la tabla $tabla en supabase/esquema.sql',
      );
    }
  });

  test('las tablas van antes que las que dependen de ellas', () {
    int posicion(String tabla) => tablasSincronizadas.indexOf(tabla);
    const dependencias = {
      'productos': ['categorias'],
      'compras': ['proveedores'],
      'lineas_compra': ['compras', 'productos'],
      'cierres': ['usuarios'],
      'lineas_cierre': ['cierres', 'productos'],
      'recaudos_cierre': ['cierres', 'metodos_pago'],
      'movimientos': ['productos', 'compras', 'salidas', 'cierres'],
    };
    for (final entrada in dependencias.entries) {
      for (final padre in entrada.value) {
        expect(
          posicion(padre) < posicion(entrada.key),
          isTrue,
          reason: '$padre debe ir antes que ${entrada.key}',
        );
      }
    }
  });

  test('no hay tablas repetidas', () {
    expect(tablasSincronizadas.toSet().length, tablasSincronizadas.length);
  });
}
