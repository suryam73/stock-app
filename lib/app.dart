import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'data/providers.dart';

class ClothStockApp extends ConsumerStatefulWidget {
  const ClothStockApp({super.key, required this.initialSettings});
  final AppSettings initialSettings;

  @override
  ConsumerState<ClothStockApp> createState() => _ClothStockAppState();
}

class _ClothStockAppState extends ConsumerState<ClothStockApp> {
  late final _router = buildRouter(widget.initialSettings);

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    return MaterialApp.router(
      title: 'ClothStock',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      locale: settings.locale,
      supportedLocales: const [Locale('en'), Locale('ta')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.themeMode,
    );
  }
}
