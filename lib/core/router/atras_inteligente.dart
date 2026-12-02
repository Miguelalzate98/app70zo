import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'historial_web.dart';

/// La flecha de atrás vuelve a la pantalla de donde se vino, no a la
/// "pantalla madre". Por ejemplo: Inicio → Compras → atrás = Inicio (antes
/// llevaba a Productos). Funciona igual que el botón atrás del navegador.
class AtrasInteligente extends StatelessWidget {
  const AtrasInteligente({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (yaSalio, _) {
        if (yaSalio) return;
        if (hayPantallaAnterior()) {
          volverAPantallaAnterior();
          return;
        }
        final navegador = Navigator.of(context);
        if (navegador.canPop()) {
          navegador.pop();
        } else {
          GoRouter.of(context).go('/inicio');
        }
      },
      child: child,
    );
  }
}
