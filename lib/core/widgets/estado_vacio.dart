import 'package:flutter/material.dart';

/// Lo que se ve cuando una pantalla todavía no tiene nada: qué va a
/// aparecer aquí, cómo empezar (en pasos cortos) y un botón para hacerlo.
/// Es el mismo diseño en todas las pantallas.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.texto,
    this.pasos = const [],
    this.accion,
    this.iconoAccion,
    this.onAccion,
    this.color,
  });

  final IconData icono;
  final String titulo;
  final String texto;

  /// Cómo empezar, en pocas palabras (se numeran solos).
  final List<String> pasos;

  final String? accion;
  final IconData? iconoAccion;
  final VoidCallback? onAccion;

  /// Color del ícono (por defecto, el principal de la app).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final tono = color ?? tema.colorScheme.primary;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      tono.withValues(alpha: 0.30),
                      tono.withValues(alpha: 0.04),
                    ],
                  ),
                  border: Border.all(color: tono.withValues(alpha: 0.35)),
                ),
                child: Icon(icono, size: 46, color: tono),
              ),
              const SizedBox(height: 22),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (pasos.isNotEmpty) ...[
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: tema.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < pasos.length; i++)
                        Padding(
                          padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                          child: Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: tono.withValues(alpha: 0.18),
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: tono,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(pasos[i])),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (accion != null && onAccion != null) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onAccion,
                  icon: Icon(iconoAccion ?? Icons.arrow_forward_rounded),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    child: Text(accion!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
