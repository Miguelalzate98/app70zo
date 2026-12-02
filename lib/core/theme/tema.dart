import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Colores de 70zo. Fondo casi negro para usar en lugares oscuros sin
/// encandilar, y un ámbar que se lee bien con poca luz.
///
/// Cada color tiene un significado y se usa igual en toda la app:
/// - [acento] (ámbar): botones, navegación y lo que se puede tocar.
/// - [morado]: la noche y su cierre.
/// - [verde]: dinero que entra, lo pagado y lo que está bien.
/// - [naranja]: lo que se debe o necesita atención.
/// - [azul]: compras y proveedores.
/// - [rojo]: cerrado, errores y lo que se anula.
abstract final class Colores70zo {
  static const fondo = Color(0xFF0B0B10);
  static const superficie = Color(0xFF15151C);
  static const superficieMedia = Color(0xFF1C1C25);
  static const superficieAlta = Color(0xFF262631);
  static const borde = Color(0xFF2E2E3A);
  static const acento = Color(0xFFFFB020);
  static const acentoClaro = Color(0xFFFFC94D);
  static const texto = Color(0xFFF2F2F5);
  // Gris de los textos de ayuda: claro para que se lea bien en el negro.
  static const textoSecundario = Color(0xFFB8B8C6);
  static const peligro = Color(0xFFFF5C5C);

  static const verde = Color(0xFF4ADE80);
  static const naranja = Color(0xFFFF8A4C);
  static const azul = Color(0xFF60A5FA);
  static const morado = Color(0xFF8E5CFF);
  static const rojo = peligro;

  /// Degradados de las tarjetas grandes.
  static const nocheAbierta = [Color(0xFF8E5CFF), Color(0xFF3F1F8C)];
  static const nocheCerrada = [Color(0xFF2E7D5B), Color(0xFF173D2E)];
  static const deuda = [Color(0xFFE8682A), Color(0xFF9C3B12)];
}

/// Esquinas redondeadas de toda la app.
abstract final class Radios70zo {
  /// Campos, botones, chips pequeños y filas.
  static const pequeno = 16.0;

  /// Tarjetas.
  static const tarjeta = 20.0;

  /// Tarjetas grandes, banner superior, hojas y diálogos.
  static const grande = 28.0;
}

