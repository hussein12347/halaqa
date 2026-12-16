// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `وضع التطبيق`
  String get themeModeTitle {
    return Intl.message(
      'وضع التطبيق',
      name: 'themeModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `تلقائي`
  String get themeModeSystem {
    return Intl.message('تلقائي', name: 'themeModeSystem', desc: '', args: []);
  }

  /// `فاتح`
  String get themeModeLight {
    return Intl.message('فاتح', name: 'themeModeLight', desc: '', args: []);
  }

  /// `داكن`
  String get themeModeDark {
    return Intl.message('داكن', name: 'themeModeDark', desc: '', args: []);
  }

  /// `لون التطبيق`
  String get themeColorTitle {
    return Intl.message(
      'لون التطبيق',
      name: 'themeColorTitle',
      desc: '',
      args: [],
    );
  }

  /// `الخط`
  String get themeFontTitle {
    return Intl.message('الخط', name: 'themeFontTitle', desc: '', args: []);
  }

  /// `أبجد هوز`
  String get themeFontSample {
    return Intl.message(
      'أبجد هوز',
      name: 'themeFontSample',
      desc: '',
      args: [],
    );
  }

  /// `اللغة`
  String get themeLanguageTitle {
    return Intl.message(
      'اللغة',
      name: 'themeLanguageTitle',
      desc: '',
      args: [],
    );
  }

  /// `لغة الجهاز`
  String get themeLanguageSystem {
    return Intl.message(
      'لغة الجهاز',
      name: 'themeLanguageSystem',
      desc: '',
      args: [],
    );
  }

  /// `تغيير اللغة`
  String get themeLanguageTooltip {
    return Intl.message(
      'تغيير اللغة',
      name: 'themeLanguageTooltip',
      desc: '',
      args: [],
    );
  }

  /// `الوضع الأسود العميق (AMOLED)`
  String get themeAmoledTitle {
    return Intl.message(
      'الوضع الأسود العميق (AMOLED)',
      name: 'themeAmoledTitle',
      desc: '',
      args: [],
    );
  }

  /// `خلفية سوداء بالكامل في الوضع الداكن`
  String get themeAmoledSubtitle {
    return Intl.message(
      'خلفية سوداء بالكامل في الوضع الداكن',
      name: 'themeAmoledSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `استعادة الافتراضي`
  String get themeReset {
    return Intl.message(
      'استعادة الافتراضي',
      name: 'themeReset',
      desc: '',
      args: [],
    );
  }

  /// `التبديل بين الفاتح والداكن`
  String get themeToggleTooltip {
    return Intl.message(
      'التبديل بين الفاتح والداكن',
      name: 'themeToggleTooltip',
      desc: '',
      args: [],
    );
  }

  /// `أزرق`
  String get themePaletteBlue {
    return Intl.message('أزرق', name: 'themePaletteBlue', desc: '', args: []);
  }

  /// `نيلي`
  String get themePaletteIndigo {
    return Intl.message('نيلي', name: 'themePaletteIndigo', desc: '', args: []);
  }

  /// `بنفسجي`
  String get themePaletteViolet {
    return Intl.message(
      'بنفسجي',
      name: 'themePaletteViolet',
      desc: '',
      args: [],
    );
  }

  /// `وردي`
  String get themePaletteRose {
    return Intl.message('وردي', name: 'themePaletteRose', desc: '', args: []);
  }

  /// `أحمر`
  String get themePaletteRed {
    return Intl.message('أحمر', name: 'themePaletteRed', desc: '', args: []);
  }

  /// `برتقالي`
  String get themePaletteOrange {
    return Intl.message(
      'برتقالي',
      name: 'themePaletteOrange',
      desc: '',
      args: [],
    );
  }

  /// `ذهبي`
  String get themePaletteGold {
    return Intl.message('ذهبي', name: 'themePaletteGold', desc: '', args: []);
  }

  /// `زمردي`
  String get themePaletteEmerald {
    return Intl.message(
      'زمردي',
      name: 'themePaletteEmerald',
      desc: '',
      args: [],
    );
  }

  /// `تركواز`
  String get themePaletteTeal {
    return Intl.message('تركواز', name: 'themePaletteTeal', desc: '', args: []);
  }

  /// `محيطي`
  String get themePaletteOcean {
    return Intl.message('محيطي', name: 'themePaletteOcean', desc: '', args: []);
  }

  /// `موكا`
  String get themePaletteMocha {
    return Intl.message('موكا', name: 'themePaletteMocha', desc: '', args: []);
  }

  /// `أردوازي`
  String get themePaletteSlate {
    return Intl.message(
      'أردوازي',
      name: 'themePaletteSlate',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'ar'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
