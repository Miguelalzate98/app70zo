import 'package:flutter/material.dart';

/// Colores de 70zo. Fondo casi negro para usar en lugares oscuros sin
/// encandilar, y un ámbar que se lee bien con poca luz.
abstract final class Colores70zo {
  static const fondo = Color(0xFF0B0B10);
  static const superficie = Color(0xFF15151C);
  static const superficieMedia = Color(0xFF1C1C25);
  static const superficieAlta = Color(0xFF262631);
  static const acento = Color(0xFFFFB020);
  static const texto = Color(0xFFF2F2F5);
  static const textoSecundario = Color(0xFFA3A3B2);
  static const peligro = Color(0xFFFF5C5C);
}

ThemeData construirTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: Colores70zo.acento,
    brightness: Brightness.dark,
  ).copyWith(
    primary: Colores70zo.acento,
    onPrimary: Colors.black,
    surface: Colores70zo.superficie,
    onSurface: Colores70zo.texto,
    onSurfaceVariant: Colores70zo.textoSecundario,
    surfaceContainerLowest: Colores70zo.fondo,
    surfaceContainerLow: Colores70zo.superficie,
    surfaceContainer: Colores70zo.superficieMedia,
    surfaceContainerHigh: Colores70zo.superficieMedia,
    surfaceContainerHighest: Colores70zo.superficieAlta,
    error: Colores70zo.peligro,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: Colores70zo.fondo,
  );
}
