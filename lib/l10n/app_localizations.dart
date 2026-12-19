import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @themeModeTitle.
  ///
  /// In en, this message translates to:
  /// **'App mode'**
  String get themeModeTitle;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @themeColorTitle.
  ///
  /// In en, this message translates to:
  /// **'App color'**
  String get themeColorTitle;

  /// No description provided for @themeFontTitle.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get themeFontTitle;

  /// No description provided for @themeFontSample.
  ///
  /// In en, this message translates to:
  /// **'Abc 123'**
  String get themeFontSample;

  /// No description provided for @themeLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get themeLanguageTitle;

  /// No description provided for @themeLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get themeLanguageSystem;

  /// No description provided for @themeLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get themeLanguageTooltip;

  /// No description provided for @themeAmoledTitle.
  ///
  /// In en, this message translates to:
  /// **'True black (AMOLED)'**
  String get themeAmoledTitle;

  /// No description provided for @themeAmoledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pure black background in dark mode'**
  String get themeAmoledSubtitle;

  /// No description provided for @themeReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get themeReset;

  /// No description provided for @themeToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch between light and dark'**
  String get themeToggleTooltip;

  /// No description provided for @themePaletteBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get themePaletteBlue;

  /// No description provided for @themePaletteIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get themePaletteIndigo;

  /// No description provided for @themePaletteViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get themePaletteViolet;

  /// No description provided for @themePaletteRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get themePaletteRose;

  /// No description provided for @themePaletteRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get themePaletteRed;

  /// No description provided for @themePaletteOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get themePaletteOrange;

  /// No description provided for @themePaletteGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get themePaletteGold;

  /// No description provided for @themePaletteEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get themePaletteEmerald;

  /// No description provided for @themePaletteTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get themePaletteTeal;

  /// No description provided for @themePaletteOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get themePaletteOcean;

  /// No description provided for @themePaletteMocha.
  ///
  /// In en, this message translates to:
  /// **'Mocha'**
  String get themePaletteMocha;

  /// No description provided for @themePaletteSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get themePaletteSlate;

  /// No description provided for @themePaletteSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get themePaletteSky;

  /// No description provided for @themePaletteCyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get themePaletteCyan;

  /// No description provided for @themePaletteForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get themePaletteForest;

  /// No description provided for @themePaletteOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get themePaletteOlive;

  /// No description provided for @themePaletteLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get themePaletteLime;

  /// No description provided for @themePaletteAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get themePaletteAmber;

  /// No description provided for @themePaletteCrimson.
  ///
  /// In en, this message translates to:
  /// **'Crimson'**
  String get themePaletteCrimson;

  /// No description provided for @themePalettePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get themePalettePink;

  /// No description provided for @themePaletteMagenta.
  ///
  /// In en, this message translates to:
  /// **'Magenta'**
  String get themePaletteMagenta;

  /// No description provided for @themePalettePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get themePalettePurple;

  /// No description provided for @themePaletteSand.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get themePaletteSand;

  /// No description provided for @themePaletteCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get themePaletteCharcoal;

  /// No description provided for @navMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get navMain;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navSetting.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSetting;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Halaqa'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Quran recitation & study companion'**
  String get appTagline;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize appearance, typography, and language'**
  String get settingsSubtitle;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsTypographySection.
  ///
  /// In en, this message translates to:
  /// **'Typography & Language'**
  String get settingsTypographySection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search surah by name or number...'**
  String get quranSearchHint;

  /// No description provided for @quranFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All (114)'**
  String get quranFilterAll;

  /// No description provided for @quranFilterMakki.
  ///
  /// In en, this message translates to:
  /// **'Makki (89)'**
  String get quranFilterMakki;

  /// No description provided for @quranFilterMadani.
  ///
  /// In en, this message translates to:
  /// **'Madani (25)'**
  String get quranFilterMadani;

  /// No description provided for @quranMakki.
  ///
  /// In en, this message translates to:
  /// **'Makki'**
  String get quranMakki;

  /// No description provided for @quranMadani.
  ///
  /// In en, this message translates to:
  /// **'Madani'**
  String get quranMadani;

  /// No description provided for @quranAyahsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ayahs'**
  String quranAyahsCount(Object count);

  /// No description provided for @quranPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String quranPageLabel(Object page);

  /// No description provided for @quranJuzLabel.
  ///
  /// In en, this message translates to:
  /// **'Juz {juz}'**
  String quranJuzLabel(Object juz);

  /// No description provided for @quranNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching surah found'**
  String get quranNoResults;

  /// No description provided for @quranTabSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get quranTabSurahs;

  /// No description provided for @quranTabJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get quranTabJuz;

  /// No description provided for @quranTabQuarters.
  ///
  /// In en, this message translates to:
  /// **'Quarters'**
  String get quranTabQuarters;

  /// No description provided for @quranHizbLabel.
  ///
  /// In en, this message translates to:
  /// **'Hizb {hizb}'**
  String quranHizbLabel(Object hizb);

  /// No description provided for @quranQuarter1.
  ///
  /// In en, this message translates to:
  /// **'1/4 Hizb {hizb}'**
  String quranQuarter1(Object hizb);

  /// No description provided for @quranQuarter2.
  ///
  /// In en, this message translates to:
  /// **'1/2 Hizb {hizb}'**
  String quranQuarter2(Object hizb);

  /// No description provided for @quranQuarter3.
  ///
  /// In en, this message translates to:
  /// **'3/4 Hizb {hizb}'**
  String quranQuarter3(Object hizb);

  /// No description provided for @surahName.
  ///
  /// In en, this message translates to:
  /// **'Surah {name}'**
  String surahName(String name);

  /// No description provided for @ayahNumber.
  ///
  /// In en, this message translates to:
  /// **'Ayah {number}'**
  String ayahNumber(int number);

  /// No description provided for @tafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafsir;

  /// No description provided for @copyAyah.
  ///
  /// In en, this message translates to:
  /// **'Copy Ayah'**
  String get copyAyah;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'back'**
  String get back;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get addToFavorites;

  /// No description provided for @recitation.
  ///
  /// In en, this message translates to:
  /// **'recitation'**
  String get recitation;

  /// No description provided for @pauseHoldSettings.
  ///
  /// In en, this message translates to:
  /// **'Pause (hold for settings)'**
  String get pauseHoldSettings;

  /// No description provided for @resumeHoldSettings.
  ///
  /// In en, this message translates to:
  /// **'Resume (hold for settings)'**
  String get resumeHoldSettings;

  /// No description provided for @playRecitation.
  ///
  /// In en, this message translates to:
  /// **'Play Recitation'**
  String get playRecitation;

  /// No description provided for @selectReciter.
  ///
  /// In en, this message translates to:
  /// **'Select Reciter'**
  String get selectReciter;

  /// No description provided for @stopRecitation.
  ///
  /// In en, this message translates to:
  /// **'Stop Recitation'**
  String get stopRecitation;

  /// No description provided for @tafsirAndTranslation.
  ///
  /// In en, this message translates to:
  /// **'Tafsir & Translation'**
  String get tafsirAndTranslation;

  /// No description provided for @tadabburAndAction.
  ///
  /// In en, this message translates to:
  /// **'Tadabbur & Action'**
  String get tadabburAndAction;

  /// No description provided for @arabicTafsir.
  ///
  /// In en, this message translates to:
  /// **'Arabic Tafsir'**
  String get arabicTafsir;

  /// No description provided for @englishTafsir.
  ///
  /// In en, this message translates to:
  /// **'English Tafsir'**
  String get englishTafsir;

  /// No description provided for @englishTranslation.
  ///
  /// In en, this message translates to:
  /// **'English Translation'**
  String get englishTranslation;

  /// No description provided for @arabicTafsirTab.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get arabicTafsirTab;

  /// No description provided for @translationTab.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translationTab;

  /// No description provided for @englishTafsirTab.
  ///
  /// In en, this message translates to:
  /// **'EN Tafsir'**
  String get englishTafsirTab;

  /// No description provided for @previousAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous Ayah'**
  String get previousAyah;

  /// No description provided for @nextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next Ayah'**
  String get nextAyah;

  /// No description provided for @playAyah.
  ///
  /// In en, this message translates to:
  /// **'Play Ayah'**
  String get playAyah;

  /// No description provided for @copyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyAction;

  /// No description provided for @copiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedMessage;

  /// No description provided for @tadabburPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Tadabbur & Action • Page {page}'**
  String tadabburPageTitle(int page);

  /// No description provided for @tadabburTabStops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get tadabburTabStops;

  /// No description provided for @tadabburTabGuidance.
  ///
  /// In en, this message translates to:
  /// **'Guidance'**
  String get tadabburTabGuidance;

  /// No description provided for @tadabburTabWorks.
  ///
  /// In en, this message translates to:
  /// **'Works'**
  String get tadabburTabWorks;

  /// No description provided for @tadabburTabMeanings.
  ///
  /// In en, this message translates to:
  /// **'Meanings'**
  String get tadabburTabMeanings;

  /// No description provided for @tadabburAyahOnly.
  ///
  /// In en, this message translates to:
  /// **'Ayah {ayah} Only'**
  String tadabburAyahOnly(int ayah);

  /// No description provided for @tadabburFullPage.
  ///
  /// In en, this message translates to:
  /// **'Full Page Tadabbur'**
  String get tadabburFullPage;

  /// No description provided for @tadabburEmptySection.
  ///
  /// In en, this message translates to:
  /// **'No tadabbur entries in this section'**
  String get tadabburEmptySection;

  /// No description provided for @playbackSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recitation Playback'**
  String get playbackSettingsTitle;

  /// No description provided for @playbackSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose reciter, range or custom values'**
  String get playbackSettingsSubtitle;

  /// No description provided for @stopAction.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopAction;

  /// No description provided for @recitationRange.
  ///
  /// In en, this message translates to:
  /// **'Recitation Range'**
  String get recitationRange;

  /// No description provided for @presetAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get presetAyah;

  /// No description provided for @presetPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get presetPage;

  /// No description provided for @presetSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get presetSurah;

  /// No description provided for @rangeFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get rangeFrom;

  /// No description provided for @rangeTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get rangeTo;

  /// No description provided for @verseRepeat.
  ///
  /// In en, this message translates to:
  /// **'Verse Repeat'**
  String get verseRepeat;

  /// No description provided for @rangeRepeat.
  ///
  /// In en, this message translates to:
  /// **'Range Repeat'**
  String get rangeRepeat;

  /// No description provided for @pauseBetweenAyahs.
  ///
  /// In en, this message translates to:
  /// **'Pause Between Ayahs'**
  String get pauseBetweenAyahs;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep Timer'**
  String get sleepTimer;

  /// No description provided for @noneOption.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneOption;

  /// No description provided for @offOption.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offOption;

  /// No description provided for @startRecitationNow.
  ///
  /// In en, this message translates to:
  /// **'Start Recitation'**
  String get startRecitationNow;

  /// No description provided for @customValue.
  ///
  /// In en, this message translates to:
  /// **'Custom value'**
  String get customValue;

  /// No description provided for @exampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. {example}'**
  String exampleHint(String example);

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @applyAction.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyAction;

  /// No description provided for @goAction.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get goAction;

  /// No description provided for @searchSurahHint.
  ///
  /// In en, this message translates to:
  /// **'Search surah...'**
  String get searchSurahHint;

  /// No description provided for @selectAyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Ayah'**
  String get selectAyahTitle;

  /// No description provided for @enterAyahRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter ayah ({min} - {max})'**
  String enterAyahRangeHint(int min, int max);

  /// No description provided for @pauseSecondsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause (seconds)'**
  String get pauseSecondsTitle;

  /// No description provided for @sleepTimerMinTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Timer (min)'**
  String get sleepTimerMinTitle;

  /// No description provided for @goToPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPageTitle;

  /// No description provided for @mushafAndAudioSection.
  ///
  /// In en, this message translates to:
  /// **'Mushaf & Audio'**
  String get mushafAndAudioSection;

  /// No description provided for @tajweedColoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Tajweed Coloring'**
  String get tajweedColoringTitle;

  /// No description provided for @tajweedColoringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Highlight Quran verses with Tajweed colors'**
  String get tajweedColoringSubtitle;

  /// No description provided for @manageAudioDownloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Audio Downloads'**
  String get manageAudioDownloadsTitle;

  /// No description provided for @audioDownloadsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download surahs or full Quran for offline listening'**
  String get audioDownloadsSubtitle;

  /// No description provided for @downloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading: {name} ({percent}%)'**
  String downloadingProgress(String name, String percent);

  /// No description provided for @pausedReciter.
  ///
  /// In en, this message translates to:
  /// **'Paused: {name}'**
  String pausedReciter(String name);

  /// No description provided for @pauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseAction;

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeAction;

  /// No description provided for @recitationAudioDownloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recitation Audio Downloads'**
  String get recitationAudioDownloadsTitle;

  /// No description provided for @searchReciterHint.
  ///
  /// In en, this message translates to:
  /// **'Search reciter...'**
  String get searchReciterHint;

  /// No description provided for @reciterAyahsProgress.
  ///
  /// In en, this message translates to:
  /// **'{type} • {downloaded} / {total} ayahs'**
  String reciterAyahsProgress(String type, int downloaded, int total);

  /// No description provided for @downloadFullQuran.
  ///
  /// In en, this message translates to:
  /// **'Download Full Quran'**
  String get downloadFullQuran;

  /// No description provided for @deleteAllAction.
  ///
  /// In en, this message translates to:
  /// **'Delete All'**
  String get deleteAllAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @downloadSurahAction.
  ///
  /// In en, this message translates to:
  /// **'Download Surah'**
  String get downloadSurahAction;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteAllReciter.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloaded audio for this reciter?'**
  String get confirmDeleteAllReciter;

  /// No description provided for @ayahProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{downloaded} / {total} ayahs'**
  String ayahProgressCount(int downloaded, int total);

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get notesTitle;

  /// No description provided for @addNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Add Bookmark'**
  String get addNoteAction;

  /// No description provided for @viewEditNoteAction.
  ///
  /// In en, this message translates to:
  /// **'View / Edit Bookmark'**
  String get viewEditNoteAction;

  /// No description provided for @noteContentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note for this bookmark (optional)...'**
  String get noteContentHint;

  /// No description provided for @noteHighlightColor.
  ///
  /// In en, this message translates to:
  /// **'Highlight Color'**
  String get noteHighlightColor;

  /// No description provided for @saveNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Save Bookmark'**
  String get saveNoteAction;

  /// No description provided for @updateNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Update Bookmark'**
  String get updateNoteAction;

  /// No description provided for @noteSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Bookmark saved'**
  String get noteSavedMessage;

  /// No description provided for @noteUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Bookmark updated'**
  String get noteUpdatedMessage;

  /// No description provided for @noteDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Bookmark deleted'**
  String get noteDeletedMessage;

  /// No description provided for @noNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks added yet'**
  String get noNotesYet;

  /// No description provided for @noNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Long-press any ayah while reading to add a bookmark'**
  String get noNotesSubtitle;

  /// No description provided for @confirmDeleteAllNotes.
  ///
  /// In en, this message translates to:
  /// **'Delete all saved bookmarks?'**
  String get confirmDeleteAllNotes;

  /// No description provided for @openInMushaf.
  ///
  /// In en, this message translates to:
  /// **'Open in Mushaf'**
  String get openInMushaf;

  /// No description provided for @quranKareemTitle.
  ///
  /// In en, this message translates to:
  /// **'Holy Quran'**
  String get quranKareemTitle;

  /// No description provided for @searchAyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Ayah'**
  String get searchAyahTitle;

  /// No description provided for @searchAyahHint.
  ///
  /// In en, this message translates to:
  /// **'Search by ayah text or translation...'**
  String get searchAyahHint;

  /// No description provided for @voiceSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Voice Search'**
  String get voiceSearchAction;

  /// No description provided for @voiceSearchListening.
  ///
  /// In en, this message translates to:
  /// **'Listening... Recite any ayah'**
  String get voiceSearchListening;

  /// No description provided for @voiceSearchPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing voice search model...'**
  String get voiceSearchPreparing;

  /// No description provided for @voiceSearchError.
  ///
  /// In en, this message translates to:
  /// **'Could not recognize recitation or microphone unavailable'**
  String get voiceSearchError;

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String searchResultsCount(int count);

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching ayahs found'**
  String get noSearchResults;

  /// No description provided for @startTypingToSearch.
  ///
  /// In en, this message translates to:
  /// **'Type any word from the Quran or tap the mic to search by voice'**
  String get startTypingToSearch;

  /// No description provided for @hideWordsAction.
  ///
  /// In en, this message translates to:
  /// **'Hide Words'**
  String get hideWordsAction;

  /// No description provided for @showWordsAction.
  ///
  /// In en, this message translates to:
  /// **'Show Words'**
  String get showWordsAction;

  /// No description provided for @tajweedCheckEnabled.
  ///
  /// In en, this message translates to:
  /// **'Tajweed On'**
  String get tajweedCheckEnabled;

  /// No description provided for @tajweedCheckDisabled.
  ///
  /// In en, this message translates to:
  /// **'Tajweed Off'**
  String get tajweedCheckDisabled;

  /// No description provided for @tasmeePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing Tasmee...'**
  String get tasmeePreparing;

  /// No description provided for @tasmeeListening.
  ///
  /// In en, this message translates to:
  /// **'Recite now...'**
  String get tasmeeListening;

  /// No description provided for @tasmeeConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasmee Setup'**
  String get tasmeeConfigTitle;

  /// No description provided for @tasmeeConfigSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the range and recitation mode'**
  String get tasmeeConfigSubtitle;

  /// No description provided for @startTasmeeNow.
  ///
  /// In en, this message translates to:
  /// **'Start Tasmee'**
  String get startTasmeeNow;

  /// No description provided for @hideWordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide words until you recite them'**
  String get hideWordsSubtitle;

  /// No description provided for @tajweedCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Madd, Ghunnah, Qalqalah & Tashkeel'**
  String get tajweedCheckSubtitle;

  /// No description provided for @tasmeeReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasmee Report'**
  String get tasmeeReportTitle;

  /// No description provided for @tasmeeAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get tasmeeAccuracy;

  /// No description provided for @tasmeeDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get tasmeeDuration;

  /// No description provided for @tasmeeCorrectWords.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get tasmeeCorrectWords;

  /// No description provided for @tasmeeTajweedWarnings.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get tasmeeTajweedWarnings;

  /// No description provided for @tasmeeMissedWords.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get tasmeeMissedWords;

  /// No description provided for @tasmeeMistakesSection.
  ///
  /// In en, this message translates to:
  /// **'Observations'**
  String get tasmeeMistakesSection;

  /// No description provided for @tasmeeNoMistakes.
  ///
  /// In en, this message translates to:
  /// **'Excellent! No mistakes recorded in this session.'**
  String get tasmeeNoMistakes;

  /// No description provided for @tasmeeSkippedWordLabel.
  ///
  /// In en, this message translates to:
  /// **'Skipped / Unmatched'**
  String get tasmeeSkippedWordLabel;

  /// No description provided for @tasmeeRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Recite Again'**
  String get tasmeeRetryAction;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @savedErrorsTab.
  ///
  /// In en, this message translates to:
  /// **'Saved Errors'**
  String get savedErrorsTab;

  /// No description provided for @wordErrorDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Word Observation'**
  String get wordErrorDialogTitle;

  /// No description provided for @saveErrorAction.
  ///
  /// In en, this message translates to:
  /// **'Save Error'**
  String get saveErrorAction;

  /// No description provided for @saveAllErrorsAction.
  ///
  /// In en, this message translates to:
  /// **'Save All Errors'**
  String get saveAllErrorsAction;

  /// No description provided for @errorSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Error saved'**
  String get errorSavedMessage;

  /// No description provided for @allErrorsSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'All errors saved'**
  String get allErrorsSavedMessage;

  /// No description provided for @errorDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Error removed'**
  String get errorDeletedMessage;

  /// No description provided for @noSavedErrorsYet.
  ///
  /// In en, this message translates to:
  /// **'No saved errors yet'**
  String get noSavedErrorsYet;

  /// No description provided for @noSavedErrorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap any highlighted word during Tasmee or save from the report'**
  String get noSavedErrorsSubtitle;

  /// No description provided for @confirmDeleteAllErrors.
  ///
  /// In en, this message translates to:
  /// **'Delete all saved errors?'**
  String get confirmDeleteAllErrors;

  /// No description provided for @yourRecitationLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Recitation'**
  String get yourRecitationLabel;

  /// No description provided for @correctPronunciationLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct Pronunciation'**
  String get correctPronunciationLabel;

  /// No description provided for @errorDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Error Details'**
  String get errorDetailsLabel;

  /// No description provided for @notRecitedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not recited'**
  String get notRecitedLabel;

  /// No description provided for @skippedWordDetails.
  ///
  /// In en, this message translates to:
  /// **'This word was skipped or not clearly recognized during recitation.'**
  String get skippedWordDetails;

  /// No description provided for @meetingHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran Meetings'**
  String get meetingHubTitle;

  /// No description provided for @meetingHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start an instant session or join with a short link'**
  String get meetingHubSubtitle;

  /// No description provided for @createMeetingAction.
  ///
  /// In en, this message translates to:
  /// **'New Meeting'**
  String get createMeetingAction;

  /// No description provided for @joinMeetingAction.
  ///
  /// In en, this message translates to:
  /// **'Join Meeting'**
  String get joinMeetingAction;

  /// No description provided for @meetingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Meeting Name'**
  String get meetingNameLabel;

  /// No description provided for @meetingNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fajr Halaqa'**
  String get meetingNameHint;

  /// No description provided for @meetingLinkOrCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste short link or code (e.g. HLQ-...)'**
  String get meetingLinkOrCodeHint;

  /// No description provided for @shortLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Short meeting link copied'**
  String get shortLinkCopied;

  /// No description provided for @invalidMeetingLink.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid meeting link or code'**
  String get invalidMeetingLink;

  /// No description provided for @meetingHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get meetingHistoryTab;

  /// No description provided for @meetingScheduleTab.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get meetingScheduleTab;

  /// No description provided for @noMeetingHistory.
  ///
  /// In en, this message translates to:
  /// **'No meetings yet'**
  String get noMeetingHistory;

  /// No description provided for @noMeetingHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meetings you create or join will appear here'**
  String get noMeetingHistorySubtitle;

  /// No description provided for @noScheduledMeetings.
  ///
  /// In en, this message translates to:
  /// **'No scheduled meetings'**
  String get noScheduledMeetings;

  /// No description provided for @noScheduledMeetingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a weekly, monthly, or yearly schedule'**
  String get noScheduledMeetingsSubtitle;

  /// No description provided for @addScheduleAction.
  ///
  /// In en, this message translates to:
  /// **'Add Schedule'**
  String get addScheduleAction;

  /// No description provided for @rejoinAction.
  ///
  /// In en, this message translates to:
  /// **'Rejoin'**
  String get rejoinAction;

  /// No description provided for @startNowAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startNowAction;

  /// No description provided for @copyLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLinkAction;

  /// No description provided for @hostBadge.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get hostBadge;

  /// No description provided for @guestBadge.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get guestBadge;

  /// No description provided for @recurrenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurrenceWeekly;

  /// No description provided for @recurrenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurrenceMonthly;

  /// No description provided for @recurrenceYearlyDates.
  ///
  /// In en, this message translates to:
  /// **'Specific Dates'**
  String get recurrenceYearlyDates;

  /// No description provided for @pickTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get pickTimeLabel;

  /// No description provided for @selectWeekdaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Select weekdays'**
  String get selectWeekdaysLabel;

  /// No description provided for @selectMonthDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Select days of month'**
  String get selectMonthDaysLabel;

  /// No description provided for @selectYearDatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Select dates in the year'**
  String get selectYearDatesLabel;

  /// No description provided for @addDateAction.
  ///
  /// In en, this message translates to:
  /// **'Add Date'**
  String get addDateAction;

  /// No description provided for @enterDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get enterDisplayNameHint;

  /// No description provided for @joinRoomAction.
  ///
  /// In en, this message translates to:
  /// **'Join Now'**
  String get joinRoomAction;

  /// No description provided for @micLabel.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get micLabel;

  /// No description provided for @cameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraLabel;

  /// No description provided for @mushafTasmeeAction.
  ///
  /// In en, this message translates to:
  /// **'Mushaf & Tasmee'**
  String get mushafTasmeeAction;

  /// No description provided for @closeMushafAction.
  ///
  /// In en, this message translates to:
  /// **'Close Mushaf'**
  String get closeMushafAction;

  /// No description provided for @saveScheduleAction.
  ///
  /// In en, this message translates to:
  /// **'Save Schedule'**
  String get saveScheduleAction;

  /// No description provided for @scheduleValidationError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name and select at least one day/date'**
  String get scheduleValidationError;

  /// No description provided for @teacherToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher Quran Tools'**
  String get teacherToolsTitle;

  /// No description provided for @teacherToolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the tool for this live session'**
  String get teacherToolsSubtitle;

  /// No description provided for @teacherRecitationTool.
  ///
  /// In en, this message translates to:
  /// **'Student Recitation & Notes'**
  String get teacherRecitationTool;

  /// No description provided for @teacherRecitationToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Track live Tasmee\' and save notes in students\' Mushaf'**
  String get teacherRecitationToolDesc;

  /// No description provided for @interactiveMushafTool.
  ///
  /// In en, this message translates to:
  /// **'Interactive Mushaf Board'**
  String get interactiveMushafTool;

  /// No description provided for @interactiveMushafToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Pen, highlighter, eraser & page turns synced to all students'**
  String get interactiveMushafToolDesc;

  /// No description provided for @selectStudentLabel.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get selectStudentLabel;

  /// No description provided for @noStudentsYet.
  ///
  /// In en, this message translates to:
  /// **'No students joined yet — you can practice locally'**
  String get noStudentsYet;

  /// No description provided for @penToolLabel.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get penToolLabel;

  /// No description provided for @highlighterToolLabel.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get highlighterToolLabel;

  /// No description provided for @eraserToolLabel.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get eraserToolLabel;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @clearPageAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearPageAction;

  /// No description provided for @fullscreenAction.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get fullscreenAction;

  /// No description provided for @selfPracticeLabel.
  ///
  /// In en, this message translates to:
  /// **'Myself (Local)'**
  String get selfPracticeLabel;

  /// No description provided for @studentNoteSent.
  ///
  /// In en, this message translates to:
  /// **'Bookmark synced to student'**
  String get studentNoteSent;

  /// No description provided for @sharePdfTool.
  ///
  /// In en, this message translates to:
  /// **'Share Interactive PDF'**
  String get sharePdfTool;

  /// No description provided for @sharePdfToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick a PDF file to draw, highlight & sync live with students'**
  String get sharePdfToolDesc;

  /// No description provided for @savedPdfsLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved PDFs'**
  String get savedPdfsLibraryTitle;

  /// No description provided for @savedPdfsLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open shared PDFs offline anytime'**
  String get savedPdfsLibrarySubtitle;

  /// No description provided for @noSavedPdfsYet.
  ///
  /// In en, this message translates to:
  /// **'No saved PDFs yet'**
  String get noSavedPdfsYet;

  /// No description provided for @noSavedPdfsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PDFs shared by your teacher will be saved here automatically'**
  String get noSavedPdfsSubtitle;

  /// No description provided for @saveAnnotationsAction.
  ///
  /// In en, this message translates to:
  /// **'Save Annotations'**
  String get saveAnnotationsAction;

  /// No description provided for @annotationsSavedBadge.
  ///
  /// In en, this message translates to:
  /// **'Annotations Saved'**
  String get annotationsSavedBadge;

  /// No description provided for @annotationsSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Teacher annotations saved to this PDF'**
  String get annotationsSavedMessage;

  /// No description provided for @annotationsRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved annotations removed'**
  String get annotationsRemovedMessage;

  /// No description provided for @receivingPdfLabel.
  ///
  /// In en, this message translates to:
  /// **'Receiving PDF...'**
  String get receivingPdfLabel;

  /// No description provided for @pdfCachedMessage.
  ///
  /// In en, this message translates to:
  /// **'Opened from local cache'**
  String get pdfCachedMessage;

  /// No description provided for @pdfSavedLocallyMessage.
  ///
  /// In en, this message translates to:
  /// **'PDF saved locally for offline access'**
  String get pdfSavedLocallyMessage;

  /// No description provided for @deletePdfConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this PDF from your library?'**
  String get deletePdfConfirm;

  /// No description provided for @openPdfAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openPdfAction;

  /// No description provided for @redoAction.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redoAction;

  /// No description provided for @shareHtmlTool.
  ///
  /// In en, this message translates to:
  /// **'Share Interactive HTML'**
  String get shareHtmlTool;

  /// No description provided for @shareHtmlToolDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick or reuse an HTML page — scroll & clicks sync live both ways'**
  String get shareHtmlToolDesc;

  /// No description provided for @savedLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Files'**
  String get savedLibraryTitle;

  /// No description provided for @savedLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open shared PDFs and HTML pages offline anytime'**
  String get savedLibrarySubtitle;

  /// No description provided for @savedPdfsTab.
  ///
  /// In en, this message translates to:
  /// **'PDFs'**
  String get savedPdfsTab;

  /// No description provided for @savedHtmlsTab.
  ///
  /// In en, this message translates to:
  /// **'HTML Pages'**
  String get savedHtmlsTab;

  /// No description provided for @noSavedHtmlsYet.
  ///
  /// In en, this message translates to:
  /// **'No saved HTML pages yet'**
  String get noSavedHtmlsYet;

  /// No description provided for @noSavedHtmlsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HTML pages you share or receive will appear here for instant reuse'**
  String get noSavedHtmlsSubtitle;

  /// No description provided for @pickNewFileAction.
  ///
  /// In en, this message translates to:
  /// **'Pick New File'**
  String get pickNewFileAction;

  /// No description provided for @savedFilesQuickReuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Previously Used Files'**
  String get savedFilesQuickReuseTitle;

  /// No description provided for @receivingHtmlLabel.
  ///
  /// In en, this message translates to:
  /// **'Receiving HTML...'**
  String get receivingHtmlLabel;

  /// No description provided for @coBrowsingActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Live Sync Active'**
  String get coBrowsingActiveBadge;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
