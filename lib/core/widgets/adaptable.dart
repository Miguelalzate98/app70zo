import 'package:flutter/material.dart';

/// Tamaños de pantalla de 70zo.
///
/// - [compacta]: celular (menos de 700 px de ancho). Barra inferior.
/// - [mediana]: tableta o ventana angosta (700 a 1100 px). Menú lateral
///   con íconos.
/// - [amplia]: computador o tableta grande (1100 px o más). Menú lateral
///   completo y pantallas en columnas.
enum TamanoPantalla { compacta, mediana, amplia }

const anchoMediano = 700.0;
const anchoAmplio = 1100.0;

TamanoPantalla tamanoPara(double ancho) {
  if (ancho >= anchoAmplio) return TamanoPantalla.amplia;
  if (ancho >= anchoMediano) return TamanoPantalla.mediana;
  return TamanoPantalla.compacta;
}

extension PantallaAdaptable on BuildContext {
  TamanoPantalla get tamanoPantalla =>
      tamanoPara(MediaQuery.sizeOf(this).width);

  /// Celular: la app se ve como siempre.
  bool get esCompacta => tamanoPantalla == TamanoPantalla.compacta;
}

/// Contenido centrado con un ancho máximo cómodo de leer.
class Centrado extends StatelessWidget {
  const Centrado({super.key, required this.anchoMaximo, required this.child});

  final double anchoMaximo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: child,
      ),
    );
  }
}

/// Reparte [children] en columnas según el ancho disponible: una sola
/// columna en el celular y 2, 3 o más en pantallas grandes. Cada columna
/// crece hacia abajo por su cuenta (como un tablero), así las tarjetas de
/// distinto alto no dejan huecos.
class RejillaAdaptable extends StatelessWidget {
  const RejillaAdaptable({
    super.key,
    required this.children,
    this.anchoMinimo = 340,
    this.maxColumnas = 4,
    this.espacio = 16,
    this.espacioVertical,
  });

  final List<Widget> children;

  /// Ancho mínimo de cada columna.
  final double anchoMinimo;
  final int maxColumnas;

  /// Espacio entre columnas.
  final double espacio;

  /// Espacio entre filas (por defecto, el mismo [espacio]).
  final double? espacioVertical;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final ancho = limites.maxWidth;
        var columnas = ((ancho + espacio) / (anchoMinimo + espacio)).floor();
        columnas = columnas.clamp(1, maxColumnas);
        final vertical = espacioVertical ?? espacio;

        if (columnas == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: vertical),
                children[i],
              ],
            ],
          );
        }

        final grupos = List.generate(columnas, (_) => <Widget>[]);
        for (var i = 0; i < children.length; i++) {
          grupos[i % columnas].add(children[i]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columnas; c++) ...[
              if (c > 0) SizedBox(width: espacio),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < grupos[c].length; i++) ...[
                      if (i > 0) SizedBox(height: vertical),
                      grupos[c][i],
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Dos columnas en pantallas grandes ([principal] más ancha a la izquierda
/// y [lateral] a la derecha); en el celular, una debajo de la otra.
class DosColumnas extends StatelessWidget {
  const DosColumnas({
    super.key,
    required this.principal,
    required this.lateral,
    this.anchoParaDividir = 900,
    this.anchoLateral = 380,
    this.espacio = 24,
    this.lateralPrimero = false,
  });

  final Widget principal;
  final Widget lateral;

  /// Desde este ancho se ponen lado a lado.
  final double anchoParaDividir;

  /// Ancho de la columna lateral cuando van lado a lado.
  final double anchoLateral;
  final double espacio;

  /// En el celular, ¿la lateral va arriba de la principal?
  final bool lateralPrimero;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        if (limites.maxWidth < anchoParaDividir) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: lateralPrimero
                ? [lateral, SizedBox(height: espacio), principal]
                : [principal, SizedBox(height: espacio), lateral],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: principal),
            SizedBox(width: espacio),
            SizedBox(width: anchoLateral, child: lateral),
          ],
        );
      },
    );
  }
}
