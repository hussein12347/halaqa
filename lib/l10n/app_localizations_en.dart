// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get themeModeTitle => 'App mode';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeColorTitle => 'App color';

  @override
  String get themeFontTitle => 'Font';

  @override
  String get themeFontSample => 'Abc 123';

  @override
  String get themeLanguageTitle => 'Language';

  @override
  String get themeLanguageSystem => 'System language';

  @override
  String get themeLanguageTooltip => 'Change language';

  @override
  String get themeAmoledTitle => 'True black (AMOLED)';

  @override
  String get themeAmoledSubtitle => 'Pure black background in dark mode';

  @override
  String get themeReset => 'Reset to default';

  @override
  String get themeToggleTooltip => 'Switch between light and dark';

  @override
  String get themePaletteBlue => 'Blue';

  @override
  String get themePaletteIndigo => 'Indigo';

  @override
  String get themePaletteViolet => 'Violet';

  @override
  String get themePaletteRose => 'Rose';

  @override
  String get themePaletteRed => 'Red';

  @override
  String get themePaletteOrange => 'Orange';

  @override
  String get themePaletteGold => 'Gold';

  @override
  String get themePaletteEmerald => 'Emerald';

  @override
  String get themePaletteTeal => 'Teal';

  @override
  String get themePaletteOcean => 'Ocean';

  @override
  String get themePaletteMocha => 'Mocha';

  @override
  String get themePaletteSlate => 'Slate';

  @override
  String get themePaletteSky => 'Sky';

  @override
  String get themePaletteCyan => 'Cyan';

  @override
  String get themePaletteForest => 'Forest';

  @override
  String get themePaletteOlive => 'Olive';

  @override
  String get themePaletteLime => 'Lime';

  @override
  String get themePaletteAmber => 'Amber';

  @override
  String get themePaletteCrimson => 'Crimson';

  @override
  String get themePalettePink => 'Pink';

  @override
  String get themePaletteMagenta => 'Magenta';

  @override
  String get themePalettePurple => 'Purple';

  @override
  String get themePaletteSand => 'Sand';

  @override
  String get themePaletteCharcoal => 'Charcoal';

  @override
  String get navMain => 'Main';

  @override
  String get navQuran => 'Quran';

  @override
  String get navSetting => 'Settings';

  @override
  String get appName => 'Halaqa';

  @override
  String get appTagline => 'Quran recitation & study companion';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle =>
      'Customize appearance, typography, and language';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsTypographySection => 'Typography & Language';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get quranSearchHint => 'Search surah by name or number...';

  @override
  String get quranFilterAll => 'All (114)';

  @override
  String get quranFilterMakki => 'Makki (89)';

  @override
  String get quranFilterMadani => 'Madani (25)';

  @override
  String get quranMakki => 'Makki';

  @override
  String get quranMadani => 'Madani';

  @override
  String quranAyahsCount(Object count) {
    return '$count ayahs';
  }

  @override
  String quranPageLabel(Object page) {
    return 'Page $page';
  }

  @override
  String quranJuzLabel(Object juz) {
    return 'Juz $juz';
  }

  @override
  String get quranNoResults => 'No matching surah found';

  @override
  String get quranTabSurahs => 'Surahs';

  @override
  String get quranTabJuz => 'Juz';

  @override
  String get quranTabQuarters => 'Quarters';

  @override
  String quranHizbLabel(Object hizb) {
    return 'Hizb $hizb';
  }

  @override
  String quranQuarter1(Object hizb) {
    return '1/4 Hizb $hizb';
  }

  @override
  String quranQuarter2(Object hizb) {
    return '1/2 Hizb $hizb';
  }

  @override
  String quranQuarter3(Object hizb) {
    return '3/4 Hizb $hizb';
  }

  @override
  String surahName(String name) {
    return 'Surah $name';
  }

  @override
  String ayahNumber(int number) {
    return 'Ayah $number';
  }

  @override
  String get tafsir => 'Tafsir';

  @override
  String get copyAyah => 'Copy Ayah';

  @override
  String get back => 'back';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get recitation => 'recitation';

  @override
  String get pauseHoldSettings => 'Pause (hold for settings)';

  @override
  String get resumeHoldSettings => 'Resume (hold for settings)';

  @override
  String get playRecitation => 'Play Recitation';

  @override
  String get selectReciter => 'Select Reciter';

  @override
  String get stopRecitation => 'Stop Recitation';

  @override
  String get tafsirAndTranslation => 'Tafsir & Translation';

  @override
  String get tadabburAndAction => 'Tadabbur & Action';

  @override
  String get arabicTafsir => 'Arabic Tafsir';

  @override
  String get englishTafsir => 'English Tafsir';

  @override
  String get englishTranslation => 'English Translation';

  @override
  String get arabicTafsirTab => 'Tafsir';

  @override
  String get translationTab => 'Translation';

  @override
  String get englishTafsirTab => 'EN Tafsir';

  @override
  String get previousAyah => 'Previous Ayah';

  @override
  String get nextAyah => 'Next Ayah';

  @override
  String get playAyah => 'Play Ayah';

  @override
  String get copyAction => 'Copy';

  @override
  String get copiedMessage => 'Copied';

  @override
  String tadabburPageTitle(int page) {
    return 'Tadabbur & Action • Page $page';
  }

  @override
  String get tadabburTabStops => 'Stops';

  @override
  String get tadabburTabGuidance => 'Guidance';

  @override
  String get tadabburTabWorks => 'Works';

  @override
  String get tadabburTabMeanings => 'Meanings';

  @override
  String tadabburAyahOnly(int ayah) {
    return 'Ayah $ayah Only';
  }

  @override
  String get tadabburFullPage => 'Full Page Tadabbur';

  @override
  String get tadabburEmptySection => 'No tadabbur entries in this section';

  @override
  String get playbackSettingsTitle => 'Recitation Playback';

  @override
  String get playbackSettingsSubtitle =>
      'Choose reciter, range or custom values';

  @override
  String get stopAction => 'Stop';

  @override
  String get recitationRange => 'Recitation Range';

  @override
  String get presetAyah => 'Ayah';

  @override
  String get presetPage => 'Page';

  @override
  String get presetSurah => 'Surah';

  @override
  String get rangeFrom => 'From';

  @override
  String get rangeTo => 'To';

  @override
  String get verseRepeat => 'Verse Repeat';

  @override
  String get rangeRepeat => 'Range Repeat';

  @override
  String get pauseBetweenAyahs => 'Pause Between Ayahs';

  @override
  String get sleepTimer => 'Sleep Timer';

  @override
  String get noneOption => 'None';

  @override
  String get offOption => 'Off';

  @override
  String get startRecitationNow => 'Start Recitation';

  @override
  String get customValue => 'Custom value';

  @override
  String exampleHint(String example) {
    return 'e.g. $example';
  }

  @override
  String get cancelAction => 'Cancel';

  @override
  String get applyAction => 'Apply';

  @override
  String get goAction => 'Go';

  @override
  String get searchSurahHint => 'Search surah...';

  @override
  String get selectAyahTitle => 'Select Ayah';

  @override
  String enterAyahRangeHint(int min, int max) {
    return 'Enter ayah ($min - $max)';
  }

  @override
  String get pauseSecondsTitle => 'Pause (seconds)';

  @override
  String get sleepTimerMinTitle => 'Sleep Timer (min)';

  @override
  String get goToPageTitle => 'Go to page';

  @override
  String get mushafAndAudioSection => 'Mushaf & Audio';

  @override
  String get tajweedColoringTitle => 'Tajweed Coloring';

  @override
  String get tajweedColoringSubtitle =>
      'Highlight Quran verses with Tajweed colors';

  @override
  String get manageAudioDownloadsTitle => 'Manage Audio Downloads';

  @override
  String get audioDownloadsSubtitle =>
      'Download surahs or full Quran for offline listening';

  @override
  String downloadingProgress(String name, String percent) {
    return 'Downloading: $name ($percent%)';
  }

  @override
  String pausedReciter(String name) {
    return 'Paused: $name';
  }

  @override
  String get pauseAction => 'Pause';

  @override
  String get resumeAction => 'Resume';

  @override
  String get recitationAudioDownloadsTitle => 'Recitation Audio Downloads';

  @override
  String get searchReciterHint => 'Search reciter...';

  @override
  String reciterAyahsProgress(String type, int downloaded, int total) {
    return '$type • $downloaded / $total ayahs';
  }

  @override
  String get downloadFullQuran => 'Download Full Quran';

  @override
  String get deleteAllAction => 'Delete All';

  @override
  String get deleteAction => 'Delete';

  @override
  String get downloadSurahAction => 'Download Surah';

  @override
  String get confirmDeleteTitle => 'Confirm Delete';

  @override
  String get confirmDeleteAllReciter =>
      'Delete all downloaded audio for this reciter?';

  @override
  String ayahProgressCount(int downloaded, int total) {
    return '$downloaded / $total ayahs';
  }

  @override
  String get notesTitle => 'Bookmarks';

  @override
  String get addNoteAction => 'Add Bookmark';

  @override
  String get viewEditNoteAction => 'View / Edit Bookmark';

  @override
  String get noteContentHint => 'Write a note for this bookmark (optional)...';

  @override
  String get noteHighlightColor => 'Highlight Color';

  @override
  String get saveNoteAction => 'Save Bookmark';

  @override
  String get updateNoteAction => 'Update Bookmark';

  @override
  String get noteSavedMessage => 'Bookmark saved';

  @override
  String get noteUpdatedMessage => 'Bookmark updated';

  @override
  String get noteDeletedMessage => 'Bookmark deleted';

  @override
  String get noNotesYet => 'No bookmarks added yet';

  @override
  String get noNotesSubtitle =>
      'Long-press any ayah while reading to add a bookmark';

  @override
  String get confirmDeleteAllNotes => 'Delete all saved bookmarks?';

  @override
  String get openInMushaf => 'Open in Mushaf';

  @override
  String get quranKareemTitle => 'Holy Quran';

  @override
  String get searchAyahTitle => 'Search Ayah';

  @override
  String get searchAyahHint => 'Search by ayah text or translation...';

  @override
  String get voiceSearchAction => 'Voice Search';

  @override
  String get voiceSearchListening => 'Listening... Recite any ayah';

  @override
  String get voiceSearchPreparing => 'Preparing voice search model...';

  @override
  String get voiceSearchError =>
      'Could not recognize recitation or microphone unavailable';

  @override
  String searchResultsCount(int count) {
    return '$count results';
  }

  @override
  String get noSearchResults => 'No matching ayahs found';

  @override
  String get startTypingToSearch =>
      'Type any word from the Quran or tap the mic to search by voice';

  @override
  String get hideWordsAction => 'Hide Words';

  @override
  String get showWordsAction => 'Show Words';

  @override
  String get tajweedCheckEnabled => 'Tajweed On';

  @override
  String get tajweedCheckDisabled => 'Tajweed Off';

  @override
  String get tasmeePreparing => 'Preparing Tasmee...';

  @override
  String get tasmeeListening => 'Recite now...';

  @override
  String get tasmeeConfigTitle => 'Tasmee Setup';

  @override
  String get tasmeeConfigSubtitle => 'Select the range and recitation mode';

  @override
  String get startTasmeeNow => 'Start Tasmee';

  @override
  String get hideWordsSubtitle => 'Hide words until you recite them';

  @override
  String get tajweedCheckSubtitle =>
      'Verify Madd, Ghunnah, Qalqalah & Tashkeel';

  @override
  String get tasmeeReportTitle => 'Tasmee Report';

  @override
  String get tasmeeAccuracy => 'Accuracy';

  @override
  String get tasmeeDuration => 'Duration';

  @override
  String get tasmeeCorrectWords => 'Correct';

  @override
  String get tasmeeTajweedWarnings => 'Tajweed';

  @override
  String get tasmeeMissedWords => 'Missed';

  @override
  String get tasmeeMistakesSection => 'Observations';

  @override
  String get tasmeeNoMistakes =>
      'Excellent! No mistakes recorded in this session.';

  @override
  String get tasmeeSkippedWordLabel => 'Skipped / Unmatched';

  @override
  String get tasmeeRetryAction => 'Recite Again';

  @override
  String get closeAction => 'Close';

  @override
  String get savedErrorsTab => 'Saved Errors';

  @override
  String get wordErrorDialogTitle => 'Word Observation';

  @override
  String get saveErrorAction => 'Save Error';

  @override
  String get saveAllErrorsAction => 'Save All Errors';

  @override
  String get errorSavedMessage => 'Error saved';

  @override
  String get allErrorsSavedMessage => 'All errors saved';

  @override
  String get errorDeletedMessage => 'Error removed';

  @override
  String get noSavedErrorsYet => 'No saved errors yet';

  @override
  String get noSavedErrorsSubtitle =>
      'Tap any highlighted word during Tasmee or save from the report';

  @override
  String get confirmDeleteAllErrors => 'Delete all saved errors?';

  @override
  String get yourRecitationLabel => 'Your Recitation';

  @override
  String get correctPronunciationLabel => 'Correct Pronunciation';

  @override
  String get errorDetailsLabel => 'Error Details';

  @override
  String get notRecitedLabel => 'Not recited';

  @override
  String get skippedWordDetails =>
      'This word was skipped or not clearly recognized during recitation.';

  @override
  String get meetingHubTitle => 'Quran Meetings';

  @override
  String get meetingHubSubtitle =>
      'Start an instant session or join with a short link';

  @override
  String get createMeetingAction => 'New Meeting';

  @override
  String get joinMeetingAction => 'Join Meeting';

  @override
  String get meetingNameLabel => 'Meeting Name';

  @override
  String get meetingNameHint => 'e.g. Fajr Halaqa';

  @override
  String get meetingLinkOrCodeHint => 'Paste short link or code (e.g. HLQ-...)';

  @override
  String get shortLinkCopied => 'Short meeting link copied';

  @override
  String get invalidMeetingLink => 'Enter a valid meeting link or code';

  @override
  String get meetingHistoryTab => 'History';

  @override
  String get meetingScheduleTab => 'Schedule';

  @override
  String get noMeetingHistory => 'No meetings yet';

  @override
  String get noMeetingHistorySubtitle =>
      'Meetings you create or join will appear here';

  @override
  String get noScheduledMeetings => 'No scheduled meetings';

  @override
  String get noScheduledMeetingsSubtitle =>
      'Add a weekly, monthly, or yearly schedule';

  @override
  String get addScheduleAction => 'Add Schedule';

  @override
  String get rejoinAction => 'Rejoin';

  @override
  String get startNowAction => 'Start';

  @override
  String get copyLinkAction => 'Copy Link';

  @override
  String get hostBadge => 'Host';

  @override
  String get guestBadge => 'Joined';

  @override
  String get recurrenceWeekly => 'Weekly';

  @override
  String get recurrenceMonthly => 'Monthly';

  @override
  String get recurrenceYearlyDates => 'Specific Dates';

  @override
  String get pickTimeLabel => 'Time';

  @override
  String get selectWeekdaysLabel => 'Select weekdays';

  @override
  String get selectMonthDaysLabel => 'Select days of month';

  @override
  String get selectYearDatesLabel => 'Select dates in the year';

  @override
  String get addDateAction => 'Add Date';

  @override
  String get enterDisplayNameHint => 'Your name';

  @override
  String get joinRoomAction => 'Join Now';

  @override
  String get micLabel => 'Microphone';

  @override
  String get cameraLabel => 'Camera';

  @override
  String get mushafTasmeeAction => 'Mushaf & Tasmee';

  @override
  String get closeMushafAction => 'Close Mushaf';

  @override
  String get saveScheduleAction => 'Save Schedule';

  @override
  String get scheduleValidationError =>
      'Please enter a name and select at least one day/date';

  @override
  String get teacherToolsTitle => 'Teacher Quran Tools';

  @override
  String get teacherToolsSubtitle => 'Choose the tool for this live session';

  @override
  String get teacherRecitationTool => 'Student Recitation & Notes';

  @override
  String get teacherRecitationToolDesc =>
      'Track live Tasmee\' and save notes in students\' Mushaf';

  @override
  String get interactiveMushafTool => 'Interactive Mushaf Board';

  @override
  String get interactiveMushafToolDesc =>
      'Pen, highlighter, eraser & page turns synced to all students';

  @override
  String get selectStudentLabel => 'Student';

  @override
  String get noStudentsYet =>
      'No students joined yet — you can practice locally';

  @override
  String get penToolLabel => 'Pen';

  @override
  String get highlighterToolLabel => 'Highlight';

  @override
  String get eraserToolLabel => 'Eraser';

  @override
  String get undoAction => 'Undo';

  @override
  String get clearPageAction => 'Clear';

  @override
  String get fullscreenAction => 'Fullscreen';

  @override
  String get selfPracticeLabel => 'Myself (Local)';

  @override
  String get studentNoteSent => 'Bookmark synced to student';

  @override
  String get sharePdfTool => 'Share Interactive PDF';

  @override
  String get sharePdfToolDesc =>
      'Pick a PDF file to draw, highlight & sync live with students';

  @override
  String get savedPdfsLibraryTitle => 'Saved PDFs';

  @override
  String get savedPdfsLibrarySubtitle => 'Open shared PDFs offline anytime';

  @override
  String get noSavedPdfsYet => 'No saved PDFs yet';

  @override
  String get noSavedPdfsSubtitle =>
      'PDFs shared by your teacher will be saved here automatically';

  @override
  String get saveAnnotationsAction => 'Save Annotations';

  @override
  String get annotationsSavedBadge => 'Annotations Saved';

  @override
  String get annotationsSavedMessage => 'Teacher annotations saved to this PDF';

  @override
  String get annotationsRemovedMessage => 'Saved annotations removed';

  @override
  String get receivingPdfLabel => 'Receiving PDF...';

  @override
  String get pdfCachedMessage => 'Opened from local cache';

  @override
  String get pdfSavedLocallyMessage => 'PDF saved locally for offline access';

  @override
  String get deletePdfConfirm => 'Delete this PDF from your library?';

  @override
  String get openPdfAction => 'Open';

  @override
  String get redoAction => 'Redo';

  @override
  String get shareHtmlTool => 'Share Interactive HTML';

  @override
  String get shareHtmlToolDesc =>
      'Pick or reuse an HTML page — scroll & clicks sync live both ways';

  @override
  String get savedLibraryTitle => 'Saved Files';

  @override
  String get savedLibrarySubtitle =>
      'Open shared PDFs and HTML pages offline anytime';

  @override
  String get savedPdfsTab => 'PDFs';

  @override
  String get savedHtmlsTab => 'HTML Pages';

  @override
  String get noSavedHtmlsYet => 'No saved HTML pages yet';

  @override
  String get noSavedHtmlsSubtitle =>
      'HTML pages you share or receive will appear here for instant reuse';

  @override
  String get pickNewFileAction => 'Pick New File';

  @override
  String get savedFilesQuickReuseTitle => 'Previously Used Files';

  @override
  String get receivingHtmlLabel => 'Receiving HTML...';

  @override
  String get coBrowsingActiveBadge => 'Live Sync Active';
}
