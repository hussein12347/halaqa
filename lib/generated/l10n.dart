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
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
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
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `App mode`
  String get themeModeTitle {
    return Intl.message(
      'App mode',
      name: 'themeModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get themeModeSystem {
    return Intl.message(
      'System',
      name: 'themeModeSystem',
      desc: '',
      args: [],
    );
  }

  /// `Light`
  String get themeModeLight {
    return Intl.message(
      'Light',
      name: 'themeModeLight',
      desc: '',
      args: [],
    );
  }

  /// `Dark`
  String get themeModeDark {
    return Intl.message(
      'Dark',
      name: 'themeModeDark',
      desc: '',
      args: [],
    );
  }

  /// `App color`
  String get themeColorTitle {
    return Intl.message(
      'App color',
      name: 'themeColorTitle',
      desc: '',
      args: [],
    );
  }

  /// `Font`
  String get themeFontTitle {
    return Intl.message(
      'Font',
      name: 'themeFontTitle',
      desc: '',
      args: [],
    );
  }

  /// `Abc 123`
  String get themeFontSample {
    return Intl.message(
      'Abc 123',
      name: 'themeFontSample',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get themeLanguageTitle {
    return Intl.message(
      'Language',
      name: 'themeLanguageTitle',
      desc: '',
      args: [],
    );
  }

  /// `System language`
  String get themeLanguageSystem {
    return Intl.message(
      'System language',
      name: 'themeLanguageSystem',
      desc: '',
      args: [],
    );
  }

  /// `Change language`
  String get themeLanguageTooltip {
    return Intl.message(
      'Change language',
      name: 'themeLanguageTooltip',
      desc: '',
      args: [],
    );
  }

  /// `True black (AMOLED)`
  String get themeAmoledTitle {
    return Intl.message(
      'True black (AMOLED)',
      name: 'themeAmoledTitle',
      desc: '',
      args: [],
    );
  }

  /// `Pure black background in dark mode`
  String get themeAmoledSubtitle {
    return Intl.message(
      'Pure black background in dark mode',
      name: 'themeAmoledSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Reset to default`
  String get themeReset {
    return Intl.message(
      'Reset to default',
      name: 'themeReset',
      desc: '',
      args: [],
    );
  }

  /// `Switch between light and dark`
  String get themeToggleTooltip {
    return Intl.message(
      'Switch between light and dark',
      name: 'themeToggleTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Blue`
  String get themePaletteBlue {
    return Intl.message(
      'Blue',
      name: 'themePaletteBlue',
      desc: '',
      args: [],
    );
  }

  /// `Indigo`
  String get themePaletteIndigo {
    return Intl.message(
      'Indigo',
      name: 'themePaletteIndigo',
      desc: '',
      args: [],
    );
  }

  /// `Violet`
  String get themePaletteViolet {
    return Intl.message(
      'Violet',
      name: 'themePaletteViolet',
      desc: '',
      args: [],
    );
  }

  /// `Rose`
  String get themePaletteRose {
    return Intl.message(
      'Rose',
      name: 'themePaletteRose',
      desc: '',
      args: [],
    );
  }

  /// `Red`
  String get themePaletteRed {
    return Intl.message(
      'Red',
      name: 'themePaletteRed',
      desc: '',
      args: [],
    );
  }

  /// `Orange`
  String get themePaletteOrange {
    return Intl.message(
      'Orange',
      name: 'themePaletteOrange',
      desc: '',
      args: [],
    );
  }

  /// `Gold`
  String get themePaletteGold {
    return Intl.message(
      'Gold',
      name: 'themePaletteGold',
      desc: '',
      args: [],
    );
  }

  /// `Emerald`
  String get themePaletteEmerald {
    return Intl.message(
      'Emerald',
      name: 'themePaletteEmerald',
      desc: '',
      args: [],
    );
  }

  /// `Teal`
  String get themePaletteTeal {
    return Intl.message(
      'Teal',
      name: 'themePaletteTeal',
      desc: '',
      args: [],
    );
  }

  /// `Ocean`
  String get themePaletteOcean {
    return Intl.message(
      'Ocean',
      name: 'themePaletteOcean',
      desc: '',
      args: [],
    );
  }

  /// `Mocha`
  String get themePaletteMocha {
    return Intl.message(
      'Mocha',
      name: 'themePaletteMocha',
      desc: '',
      args: [],
    );
  }

  /// `Slate`
  String get themePaletteSlate {
    return Intl.message(
      'Slate',
      name: 'themePaletteSlate',
      desc: '',
      args: [],
    );
  }

  /// `Sky`
  String get themePaletteSky {
    return Intl.message(
      'Sky',
      name: 'themePaletteSky',
      desc: '',
      args: [],
    );
  }

  /// `Cyan`
  String get themePaletteCyan {
    return Intl.message(
      'Cyan',
      name: 'themePaletteCyan',
      desc: '',
      args: [],
    );
  }

  /// `Forest`
  String get themePaletteForest {
    return Intl.message(
      'Forest',
      name: 'themePaletteForest',
      desc: '',
      args: [],
    );
  }

  /// `Olive`
  String get themePaletteOlive {
    return Intl.message(
      'Olive',
      name: 'themePaletteOlive',
      desc: '',
      args: [],
    );
  }

  /// `Lime`
  String get themePaletteLime {
    return Intl.message(
      'Lime',
      name: 'themePaletteLime',
      desc: '',
      args: [],
    );
  }

  /// `Amber`
  String get themePaletteAmber {
    return Intl.message(
      'Amber',
      name: 'themePaletteAmber',
      desc: '',
      args: [],
    );
  }

  /// `Crimson`
  String get themePaletteCrimson {
    return Intl.message(
      'Crimson',
      name: 'themePaletteCrimson',
      desc: '',
      args: [],
    );
  }

  /// `Pink`
  String get themePalettePink {
    return Intl.message(
      'Pink',
      name: 'themePalettePink',
      desc: '',
      args: [],
    );
  }

  /// `Magenta`
  String get themePaletteMagenta {
    return Intl.message(
      'Magenta',
      name: 'themePaletteMagenta',
      desc: '',
      args: [],
    );
  }

  /// `Purple`
  String get themePalettePurple {
    return Intl.message(
      'Purple',
      name: 'themePalettePurple',
      desc: '',
      args: [],
    );
  }

  /// `Sand`
  String get themePaletteSand {
    return Intl.message(
      'Sand',
      name: 'themePaletteSand',
      desc: '',
      args: [],
    );
  }

  /// `Charcoal`
  String get themePaletteCharcoal {
    return Intl.message(
      'Charcoal',
      name: 'themePaletteCharcoal',
      desc: '',
      args: [],
    );
  }

  /// `Main`
  String get navMain {
    return Intl.message(
      'Main',
      name: 'navMain',
      desc: '',
      args: [],
    );
  }

  /// `Quran`
  String get navQuran {
    return Intl.message(
      'Quran',
      name: 'navQuran',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get navSetting {
    return Intl.message(
      'Settings',
      name: 'navSetting',
      desc: '',
      args: [],
    );
  }

  /// `Halaqa`
  String get appName {
    return Intl.message(
      'Halaqa',
      name: 'appName',
      desc: '',
      args: [],
    );
  }

  /// `Quran recitation & study companion`
  String get appTagline {
    return Intl.message(
      'Quran recitation & study companion',
      name: 'appTagline',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settingsTitle {
    return Intl.message(
      'Settings',
      name: 'settingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Customize appearance, typography, and language`
  String get settingsSubtitle {
    return Intl.message(
      'Customize appearance, typography, and language',
      name: 'settingsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get settingsAppearanceSection {
    return Intl.message(
      'Appearance',
      name: 'settingsAppearanceSection',
      desc: '',
      args: [],
    );
  }

  /// `Typography & Language`
  String get settingsTypographySection {
    return Intl.message(
      'Typography & Language',
      name: 'settingsTypographySection',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get settingsAboutSection {
    return Intl.message(
      'About',
      name: 'settingsAboutSection',
      desc: '',
      args: [],
    );
  }

  /// `Version`
  String get settingsVersionLabel {
    return Intl.message(
      'Version',
      name: 'settingsVersionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Search surah by name or number...`
  String get quranSearchHint {
    return Intl.message(
      'Search surah by name or number...',
      name: 'quranSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `All (114)`
  String get quranFilterAll {
    return Intl.message(
      'All (114)',
      name: 'quranFilterAll',
      desc: '',
      args: [],
    );
  }

  /// `Makki (89)`
  String get quranFilterMakki {
    return Intl.message(
      'Makki (89)',
      name: 'quranFilterMakki',
      desc: '',
      args: [],
    );
  }

  /// `Madani (25)`
  String get quranFilterMadani {
    return Intl.message(
      'Madani (25)',
      name: 'quranFilterMadani',
      desc: '',
      args: [],
    );
  }

  /// `Makki`
  String get quranMakki {
    return Intl.message(
      'Makki',
      name: 'quranMakki',
      desc: '',
      args: [],
    );
  }

  /// `Madani`
  String get quranMadani {
    return Intl.message(
      'Madani',
      name: 'quranMadani',
      desc: '',
      args: [],
    );
  }

  /// `{count} ayahs`
  String quranAyahsCount(Object count) {
    return Intl.message(
      '$count ayahs',
      name: 'quranAyahsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Page {page}`
  String quranPageLabel(Object page) {
    return Intl.message(
      'Page $page',
      name: 'quranPageLabel',
      desc: '',
      args: [page],
    );
  }

  /// `Juz {juz}`
  String quranJuzLabel(Object juz) {
    return Intl.message(
      'Juz $juz',
      name: 'quranJuzLabel',
      desc: '',
      args: [juz],
    );
  }

  /// `No matching surah found`
  String get quranNoResults {
    return Intl.message(
      'No matching surah found',
      name: 'quranNoResults',
      desc: '',
      args: [],
    );
  }

  /// `Surahs`
  String get quranTabSurahs {
    return Intl.message(
      'Surahs',
      name: 'quranTabSurahs',
      desc: '',
      args: [],
    );
  }

  /// `Juz`
  String get quranTabJuz {
    return Intl.message(
      'Juz',
      name: 'quranTabJuz',
      desc: '',
      args: [],
    );
  }

  /// `Quarters`
  String get quranTabQuarters {
    return Intl.message(
      'Quarters',
      name: 'quranTabQuarters',
      desc: '',
      args: [],
    );
  }

  /// `Hizb {hizb}`
  String quranHizbLabel(Object hizb) {
    return Intl.message(
      'Hizb $hizb',
      name: 'quranHizbLabel',
      desc: '',
      args: [hizb],
    );
  }

  /// `1/4 Hizb {hizb}`
  String quranQuarter1(Object hizb) {
    return Intl.message(
      '1/4 Hizb $hizb',
      name: 'quranQuarter1',
      desc: '',
      args: [hizb],
    );
  }

  /// `1/2 Hizb {hizb}`
  String quranQuarter2(Object hizb) {
    return Intl.message(
      '1/2 Hizb $hizb',
      name: 'quranQuarter2',
      desc: '',
      args: [hizb],
    );
  }

  /// `3/4 Hizb {hizb}`
  String quranQuarter3(Object hizb) {
    return Intl.message(
      '3/4 Hizb $hizb',
      name: 'quranQuarter3',
      desc: '',
      args: [hizb],
    );
  }

  /// `Surah {name}`
  String surahName(String name) {
    return Intl.message(
      'Surah $name',
      name: 'surahName',
      desc: '',
      args: [name],
    );
  }

  /// `Ayah {number}`
  String ayahNumber(int number) {
    return Intl.message(
      'Ayah $number',
      name: 'ayahNumber',
      desc: '',
      args: [number],
    );
  }

  /// `Tafsir`
  String get tafsir {
    return Intl.message(
      'Tafsir',
      name: 'tafsir',
      desc: '',
      args: [],
    );
  }

  /// `Copy Ayah`
  String get copyAyah {
    return Intl.message(
      'Copy Ayah',
      name: 'copyAyah',
      desc: '',
      args: [],
    );
  }

  /// `back`
  String get back {
    return Intl.message(
      'back',
      name: 'back',
      desc: '',
      args: [],
    );
  }

  /// `Add to Favorites`
  String get addToFavorites {
    return Intl.message(
      'Add to Favorites',
      name: 'addToFavorites',
      desc: '',
      args: [],
    );
  }

  /// `recitation`
  String get recitation {
    return Intl.message(
      'recitation',
      name: 'recitation',
      desc: '',
      args: [],
    );
  }

  /// `Pause (hold for settings)`
  String get pauseHoldSettings {
    return Intl.message(
      'Pause (hold for settings)',
      name: 'pauseHoldSettings',
      desc: '',
      args: [],
    );
  }

  /// `Resume (hold for settings)`
  String get resumeHoldSettings {
    return Intl.message(
      'Resume (hold for settings)',
      name: 'resumeHoldSettings',
      desc: '',
      args: [],
    );
  }

  /// `Play Recitation`
  String get playRecitation {
    return Intl.message(
      'Play Recitation',
      name: 'playRecitation',
      desc: '',
      args: [],
    );
  }

  /// `Select Reciter`
  String get selectReciter {
    return Intl.message(
      'Select Reciter',
      name: 'selectReciter',
      desc: '',
      args: [],
    );
  }

  /// `Stop Recitation`
  String get stopRecitation {
    return Intl.message(
      'Stop Recitation',
      name: 'stopRecitation',
      desc: '',
      args: [],
    );
  }

  /// `Tafsir & Translation`
  String get tafsirAndTranslation {
    return Intl.message(
      'Tafsir & Translation',
      name: 'tafsirAndTranslation',
      desc: '',
      args: [],
    );
  }

  /// `Tadabbur & Action`
  String get tadabburAndAction {
    return Intl.message(
      'Tadabbur & Action',
      name: 'tadabburAndAction',
      desc: '',
      args: [],
    );
  }

  /// `Arabic Tafsir`
  String get arabicTafsir {
    return Intl.message(
      'Arabic Tafsir',
      name: 'arabicTafsir',
      desc: '',
      args: [],
    );
  }

  /// `English Tafsir`
  String get englishTafsir {
    return Intl.message(
      'English Tafsir',
      name: 'englishTafsir',
      desc: '',
      args: [],
    );
  }

  /// `English Translation`
  String get englishTranslation {
    return Intl.message(
      'English Translation',
      name: 'englishTranslation',
      desc: '',
      args: [],
    );
  }

  /// `Tafsir`
  String get arabicTafsirTab {
    return Intl.message(
      'Tafsir',
      name: 'arabicTafsirTab',
      desc: '',
      args: [],
    );
  }

  /// `Translation`
  String get translationTab {
    return Intl.message(
      'Translation',
      name: 'translationTab',
      desc: '',
      args: [],
    );
  }

  /// `EN Tafsir`
  String get englishTafsirTab {
    return Intl.message(
      'EN Tafsir',
      name: 'englishTafsirTab',
      desc: '',
      args: [],
    );
  }

  /// `Previous Ayah`
  String get previousAyah {
    return Intl.message(
      'Previous Ayah',
      name: 'previousAyah',
      desc: '',
      args: [],
    );
  }

  /// `Next Ayah`
  String get nextAyah {
    return Intl.message(
      'Next Ayah',
      name: 'nextAyah',
      desc: '',
      args: [],
    );
  }

  /// `Play Ayah`
  String get playAyah {
    return Intl.message(
      'Play Ayah',
      name: 'playAyah',
      desc: '',
      args: [],
    );
  }

  /// `Copy`
  String get copyAction {
    return Intl.message(
      'Copy',
      name: 'copyAction',
      desc: '',
      args: [],
    );
  }

  /// `Copied`
  String get copiedMessage {
    return Intl.message(
      'Copied',
      name: 'copiedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Tadabbur & Action • Page {page}`
  String tadabburPageTitle(int page) {
    return Intl.message(
      'Tadabbur & Action • Page $page',
      name: 'tadabburPageTitle',
      desc: '',
      args: [page],
    );
  }

  /// `Stops`
  String get tadabburTabStops {
    return Intl.message(
      'Stops',
      name: 'tadabburTabStops',
      desc: '',
      args: [],
    );
  }

  /// `Guidance`
  String get tadabburTabGuidance {
    return Intl.message(
      'Guidance',
      name: 'tadabburTabGuidance',
      desc: '',
      args: [],
    );
  }

  /// `Works`
  String get tadabburTabWorks {
    return Intl.message(
      'Works',
      name: 'tadabburTabWorks',
      desc: '',
      args: [],
    );
  }

  /// `Meanings`
  String get tadabburTabMeanings {
    return Intl.message(
      'Meanings',
      name: 'tadabburTabMeanings',
      desc: '',
      args: [],
    );
  }

  /// `Ayah {ayah} Only`
  String tadabburAyahOnly(int ayah) {
    return Intl.message(
      'Ayah $ayah Only',
      name: 'tadabburAyahOnly',
      desc: '',
      args: [ayah],
    );
  }

  /// `Full Page Tadabbur`
  String get tadabburFullPage {
    return Intl.message(
      'Full Page Tadabbur',
      name: 'tadabburFullPage',
      desc: '',
      args: [],
    );
  }

  /// `No tadabbur entries in this section`
  String get tadabburEmptySection {
    return Intl.message(
      'No tadabbur entries in this section',
      name: 'tadabburEmptySection',
      desc: '',
      args: [],
    );
  }

  /// `Recitation Playback`
  String get playbackSettingsTitle {
    return Intl.message(
      'Recitation Playback',
      name: 'playbackSettingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose reciter, range or custom values`
  String get playbackSettingsSubtitle {
    return Intl.message(
      'Choose reciter, range or custom values',
      name: 'playbackSettingsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Stop`
  String get stopAction {
    return Intl.message(
      'Stop',
      name: 'stopAction',
      desc: '',
      args: [],
    );
  }

  /// `Recitation Range`
  String get recitationRange {
    return Intl.message(
      'Recitation Range',
      name: 'recitationRange',
      desc: '',
      args: [],
    );
  }

  /// `Ayah`
  String get presetAyah {
    return Intl.message(
      'Ayah',
      name: 'presetAyah',
      desc: '',
      args: [],
    );
  }

  /// `Page`
  String get presetPage {
    return Intl.message(
      'Page',
      name: 'presetPage',
      desc: '',
      args: [],
    );
  }

  /// `Surah`
  String get presetSurah {
    return Intl.message(
      'Surah',
      name: 'presetSurah',
      desc: '',
      args: [],
    );
  }

  /// `From`
  String get rangeFrom {
    return Intl.message(
      'From',
      name: 'rangeFrom',
      desc: '',
      args: [],
    );
  }

  /// `To`
  String get rangeTo {
    return Intl.message(
      'To',
      name: 'rangeTo',
      desc: '',
      args: [],
    );
  }

  /// `Verse Repeat`
  String get verseRepeat {
    return Intl.message(
      'Verse Repeat',
      name: 'verseRepeat',
      desc: '',
      args: [],
    );
  }

  /// `Range Repeat`
  String get rangeRepeat {
    return Intl.message(
      'Range Repeat',
      name: 'rangeRepeat',
      desc: '',
      args: [],
    );
  }

  /// `Pause Between Ayahs`
  String get pauseBetweenAyahs {
    return Intl.message(
      'Pause Between Ayahs',
      name: 'pauseBetweenAyahs',
      desc: '',
      args: [],
    );
  }

  /// `Sleep Timer`
  String get sleepTimer {
    return Intl.message(
      'Sleep Timer',
      name: 'sleepTimer',
      desc: '',
      args: [],
    );
  }

  /// `None`
  String get noneOption {
    return Intl.message(
      'None',
      name: 'noneOption',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get offOption {
    return Intl.message(
      'Off',
      name: 'offOption',
      desc: '',
      args: [],
    );
  }

  /// `Start Recitation`
  String get startRecitationNow {
    return Intl.message(
      'Start Recitation',
      name: 'startRecitationNow',
      desc: '',
      args: [],
    );
  }

  /// `Custom value`
  String get customValue {
    return Intl.message(
      'Custom value',
      name: 'customValue',
      desc: '',
      args: [],
    );
  }

  /// `e.g. {example}`
  String exampleHint(String example) {
    return Intl.message(
      'e.g. $example',
      name: 'exampleHint',
      desc: '',
      args: [example],
    );
  }

  /// `Cancel`
  String get cancelAction {
    return Intl.message(
      'Cancel',
      name: 'cancelAction',
      desc: '',
      args: [],
    );
  }

  /// `Apply`
  String get applyAction {
    return Intl.message(
      'Apply',
      name: 'applyAction',
      desc: '',
      args: [],
    );
  }

  /// `Go`
  String get goAction {
    return Intl.message(
      'Go',
      name: 'goAction',
      desc: '',
      args: [],
    );
  }

  /// `Search surah...`
  String get searchSurahHint {
    return Intl.message(
      'Search surah...',
      name: 'searchSurahHint',
      desc: '',
      args: [],
    );
  }

  /// `Select Ayah`
  String get selectAyahTitle {
    return Intl.message(
      'Select Ayah',
      name: 'selectAyahTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter ayah ({min} - {max})`
  String enterAyahRangeHint(int min, int max) {
    return Intl.message(
      'Enter ayah ($min - $max)',
      name: 'enterAyahRangeHint',
      desc: '',
      args: [min, max],
    );
  }

  /// `Pause (seconds)`
  String get pauseSecondsTitle {
    return Intl.message(
      'Pause (seconds)',
      name: 'pauseSecondsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Sleep Timer (min)`
  String get sleepTimerMinTitle {
    return Intl.message(
      'Sleep Timer (min)',
      name: 'sleepTimerMinTitle',
      desc: '',
      args: [],
    );
  }

  /// `Go to page`
  String get goToPageTitle {
    return Intl.message(
      'Go to page',
      name: 'goToPageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Mushaf & Audio`
  String get mushafAndAudioSection {
    return Intl.message(
      'Mushaf & Audio',
      name: 'mushafAndAudioSection',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed Coloring`
  String get tajweedColoringTitle {
    return Intl.message(
      'Tajweed Coloring',
      name: 'tajweedColoringTitle',
      desc: '',
      args: [],
    );
  }

  /// `Highlight Quran verses with Tajweed colors`
  String get tajweedColoringSubtitle {
    return Intl.message(
      'Highlight Quran verses with Tajweed colors',
      name: 'tajweedColoringSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Manage Audio Downloads`
  String get manageAudioDownloadsTitle {
    return Intl.message(
      'Manage Audio Downloads',
      name: 'manageAudioDownloadsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Download surahs or full Quran for offline listening`
  String get audioDownloadsSubtitle {
    return Intl.message(
      'Download surahs or full Quran for offline listening',
      name: 'audioDownloadsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Downloading: {name} ({percent}%)`
  String downloadingProgress(String name, String percent) {
    return Intl.message(
      'Downloading: $name ($percent%)',
      name: 'downloadingProgress',
      desc: '',
      args: [name, percent],
    );
  }

  /// `Paused: {name}`
  String pausedReciter(String name) {
    return Intl.message(
      'Paused: $name',
      name: 'pausedReciter',
      desc: '',
      args: [name],
    );
  }

  /// `Pause`
  String get pauseAction {
    return Intl.message(
      'Pause',
      name: 'pauseAction',
      desc: '',
      args: [],
    );
  }

  /// `Resume`
  String get resumeAction {
    return Intl.message(
      'Resume',
      name: 'resumeAction',
      desc: '',
      args: [],
    );
  }

  /// `Recitation Audio Downloads`
  String get recitationAudioDownloadsTitle {
    return Intl.message(
      'Recitation Audio Downloads',
      name: 'recitationAudioDownloadsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Search reciter...`
  String get searchReciterHint {
    return Intl.message(
      'Search reciter...',
      name: 'searchReciterHint',
      desc: '',
      args: [],
    );
  }

  /// `{type} • {downloaded} / {total} ayahs`
  String reciterAyahsProgress(String type, int downloaded, int total) {
    return Intl.message(
      '$type • $downloaded / $total ayahs',
      name: 'reciterAyahsProgress',
      desc: '',
      args: [type, downloaded, total],
    );
  }

  /// `Download Full Quran`
  String get downloadFullQuran {
    return Intl.message(
      'Download Full Quran',
      name: 'downloadFullQuran',
      desc: '',
      args: [],
    );
  }

  /// `Delete All`
  String get deleteAllAction {
    return Intl.message(
      'Delete All',
      name: 'deleteAllAction',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get deleteAction {
    return Intl.message(
      'Delete',
      name: 'deleteAction',
      desc: '',
      args: [],
    );
  }

  /// `Download Surah`
  String get downloadSurahAction {
    return Intl.message(
      'Download Surah',
      name: 'downloadSurahAction',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Delete`
  String get confirmDeleteTitle {
    return Intl.message(
      'Confirm Delete',
      name: 'confirmDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Delete all downloaded audio for this reciter?`
  String get confirmDeleteAllReciter {
    return Intl.message(
      'Delete all downloaded audio for this reciter?',
      name: 'confirmDeleteAllReciter',
      desc: '',
      args: [],
    );
  }

  /// `{downloaded} / {total} ayahs`
  String ayahProgressCount(int downloaded, int total) {
    return Intl.message(
      '$downloaded / $total ayahs',
      name: 'ayahProgressCount',
      desc: '',
      args: [downloaded, total],
    );
  }

  /// `Bookmarks`
  String get notesTitle {
    return Intl.message(
      'Bookmarks',
      name: 'notesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add Bookmark`
  String get addNoteAction {
    return Intl.message(
      'Add Bookmark',
      name: 'addNoteAction',
      desc: '',
      args: [],
    );
  }

  /// `View / Edit Bookmark`
  String get viewEditNoteAction {
    return Intl.message(
      'View / Edit Bookmark',
      name: 'viewEditNoteAction',
      desc: '',
      args: [],
    );
  }

  /// `Write a note for this bookmark (optional)...`
  String get noteContentHint {
    return Intl.message(
      'Write a note for this bookmark (optional)...',
      name: 'noteContentHint',
      desc: '',
      args: [],
    );
  }

  /// `Highlight Color`
  String get noteHighlightColor {
    return Intl.message(
      'Highlight Color',
      name: 'noteHighlightColor',
      desc: '',
      args: [],
    );
  }

  /// `Save Bookmark`
  String get saveNoteAction {
    return Intl.message(
      'Save Bookmark',
      name: 'saveNoteAction',
      desc: '',
      args: [],
    );
  }

  /// `Update Bookmark`
  String get updateNoteAction {
    return Intl.message(
      'Update Bookmark',
      name: 'updateNoteAction',
      desc: '',
      args: [],
    );
  }

  /// `Bookmark saved`
  String get noteSavedMessage {
    return Intl.message(
      'Bookmark saved',
      name: 'noteSavedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Bookmark updated`
  String get noteUpdatedMessage {
    return Intl.message(
      'Bookmark updated',
      name: 'noteUpdatedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Bookmark deleted`
  String get noteDeletedMessage {
    return Intl.message(
      'Bookmark deleted',
      name: 'noteDeletedMessage',
      desc: '',
      args: [],
    );
  }

  /// `No bookmarks added yet`
  String get noNotesYet {
    return Intl.message(
      'No bookmarks added yet',
      name: 'noNotesYet',
      desc: '',
      args: [],
    );
  }

  /// `Long-press any ayah while reading to add a bookmark`
  String get noNotesSubtitle {
    return Intl.message(
      'Long-press any ayah while reading to add a bookmark',
      name: 'noNotesSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Delete all saved bookmarks?`
  String get confirmDeleteAllNotes {
    return Intl.message(
      'Delete all saved bookmarks?',
      name: 'confirmDeleteAllNotes',
      desc: '',
      args: [],
    );
  }

  /// `Open in Mushaf`
  String get openInMushaf {
    return Intl.message(
      'Open in Mushaf',
      name: 'openInMushaf',
      desc: '',
      args: [],
    );
  }

  /// `Holy Quran`
  String get quranKareemTitle {
    return Intl.message(
      'Holy Quran',
      name: 'quranKareemTitle',
      desc: '',
      args: [],
    );
  }

  /// `Search Ayah`
  String get searchAyahTitle {
    return Intl.message(
      'Search Ayah',
      name: 'searchAyahTitle',
      desc: '',
      args: [],
    );
  }

  /// `Search by ayah text or translation...`
  String get searchAyahHint {
    return Intl.message(
      'Search by ayah text or translation...',
      name: 'searchAyahHint',
      desc: '',
      args: [],
    );
  }

  /// `Voice Search`
  String get voiceSearchAction {
    return Intl.message(
      'Voice Search',
      name: 'voiceSearchAction',
      desc: '',
      args: [],
    );
  }

  /// `Listening... Recite any ayah`
  String get voiceSearchListening {
    return Intl.message(
      'Listening... Recite any ayah',
      name: 'voiceSearchListening',
      desc: '',
      args: [],
    );
  }

  /// `Preparing voice search model...`
  String get voiceSearchPreparing {
    return Intl.message(
      'Preparing voice search model...',
      name: 'voiceSearchPreparing',
      desc: '',
      args: [],
    );
  }

  /// `Could not recognize recitation or microphone unavailable`
  String get voiceSearchError {
    return Intl.message(
      'Could not recognize recitation or microphone unavailable',
      name: 'voiceSearchError',
      desc: '',
      args: [],
    );
  }

  /// `{count} results`
  String searchResultsCount(int count) {
    return Intl.message(
      '$count results',
      name: 'searchResultsCount',
      desc: '',
      args: [count],
    );
  }

  /// `No matching ayahs found`
  String get noSearchResults {
    return Intl.message(
      'No matching ayahs found',
      name: 'noSearchResults',
      desc: '',
      args: [],
    );
  }

  /// `Type any word from the Quran or tap the mic to search by voice`
  String get startTypingToSearch {
    return Intl.message(
      'Type any word from the Quran or tap the mic to search by voice',
      name: 'startTypingToSearch',
      desc: '',
      args: [],
    );
  }

  /// `Hide Words`
  String get hideWordsAction {
    return Intl.message(
      'Hide Words',
      name: 'hideWordsAction',
      desc: '',
      args: [],
    );
  }

  /// `Show Words`
  String get showWordsAction {
    return Intl.message(
      'Show Words',
      name: 'showWordsAction',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed On`
  String get tajweedCheckEnabled {
    return Intl.message(
      'Tajweed On',
      name: 'tajweedCheckEnabled',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed Off`
  String get tajweedCheckDisabled {
    return Intl.message(
      'Tajweed Off',
      name: 'tajweedCheckDisabled',
      desc: '',
      args: [],
    );
  }

  /// `Preparing Tasmee...`
  String get tasmeePreparing {
    return Intl.message(
      'Preparing Tasmee...',
      name: 'tasmeePreparing',
      desc: '',
      args: [],
    );
  }

  /// `Recite now...`
  String get tasmeeListening {
    return Intl.message(
      'Recite now...',
      name: 'tasmeeListening',
      desc: '',
      args: [],
    );
  }

  /// `Tasmee Setup`
  String get tasmeeConfigTitle {
    return Intl.message(
      'Tasmee Setup',
      name: 'tasmeeConfigTitle',
      desc: '',
      args: [],
    );
  }

  /// `Select the range and recitation mode`
  String get tasmeeConfigSubtitle {
    return Intl.message(
      'Select the range and recitation mode',
      name: 'tasmeeConfigSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Start Tasmee`
  String get startTasmeeNow {
    return Intl.message(
      'Start Tasmee',
      name: 'startTasmeeNow',
      desc: '',
      args: [],
    );
  }

  /// `Hide words until you recite them`
  String get hideWordsSubtitle {
    return Intl.message(
      'Hide words until you recite them',
      name: 'hideWordsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Verify Madd, Ghunnah, Qalqalah & Tashkeel`
  String get tajweedCheckSubtitle {
    return Intl.message(
      'Verify Madd, Ghunnah, Qalqalah & Tashkeel',
      name: 'tajweedCheckSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Tasmee Report`
  String get tasmeeReportTitle {
    return Intl.message(
      'Tasmee Report',
      name: 'tasmeeReportTitle',
      desc: '',
      args: [],
    );
  }

  /// `Accuracy`
  String get tasmeeAccuracy {
    return Intl.message(
      'Accuracy',
      name: 'tasmeeAccuracy',
      desc: '',
      args: [],
    );
  }

  /// `Duration`
  String get tasmeeDuration {
    return Intl.message(
      'Duration',
      name: 'tasmeeDuration',
      desc: '',
      args: [],
    );
  }

  /// `Correct`
  String get tasmeeCorrectWords {
    return Intl.message(
      'Correct',
      name: 'tasmeeCorrectWords',
      desc: '',
      args: [],
    );
  }

  /// `Tajweed`
  String get tasmeeTajweedWarnings {
    return Intl.message(
      'Tajweed',
      name: 'tasmeeTajweedWarnings',
      desc: '',
      args: [],
    );
  }

  /// `Missed`
  String get tasmeeMissedWords {
    return Intl.message(
      'Missed',
      name: 'tasmeeMissedWords',
      desc: '',
      args: [],
    );
  }

  /// `Observations`
  String get tasmeeMistakesSection {
    return Intl.message(
      'Observations',
      name: 'tasmeeMistakesSection',
      desc: '',
      args: [],
    );
  }

  /// `Excellent! No mistakes recorded in this session.`
  String get tasmeeNoMistakes {
    return Intl.message(
      'Excellent! No mistakes recorded in this session.',
      name: 'tasmeeNoMistakes',
      desc: '',
      args: [],
    );
  }

  /// `Skipped / Unmatched`
  String get tasmeeSkippedWordLabel {
    return Intl.message(
      'Skipped / Unmatched',
      name: 'tasmeeSkippedWordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Recite Again`
  String get tasmeeRetryAction {
    return Intl.message(
      'Recite Again',
      name: 'tasmeeRetryAction',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get closeAction {
    return Intl.message(
      'Close',
      name: 'closeAction',
      desc: '',
      args: [],
    );
  }

  /// `Saved Errors`
  String get savedErrorsTab {
    return Intl.message(
      'Saved Errors',
      name: 'savedErrorsTab',
      desc: '',
      args: [],
    );
  }

  /// `Word Observation`
  String get wordErrorDialogTitle {
    return Intl.message(
      'Word Observation',
      name: 'wordErrorDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Save Error`
  String get saveErrorAction {
    return Intl.message(
      'Save Error',
      name: 'saveErrorAction',
      desc: '',
      args: [],
    );
  }

  /// `Save All Errors`
  String get saveAllErrorsAction {
    return Intl.message(
      'Save All Errors',
      name: 'saveAllErrorsAction',
      desc: '',
      args: [],
    );
  }

  /// `Error saved`
  String get errorSavedMessage {
    return Intl.message(
      'Error saved',
      name: 'errorSavedMessage',
      desc: '',
      args: [],
    );
  }

  /// `All errors saved`
  String get allErrorsSavedMessage {
    return Intl.message(
      'All errors saved',
      name: 'allErrorsSavedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Error removed`
  String get errorDeletedMessage {
    return Intl.message(
      'Error removed',
      name: 'errorDeletedMessage',
      desc: '',
      args: [],
    );
  }

  /// `No saved errors yet`
  String get noSavedErrorsYet {
    return Intl.message(
      'No saved errors yet',
      name: 'noSavedErrorsYet',
      desc: '',
      args: [],
    );
  }

  /// `Tap any highlighted word during Tasmee or save from the report`
  String get noSavedErrorsSubtitle {
    return Intl.message(
      'Tap any highlighted word during Tasmee or save from the report',
      name: 'noSavedErrorsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Delete all saved errors?`
  String get confirmDeleteAllErrors {
    return Intl.message(
      'Delete all saved errors?',
      name: 'confirmDeleteAllErrors',
      desc: '',
      args: [],
    );
  }

  /// `Your Recitation`
  String get yourRecitationLabel {
    return Intl.message(
      'Your Recitation',
      name: 'yourRecitationLabel',
      desc: '',
      args: [],
    );
  }

  /// `Correct Pronunciation`
  String get correctPronunciationLabel {
    return Intl.message(
      'Correct Pronunciation',
      name: 'correctPronunciationLabel',
      desc: '',
      args: [],
    );
  }

  /// `Error Details`
  String get errorDetailsLabel {
    return Intl.message(
      'Error Details',
      name: 'errorDetailsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Not recited`
  String get notRecitedLabel {
    return Intl.message(
      'Not recited',
      name: 'notRecitedLabel',
      desc: '',
      args: [],
    );
  }

  /// `This word was skipped or not clearly recognized during recitation.`
  String get skippedWordDetails {
    return Intl.message(
      'This word was skipped or not clearly recognized during recitation.',
      name: 'skippedWordDetails',
      desc: '',
      args: [],
    );
  }

  /// `Quran Meetings`
  String get meetingHubTitle {
    return Intl.message(
      'Quran Meetings',
      name: 'meetingHubTitle',
      desc: '',
      args: [],
    );
  }

  /// `Start an instant session or join with a short link`
  String get meetingHubSubtitle {
    return Intl.message(
      'Start an instant session or join with a short link',
      name: 'meetingHubSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `New Meeting`
  String get createMeetingAction {
    return Intl.message(
      'New Meeting',
      name: 'createMeetingAction',
      desc: '',
      args: [],
    );
  }

  /// `Join Meeting`
  String get joinMeetingAction {
    return Intl.message(
      'Join Meeting',
      name: 'joinMeetingAction',
      desc: '',
      args: [],
    );
  }

  /// `Meeting Name`
  String get meetingNameLabel {
    return Intl.message(
      'Meeting Name',
      name: 'meetingNameLabel',
      desc: '',
      args: [],
    );
  }

  /// `e.g. Fajr Halaqa`
  String get meetingNameHint {
    return Intl.message(
      'e.g. Fajr Halaqa',
      name: 'meetingNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Paste short link or code (e.g. HLQ-...)`
  String get meetingLinkOrCodeHint {
    return Intl.message(
      'Paste short link or code (e.g. HLQ-...)',
      name: 'meetingLinkOrCodeHint',
      desc: '',
      args: [],
    );
  }

  /// `Short meeting link copied`
  String get shortLinkCopied {
    return Intl.message(
      'Short meeting link copied',
      name: 'shortLinkCopied',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid meeting link or code`
  String get invalidMeetingLink {
    return Intl.message(
      'Enter a valid meeting link or code',
      name: 'invalidMeetingLink',
      desc: '',
      args: [],
    );
  }

  /// `History`
  String get meetingHistoryTab {
    return Intl.message(
      'History',
      name: 'meetingHistoryTab',
      desc: '',
      args: [],
    );
  }

  /// `Schedule`
  String get meetingScheduleTab {
    return Intl.message(
      'Schedule',
      name: 'meetingScheduleTab',
      desc: '',
      args: [],
    );
  }

  /// `No meetings yet`
  String get noMeetingHistory {
    return Intl.message(
      'No meetings yet',
      name: 'noMeetingHistory',
      desc: '',
      args: [],
    );
  }

  /// `Meetings you create or join will appear here`
  String get noMeetingHistorySubtitle {
    return Intl.message(
      'Meetings you create or join will appear here',
      name: 'noMeetingHistorySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `No scheduled meetings`
  String get noScheduledMeetings {
    return Intl.message(
      'No scheduled meetings',
      name: 'noScheduledMeetings',
      desc: '',
      args: [],
    );
  }

  /// `Add a weekly, monthly, or yearly schedule`
  String get noScheduledMeetingsSubtitle {
    return Intl.message(
      'Add a weekly, monthly, or yearly schedule',
      name: 'noScheduledMeetingsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Add Schedule`
  String get addScheduleAction {
    return Intl.message(
      'Add Schedule',
      name: 'addScheduleAction',
      desc: '',
      args: [],
    );
  }

  /// `Rejoin`
  String get rejoinAction {
    return Intl.message(
      'Rejoin',
      name: 'rejoinAction',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get startNowAction {
    return Intl.message(
      'Start',
      name: 'startNowAction',
      desc: '',
      args: [],
    );
  }

  /// `Copy Link`
  String get copyLinkAction {
    return Intl.message(
      'Copy Link',
      name: 'copyLinkAction',
      desc: '',
      args: [],
    );
  }

  /// `Host`
  String get hostBadge {
    return Intl.message(
      'Host',
      name: 'hostBadge',
      desc: '',
      args: [],
    );
  }

  /// `Joined`
  String get guestBadge {
    return Intl.message(
      'Joined',
      name: 'guestBadge',
      desc: '',
      args: [],
    );
  }

  /// `Weekly`
  String get recurrenceWeekly {
    return Intl.message(
      'Weekly',
      name: 'recurrenceWeekly',
      desc: '',
      args: [],
    );
  }

  /// `Monthly`
  String get recurrenceMonthly {
    return Intl.message(
      'Monthly',
      name: 'recurrenceMonthly',
      desc: '',
      args: [],
    );
  }

  /// `Specific Dates`
  String get recurrenceYearlyDates {
    return Intl.message(
      'Specific Dates',
      name: 'recurrenceYearlyDates',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get pickTimeLabel {
    return Intl.message(
      'Time',
      name: 'pickTimeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Select weekdays`
  String get selectWeekdaysLabel {
    return Intl.message(
      'Select weekdays',
      name: 'selectWeekdaysLabel',
      desc: '',
      args: [],
    );
  }

  /// `Select days of month`
  String get selectMonthDaysLabel {
    return Intl.message(
      'Select days of month',
      name: 'selectMonthDaysLabel',
      desc: '',
      args: [],
    );
  }

  /// `Select dates in the year`
  String get selectYearDatesLabel {
    return Intl.message(
      'Select dates in the year',
      name: 'selectYearDatesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Add Date`
  String get addDateAction {
    return Intl.message(
      'Add Date',
      name: 'addDateAction',
      desc: '',
      args: [],
    );
  }

  /// `Your name`
  String get enterDisplayNameHint {
    return Intl.message(
      'Your name',
      name: 'enterDisplayNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Join Now`
  String get joinRoomAction {
    return Intl.message(
      'Join Now',
      name: 'joinRoomAction',
      desc: '',
      args: [],
    );
  }

  /// `Microphone`
  String get micLabel {
    return Intl.message(
      'Microphone',
      name: 'micLabel',
      desc: '',
      args: [],
    );
  }

  /// `Camera`
  String get cameraLabel {
    return Intl.message(
      'Camera',
      name: 'cameraLabel',
      desc: '',
      args: [],
    );
  }

  /// `Mushaf & Tasmee`
  String get mushafTasmeeAction {
    return Intl.message(
      'Mushaf & Tasmee',
      name: 'mushafTasmeeAction',
      desc: '',
      args: [],
    );
  }

  /// `Close Mushaf`
  String get closeMushafAction {
    return Intl.message(
      'Close Mushaf',
      name: 'closeMushafAction',
      desc: '',
      args: [],
    );
  }

  /// `Save Schedule`
  String get saveScheduleAction {
    return Intl.message(
      'Save Schedule',
      name: 'saveScheduleAction',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a name and select at least one day/date`
  String get scheduleValidationError {
    return Intl.message(
      'Please enter a name and select at least one day/date',
      name: 'scheduleValidationError',
      desc: '',
      args: [],
    );
  }

  /// `Teacher Quran Tools`
  String get teacherToolsTitle {
    return Intl.message(
      'Teacher Quran Tools',
      name: 'teacherToolsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose the tool for this live session`
  String get teacherToolsSubtitle {
    return Intl.message(
      'Choose the tool for this live session',
      name: 'teacherToolsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Student Recitation & Notes`
  String get teacherRecitationTool {
    return Intl.message(
      'Student Recitation & Notes',
      name: 'teacherRecitationTool',
      desc: '',
      args: [],
    );
  }

  /// `Track live Tasmee' and save notes in students' Mushaf`
  String get teacherRecitationToolDesc {
    return Intl.message(
      'Track live Tasmee\' and save notes in students\' Mushaf',
      name: 'teacherRecitationToolDesc',
      desc: '',
      args: [],
    );
  }

  /// `Interactive Mushaf Board`
  String get interactiveMushafTool {
    return Intl.message(
      'Interactive Mushaf Board',
      name: 'interactiveMushafTool',
      desc: '',
      args: [],
    );
  }

  /// `Pen, highlighter, eraser & page turns synced to all students`
  String get interactiveMushafToolDesc {
    return Intl.message(
      'Pen, highlighter, eraser & page turns synced to all students',
      name: 'interactiveMushafToolDesc',
      desc: '',
      args: [],
    );
  }

  /// `Student`
  String get selectStudentLabel {
    return Intl.message(
      'Student',
      name: 'selectStudentLabel',
      desc: '',
      args: [],
    );
  }

  /// `No students joined yet — you can practice locally`
  String get noStudentsYet {
    return Intl.message(
      'No students joined yet — you can practice locally',
      name: 'noStudentsYet',
      desc: '',
      args: [],
    );
  }

  /// `Pen`
  String get penToolLabel {
    return Intl.message(
      'Pen',
      name: 'penToolLabel',
      desc: '',
      args: [],
    );
  }

  /// `Highlight`
  String get highlighterToolLabel {
    return Intl.message(
      'Highlight',
      name: 'highlighterToolLabel',
      desc: '',
      args: [],
    );
  }

  /// `Eraser`
  String get eraserToolLabel {
    return Intl.message(
      'Eraser',
      name: 'eraserToolLabel',
      desc: '',
      args: [],
    );
  }

  /// `Undo`
  String get undoAction {
    return Intl.message(
      'Undo',
      name: 'undoAction',
      desc: '',
      args: [],
    );
  }

  /// `Clear`
  String get clearPageAction {
    return Intl.message(
      'Clear',
      name: 'clearPageAction',
      desc: '',
      args: [],
    );
  }

  /// `Fullscreen`
  String get fullscreenAction {
    return Intl.message(
      'Fullscreen',
      name: 'fullscreenAction',
      desc: '',
      args: [],
    );
  }

  /// `Myself (Local)`
  String get selfPracticeLabel {
    return Intl.message(
      'Myself (Local)',
      name: 'selfPracticeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Bookmark synced to student`
  String get studentNoteSent {
    return Intl.message(
      'Bookmark synced to student',
      name: 'studentNoteSent',
      desc: '',
      args: [],
    );
  }

  /// `Share Interactive PDF`
  String get sharePdfTool {
    return Intl.message(
      'Share Interactive PDF',
      name: 'sharePdfTool',
      desc: '',
      args: [],
    );
  }

  /// `Pick a PDF file to draw, highlight & sync live with students`
  String get sharePdfToolDesc {
    return Intl.message(
      'Pick a PDF file to draw, highlight & sync live with students',
      name: 'sharePdfToolDesc',
      desc: '',
      args: [],
    );
  }

  /// `Saved PDFs`
  String get savedPdfsLibraryTitle {
    return Intl.message(
      'Saved PDFs',
      name: 'savedPdfsLibraryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Open shared PDFs offline anytime`
  String get savedPdfsLibrarySubtitle {
    return Intl.message(
      'Open shared PDFs offline anytime',
      name: 'savedPdfsLibrarySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `No saved PDFs yet`
  String get noSavedPdfsYet {
    return Intl.message(
      'No saved PDFs yet',
      name: 'noSavedPdfsYet',
      desc: '',
      args: [],
    );
  }

  /// `PDFs shared by your teacher will be saved here automatically`
  String get noSavedPdfsSubtitle {
    return Intl.message(
      'PDFs shared by your teacher will be saved here automatically',
      name: 'noSavedPdfsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Save Annotations`
  String get saveAnnotationsAction {
    return Intl.message(
      'Save Annotations',
      name: 'saveAnnotationsAction',
      desc: '',
      args: [],
    );
  }

  /// `Annotations Saved`
  String get annotationsSavedBadge {
    return Intl.message(
      'Annotations Saved',
      name: 'annotationsSavedBadge',
      desc: '',
      args: [],
    );
  }

  /// `Teacher annotations saved to this PDF`
  String get annotationsSavedMessage {
    return Intl.message(
      'Teacher annotations saved to this PDF',
      name: 'annotationsSavedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Saved annotations removed`
  String get annotationsRemovedMessage {
    return Intl.message(
      'Saved annotations removed',
      name: 'annotationsRemovedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Receiving PDF...`
  String get receivingPdfLabel {
    return Intl.message(
      'Receiving PDF...',
      name: 'receivingPdfLabel',
      desc: '',
      args: [],
    );
  }

  /// `Opened from local cache`
  String get pdfCachedMessage {
    return Intl.message(
      'Opened from local cache',
      name: 'pdfCachedMessage',
      desc: '',
      args: [],
    );
  }

  /// `PDF saved locally for offline access`
  String get pdfSavedLocallyMessage {
    return Intl.message(
      'PDF saved locally for offline access',
      name: 'pdfSavedLocallyMessage',
      desc: '',
      args: [],
    );
  }

  /// `Delete this PDF from your library?`
  String get deletePdfConfirm {
    return Intl.message(
      'Delete this PDF from your library?',
      name: 'deletePdfConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get openPdfAction {
    return Intl.message(
      'Open',
      name: 'openPdfAction',
      desc: '',
      args: [],
    );
  }

  /// `Redo`
  String get redoAction {
    return Intl.message(
      'Redo',
      name: 'redoAction',
      desc: '',
      args: [],
    );
  }

  /// `Share Interactive HTML`
  String get shareHtmlTool {
    return Intl.message(
      'Share Interactive HTML',
      name: 'shareHtmlTool',
      desc: '',
      args: [],
    );
  }

  /// `Pick or reuse an HTML page — scroll & clicks sync live both ways`
  String get shareHtmlToolDesc {
    return Intl.message(
      'Pick or reuse an HTML page — scroll & clicks sync live both ways',
      name: 'shareHtmlToolDesc',
      desc: '',
      args: [],
    );
  }

  /// `Saved Files`
  String get savedLibraryTitle {
    return Intl.message(
      'Saved Files',
      name: 'savedLibraryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Open shared PDFs and HTML pages offline anytime`
  String get savedLibrarySubtitle {
    return Intl.message(
      'Open shared PDFs and HTML pages offline anytime',
      name: 'savedLibrarySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `PDFs`
  String get savedPdfsTab {
    return Intl.message(
      'PDFs',
      name: 'savedPdfsTab',
      desc: '',
      args: [],
    );
  }

  /// `HTML Pages`
  String get savedHtmlsTab {
    return Intl.message(
      'HTML Pages',
      name: 'savedHtmlsTab',
      desc: '',
      args: [],
    );
  }

  /// `No saved HTML pages yet`
  String get noSavedHtmlsYet {
    return Intl.message(
      'No saved HTML pages yet',
      name: 'noSavedHtmlsYet',
      desc: '',
      args: [],
    );
  }

  /// `HTML pages you share or receive will appear here for instant reuse`
  String get noSavedHtmlsSubtitle {
    return Intl.message(
      'HTML pages you share or receive will appear here for instant reuse',
      name: 'noSavedHtmlsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Pick New File`
  String get pickNewFileAction {
    return Intl.message(
      'Pick New File',
      name: 'pickNewFileAction',
      desc: '',
      args: [],
    );
  }

  /// `Previously Used Files`
  String get savedFilesQuickReuseTitle {
    return Intl.message(
      'Previously Used Files',
      name: 'savedFilesQuickReuseTitle',
      desc: '',
      args: [],
    );
  }

  /// `Receiving HTML...`
  String get receivingHtmlLabel {
    return Intl.message(
      'Receiving HTML...',
      name: 'receivingHtmlLabel',
      desc: '',
      args: [],
    );
  }

  /// `Live Sync Active`
  String get coBrowsingActiveBadge {
    return Intl.message(
      'Live Sync Active',
      name: 'coBrowsingActiveBadge',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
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