ThemeData construirTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: Colores70zo.acento,
    brightness: Brightness.dark,
  ).copyWith(
    primary: Colores70zo.acento,
    onPrimary: Colors.black,
    secondary: Colores70zo.morado,
    onSecondary: Colors.white,
    surface: Colores70zo.superficie,
    onSurface: Colores70zo.texto,
    onSurfaceVariant: Colores70zo.textoSecundario,
    surfaceContainerLowest: Colores70zo.fondo,
    surfaceContainerLow: Colores70zo.superficie,
    surfaceContainer: Colores70zo.superficieMedia,
    surfaceContainerHigh: Colores70zo.superficieMedia,
    surfaceContainerHighest: Colores70zo.superficieAlta,
    outline: Colores70zo.borde,
    outlineVariant: Colores70zo.borde,
    error: Colores70zo.peligro,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: esquema,
  );
  final textos = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium
        ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
    headlineSmall: base.textTheme.headlineSmall
        ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
    titleLarge: base.textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
    titleMedium:
    base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    labelLarge:
    base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    // Los textos pequeños de ayuda, un poco más grandes y legibles.
    bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 13, height: 1.35),
    labelSmall: base.textTheme.labelSmall?.copyWith(fontSize: 12),
  );

  const redondoPequeno = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(Radios70zo.pequeno)),
  );
  const redondoTarjeta = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(Radios70zo.tarjeta)),
  );
  const redondoGrande = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(Radios70zo.grande)),
  );
  OutlineInputBorder bordeCampo(Color color, [double ancho = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
        borderSide: color == Colors.transparent
            ? BorderSide.none
            : BorderSide(color: color, width: ancho),
      );

  return base.copyWith(
    scaffoldBackgroundColor: Colores70zo.fondo,
    textTheme: textos,

    // Banner superior de todas las pantallas: una franja con esquinas
    // redondeadas abajo, título grande y flecha de volver en ámbar.
    appBarTheme: AppBarThemeData(
      backgroundColor: Colores70zo.superficie,
      foregroundColor: Colores70zo.texto,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 6,
      shadowColor: Colors.black,
      centerTitle: false,
      toolbarHeight: 64,
      titleSpacing: 20,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(Radios70zo.grande),
        ),
      ),
      iconTheme: const IconThemeData(color: Colores70zo.acento, size: 24),
      actionsIconTheme:
      const IconThemeData(color: Colores70zo.texto, size: 24),
      actionsPadding: const EdgeInsets.only(right: 8),
      titleTextStyle: textos.titleLarge?.copyWith(
        color: Colores70zo.texto,
        fontSize: 22,
        fontWeight: FontWeight.w900,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
    ),

    cardTheme: const CardThemeData(
      color: Colores70zo.superficieMedia,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: redondoTarjeta,
      clipBehavior: Clip.antiAlias,
    ),

    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colores70zo.superficieAlta,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: bordeCampo(Colors.transparent),
      enabledBorder: bordeCampo(Colors.transparent),
      disabledBorder: bordeCampo(Colors.transparent),
      focusedBorder: bordeCampo(Colores70zo.acento),
      errorBorder: bordeCampo(Colores70zo.peligro, 1),
      focusedErrorBorder: bordeCampo(Colores70zo.peligro),
      labelStyle: const TextStyle(color: Colores70zo.textoSecundario),
      floatingLabelStyle: const TextStyle(
        color: Colores70zo.acento,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(color: Colores70zo.textoSecundario),
      prefixIconColor: Colores70zo.textoSecundario,
      suffixIconColor: Colores70zo.textoSecundario,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: redondoPequeno,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: redondoPequeno,
        minimumSize: const Size(48, 52),
        side: const BorderSide(color: Colores70zo.borde, width: 1.5),
        foregroundColor: Colores70zo.texto,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colores70zo.acento,
        shape: redondoPequeno,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colores70zo.acento,
      foregroundColor: Colors.black,
      elevation: 4,
      shape: redondoTarjeta,
      extendedTextStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: Colores70zo.superficieMedia,
      selectedColor: Colores70zo.acento.withValues(alpha: 0.2),
      secondarySelectedColor: Colores70zo.acento.withValues(alpha: 0.2),
      checkmarkColor: Colores70zo.acento,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      labelStyle: const TextStyle(
        color: Colores70zo.texto,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: const TextStyle(
        color: Colores70zo.acento,
        fontWeight: FontWeight.w800,
      ),
    ),

    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: Colores70zo.borde, width: 1.5),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
              (estados) => estados.contains(WidgetState.selected)
              ? Colores70zo.acento.withValues(alpha: 0.2)
              : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
              (estados) => estados.contains(WidgetState.selected)
              ? Colores70zo.acento
              : Colores70zo.textoSecundario,
        ),
      ),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colores70zo.superficie,
      modalBackgroundColor: Colores70zo.superficie,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Colores70zo.borde,
      // En tableta y computador la hoja queda centrada con un ancho cómodo
      // (en el celular no cambia nada: es más angosto).
      constraints: BoxConstraints(maxWidth: 640),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Radios70zo.grande),
        ),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colores70zo.superficie,
      surfaceTintColor: Colors.transparent,
      shape: redondoGrande,
      titleTextStyle: textos.titleLarge?.copyWith(color: Colores70zo.texto),
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: Colores70zo.superficie,
      surfaceTintColor: Colors.transparent,
      shape: redondoGrande,
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Colores70zo.superficieAlta,
      surfaceTintColor: Colors.transparent,
      shape: redondoPequeno,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colores70zo.superficieAlta,
      contentTextStyle: TextStyle(
        color: Colores70zo.texto,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: Colores70zo.acento,
      shape: redondoPequeno,
      insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),

    listTileTheme: const ListTileThemeData(
      iconColor: Colores70zo.textoSecundario,
      shape: redondoPequeno,
      contentPadding: EdgeInsets.symmetric(horizontal: 20),
    ),
    dividerTheme: const DividerThemeData(
      color: Colores70zo.borde,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Colores70zo.acento,
      linearTrackColor: Colores70zo.superficieAlta,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Colores70zo.superficie,
    ),
    tooltipTheme: const TooltipThemeData(
      decoration: BoxDecoration(
        color: Colores70zo.superficieAlta,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      textStyle: TextStyle(color: Colores70zo.texto),
    ),
  );
}
