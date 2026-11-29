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

/// Una parte de una pantalla armada con [ListaPorSecciones].
class Seccion {
  /// Bloque normal: en pantallas grandes va en una de las dos columnas.
  const Seccion(this.hijos)
      : ancha = false,
        rejilla = false;

  /// Ocupa todo el ancho (encabezados, buscadores, filtros, totales).
  const Seccion.ancha(this.hijos)
      : ancha = true,
        rejilla = false;

  /// Una lista de tarjetas o filas: en pantallas grandes, en columnas.
  const Seccion.rejilla(this.hijos)
      : ancha = true,
        rejilla = true;

  final List<Widget> hijos;
  final bool ancha;
  final bool rejilla;
}

/// Lista de una pantalla (formulario, detalle o listado).
///
/// - Celular: la misma lista de siempre, una cosa debajo de la otra (con
///   el [padding] de siempre). No cambia nada.
/// - Tableta y computador: aprovecha el ancho. Las secciones normales van
///   en dos columnas (en orden: las primeras a la izquierda), las anchas
///   ocupan todo el ancho y las de rejilla reparten sus filas en columnas.
class ListaPorSecciones extends StatelessWidget {
  const ListaPorSecciones({
    super.key,
    required this.secciones,
    this.padding,
    this.controller,
    this.anchoParaColumnas = anchoMediano,
    this.anchoMinimoFila = 360,
  });

  final List<Seccion> secciones;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  /// Desde este ancho se usan columnas.
  final double anchoParaColumnas;

  /// Ancho mínimo de cada columna en las secciones de rejilla.
  final double anchoMinimoFila;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        if (limites.maxWidth < anchoParaColumnas) {
          return ListView(
            controller: controller,
            padding: padding,
            children: [
              for (final seccion in secciones) ...seccion.hijos,
            ],
          );
        }

        Widget columna(List<Widget> hijos) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: hijos,
            );

        // Junta las secciones normales seguidas en un bloque de dos
        // columnas; las anchas y las de rejilla van solas.
        final bloques = <Widget>[];
        var normales = <Seccion>[];
        void cerrarNormales() {
          if (normales.isEmpty) return;
          if (normales.length == 1) {
            bloques.add(columna(normales.first.hijos));
          } else {
            final mitad = (normales.length / 2).ceil();
            bloques.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: columna([
                      for (final s in normales.take(mitad)) ...s.hijos,
                    ]),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: columna([
                      for (final s in normales.skip(mitad)) ...s.hijos,
                    ]),
                  ),
                ],
              ),
            );
          }
          normales = <Seccion>[];
        }

        for (final seccion in secciones) {
          if (!seccion.ancha) {
            normales.add(seccion);
            continue;
          }
          cerrarNormales();
          if (seccion.rejilla) {
            bloques.add(
              RejillaAdaptable(
                anchoMinimo: anchoMinimoFila,
                maxColumnas: 3,
                espacio: 16,
                espacioVertical: 0,
                children: seccion.hijos,
              ),
            );
          } else {
            bloques.add(columna(seccion.hijos));
          }
        }
        cerrarNormales();

        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: bloques,
        );
      },
    );
  }
}
