import 'package:flutter/material.dart';

import '../../core/utils/formato.dart';
import 'calculos_cierre.dart';

Color colorCaja(BuildContext context, EstadoCaja estado) {
  final esquema = Theme.of(context).colorScheme;
  return switch (estado) {
    EstadoCaja.cuadra => const Color(0xFF4ADE80),
    EstadoCaja.faltante => esquema.error,
    EstadoCaja.sobrante => const Color(0xFFFFB020),
  };
}

/// "Faltante $50.000", "Sobrante $20.000" o "Cuadra".
String textoDiferencia(int diferencia) {
  final estado = estadoCaja(diferencia);
  if (estado == EstadoCaja.cuadra) return 'Cuadra';
  return '${etiquetaCaja(estado)} ${formatoPesos(diferencia.abs())}';
}

/// Etiqueta con el estado de la caja.
class InsigniaCaja extends StatelessWidget {
  const InsigniaCaja({super.key, required this.diferencia});

  final int diferencia;

  @override
  Widget build(BuildContext context) {
    final color = colorCaja(context, estadoCaja(diferencia));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        textoDiferencia(diferencia),
        style: TextStyle(color: color, fontSize: 12),
      ),
    );
  }
}

/// Fila "etiqueta ........ valor" para resúmenes.
class FilaValor extends StatelessWidget {
  const FilaValor(
    this.etiqueta,
    this.valor, {
    super.key,
    this.color,
    this.destacado = false,
  });

  final String etiqueta;
  final String valor;
  final Color? color;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = destacado
        ? tema.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          )
        : tema.textTheme.titleMedium?.copyWith(color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(etiqueta)),
          Text(valor, style: estilo),
        ],
      ),
    );
  }
}
