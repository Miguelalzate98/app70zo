import 'package:flutter/material.dart';

import '../../core/theme/tema.dart';
import 'calculos.dart';

/// Colores del estado del stock, legibles sobre el fondo oscuro.
Color colorEstado(BuildContext context, EstadoStock estado) {
  final esquema = Theme.of(context).colorScheme;
  return switch (estado) {
    EstadoStock.agotado => esquema.error,
    EstadoStock.bajo => Colores70zo.naranja,
    EstadoStock.normal => Colores70zo.verde,
  };
}

String etiquetaEstado(EstadoStock estado) => switch (estado) {
  EstadoStock.agotado => 'Agotado',
  EstadoStock.bajo => 'Por agotarse',
  EstadoStock.normal => 'Disponible',
};

/// Etiqueta pequeña con el estado del stock.
class InsigniaEstado extends StatelessWidget {
  const InsigniaEstado({super.key, required this.estado});

  final EstadoStock estado;

  @override
  Widget build(BuildContext context) {
    final color = colorEstado(context, estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        etiquetaEstado(estado),
        style: TextStyle(color: color, fontSize: 12),
      ),
    );
  }
}

/// Bloque con un número grande y su descripción.
class Cifra extends StatelessWidget {
  const Cifra({
    super.key,
    required this.valor,
    required this.etiqueta,
    this.color,
  });

  final String valor;
  final String etiqueta;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valor,
          style: tema.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          etiqueta,
          style: tema.textTheme.bodySmall
              ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Encabezado de grupo dentro de una lista.
class EncabezadoGrupo extends StatelessWidget {
  const EncabezadoGrupo(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        texto.toUpperCase(),
        style: tema.textTheme.labelLarge?.copyWith(
          color: tema.colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// Un ícono que se parece a lo que hay en la categoría.
IconData iconoCategoria(String nombreCategoria) {
  final n = nombreCategoria.toLowerCase();
  if (n.contains('cerve')) return Icons.sports_bar;
  if (n.contains('vino') || n.contains('champ')) return Icons.wine_bar;
  if (n.contains('agua') ||
      n.contains('gaseosa') ||
      n.contains('jugo') ||
      n.contains('soda')) {
    return Icons.local_drink;
  }
  if (n.contains('energ')) return Icons.bolt;
  if (n.contains('cigar')) return Icons.smoking_rooms;
  if (n.contains('hielo')) return Icons.ac_unit;
  return Icons.liquor;
}
