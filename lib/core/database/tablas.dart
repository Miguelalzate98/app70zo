import 'package:drift/drift.dart';

import 'ids.dart';

/// Columnas que llevan todas las tablas de 70zo.
///
/// Dejan la base de datos lista para sincronizar más adelante:
/// - [id]: UUID, nunca un número consecutivo.
/// - [creadoEn] y [actualizadoEn]: para saber qué cambió y cuándo.
/// - [eliminadoEn]: borrado lógico; los registros no se borran de verdad.
/// - [pendienteSync]: marca lo que aún no se ha subido a la nube.
mixin ColumnasSync on Table {
  TextColumn get id => text().clientDefault(nuevoId)();
  DateTimeColumn get creadoEn => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get actualizadoEn => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get eliminadoEn => dateTime().nullable()();
  BoolColumn get pendienteSync => boolean().withDefault(const Constant(true))();
}

/// Ajustes generales de la discoteca. Siempre hay una sola fila.
@DataClassName('Configuracion')
class Configuraciones extends Table with ColumnasSync {
  TextColumn get nombreDiscoteca =>
      text().withDefault(const Constant('Mi discoteca'))();

  /// Hora (0 a 12) en que termina una jornada. Con 6, lo que ocurra
  /// antes de las 6:00 a. m. cuenta para la noche anterior.
  IntColumn get horaCorteJornada =>
      integer().withDefault(const Constant(6))();

