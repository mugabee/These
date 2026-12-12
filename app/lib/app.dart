import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/language.dart';
import 'router.dart';

/// Twese's brand colour, used to generate the whole colour scheme.
const _brandColor = Color(0xFF0B7A55); // green

class TweseApp extends ConsumerWidget {
  const TweseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Twese',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _brandColor),
      ),
      locale: Locale(ref.watch(appLanguageProvider)),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
