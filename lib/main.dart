import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/theme.dart';
import 'generated/l10n.dart';
import 'recitation/recitation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = await ThemeController.create();
  runApp(HalaqaApp(themeController: themeController));
}

/// The app shell: the project's own theme system (theme controller, palette, font,
/// AMOLED and language) around the recitation screen.
class HalaqaApp extends StatelessWidget {
  const HalaqaApp({super.key, required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ThemeBuilder(
      controller: themeController,
      builder: (context, theme) => MaterialApp(
        title: 'Halaqa',
        debugShowCheckedModeBanner: false,
        theme: theme.lightTheme,
        darkTheme: theme.darkTheme,
        themeMode: theme.themeMode,
        locale: theme.locale,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: const RecitationScreen(),
      ),
    );
  }
}
