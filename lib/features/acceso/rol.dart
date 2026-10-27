import '../../core/database/database.dart';

/// Lo que cada persona puede hacer en la app.
enum Rol {
  /// Ve y cambia todo: precios, ajustes, usuarios, cierres y bitácora.
  admin('admin', 'Administrador'),

  /// Hace el trabajo del día a día (compras, salidas, conteos), sin
  /// cambiar ajustes ni ver costos.
  empleado('empleado', 'Empleado');

  const Rol(this.codigo, this.etiqueta);

  /// Lo que se guarda en la base de datos.
  final String codigo;

  /// Lo que se muestra en pantalla.
  final String etiqueta;

  static Rol desdeCodigo(String codigo) {
    return Rol.values.firstWhere(
      (rol) => rol.codigo == codigo,
      orElse: () => Rol.empleado,
    );
  }
}

extension RolDeUsuario on Usuario {
  Rol get rolUsuario => Rol.desdeCodigo(rol);

  bool get esAdmin => rolUsuario == Rol.admin;
}
