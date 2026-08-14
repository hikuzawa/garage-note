import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'router.dart';
import 'theme.dart';

class GarageNoteApp extends ConsumerStatefulWidget {
  const GarageNoteApp({super.key});

  @override
  ConsumerState<GarageNoteApp> createState() => _GarageNoteAppState();
}

class _GarageNoteAppState extends ConsumerState<GarageNoteApp> {
  // GoRouter は状態を持つので、build のたびに作り直してはいけない。
  final _router = createRouter();

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(reviewPromptServiceProvider).onAppOpened());
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));

    return MaterialApp.router(
      title: 'GarageNote',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: const Locale('ja'),
      supportedLocales: const [Locale('ja'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
