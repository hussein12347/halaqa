import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_font.dart';
import 'app_language.dart';
import 'app_palette.dart';
import 'app_theme.dart';

/// المتحكم الوحيد في مظهر ولغة التطبيق: الوضع (تلقائي/فاتح/داكن)،
/// لوحة الألوان، الخط، وضع AMOLED، واللغة. يحفظ كل الاختيارات تلقائياً.
///
/// ## الاستخدام في `main.dart`
///
/// ```dart
/// import 'package:flutter_localizations/flutter_localizations.dart';
/// import 'generated/l10n.dart';
/// import 'core/theme/theme.dart';
///
/// Future<void> main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///
///   // 1) حمّل المتحكم مرة واحدة قبل تشغيل التطبيق.
///   final themeController = await ThemeController.create();
///
///   runApp(MyApp(themeController: themeController));
/// }
///
/// class MyApp extends StatelessWidget {
///   const MyApp({super.key, required this.themeController});
///   final ThemeController themeController;
///
///   @override
///   Widget build(BuildContext context) {
///     // 2) ThemeBuilder يوفر ThemeScope ويعيد بناء MaterialApp
///     //    تلقائياً عند أي تغيير في الثيم.
///     return ThemeBuilder(
///       controller: themeController,
///       builder: (context, theme) => MaterialApp(
///         theme: theme.lightTheme,
///         darkTheme: theme.darkTheme,
///         themeMode: theme.themeMode,
///         locale: theme.locale, // null = لغة الجهاز
///         localizationsDelegates: const [
///           S.delegate, // مطلوب لويدجتس الثيم (S.of(context))
///           GlobalMaterialLocalizations.delegate,
///           GlobalWidgetsLocalizations.delegate,
///           GlobalCupertinoLocalizations.delegate,
///         ],
///         supportedLocales: S.delegate.supportedLocales,
///         home: const HomePage(),
///       ),
///     );
///   }
/// }
/// ```
///
/// ## الاستخدام في أي شاشة
///
/// ```dart
/// // ويدجتس جاهزة:
/// const ThemeSettingsSection();   // كل الإعدادات مع بعض
/// const ThemeModeSelector();      // فاتح / داكن / تلقائي
/// const PaletteSelector();        // الألوان
/// const FontSelector();           // الخطوط
/// const LanguageSelector();       // اللغة
/// const AmoledSwitchTile();       // الأسود العميق
/// const ThemeModeToggleButton();  // زر سريع للـ AppBar
/// const LanguageMenuButton();     // قائمة لغات للـ AppBar
///
/// // أو برمجياً:
/// context.themeController.setPalette(AppPalettes.emerald);
/// context.themeController.setFont(AppFonts.tajawal);
/// context.themeController.setThemeMode(ThemeMode.dark);
/// context.themeController.setAmoled(true);
/// context.themeController.setLocale(const Locale('en'));
/// context.themeController.setLocale(null); // لغة الجهاز
/// ```
class ThemeController extends ChangeNotifier {
  ThemeController._(this._prefs) {
    _themeMode = _readThemeMode();
    _palette = AppPalettes.byId(_prefs.getString(_kPalette));
    _font = AppFonts.byId(_prefs.getString(_kFont));
    _locale = AppLanguages.byCode(_prefs.getString(_kLocale))?.locale;
    _amoled = _prefs.getBool(_kAmoled) ?? false;
    _rebuild();
  }

