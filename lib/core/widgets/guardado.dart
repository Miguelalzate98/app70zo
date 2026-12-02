import 'package:flutter/material.dart';

/// Muestra un chulo verde grande en el centro de la pantalla por un
/// momento, para que se note que algo quedó guardado. No bloquea nada:
/// se puede seguir usando la app mientras desaparece.
///
/// Se pone encima de todo (en el Overlay principal), así se ve aunque la
/// pantalla se cierre justo después de guardar.
void celebrarGuardado(BuildContext context) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (_) => _ChuloGuardado(alTerminar: () => entrada.remove()),
  );
  overlay.insert(entrada);
}

class _ChuloGuardado extends StatefulWidget {
  const _ChuloGuardado({required this.alTerminar});

  final VoidCallback alTerminar;

  @override
  State<_ChuloGuardado> createState() => _ChuloGuardadoState();
}

class _ChuloGuardadoState extends State<_ChuloGuardado>
    with SingleTickerProviderStateMixin {
  late final _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward().whenComplete(widget.alTerminar);

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Entra creciendo con rebote, se queda y se desvanece al final.
    final escala = CurvedAnimation(
      parent: _control,
      curve: const Interval(0, 0.35, curve: Curves.elasticOut),
    );
    final trazo = CurvedAnimation(
      parent: _control,
      curve: const Interval(0.15, 0.5, curve: Curves.easeOut),
    );
    final salida = CurvedAnimation(
      parent: _control,
      curve: const Interval(0.75, 1, curve: Curves.easeIn),
    );
    return IgnorePointer(
      child: Center(
        child: AnimatedBuilder(
          animation: _control,
          builder: (context, _) => Opacity(
            opacity: 1 - salida.value,
            child: Transform.scale(
              scale: 0.4 + 0.6 * escala.value,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.45),
                      blurRadius: 32,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: CustomPaint(painter: _Chulo(trazo.value)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El chulo (✓) que se va dibujando según [avance] (0 a 1).
class _Chulo extends CustomPainter {
  _Chulo(this.avance);

  final double avance;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final a = Offset(size.width * 0.28, size.height * 0.52);
    final b = Offset(size.width * 0.44, size.height * 0.67);
    final c = Offset(size.width * 0.73, size.height * 0.36);
    final primero = (b - a).distance;
    final total = primero + (c - b).distance;
    final hecho = total * avance;
    final camino = Path()..moveTo(a.dx, a.dy);
    if (hecho <= primero) {
      final p = Offset.lerp(a, b, hecho / primero)!;
      camino.lineTo(p.dx, p.dy);
    } else {
      camino.lineTo(b.dx, b.dy);
      final p = Offset.lerp(b, c, (hecho - primero) / (total - primero))!;
      camino.lineTo(p.dx, p.dy);
    }
    if (avance > 0) canvas.drawPath(camino, pincel);
  }

  @override
  bool shouldRepaint(_Chulo viejo) => viejo.avance != avance;
}
