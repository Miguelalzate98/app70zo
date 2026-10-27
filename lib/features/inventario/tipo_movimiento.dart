/// Razones por las que entra o sale una unidad del inventario.
enum TipoMovimiento {
  inicial('inicial', 'Inventario inicial'),
  ajuste('ajuste', 'Ajuste por conteo'),

  // Módulo 4: compras a proveedores.
  compra('compra', 'Compra'),
  devolucionProveedor('devolucion_proveedor', 'Devolución al proveedor'),

  // Módulo 5: salidas sin venta.
  cortesia('cortesia', 'Cortesía'),
  rotura('rotura', 'Rotura'),
  consumoPersonal('consumo_personal', 'Consumo del personal'),
  vencido('vencido', 'Vencido o dañado'),

  // Módulo 6: lo vendido en la noche, calculado al cerrar.
  venta('venta', 'Vendido en la noche');

  const TipoMovimiento(this.codigo, this.etiqueta);

  final String codigo;
  final String etiqueta;

  static TipoMovimiento? desdeCodigo(String codigo) {
    for (final tipo in TipoMovimiento.values) {
      if (tipo.codigo == codigo) return tipo;
    }
    return null;
  }

  /// Tipos de salida sin venta (módulo 5).
  static const salidas = [cortesia, rotura, consumoPersonal, vencido];

  bool get esSalida => salidas.contains(this);

  static String etiquetaDe(String codigo) =>
      desdeCodigo(codigo)?.etiqueta ?? codigo;
}
