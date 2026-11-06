import 'package:flutter/material.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/utils/formato.dart';

/// Una línea de la bitácora: qué pasó, cuándo y quién lo hizo.
class FilaBitacora extends StatelessWidget {
  const FilaBitacora({super.key, required this.entrada});

  final EntradaBitacora entrada;

  IconData get _icono => switch (entrada.registro.entidad) {
        'configuracion' => Icons.tune,
        'metodo_pago' => Icons.payments_outlined,
        'usuario' => Icons.person_outline,
        'categoria' => Icons.category_outlined,
        'producto' => Icons.liquor_outlined,
        'inventario' => Icons.fact_check_outlined,
        'proveedor' => Icons.storefront_outlined,
        'compra' => Icons.local_shipping_outlined,
        'salida' => Icons.outbox_outlined,
        'cierre' => Icons.nightlife_outlined,
        'respaldo' => Icons.backup_outlined,
        'acceso' => switch (entrada.registro.accion) {
            'ingreso_fallido' => Icons.warning_amber,
            'ingreso' => Icons.login,
            _ => Icons.logout,
          },
        _ => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final registro = entrada.registro;
    final quien = entrada.nombreUsuario ?? 'Sistema';
    final esAlerta = registro.accion == 'ingreso_fallido';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: tema.colorScheme.surfaceContainerHighest,
        foregroundColor:
            esAlerta ? tema.colorScheme.error : tema.colorScheme.primary,
        child: Icon(_icono, size: 20),
      ),
      title: Text(registro.descripcion),
      subtitle: Text('${formatoFechaHora(registro.fecha)} · $quien'),
    );
  }
}
