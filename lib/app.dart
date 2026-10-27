import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/router.dart';
import 'core/theme/tema.dart';

class App70zo extends ConsumerWidget {
  const App70zo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final tema = construirTema();

    return MaterialApp.router(
      title: '70zo',
      debugShowCheckedModeBanner: false,
      theme: tema,
      darkTheme: tema,
      themeMode: ThemeMode.dark,
      locale: const Locale('es', 'CO'),
      supportedLocales: const [Locale('es', 'CO'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    );
  }
}
