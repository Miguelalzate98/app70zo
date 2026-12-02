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

/// Cuadre de caja grande: lo que debía entrar, lo que entró y la diferencia
/// en letra grande y en color (verde cuadra, rojo faltante, ámbar sobrante).
class CuadreCaja extends StatelessWidget {
  const CuadreCaja({super.key, required this.esperado, required this.recibido});

  final int esperado;
  final int recibido;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final diferencia = diferenciaCaja(recaudado: recibido, esperado: esperado);
    final estado = estadoCaja(diferencia);
    final color = colorCaja(context, estado);
    final titulo = switch (estado) {
      EstadoCaja.cuadra => 'LA CAJA CUADRA',
      EstadoCaja.faltante => 'FALTA PLATA',
      EstadoCaja.sobrante => 'SOBRA PLATA',
    };
    final icono = switch (estado) {
      EstadoCaja.cuadra => Icons.check_circle,
      EstadoCaja.faltante => Icons.error,
      EstadoCaja.sobrante => Icons.info,
    };
    Widget dato(String etiqueta, int valor) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: tema.textTheme.labelSmall
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatoPesos(valor),
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              dato('Debía entrar', esperado),
              const SizedBox(width: 12),
              dato('Entró', recibido),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Icon(icono, color: color, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    if (estado != EstadoCaja.cuadra)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatoPesos(diferencia.abs()),
                          style: tema.textTheme.headlineMedium?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