  TextColumn get moneda => text().withDefault(const Constant('COP'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Formas en que se recauda el dinero de la noche (efectivo, tarjeta...).
@DataClassName('MetodoPago')
class MetodosPago extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
  IntColumn get orden => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Personas que usan la app. Cada una entra con su propio PIN.
@DataClassName('Usuario')
class Usuarios extends Table with ColumnasSync {
  TextColumn get nombre => text()();

  /// 'admin' o 'empleado' (ver Rol en features/acceso/rol.dart).
  TextColumn get rol => text()();

  /// El PIN nunca se guarda tal cual: solo su huella (hash) con una sal.
  TextColumn get pinHash => text()();
  TextColumn get pinSal => text()();

  BoolColumn get activo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get ultimoIngreso => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Grupos de productos: Aguardiente, Ron, Cerveza, Gaseosas...
@DataClassName('Categoria')
class Categorias extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  IntColumn get orden => integer().withDefault(const Constant(0))();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cada bebida que se compra y se vende. Los valores van en pesos
/// enteros, sin decimales.
@DataClassName('Producto')
class Productos extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  TextColumn get categoriaId => text().references(Categorias, #id)();

  /// Tamaño o envase: "750 ml", "Lata 330 ml", "Botella 375 ml".
  TextColumn get presentacion => text().withDefault(const Constant(''))();

  /// Cuántas unidades trae una caja o paca (1 si se compra por unidad).
  IntColumn get unidadesPorCaja => integer().withDefault(const Constant(1))();

  /// Costo de una unidad. Desde el módulo 4 se actualiza con el costo
  /// promedio de las compras.
  IntColumn get costoUnitario => integer().withDefault(const Constant(0))();

  /// Precio al que se vende una unidad en la discoteca.
  IntColumn get precioVenta => integer().withDefault(const Constant(0))();

  /// Por debajo de esta cantidad, el producto aparece "por agotarse".
  IntColumn get stockMinimo => integer().withDefault(const Constant(0))();

  BoolColumn get activo => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Libro de movimientos: cada entrada o salida de unidades.
///
/// El stock de un producto NUNCA se guarda ni se edita a mano: siempre es
/// la suma de sus movimientos. Así se sabe por qué cambió cada unidad.
@DataClassName('Movimiento')
class Movimientos extends Table with ColumnasSync {
  TextColumn get productoId => text().references(Productos, #id)();

  /// Ver TipoMovimiento en features/inventario/tipo_movimiento.dart.
  TextColumn get tipo => text()();

  /// Positiva si entran unidades, negativa si salen.
  IntColumn get cantidad => integer()();

  DateTimeColumn get fecha => dateTime().clientDefault(DateTime.now)();

  /// La noche a la que pertenece (según la hora de corte).
  DateTimeColumn get jornada => dateTime()();

  TextColumn get usuarioId => text().nullable()();

  /// Costo de una unidad en el momento del movimiento.
  IntColumn get costoUnitario => integer().nullable()();

  TextColumn get nota => text().nullable()();

  /// Compra, salida o cierre del que viene este movimiento (módulos 4 a 6).
  TextColumn get referenciaId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Empresas o personas a las que se les compra.
@DataClassName('Proveedor')
class Proveedores extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  TextColumn get telefono => text().nullable()();
  TextColumn get nit => text().nullable()();
  TextColumn get notas => text().nullable()();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Una compra (o una devolución al proveedor) con su total.
@DataClassName('Compra')
class Compras extends Table with ColumnasSync {
  /// 'compra' o 'devolucion'.
  TextColumn get tipo => text()();
  TextColumn get proveedorId => text().references(Proveedores, #id)();
  DateTimeColumn get fecha => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get jornada => dateTime()();
  TextColumn get numeroFactura => text().nullable()();
  IntColumn get total => integer()();
  TextColumn get usuarioId => text().nullable()();
  TextColumn get nota => text().nullable()();

  /// Una compra anulada deja de contar: sus movimientos se retiran.
  BoolColumn get anulada => boolean().withDefault(const Constant(false))();
  TextColumn get motivoAnulacion => text().nullable()();
  TextColumn get anuladaPor => text().nullable()();
  DateTimeColumn get anuladaEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cada producto dentro de una compra.
@DataClassName('LineaCompra')
class LineasCompra extends Table with ColumnasSync {
  TextColumn get compraId => text().references(Compras, #id)();
  TextColumn get productoId => text().references(Productos, #id)();
  IntColumn get cajas => integer()();
  IntColumn get sueltas => integer()();

  /// Total de unidades: cajas por unidades por caja, más sueltas.
  IntColumn get unidades => integer()();

  /// Costo de una unidad en esta compra.
  IntColumn get costoUnitario => integer()();
  IntColumn get subtotal => integer()();

  /// Costo del producto antes y después de esta compra (costo promedio).
  /// Sirve para devolver el costo si la compra se anula.
  IntColumn get costoAnterior => integer()();
  IntColumn get costoResultante => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cada pago que se le hace a una factura de compra: el pago de contado,
/// la cuota inicial o un abono posterior. Lo que se debe es el total de
/// la compra menos la suma de sus pagos.
@DataClassName('PagoCompra')
class PagosCompra extends Table with ColumnasSync {
  TextColumn get compraId => text().references(Compras, #id)();
  IntColumn get valor => integer()();
  DateTimeColumn get fecha => dateTime().clientDefault(DateTime.now)();
  TextColumn get usuarioId => text().nullable()();
  TextColumn get nota => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Unidades que salen sin venderse: cortesías, roturas, consumo del
/// personal o producto vencido. Los productos de cada salida son los
/// movimientos con referenciaId igual al id de la salida.
@DataClassName('Salida')
class Salidas extends Table with ColumnasSync {
  /// Código de TipoMovimiento: cortesia, rotura, consumo_personal, vencido.
  TextColumn get tipo => text()();

  /// Por qué salió: "Botella para la mesa del cumpleañero", "Se cayó"...
  TextColumn get motivo => text()();

  /// A quién se le dio o quién la causó: "Mesa VIP 3", "DJ", "Juan".
  TextColumn get responsable => text().nullable()();

  DateTimeColumn get fecha => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get jornada => dateTime()();
  TextColumn get usuarioId => text().nullable()();

  IntColumn get unidades => integer()();

  /// Lo que costaron las unidades y lo que se habrían vendido.
  IntColumn get valorCosto => integer()();
  IntColumn get valorVenta => integer()();

  BoolColumn get anulada => boolean().withDefault(const Constant(false))();
  TextColumn get motivoAnulacion => text().nullable()();
  TextColumn get anuladaPor => text().nullable()();
  DateTimeColumn get anuladaEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cierre de una noche: conteo final, lo vendido y el cuadre de caja.
@DataClassName('Cierre')
class Cierres extends Table with ColumnasSync {
  /// La noche que se cierra (según la hora de corte).
  DateTimeColumn get jornada => dateTime()();
  DateTimeColumn get fecha => dateTime().clientDefault(DateTime.now)();
  TextColumn get usuarioId => text().nullable()();

  IntColumn get unidadesVendidas => integer()();

  /// Lo vendido por el precio de venta de cada producto en ese momento.
  IntColumn get ventasEsperadas => integer()();

  /// Lo vendido por el costo de cada producto en ese momento.
  IntColumn get costoVendido => integer()();

  /// Dinero que entró, sumando todos los métodos de pago.
  IntColumn get recaudado => integer()();

  /// Recaudado menos ventas esperadas: negativo = faltante.
  IntColumn get diferencia => integer()();

  TextColumn get nota => text().nullable()();

  /// Un cierre anulado se puede volver a hacer (corrección).
  BoolColumn get anulado => boolean().withDefault(const Constant(false))();
  TextColumn get motivoAnulacion => text().nullable()();
  TextColumn get anuladoPor => text().nullable()();
  DateTimeColumn get anuladoEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cómo quedó cada producto en un cierre. Guarda los precios del momento
/// para que un cambio de precio no altere cierres pasados.
@DataClassName('LineaCierre')
class LineasCierre extends Table with ColumnasSync {
  TextColumn get cierreId => text().references(Cierres, #id)();
  TextColumn get productoId => text().references(Productos, #id)();

  /// Inicial + entradas - salidas + ajustes = sistema.
  IntColumn get stockInicial => integer()();
  IntColumn get entradas => integer()();
  IntColumn get salidas => integer()();
  IntColumn get ajustes => integer()();
  IntColumn get stockSistema => integer()();

  IntColumn get contado => integer()();

  /// Sistema - contado (si es positivo).
  IntColumn get vendido => integer()();

  /// Contado - sistema (si hubo más de lo esperado).
  IntColumn get sobrante => integer()();

  IntColumn get precioVenta => integer()();
  IntColumn get costoUnitario => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Dinero recaudado en un cierre por cada método de pago.
@DataClassName('RecaudoCierre')
class RecaudosCierre extends Table with ColumnasSync {
  TextColumn get cierreId => text().references(Cierres, #id)();
  TextColumn get metodoPagoId => text().references(MetodosPago, #id)();

  /// Nombre del método en ese momento (por si después lo renombran).
  TextColumn get nombreMetodo => text()();
  IntColumn get valor => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Estado de la sincronización de ESTE celular. No se sincroniza: cada
/// celular tiene el suyo. Siempre hay una sola fila (id 'principal').
@DataClassName('EstadoSync')
class EstadosSync extends Table {
  TextColumn get id => text()();

  /// Dirección del proyecto de Supabase y su clave pública (anon key).
  TextColumn get url => text().nullable()();
  TextColumn get claveAnonima => text().nullable()();
  TextColumn get correo => text().nullable()();

  /// Hasta dónde se bajó cada tabla (JSON: tabla -> fecha del servidor).
  TextColumn get marcas => text().withDefault(const Constant('{}'))();

  DateTimeColumn get ultimaSincronizacion => dateTime().nullable()();
  TextColumn get ultimoError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bitácora: registro de cada acción hecha en la app.
@DataClassName('RegistroBitacora')
class RegistrosBitacora extends Table with ColumnasSync {
  DateTimeColumn get fecha => dateTime().clientDefault(DateTime.now)();

  /// Quién hizo la acción. Se llena desde el módulo 2 (Acceso).
  TextColumn get usuarioId => text().nullable()();

  /// Qué tipo de cosa se tocó: 'configuracion', 'metodo_pago', 'sistema'...
  TextColumn get entidad => text()();
  TextColumn get entidadId => text().nullable()();

  /// 'crear', 'actualizar', 'activar', 'desactivar'...
  TextColumn get accion => text()();

  /// Frase legible para mostrar en pantalla.
  TextColumn get descripcion => text()();

  /// Datos del cambio en JSON (valor anterior y nuevo, por ejemplo).
  TextColumn get detalle => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}