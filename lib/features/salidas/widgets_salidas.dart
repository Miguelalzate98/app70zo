import 'package:flutter/material.dart';

import '../inventario/tipo_movimiento.dart';

IconData iconoSalida(TipoMovimiento tipo) => switch (tipo) {
      TipoMovimiento.cortesia => Icons.card_giftcard,
      TipoMovimiento.rotura => Icons.broken_image_outlined,
      TipoMovimiento.consumoPersonal => Icons.badge_outlined,
      TipoMovimiento.vencido => Icons.event_busy,
      _ => Icons.outbox_outlined,
    };

/// Ejemplo para el campo "responsable" según el tipo de salida.
String ejemploResponsable(TipoMovimiento tipo) => switch (tipo) {
      TipoMovimiento.cortesia => 'Mesa VIP 3, el DJ, invitado del dueño...',
      TipoMovimiento.rotura => 'Quién la rompió o en qué barra',
      TipoMovimiento.consumoPersonal => 'Nombre del empleado',
      TipoMovimiento.vencido => 'Quién lo encontró',
      _ => '',
    };

String ejemploMotivo(TipoMovimiento tipo) => switch (tipo) {
      TipoMovimiento.cortesia => 'Cumpleaños, cliente frecuente, promoción...',
      TipoMovimiento.rotura => 'Se cayó en la barra, llegó rota...',
      TipoMovimiento.consumoPersonal => 'Hidratación del turno, comida...',
      TipoMovimiento.vencido => 'Fecha vencida, tapa dañada...',
      _ => '',
    };
