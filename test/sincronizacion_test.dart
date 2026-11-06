import 'package:app70zo/features/sincronizacion/servicio_sincronizacion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Las tablas se guardan y se juntan en este orden (primero las que no
  // dependen de otras). Supabase ya no se usa: los datos van al Drive.
  test('las tablas van antes que las que dependen de ellas', () {
    int posicion(String tabla) => tablasSincronizadas.indexOf(tabla);
    const dependencias = {
      'productos': ['categorias'],
      'compras': ['proveedores'],
      'lineas_compra': ['compras', 'productos'],
      'pagos_compra': ['compras'],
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