  /// يُستدعى مرة واحدة قبل `runApp`.
  static Future<ThemeController> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeController._(prefs);
  }

  static const _kMode = 'theme_mode';
  static const _kPalette = 'theme_palette';
  static const _kFont = 'theme_font';
  static const _kLocale = 'app_locale';
  static const _kAmoled = 'theme_amoled';

  final SharedPreferences _prefs;

  late ThemeMode _themeMode;
  late AppPalette _palette;
  late AppFont _font;
  Locale? _locale;
  late bool _amoled;

  late ThemeData _lightTheme;
  late ThemeData _darkTheme;

  ThemeMode get themeMode => _themeMode;
  AppPalette get palette => _palette;
  AppFont get font => _font;

  /// اللغة المختارة، أو null لاتباع لغة الجهاز.
  Locale? get locale => _locale;

  /// اللغة المختارة كـ [AppLanguage]، أو null لاتباع لغة الجهاز.
  AppLanguage? get language => AppLanguages.byCode(_locale?.languageCode);
  bool get amoled => _amoled;

  ThemeData get lightTheme => _lightTheme;
  ThemeData get darkTheme => _darkTheme;

  List<AppPalette> get palettes => AppPalettes.all;
  List<AppFont> get fonts => AppFonts.all;
  List<AppLanguage> get languages => AppLanguages.all;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_kMode, mode.name);
  }

  Future<void> setPalette(AppPalette palette) async {
    if (palette == _palette) return;
    _palette = palette;
    _rebuild();
    notifyListeners();
    await _prefs.setString(_kPalette, palette.id);
  }

  Future<void> setFont(AppFont font) async {
    if (font == _font) return;
    _font = font;
    _rebuild();
    notifyListeners();
    await _prefs.setString(_kFont, font.id);
  }

  /// يغيّر لغة التطبيق. مرّر null لاتباع لغة الجهاز.
  Future<void> setLocale(Locale? locale) async {
    final language = AppLanguages.byCode(locale?.languageCode);
    final next = language?.locale;
    if (next == _locale) return;
    _locale = next;
    notifyListeners();
    if (language == null) {
      await _prefs.remove(_kLocale);
    } else {
      await _prefs.setString(_kLocale, language.code);
    }
  }

  Future<void> setAmoled(bool value) async {
    if (value == _amoled) return;
    _amoled = value;
    _rebuild();
    notifyListeners();
    await _prefs.setBool(_kAmoled, value);
  }

  /// يرجع كل الإعدادات للقيم الافتراضية.
  Future<void> reset() async {
    _themeMode = ThemeMode.system;
    _palette = AppPalettes.defaultPalette;
    _font = AppFonts.defaultFont;
    _locale = null;
    _amoled = false;
    _rebuild();
    notifyListeners();
    await _prefs.remove(_kMode);
    await _prefs.remove(_kPalette);
    await _prefs.remove(_kFont);
    await _prefs.remove(_kLocale);
    await _prefs.remove(_kAmoled);
  }

  void _rebuild() {
    _lightTheme = AppTheme.light(_palette, font: _font);
    _darkTheme = AppTheme.dark(_palette, font: _font, amoled: _amoled);
  }

  ThemeMode _readThemeMode() {
    final saved = _prefs.getString(_kMode);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }
}

/// يوفر [ThemeController] لكل الشاشات تحته.
/// الويدجتس التي تقرأه عبر [ThemeScope.of] تُعاد بناؤها تلقائياً عند التغيير.
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope غير موجود أعلى الشجرة. استخدم ThemeBuilder في main.');
    return scope!.notifier!;
  }
}

/// أسهل طريقة لربط التطبيق بالثيم في `main`:
/// يضع [ThemeScope] ثم يستدعي [builder] ومعه المتحكم،
/// وبذلك يُعاد بناء `MaterialApp` عند أي تغيير.
class ThemeBuilder extends StatelessWidget {
  const ThemeBuilder({
    super.key,
    required this.controller,
    required this.builder,
  });

  final ThemeController controller;
  final Widget Function(BuildContext context, ThemeController theme) builder;

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: controller,
      child: Builder(
        builder: (context) => builder(context, ThemeScope.of(context)),
      ),
    );
  }
}

/// اختصار: `context.themeController`.
extension ThemeControllerContext on BuildContext {
  ThemeController get themeController => ThemeScope.of(this);
}
