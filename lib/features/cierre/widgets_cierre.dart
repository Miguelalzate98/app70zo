import 'package:flutter/material.dart';

import 'calculos_cierre.dart';

Color colorCaja(BuildContext context, EstadoCaja estado) {
  final esquema = Theme.of(context).colorScheme;
  return switch (estado) {
    EstadoCaja.cuadra => const Color(0xFF4ADE80),
    EstadoCaja.faltante => esquema.error,
    EstadoCaja.sobrante => const Color(0xFFFFB020),
  };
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
