import 'package:flutter/material.dart';

import '../../core/database/database.dart';
import '../../core/utils/formato.dart';

/// Una línea de la bitácora: qué pasó y cuándo.
class FilaBitacora extends StatelessWidget {
  const FilaBitacora({super.key, required this.registro});

  final RegistroBitacora registro;

  IconData get _icono => switch (registro.entidad) {
        'configuracion' => Icons.tune,
        'metodo_pago' => Icons.payments_outlined,
        _ => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: tema.colorScheme.surfaceContainerHighest,
        foregroundColor: tema.colorScheme.primary,
        child: Icon(_icono, size: 20),
      ),
      title: Text(registro.descripcion),
      subtitle: Text(formatoFechaHora(registro.fecha)),
    );
  }
}
