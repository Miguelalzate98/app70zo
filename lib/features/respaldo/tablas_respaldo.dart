/// Tablas que se guardan en los respaldos y en Google Drive, en orden:
/// primero las que no dependen de otras (así se pueden restaurar y juntar
/// sin romper las relaciones). Los nombres son los de SQLite.
const tablasSincronizadas = [
  'configuraciones',
  'metodos_pago',
  'usuarios',
  'categorias',
  'productos',
  'proveedores',
  'compras',
  'lineas_compra',
  'pagos_compra',
  'salidas',
  'cierres',
  'lineas_cierre',
  'recaudos_cierre',
  'movimientos',
  'registros_bitacora',
];
