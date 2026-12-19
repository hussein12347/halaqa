// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(number) => "Ayah ${number}";

  static String m1(downloaded, total) => "${downloaded} / ${total} ayahs";

  static String m2(name, percent) => "Downloading: ${name} (${percent}%)";

  static String m3(min, max) => "Enter ayah (${min} - ${max})";

  static String m4(example) => "e.g. ${example}";

  static String m5(name) => "Paused: ${name}";

  static String m6(count) => "${count} ayahs";

  static String m7(hizb) => "Hizb ${hizb}";

  static String m8(juz) => "Juz ${juz}";

  static String m9(page) => "Page ${page}";

  static String m10(hizb) => "1/4 Hizb ${hizb}";

  static String m11(hizb) => "1/2 Hizb ${hizb}";

  static String m12(hizb) => "3/4 Hizb ${hizb}";

  static String m13(type, downloaded, total) =>
      "${type} • ${downloaded} / ${total} ayahs";

  static String m14(count) => "${count} results";

  static String m15(name) => "Surah ${name}";

  static String m16(ayah) => "Ayah ${ayah} Only";

  static String m17(page) => "Tadabbur & Action • Page ${page}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "addDateAction": MessageLookupByLibrary.simpleMessage("Add Date"),
        "addNoteAction": MessageLookupByLibrary.simpleMessage("Add Bookmark"),
        "addScheduleAction":
            MessageLookupByLibrary.simpleMessage("Add Schedule"),
        "addToFavorites":
            MessageLookupByLibrary.simpleMessage("Add to Favorites"),
        "allErrorsSavedMessage":
            MessageLookupByLibrary.simpleMessage("All errors saved"),
        "annotationsRemovedMessage":
            MessageLookupByLibrary.simpleMessage("Saved annotations removed"),
        "annotationsSavedBadge":
            MessageLookupByLibrary.simpleMessage("Annotations Saved"),
        "annotationsSavedMessage": MessageLookupByLibrary.simpleMessage(
            "Teacher annotations saved to this PDF"),
        "appName": MessageLookupByLibrary.simpleMessage("Halaqa"),
        "appTagline": MessageLookupByLibrary.simpleMessage(
            "Quran recitation & study companion"),
        "applyAction": MessageLookupByLibrary.simpleMessage("Apply"),
        "arabicTafsir": MessageLookupByLibrary.simpleMessage("Arabic Tafsir"),
        "arabicTafsirTab": MessageLookupByLibrary.simpleMessage("Tafsir"),
        "audioDownloadsSubtitle": MessageLookupByLibrary.simpleMessage(
            "Download surahs or full Quran for offline listening"),
        "ayahNumber": m0,
        "ayahProgressCount": m1,
        "back": MessageLookupByLibrary.simpleMessage("back"),
        "cameraLabel": MessageLookupByLibrary.simpleMessage("Camera"),
        "cancelAction": MessageLookupByLibrary.simpleMessage("Cancel"),
        "clearPageAction": MessageLookupByLibrary.simpleMessage("Clear"),
        "closeAction": MessageLookupByLibrary.simpleMessage("Close"),
        "closeMushafAction":
            MessageLookupByLibrary.simpleMessage("Close Mushaf"),
        "coBrowsingActiveBadge":
            MessageLookupByLibrary.simpleMessage("Live Sync Active"),
        "confirmDeleteAllErrors":
            MessageLookupByLibrary.simpleMessage("Delete all saved errors?"),
        "confirmDeleteAllNotes":
            MessageLookupByLibrary.simpleMessage("Delete all saved bookmarks?"),
        "confirmDeleteAllReciter": MessageLookupByLibrary.simpleMessage(
            "Delete all downloaded audio for this reciter?"),
        "confirmDeleteTitle":
            MessageLookupByLibrary.simpleMessage("Confirm Delete"),
        "copiedMessage": MessageLookupByLibrary.simpleMessage("Copied"),
        "copyAction": MessageLookupByLibrary.simpleMessage("Copy"),
        "copyAyah": MessageLookupByLibrary.simpleMessage("Copy Ayah"),
        "copyLinkAction": MessageLookupByLibrary.simpleMessage("Copy Link"),
        "correctPronunciationLabel":
            MessageLookupByLibrary.simpleMessage("Correct Pronunciation"),
        "createMeetingAction":
            MessageLookupByLibrary.simpleMessage("New Meeting"),
        "customValue": MessageLookupByLibrary.simpleMessage("Custom value"),
        "deleteAction": MessageLookupByLibrary.simpleMessage("Delete"),
        "deleteAllAction": MessageLookupByLibrary.simpleMessage("Delete All"),
        "deletePdfConfirm": MessageLookupByLibrary.simpleMessage(
            "Delete this PDF from your library?"),
        "downloadFullQuran":
            MessageLookupByLibrary.simpleMessage("Download Full Quran"),
        "downloadSurahAction":
            MessageLookupByLibrary.simpleMessage("Download Surah"),
        "downloadingProgress": m2,
        "englishTafsir": MessageLookupByLibrary.simpleMessage("English Tafsir"),
        "englishTafsirTab": MessageLookupByLibrary.simpleMessage("EN Tafsir"),
        "englishTranslation":
            MessageLookupByLibrary.simpleMessage("English Translation"),
        "enterAyahRangeHint": m3,
        "enterDisplayNameHint":
            MessageLookupByLibrary.simpleMessage("Your name"),
        "eraserToolLabel": MessageLookupByLibrary.simpleMessage("Eraser"),
        "errorDeletedMessage":
            MessageLookupByLibrary.simpleMessage("Error removed"),
        "errorDetailsLabel":
            MessageLookupByLibrary.simpleMessage("Error Details"),
        "errorSavedMessage":
            MessageLookupByLibrary.simpleMessage("Error saved"),
        "exampleHint": m4,
        "fullscreenAction": MessageLookupByLibrary.simpleMessage("Fullscreen"),
        "goAction": MessageLookupByLibrary.simpleMessage("Go"),
        "goToPageTitle": MessageLookupByLibrary.simpleMessage("Go to page"),
        "guestBadge": MessageLookupByLibrary.simpleMessage("Joined"),
        "hideWordsAction": MessageLookupByLibrary.simpleMessage("Hide Words"),
        "hideWordsSubtitle": MessageLookupByLibrary.simpleMessage(
            "Hide words until you recite them"),
        "highlighterToolLabel":
            MessageLookupByLibrary.simpleMessage("Highlight"),
        "hostBadge": MessageLookupByLibrary.simpleMessage("Host"),
        "interactiveMushafTool":
            MessageLookupByLibrary.simpleMessage("Interactive Mushaf Board"),
        "interactiveMushafToolDesc": MessageLookupByLibrary.simpleMessage(
            "Pen, highlighter, eraser & page turns synced to all students"),
        "invalidMeetingLink": MessageLookupByLibrary.simpleMessage(
            "Enter a valid meeting link or code"),
        "joinMeetingAction":
            MessageLookupByLibrary.simpleMessage("Join Meeting"),
        "joinRoomAction": MessageLookupByLibrary.simpleMessage("Join Now"),
        "manageAudioDownloadsTitle":
            MessageLookupByLibrary.simpleMessage("Manage Audio Downloads"),
        "meetingHistoryTab": MessageLookupByLibrary.simpleMessage("History"),
        "meetingHubSubtitle": MessageLookupByLibrary.simpleMessage(
            "Start an instant session or join with a short link"),
        "meetingHubTitle":
            MessageLookupByLibrary.simpleMessage("Quran Meetings"),
        "meetingLinkOrCodeHint": MessageLookupByLibrary.simpleMessage(
            "Paste short link or code (e.g. HLQ-...)"),
        "meetingNameHint":
            MessageLookupByLibrary.simpleMessage("e.g. Fajr Halaqa"),
        "meetingNameLabel":
            MessageLookupByLibrary.simpleMessage("Meeting Name"),
        "meetingScheduleTab": MessageLookupByLibrary.simpleMessage("Schedule"),
        "micLabel": MessageLookupByLibrary.simpleMessage("Microphone"),
        "mushafAndAudioSection":
            MessageLookupByLibrary.simpleMessage("Mushaf & Audio"),
        "mushafTasmeeAction":
            MessageLookupByLibrary.simpleMessage("Mushaf & Tasmee"),
        "navMain": MessageLookupByLibrary.simpleMessage("Main"),
        "navQuran": MessageLookupByLibrary.simpleMessage("Quran"),
        "navSetting": MessageLookupByLibrary.simpleMessage("Settings"),
        "nextAyah": MessageLookupByLibrary.simpleMessage("Next Ayah"),
        "noMeetingHistory":
            MessageLookupByLibrary.simpleMessage("No meetings yet"),
        "noMeetingHistorySubtitle": MessageLookupByLibrary.simpleMessage(
            "Meetings you create or join will appear here"),
        "noNotesSubtitle": MessageLookupByLibrary.simpleMessage(
            "Long-press any ayah while reading to add a bookmark"),
        "noNotesYet":
            MessageLookupByLibrary.simpleMessage("No bookmarks added yet"),
        "noSavedErrorsSubtitle": MessageLookupByLibrary.simpleMessage(
            "Tap any highlighted word during Tasmee or save from the report"),
        "noSavedErrorsYet":
            MessageLookupByLibrary.simpleMessage("No saved errors yet"),
        "noSavedHtmlsSubtitle": MessageLookupByLibrary.simpleMessage(
            "HTML pages you share or receive will appear here for instant reuse"),
        "noSavedHtmlsYet":
            MessageLookupByLibrary.simpleMessage("No saved HTML pages yet"),
        "noSavedPdfsSubtitle": MessageLookupByLibrary.simpleMessage(
            "PDFs shared by your teacher will be saved here automatically"),
        "noSavedPdfsYet":
            MessageLookupByLibrary.simpleMessage("No saved PDFs yet"),
        "noScheduledMeetings":
            MessageLookupByLibrary.simpleMessage("No scheduled meetings"),
        "noScheduledMeetingsSubtitle": MessageLookupByLibrary.simpleMessage(
            "Add a weekly, monthly, or yearly schedule"),
        "noSearchResults":
            MessageLookupByLibrary.simpleMessage("No matching ayahs found"),
        "noStudentsYet": MessageLookupByLibrary.simpleMessage(
            "No students joined yet — you can practice locally"),
        "noneOption": MessageLookupByLibrary.simpleMessage("None"),
        "notRecitedLabel": MessageLookupByLibrary.simpleMessage("Not recited"),
        "noteContentHint": MessageLookupByLibrary.simpleMessage(
            "Write a note for this bookmark (optional)..."),
        "noteDeletedMessage":
            MessageLookupByLibrary.simpleMessage("Bookmark deleted"),
        "noteHighlightColor":
            MessageLookupByLibrary.simpleMessage("Highlight Color"),
        "noteSavedMessage":
            MessageLookupByLibrary.simpleMessage("Bookmark saved"),
        "noteUpdatedMessage":
            MessageLookupByLibrary.simpleMessage("Bookmark updated"),
        "notesTitle": MessageLookupByLibrary.simpleMessage("Bookmarks"),
        "offOption": MessageLookupByLibrary.simpleMessage("Off"),
        "openInMushaf": MessageLookupByLibrary.simpleMessage("Open in Mushaf"),
        "openPdfAction": MessageLookupByLibrary.simpleMessage("Open"),
        "pauseAction": MessageLookupByLibrary.simpleMessage("Pause"),
        "pauseBetweenAyahs":
            MessageLookupByLibrary.simpleMessage("Pause Between Ayahs"),
        "pauseHoldSettings":
            MessageLookupByLibrary.simpleMessage("Pause (hold for settings)"),
        "pauseSecondsTitle":
            MessageLookupByLibrary.simpleMessage("Pause (seconds)"),
        "pausedReciter": m5,
        "pdfCachedMessage":
            MessageLookupByLibrary.simpleMessage("Opened from local cache"),
        "pdfSavedLocallyMessage": MessageLookupByLibrary.simpleMessage(
            "PDF saved locally for offline access"),
        "penToolLabel": MessageLookupByLibrary.simpleMessage("Pen"),
        "pickNewFileAction":
            MessageLookupByLibrary.simpleMessage("Pick New File"),
        "pickTimeLabel": MessageLookupByLibrary.simpleMessage("Time"),
        "playAyah": MessageLookupByLibrary.simpleMessage("Play Ayah"),
        "playRecitation":
            MessageLookupByLibrary.simpleMessage("Play Recitation"),
        "playbackSettingsSubtitle": MessageLookupByLibrary.simpleMessage(
            "Choose reciter, range or custom values"),
        "playbackSettingsTitle":
            MessageLookupByLibrary.simpleMessage("Recitation Playback"),
        "presetAyah": MessageLookupByLibrary.simpleMessage("Ayah"),
        "presetPage": MessageLookupByLibrary.simpleMessage("Page"),
        "presetSurah": MessageLookupByLibrary.simpleMessage("Surah"),
        "previousAyah": MessageLookupByLibrary.simpleMessage("Previous Ayah"),
        "quranAyahsCount": m6,
        "quranFilterAll": MessageLookupByLibrary.simpleMessage("All (114)"),
        "quranFilterMadani":
            MessageLookupByLibrary.simpleMessage("Madani (25)"),
        "quranFilterMakki": MessageLookupByLibrary.simpleMessage("Makki (89)"),
        "quranHizbLabel": m7,
        "quranJuzLabel": m8,
        "quranKareemTitle": MessageLookupByLibrary.simpleMessage("Holy Quran"),
        "quranMadani": MessageLookupByLibrary.simpleMessage("Madani"),
        "quranMakki": MessageLookupByLibrary.simpleMessage("Makki"),
        "quranNoResults":
            MessageLookupByLibrary.simpleMessage("No matching surah found"),
        "quranPageLabel": m9,
        "quranQuarter1": m10,
        "quranQuarter2": m11,
        "quranQuarter3": m12,
        "quranSearchHint": MessageLookupByLibrary.simpleMessage(
            "Search surah by name or number..."),
        "quranTabJuz": MessageLookupByLibrary.simpleMessage("Juz"),
        "quranTabQuarters": MessageLookupByLibrary.simpleMessage("Quarters"),
        "quranTabSurahs": MessageLookupByLibrary.simpleMessage("Surahs"),
        "rangeFrom": MessageLookupByLibrary.simpleMessage("From"),
        "rangeRepeat": MessageLookupByLibrary.simpleMessage("Range Repeat"),
        "rangeTo": MessageLookupByLibrary.simpleMessage("To"),
        "receivingHtmlLabel":
            MessageLookupByLibrary.simpleMessage("Receiving HTML..."),
        "receivingPdfLabel":
            MessageLookupByLibrary.simpleMessage("Receiving PDF..."),
        "recitation": MessageLookupByLibrary.simpleMessage("recitation"),
        "recitationAudioDownloadsTitle":
            MessageLookupByLibrary.simpleMessage("Recitation Audio Downloads"),
        "recitationRange":
            MessageLookupByLibrary.simpleMessage("Recitation Range"),
        "reciterAyahsProgress": m13,
        "recurrenceMonthly": MessageLookupByLibrary.simpleMessage("Monthly"),
        "recurrenceWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
        "recurrenceYearlyDates":
            MessageLookupByLibrary.simpleMessage("Specific Dates"),
        "redoAction": MessageLookupByLibrary.simpleMessage("Redo"),
        "rejoinAction": MessageLookupByLibrary.simpleMessage("Rejoin"),
        "resumeAction": MessageLookupByLibrary.simpleMessage("Resume"),
        "resumeHoldSettings":
            MessageLookupByLibrary.simpleMessage("Resume (hold for settings)"),
        "saveAllErrorsAction":
            MessageLookupByLibrary.simpleMessage("Save All Errors"),
        "saveAnnotationsAction":
            MessageLookupByLibrary.simpleMessage("Save Annotations"),
        "saveErrorAction": MessageLookupByLibrary.simpleMessage("Save Error"),
        "saveNoteAction": MessageLookupByLibrary.simpleMessage("Save Bookmark"),
        "saveScheduleAction":
            MessageLookupByLibrary.simpleMessage("Save Schedule"),
        "savedErrorsTab": MessageLookupByLibrary.simpleMessage("Saved Errors"),
        "savedFilesQuickReuseTitle":
            MessageLookupByLibrary.simpleMessage("Previously Used Files"),
        "savedHtmlsTab": MessageLookupByLibrary.simpleMessage("HTML Pages"),
        "savedLibrarySubtitle": MessageLookupByLibrary.simpleMessage(
            "Open shared PDFs and HTML pages offline anytime"),
        "savedLibraryTitle":
            MessageLookupByLibrary.simpleMessage("Saved Files"),
        "savedPdfsLibrarySubtitle": MessageLookupByLibrary.simpleMessage(
            "Open shared PDFs offline anytime"),
        "savedPdfsLibraryTitle":
            MessageLookupByLibrary.simpleMessage("Saved PDFs"),
        "savedPdfsTab": MessageLookupByLibrary.simpleMessage("PDFs"),
        "scheduleValidationError": MessageLookupByLibrary.simpleMessage(
            "Please enter a name and select at least one day/date"),
        "searchAyahHint": MessageLookupByLibrary.simpleMessage(
            "Search by ayah text or translation..."),
        "searchAyahTitle": MessageLookupByLibrary.simpleMessage("Search Ayah"),
        "searchReciterHint":
            MessageLookupByLibrary.simpleMessage("Search reciter..."),
        "searchResultsCount": m14,
        "searchSurahHint":
            MessageLookupByLibrary.simpleMessage("Search surah..."),
        "selectAyahTitle": MessageLookupByLibrary.simpleMessage("Select Ayah"),
        "selectMonthDaysLabel":
            MessageLookupByLibrary.simpleMessage("Select days of month"),
        "selectReciter": MessageLookupByLibrary.simpleMessage("Select Reciter"),
        "selectStudentLabel": MessageLookupByLibrary.simpleMessage("Student"),
        "selectWeekdaysLabel":
            MessageLookupByLibrary.simpleMessage("Select weekdays"),
        "selectYearDatesLabel":
            MessageLookupByLibrary.simpleMessage("Select dates in the year"),
        "selfPracticeLabel":
            MessageLookupByLibrary.simpleMessage("Myself (Local)"),
        "settingsAboutSection": MessageLookupByLibrary.simpleMessage("About"),
        "settingsAppearanceSection":
            MessageLookupByLibrary.simpleMessage("Appearance"),
        "settingsSubtitle": MessageLookupByLibrary.simpleMessage(
            "Customize appearance, typography, and language"),
        "settingsTitle": MessageLookupByLibrary.simpleMessage("Settings"),
        "settingsTypographySection":
            MessageLookupByLibrary.simpleMessage("Typography & Language"),
        "settingsVersionLabel": MessageLookupByLibrary.simpleMessage("Version"),
        "shareHtmlTool":
            MessageLookupByLibrary.simpleMessage("Share Interactive HTML"),
        "shareHtmlToolDesc": MessageLookupByLibrary.simpleMessage(
            "Pick or reuse an HTML page — scroll & clicks sync live both ways"),
        "sharePdfTool":
            MessageLookupByLibrary.simpleMessage("Share Interactive PDF"),
        "sharePdfToolDesc": MessageLookupByLibrary.simpleMessage(
            "Pick a PDF file to draw, highlight & sync live with students"),
        "shortLinkCopied":
            MessageLookupByLibrary.simpleMessage("Short meeting link copied"),
        "showWordsAction": MessageLookupByLibrary.simpleMessage("Show Words"),
        "skippedWordDetails": MessageLookupByLibrary.simpleMessage(
            "This word was skipped or not clearly recognized during recitation."),
        "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep Timer"),
        "sleepTimerMinTitle":
            MessageLookupByLibrary.simpleMessage("Sleep Timer (min)"),
        "startNowAction": MessageLookupByLibrary.simpleMessage("Start"),
        "startRecitationNow":
            MessageLookupByLibrary.simpleMessage("Start Recitation"),
        "startTasmeeNow": MessageLookupByLibrary.simpleMessage("Start Tasmee"),
        "startTypingToSearch": MessageLookupByLibrary.simpleMessage(
            "Type any word from the Quran or tap the mic to search by voice"),
        "stopAction": MessageLookupByLibrary.simpleMessage("Stop"),
        "stopRecitation":
            MessageLookupByLibrary.simpleMessage("Stop Recitation"),
        "studentNoteSent":
            MessageLookupByLibrary.simpleMessage("Bookmark synced to student"),
        "surahName": m15,
        "tadabburAndAction":
            MessageLookupByLibrary.simpleMessage("Tadabbur & Action"),
        "tadabburAyahOnly": m16,
        "tadabburEmptySection": MessageLookupByLibrary.simpleMessage(
            "No tadabbur entries in this section"),
        "tadabburFullPage":
            MessageLookupByLibrary.simpleMessage("Full Page Tadabbur"),
        "tadabburPageTitle": m17,
        "tadabburTabGuidance": MessageLookupByLibrary.simpleMessage("Guidance"),
        "tadabburTabMeanings": MessageLookupByLibrary.simpleMessage("Meanings"),
        "tadabburTabStops": MessageLookupByLibrary.simpleMessage("Stops"),
        "tadabburTabWorks": MessageLookupByLibrary.simpleMessage("Works"),
        "tafsir": MessageLookupByLibrary.simpleMessage("Tafsir"),
        "tafsirAndTranslation":
            MessageLookupByLibrary.simpleMessage("Tafsir & Translation"),
        "tajweedCheckDisabled":
            MessageLookupByLibrary.simpleMessage("Tajweed Off"),
        "tajweedCheckEnabled":
            MessageLookupByLibrary.simpleMessage("Tajweed On"),
        "tajweedCheckSubtitle": MessageLookupByLibrary.simpleMessage(
            "Verify Madd, Ghunnah, Qalqalah & Tashkeel"),
        "tajweedColoringSubtitle": MessageLookupByLibrary.simpleMessage(
            "Highlight Quran verses with Tajweed colors"),
        "tajweedColoringTitle":
            MessageLookupByLibrary.simpleMessage("Tajweed Coloring"),
        "tasmeeAccuracy": MessageLookupByLibrary.simpleMessage("Accuracy"),
        "tasmeeConfigSubtitle": MessageLookupByLibrary.simpleMessage(
            "Select the range and recitation mode"),
        "tasmeeConfigTitle":
            MessageLookupByLibrary.simpleMessage("Tasmee Setup"),
        "tasmeeCorrectWords": MessageLookupByLibrary.simpleMessage("Correct"),
        "tasmeeDuration": MessageLookupByLibrary.simpleMessage("Duration"),
        "tasmeeListening":
            MessageLookupByLibrary.simpleMessage("Recite now..."),
        "tasmeeMissedWords": MessageLookupByLibrary.simpleMessage("Missed"),
        "tasmeeMistakesSection":
            MessageLookupByLibrary.simpleMessage("Observations"),
        "tasmeeNoMistakes": MessageLookupByLibrary.simpleMessage(
            "Excellent! No mistakes recorded in this session."),
        "tasmeePreparing":
            MessageLookupByLibrary.simpleMessage("Preparing Tasmee..."),
        "tasmeeReportTitle":
            MessageLookupByLibrary.simpleMessage("Tasmee Report"),
        "tasmeeRetryAction":
            MessageLookupByLibrary.simpleMessage("Recite Again"),
        "tasmeeSkippedWordLabel":
            MessageLookupByLibrary.simpleMessage("Skipped / Unmatched"),
        "tasmeeTajweedWarnings":
            MessageLookupByLibrary.simpleMessage("Tajweed"),
        "teacherRecitationTool":
            MessageLookupByLibrary.simpleMessage("Student Recitation & Notes"),
        "teacherRecitationToolDesc": MessageLookupByLibrary.simpleMessage(
            "Track live Tasmee\' and save notes in students\' Mushaf"),
        "teacherToolsSubtitle": MessageLookupByLibrary.simpleMessage(
            "Choose the tool for this live session"),
        "teacherToolsTitle":
            MessageLookupByLibrary.simpleMessage("Teacher Quran Tools"),
        "themeAmoledSubtitle": MessageLookupByLibrary.simpleMessage(
            "Pure black background in dark mode"),
        "themeAmoledTitle":
            MessageLookupByLibrary.simpleMessage("True black (AMOLED)"),
        "themeColorTitle": MessageLookupByLibrary.simpleMessage("App color"),
        "themeFontSample": MessageLookupByLibrary.simpleMessage("Abc 123"),
        "themeFontTitle": MessageLookupByLibrary.simpleMessage("Font"),
        "themeLanguageSystem":
            MessageLookupByLibrary.simpleMessage("System language"),
        "themeLanguageTitle": MessageLookupByLibrary.simpleMessage("Language"),
        "themeLanguageTooltip":
            MessageLookupByLibrary.simpleMessage("Change language"),
        "themeModeDark": MessageLookupByLibrary.simpleMessage("Dark"),
        "themeModeLight": MessageLookupByLibrary.simpleMessage("Light"),
        "themeModeSystem": MessageLookupByLibrary.simpleMessage("System"),
        "themeModeTitle": MessageLookupByLibrary.simpleMessage("App mode"),
        "themePaletteAmber": MessageLookupByLibrary.simpleMessage("Amber"),
        "themePaletteBlue": MessageLookupByLibrary.simpleMessage("Blue"),
        "themePaletteCharcoal":
            MessageLookupByLibrary.simpleMessage("Charcoal"),
        "themePaletteCrimson": MessageLookupByLibrary.simpleMessage("Crimson"),
        "themePaletteCyan": MessageLookupByLibrary.simpleMessage("Cyan"),
        "themePaletteEmerald": MessageLookupByLibrary.simpleMessage("Emerald"),
        "themePaletteForest": MessageLookupByLibrary.simpleMessage("Forest"),
        "themePaletteGold": MessageLookupByLibrary.simpleMessage("Gold"),
        "themePaletteIndigo": MessageLookupByLibrary.simpleMessage("Indigo"),
        "themePaletteLime": MessageLookupByLibrary.simpleMessage("Lime"),
        "themePaletteMagenta": MessageLookupByLibrary.simpleMessage("Magenta"),
        "themePaletteMocha": MessageLookupByLibrary.simpleMessage("Mocha"),
        "themePaletteOcean": MessageLookupByLibrary.simpleMessage("Ocean"),
        "themePaletteOlive": MessageLookupByLibrary.simpleMessage("Olive"),
        "themePaletteOrange": MessageLookupByLibrary.simpleMessage("Orange"),
        "themePalettePink": MessageLookupByLibrary.simpleMessage("Pink"),
        "themePalettePurple": MessageLookupByLibrary.simpleMessage("Purple"),
        "themePaletteRed": MessageLookupByLibrary.simpleMessage("Red"),
        "themePaletteRose": MessageLookupByLibrary.simpleMessage("Rose"),
        "themePaletteSand": MessageLookupByLibrary.simpleMessage("Sand"),
        "themePaletteSky": MessageLookupByLibrary.simpleMessage("Sky"),
        "themePaletteSlate": MessageLookupByLibrary.simpleMessage("Slate"),
        "themePaletteTeal": MessageLookupByLibrary.simpleMessage("Teal"),
        "themePaletteViolet": MessageLookupByLibrary.simpleMessage("Violet"),
        "themeReset": MessageLookupByLibrary.simpleMessage("Reset to default"),
        "themeToggleTooltip": MessageLookupByLibrary.simpleMessage(
            "Switch between light and dark"),
        "translationTab": MessageLookupByLibrary.simpleMessage("Translation"),
        "undoAction": MessageLookupByLibrary.simpleMessage("Undo"),
        "updateNoteAction":
            MessageLookupByLibrary.simpleMessage("Update Bookmark"),
        "verseRepeat": MessageLookupByLibrary.simpleMessage("Verse Repeat"),
        "viewEditNoteAction":
            MessageLookupByLibrary.simpleMessage("View / Edit Bookmark"),
        "voiceSearchAction":
            MessageLookupByLibrary.simpleMessage("Voice Search"),
        "voiceSearchError": MessageLookupByLibrary.simpleMessage(
            "Could not recognize recitation or microphone unavailable"),
        "voiceSearchListening": MessageLookupByLibrary.simpleMessage(
            "Listening... Recite any ayah"),
        "voiceSearchPreparing": MessageLookupByLibrary.simpleMessage(
            "Preparing voice search model..."),
        "wordErrorDialogTitle":
            MessageLookupByLibrary.simpleMessage("Word Observation"),
        "yourRecitationLabel":
            MessageLookupByLibrary.simpleMessage("Your Recitation")
      };
}
