// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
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
  String get localeName => 'ar';

  static String m0(number) => "الآية ${number}";

  static String m1(downloaded, total) => "${downloaded} / ${total} آية";

  static String m2(name, percent) => "جاري التنزيل: ${name} (${percent}%)";

  static String m3(min, max) => "اكتب رقم الآية (${min} - ${max})";

  static String m4(example) => "مثال: ${example}";

  static String m5(name) => "متوقف مؤقتاً: ${name}";

  static String m6(count) => "${count} آيات";

  static String m7(hizb) => "الحزب ${hizb}";

  static String m8(juz) => "الجزء ${juz}";

  static String m9(page) => "صفحة ${page}";

  static String m10(hizb) => "ربع الحزب ${hizb}";

  static String m11(hizb) => "نصف الحزب ${hizb}";

  static String m12(hizb) => "ثلاثة أرباع الحزب ${hizb}";

  static String m13(type, downloaded, total) =>
      "${type} • ${downloaded} / ${total} آية";

  static String m14(count) => "${count} نتيجة";

  static String m15(name) => "سورة ${name}";

  static String m16(ayah) => "تأملات الآية ${ayah}";

  static String m17(page) => "التدبر والعمل • صفحة ${page}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "addDateAction": MessageLookupByLibrary.simpleMessage("إضافة تاريخ"),
        "addNoteAction":
            MessageLookupByLibrary.simpleMessage("إضافة علامة مرجعية"),
        "addScheduleAction":
            MessageLookupByLibrary.simpleMessage("إضافة للجدول"),
        "addToFavorites":
            MessageLookupByLibrary.simpleMessage("إضافة إلى المفضلة"),
        "allErrorsSavedMessage":
            MessageLookupByLibrary.simpleMessage("تم حفظ جميع الأخطاء"),
        "annotationsRemovedMessage":
            MessageLookupByLibrary.simpleMessage("تم إلغاء حفظ التفاعل"),
        "annotationsSavedBadge":
            MessageLookupByLibrary.simpleMessage("التفاعل محفوظ"),
        "annotationsSavedMessage": MessageLookupByLibrary.simpleMessage(
            "تم حفظ تفاعل المعلم على ملف الـ PDF"),
        "appName": MessageLookupByLibrary.simpleMessage("حلقة"),
        "appTagline": MessageLookupByLibrary.simpleMessage(
            "رفيقك لتلاوة القرآن الكريم وتدارسه"),
        "applyAction": MessageLookupByLibrary.simpleMessage("تطبيق"),
        "arabicTafsir": MessageLookupByLibrary.simpleMessage("التفسير العربي"),
        "arabicTafsirTab": MessageLookupByLibrary.simpleMessage("التفسير"),
        "audioDownloadsSubtitle": MessageLookupByLibrary.simpleMessage(
            "تنزيل سور محددة أو القرآن كاملاً للاستماع بدون إنترنت"),
        "ayahNumber": m0,
        "ayahProgressCount": m1,
        "back": MessageLookupByLibrary.simpleMessage("رجوع"),
        "cameraLabel": MessageLookupByLibrary.simpleMessage("الكاميرا"),
        "cancelAction": MessageLookupByLibrary.simpleMessage("إلغاء"),
        "clearPageAction": MessageLookupByLibrary.simpleMessage("مسح"),
        "closeAction": MessageLookupByLibrary.simpleMessage("إغلاق"),
        "closeMushafAction":
            MessageLookupByLibrary.simpleMessage("إغلاق المصحف"),
        "coBrowsingActiveBadge":
            MessageLookupByLibrary.simpleMessage("تفاعل مشترك مباشر"),
        "confirmDeleteAllErrors":
            MessageLookupByLibrary.simpleMessage("حذف جميع الأخطاء المحفوظة؟"),
        "confirmDeleteAllNotes": MessageLookupByLibrary.simpleMessage(
            "حذف جميع العلامات المرجعية المحفوظة؟"),
        "confirmDeleteAllReciter":
            MessageLookupByLibrary.simpleMessage("حذف جميع تلاوات هذا القارئ؟"),
        "confirmDeleteTitle":
            MessageLookupByLibrary.simpleMessage("تأكيد الحذف"),
        "copiedMessage": MessageLookupByLibrary.simpleMessage("تم النسخ"),
        "copyAction": MessageLookupByLibrary.simpleMessage("نسخ"),
        "copyAyah": MessageLookupByLibrary.simpleMessage("نسخ الآية"),
        "copyLinkAction": MessageLookupByLibrary.simpleMessage("نسخ الرابط"),
        "correctPronunciationLabel":
            MessageLookupByLibrary.simpleMessage("النطق الصحيح"),
        "createMeetingAction":
            MessageLookupByLibrary.simpleMessage("إنشاء ميتنج"),
        "customValue": MessageLookupByLibrary.simpleMessage("قيمة مخصصة"),
        "deleteAction": MessageLookupByLibrary.simpleMessage("حذف"),
        "deleteAllAction": MessageLookupByLibrary.simpleMessage("حذف الكل"),
        "deletePdfConfirm": MessageLookupByLibrary.simpleMessage(
            "حذف ملف الـ PDF هذا من المكتبة؟"),
        "downloadFullQuran":
            MessageLookupByLibrary.simpleMessage("تنزيل القرآن كاملاً"),
        "downloadSurahAction":
            MessageLookupByLibrary.simpleMessage("تنزيل السورة"),
        "downloadingProgress": m2,
        "englishTafsir":
            MessageLookupByLibrary.simpleMessage("التفسير الإنجليزي"),
        "englishTafsirTab": MessageLookupByLibrary.simpleMessage("تفسير EN"),
        "englishTranslation":
            MessageLookupByLibrary.simpleMessage("الترجمة الإنجليزية"),
        "enterAyahRangeHint": m3,
        "enterDisplayNameHint": MessageLookupByLibrary.simpleMessage("اسمك"),
        "eraserToolLabel": MessageLookupByLibrary.simpleMessage("أستيكة"),
        "errorDeletedMessage":
            MessageLookupByLibrary.simpleMessage("تم حذف الخطأ"),
        "errorDetailsLabel":
            MessageLookupByLibrary.simpleMessage("تفاصيل الخطأ"),
        "errorSavedMessage":
            MessageLookupByLibrary.simpleMessage("تم حفظ الخطأ"),
        "exampleHint": m4,
        "fullscreenAction": MessageLookupByLibrary.simpleMessage("ملء الشاشة"),
        "goAction": MessageLookupByLibrary.simpleMessage("انتقال"),
        "goToPageTitle":
            MessageLookupByLibrary.simpleMessage("الانتقال إلى صفحة"),
        "guestBadge": MessageLookupByLibrary.simpleMessage("مشارك"),
        "hideWordsAction":
            MessageLookupByLibrary.simpleMessage("إخفاء الكلمات"),
        "hideWordsSubtitle": MessageLookupByLibrary.simpleMessage(
            "إخفاء الكلمات حتى تقوم بتلاوتها"),
        "highlighterToolLabel": MessageLookupByLibrary.simpleMessage("تظليل"),
        "hostBadge": MessageLookupByLibrary.simpleMessage("مضيف"),
        "interactiveMushafTool":
            MessageLookupByLibrary.simpleMessage("الشرح التفاعلي على المصحف"),
        "interactiveMushafToolDesc": MessageLookupByLibrary.simpleMessage(
            "قلم وتظليل وأستيكة وتقليب الصفحات — يُعرض مباشرة للجميع"),
        "invalidMeetingLink": MessageLookupByLibrary.simpleMessage(
            "أدخل رابط أو كود ميتنج صحيحاً"),
        "joinMeetingAction":
            MessageLookupByLibrary.simpleMessage("انضمام لميتنج"),
        "joinRoomAction": MessageLookupByLibrary.simpleMessage("دخول الآن"),
        "manageAudioDownloadsTitle":
            MessageLookupByLibrary.simpleMessage("إدارة تنزيل التلاوات"),
        "meetingHistoryTab": MessageLookupByLibrary.simpleMessage("السجل"),
        "meetingHubSubtitle": MessageLookupByLibrary.simpleMessage(
            "أنشئ اجتماعاً فورياً أو انضم عبر الرابط المختصر"),
        "meetingHubTitle":
            MessageLookupByLibrary.simpleMessage("لقاءات القرآن"),
        "meetingLinkOrCodeHint": MessageLookupByLibrary.simpleMessage(
            "الصق الرابط المختصر أو الكود (مثل HLQ-...)"),
        "meetingNameHint":
            MessageLookupByLibrary.simpleMessage("مثال: حلقة الفجر"),
        "meetingNameLabel": MessageLookupByLibrary.simpleMessage("اسم الميتنج"),
        "meetingScheduleTab": MessageLookupByLibrary.simpleMessage("الجدول"),
        "micLabel": MessageLookupByLibrary.simpleMessage("الميكروفون"),
        "mushafAndAudioSection":
            MessageLookupByLibrary.simpleMessage("المصحف والصوتيات"),
        "mushafTasmeeAction":
            MessageLookupByLibrary.simpleMessage("المصحف والتسميع"),
        "navMain": MessageLookupByLibrary.simpleMessage("الرئيسية"),
        "navQuran": MessageLookupByLibrary.simpleMessage("القرآن"),
        "navSetting": MessageLookupByLibrary.simpleMessage("الإعدادات"),
        "nextAyah": MessageLookupByLibrary.simpleMessage("الآية التالية"),
        "noMeetingHistory":
            MessageLookupByLibrary.simpleMessage("لا يوجد سجل اجتماعات بعد"),
        "noMeetingHistorySubtitle": MessageLookupByLibrary.simpleMessage(
            "الاجتماعات التي تنشئها أو تنضم إليها ستظهر هنا"),
        "noNotesSubtitle": MessageLookupByLibrary.simpleMessage(
            "اضغط مطولاً على أي آية أثناء القراءة لإضافة علامة مرجعية"),
        "noNotesYet":
            MessageLookupByLibrary.simpleMessage("لا توجد علامات مرجعية بعد"),
        "noSavedErrorsSubtitle": MessageLookupByLibrary.simpleMessage(
            "اضغط على أي كلمة ملونة أثناء التسميع أو احفظها من التقرير"),
        "noSavedErrorsYet":
            MessageLookupByLibrary.simpleMessage("لا توجد أخطاء محفوظة بعد"),
        "noSavedHtmlsSubtitle": MessageLookupByLibrary.simpleMessage(
            "الصفحات التي تشاركها أو تستلمها تُحفظ هنا لإعادة استخدامها فوراً"),
        "noSavedHtmlsYet": MessageLookupByLibrary.simpleMessage(
            "لا توجد صفحات HTML محفوظة بعد"),
        "noSavedPdfsSubtitle": MessageLookupByLibrary.simpleMessage(
            "الملفات التي يشاركها المعلم تُحفظ هنا تلقائياً لفتحها في أي وقت"),
        "noSavedPdfsYet": MessageLookupByLibrary.simpleMessage(
            "لا توجد ملفات PDF محفوظة بعد"),
        "noScheduledMeetings":
            MessageLookupByLibrary.simpleMessage("لا توجد مواعيد مجدولة"),
        "noScheduledMeetingsSubtitle": MessageLookupByLibrary.simpleMessage(
            "أضف جدولاً أسبوعياً أو شهرياً أو بأيام محددة في السنة"),
        "noSearchResults": MessageLookupByLibrary.simpleMessage(
            "لم يتم العثور على آيات مطابقة"),
        "noStudentsYet": MessageLookupByLibrary.simpleMessage(
            "لم ينضم طلاب بعد — يمكنك التجربة محلياً"),
        "noneOption": MessageLookupByLibrary.simpleMessage("بدون"),
        "notRecitedLabel": MessageLookupByLibrary.simpleMessage("لم تُنطق"),
        "noteContentHint": MessageLookupByLibrary.simpleMessage(
            "اكتب تعليقاً أو تذكيراً لهذه العلامة (اختياري)..."),
        "noteDeletedMessage":
            MessageLookupByLibrary.simpleMessage("تم حذف العلامة المرجعية"),
        "noteHighlightColor":
            MessageLookupByLibrary.simpleMessage("لون التمييز"),
        "noteSavedMessage":
            MessageLookupByLibrary.simpleMessage("تم حفظ العلامة المرجعية"),
        "noteUpdatedMessage":
            MessageLookupByLibrary.simpleMessage("تم تحديث العلامة المرجعية"),
        "notesTitle": MessageLookupByLibrary.simpleMessage("العلامات المرجعية"),
        "offOption": MessageLookupByLibrary.simpleMessage("إيقاف"),
        "openInMushaf": MessageLookupByLibrary.simpleMessage("فتح في المصحف"),
        "openPdfAction": MessageLookupByLibrary.simpleMessage("فتح"),
        "pauseAction": MessageLookupByLibrary.simpleMessage("إيقاف مؤقت"),
        "pauseBetweenAyahs":
            MessageLookupByLibrary.simpleMessage("الفاصل بين الآيات"),
        "pauseHoldSettings": MessageLookupByLibrary.simpleMessage(
            "إيقاف مؤقت (اضغط مطولاً للإعدادات)"),
        "pauseSecondsTitle":
            MessageLookupByLibrary.simpleMessage("الفاصل بالثواني"),
        "pausedReciter": m5,
        "pdfCachedMessage":
            MessageLookupByLibrary.simpleMessage("تم الفتح من النسخة المحفوظة"),
        "pdfSavedLocallyMessage": MessageLookupByLibrary.simpleMessage(
            "تم حفظ الملف محلياً لفتحه في أي وقت"),
        "penToolLabel": MessageLookupByLibrary.simpleMessage("قلم"),
        "pickNewFileAction":
            MessageLookupByLibrary.simpleMessage("اختيار ملف جديد"),
        "pickTimeLabel": MessageLookupByLibrary.simpleMessage("الوقت"),
        "playAyah": MessageLookupByLibrary.simpleMessage("تشغيل الآية"),
        "playRecitation": MessageLookupByLibrary.simpleMessage("تشغيل التلاوة"),
        "playbackSettingsSubtitle": MessageLookupByLibrary.simpleMessage(
            "اختر القارئ والنطاق أو أدخل قيماً مخصصة"),
        "playbackSettingsTitle":
            MessageLookupByLibrary.simpleMessage("إعدادات تشغيل التلاوة"),
        "presetAyah": MessageLookupByLibrary.simpleMessage("الآية"),
        "presetPage": MessageLookupByLibrary.simpleMessage("الصفحة"),
        "presetSurah": MessageLookupByLibrary.simpleMessage("السورة"),
        "previousAyah": MessageLookupByLibrary.simpleMessage("الآية السابقة"),
        "quranAyahsCount": m6,
        "quranFilterAll": MessageLookupByLibrary.simpleMessage("الكل (١١٤)"),
        "quranFilterMadani": MessageLookupByLibrary.simpleMessage("مدنية (٢٥)"),
        "quranFilterMakki": MessageLookupByLibrary.simpleMessage("مكية (٨٩)"),
        "quranHizbLabel": m7,
        "quranJuzLabel": m8,
        "quranKareemTitle":
            MessageLookupByLibrary.simpleMessage("القرآن الكريم"),
        "quranMadani": MessageLookupByLibrary.simpleMessage("مدنية"),
        "quranMakki": MessageLookupByLibrary.simpleMessage("مكية"),
        "quranNoResults": MessageLookupByLibrary.simpleMessage(
            "لم يتم العثور على سورة مطابقة"),
        "quranPageLabel": m9,
        "quranQuarter1": m10,
        "quranQuarter2": m11,
        "quranQuarter3": m12,
        "quranSearchHint": MessageLookupByLibrary.simpleMessage(
            "ابحث عن سورة بالاسم أو الرقم..."),
        "quranTabJuz": MessageLookupByLibrary.simpleMessage("الأجزاء"),
        "quranTabQuarters": MessageLookupByLibrary.simpleMessage("الأرباع"),
        "quranTabSurahs": MessageLookupByLibrary.simpleMessage("السور"),
        "rangeFrom": MessageLookupByLibrary.simpleMessage("من"),
        "rangeRepeat": MessageLookupByLibrary.simpleMessage("تكرار المقطع"),
        "rangeTo": MessageLookupByLibrary.simpleMessage("إلى"),
        "receivingHtmlLabel":
            MessageLookupByLibrary.simpleMessage("جاري استلام الصفحة..."),
        "receivingPdfLabel":
            MessageLookupByLibrary.simpleMessage("جاري استلام الملف..."),
        "recitation": MessageLookupByLibrary.simpleMessage("تسميع"),
        "recitationAudioDownloadsTitle":
            MessageLookupByLibrary.simpleMessage("تنزيل صوت التلاوات"),
        "recitationRange": MessageLookupByLibrary.simpleMessage("نطاق التلاوة"),
        "reciterAyahsProgress": m13,
        "recurrenceMonthly": MessageLookupByLibrary.simpleMessage("شهري"),
        "recurrenceWeekly": MessageLookupByLibrary.simpleMessage("أسبوعي"),
        "recurrenceYearlyDates":
            MessageLookupByLibrary.simpleMessage("أيام محددة في السنة"),
        "redoAction": MessageLookupByLibrary.simpleMessage("استرجاع"),
        "rejoinAction": MessageLookupByLibrary.simpleMessage("إعادة الدخول"),
        "resumeAction": MessageLookupByLibrary.simpleMessage("استئناف"),
        "resumeHoldSettings": MessageLookupByLibrary.simpleMessage(
            "استئناف (اضغط مطولاً للإعدادات)"),
        "saveAllErrorsAction":
            MessageLookupByLibrary.simpleMessage("حفظ كل الأخطاء"),
        "saveAnnotationsAction":
            MessageLookupByLibrary.simpleMessage("حفظ التفاعل"),
        "saveErrorAction": MessageLookupByLibrary.simpleMessage("حفظ الخطأ"),
        "saveNoteAction": MessageLookupByLibrary.simpleMessage("حفظ العلامة"),
        "saveScheduleAction":
            MessageLookupByLibrary.simpleMessage("حفظ في الجدول"),
        "savedErrorsTab":
            MessageLookupByLibrary.simpleMessage("الأخطاء المحفوظة"),
        "savedFilesQuickReuseTitle":
            MessageLookupByLibrary.simpleMessage("الملفات المستخدمة سابقاً"),
        "savedHtmlsTab": MessageLookupByLibrary.simpleMessage("صفحات HTML"),
        "savedLibrarySubtitle": MessageLookupByLibrary.simpleMessage(
            "افتح ملفات PDF وصفحات HTML المشتركة في أي وقت"),
        "savedLibraryTitle":
            MessageLookupByLibrary.simpleMessage("الملفات المحفوظة"),
        "savedPdfsLibrarySubtitle": MessageLookupByLibrary.simpleMessage(
            "افتح الملفات المشتركة في أي وقت بدون إنترنت"),
        "savedPdfsLibraryTitle":
            MessageLookupByLibrary.simpleMessage("ملفات PDF المحفوظة"),
        "savedPdfsTab": MessageLookupByLibrary.simpleMessage("ملفات PDF"),
        "scheduleValidationError": MessageLookupByLibrary.simpleMessage(
            "يرجى إدخال الاسم واختيار يوم أو تاريخ واحد على الأقل"),
        "searchAyahHint": MessageLookupByLibrary.simpleMessage(
            "ابحث بنص الآية أو الترجمة..."),
        "searchAyahTitle": MessageLookupByLibrary.simpleMessage("البحث عن آية"),
        "searchReciterHint":
            MessageLookupByLibrary.simpleMessage("ابحث عن قارئ..."),
        "searchResultsCount": m14,
        "searchSurahHint":
            MessageLookupByLibrary.simpleMessage("ابحث عن سورة..."),
        "selectAyahTitle": MessageLookupByLibrary.simpleMessage("اختر الآية"),
        "selectMonthDaysLabel":
            MessageLookupByLibrary.simpleMessage("اختر أيام الشهر"),
        "selectReciter": MessageLookupByLibrary.simpleMessage("اختر القارئ"),
        "selectStudentLabel": MessageLookupByLibrary.simpleMessage("الطالب"),
        "selectWeekdaysLabel":
            MessageLookupByLibrary.simpleMessage("اختر أيام الأسبوع"),
        "selectYearDatesLabel":
            MessageLookupByLibrary.simpleMessage("اختر تواريخ في السنة"),
        "selfPracticeLabel":
            MessageLookupByLibrary.simpleMessage("نفسي (محلي)"),
        "settingsAboutSection":
            MessageLookupByLibrary.simpleMessage("حول التطبيق"),
        "settingsAppearanceSection":
            MessageLookupByLibrary.simpleMessage("المظهر"),
        "settingsSubtitle": MessageLookupByLibrary.simpleMessage(
            "خصّص المظهر والخطوط واللغة بما يناسبك"),
        "settingsTitle": MessageLookupByLibrary.simpleMessage("الإعدادات"),
        "settingsTypographySection":
            MessageLookupByLibrary.simpleMessage("الخطوط واللغة"),
        "settingsVersionLabel": MessageLookupByLibrary.simpleMessage("الإصدار"),
        "shareHtmlTool":
            MessageLookupByLibrary.simpleMessage("مشاركة صفحة HTML تفاعلية"),
        "shareHtmlToolDesc": MessageLookupByLibrary.simpleMessage(
            "اختر ملف HTML أو أعد استخدام المحفوظ — التمرير والضغط يتزامن للطرفين"),
        "sharePdfTool":
            MessageLookupByLibrary.simpleMessage("مشاركة ملف PDF تفاعلي"),
        "sharePdfToolDesc": MessageLookupByLibrary.simpleMessage(
            "اختر ملف PDF للشرح والرسم والتظليل ومزامنته مع الطلاب"),
        "shortLinkCopied":
            MessageLookupByLibrary.simpleMessage("تم نسخ رابط الميتنج المختصر"),
        "showWordsAction":
            MessageLookupByLibrary.simpleMessage("إظهار الكلمات"),
        "skippedWordDetails": MessageLookupByLibrary.simpleMessage(
            "تم تخطي هذه الكلمة أو لم يتم نطقها بوضوح أثناء التسميع."),
        "sleepTimer": MessageLookupByLibrary.simpleMessage("مؤقت النوم"),
        "sleepTimerMinTitle":
            MessageLookupByLibrary.simpleMessage("مؤقت النوم (دقيقة)"),
        "startNowAction": MessageLookupByLibrary.simpleMessage("بدء"),
        "startRecitationNow":
            MessageLookupByLibrary.simpleMessage("تشغيل التلاوة الآن"),
        "startTasmeeNow": MessageLookupByLibrary.simpleMessage("ابدأ التسميع"),
        "startTypingToSearch": MessageLookupByLibrary.simpleMessage(
            "اكتب أي كلمة من القرآن أو اضغط على الميكروفون للبحث بالصوت"),
        "stopAction": MessageLookupByLibrary.simpleMessage("إيقاف"),
        "stopRecitation": MessageLookupByLibrary.simpleMessage("إيقاف التلاوة"),
        "studentNoteSent": MessageLookupByLibrary.simpleMessage(
            "تم إرسال العلامة المرجعية للطالب"),
        "surahName": m15,
        "tadabburAndAction":
            MessageLookupByLibrary.simpleMessage("التدبر والعمل"),
        "tadabburAyahOnly": m16,
        "tadabburEmptySection": MessageLookupByLibrary.simpleMessage(
            "لا توجد بيانات تدبر في هذا القسم"),
        "tadabburFullPage":
            MessageLookupByLibrary.simpleMessage("تأملات الصفحة كاملة"),
        "tadabburPageTitle": m17,
        "tadabburTabGuidance": MessageLookupByLibrary.simpleMessage("توجيهات"),
        "tadabburTabMeanings": MessageLookupByLibrary.simpleMessage("معاني"),
        "tadabburTabStops": MessageLookupByLibrary.simpleMessage("وقفات"),
        "tadabburTabWorks": MessageLookupByLibrary.simpleMessage("أعمال"),
        "tafsir": MessageLookupByLibrary.simpleMessage("التفسير"),
        "tafsirAndTranslation":
            MessageLookupByLibrary.simpleMessage("التفسير والترجمة"),
        "tajweedCheckDisabled":
            MessageLookupByLibrary.simpleMessage("التجويد متوقف"),
        "tajweedCheckEnabled":
            MessageLookupByLibrary.simpleMessage("التجويد مفعّل"),
        "tajweedCheckSubtitle": MessageLookupByLibrary.simpleMessage(
            "فحص المد والغنة والقلقلة والتشكيل"),
        "tajweedColoringSubtitle": MessageLookupByLibrary.simpleMessage(
            "عرض آيات المصحف بألوان أحكام التجويد"),
        "tajweedColoringTitle":
            MessageLookupByLibrary.simpleMessage("تفعيل ألوان التجويد"),
        "tasmeeAccuracy": MessageLookupByLibrary.simpleMessage("الدقة"),
        "tasmeeConfigSubtitle": MessageLookupByLibrary.simpleMessage(
            "اختر ما تريد تسميعه وخيارات التسميع"),
        "tasmeeConfigTitle":
            MessageLookupByLibrary.simpleMessage("إعدادات التسميع"),
        "tasmeeCorrectWords": MessageLookupByLibrary.simpleMessage("صحيح"),
        "tasmeeDuration": MessageLookupByLibrary.simpleMessage("المدة"),
        "tasmeeListening": MessageLookupByLibrary.simpleMessage("اتلُ الآن..."),
        "tasmeeMissedWords": MessageLookupByLibrary.simpleMessage("أخطاء"),
        "tasmeeMistakesSection":
            MessageLookupByLibrary.simpleMessage("الملاحظات المسجلة"),
        "tasmeeNoMistakes": MessageLookupByLibrary.simpleMessage(
            "أحسنت! لم تُسجَّل أخطاء في هذه الجلسة."),
        "tasmeePreparing":
            MessageLookupByLibrary.simpleMessage("جاري تجهيز التسميع..."),
        "tasmeeReportTitle":
            MessageLookupByLibrary.simpleMessage("تقرير التسميع"),
        "tasmeeRetryAction":
            MessageLookupByLibrary.simpleMessage("إعادة التسميع"),
        "tasmeeSkippedWordLabel":
            MessageLookupByLibrary.simpleMessage("كلمة متخطاة / غير مطابقة"),
        "tasmeeTajweedWarnings": MessageLookupByLibrary.simpleMessage("تجويد"),
        "teacherRecitationTool": MessageLookupByLibrary.simpleMessage(
            "تتبع تسميع الطالب والملاحظات"),
        "teacherRecitationToolDesc": MessageLookupByLibrary.simpleMessage(
            "متابعة التسميع المباشر وحفظ العلامات المرجعية في مصحف الطلاب"),
        "teacherToolsSubtitle": MessageLookupByLibrary.simpleMessage(
            "اختر الأداة المناسبة للجلسة الحالية"),
        "teacherToolsTitle":
            MessageLookupByLibrary.simpleMessage("أدوات المعلم القرآنية"),
        "themeAmoledSubtitle": MessageLookupByLibrary.simpleMessage(
            "خلفية سوداء بالكامل في الوضع الداكن"),
        "themeAmoledTitle": MessageLookupByLibrary.simpleMessage(
            "الوضع الأسود العميق (AMOLED)"),
        "themeColorTitle": MessageLookupByLibrary.simpleMessage("لون التطبيق"),
        "themeFontSample": MessageLookupByLibrary.simpleMessage("أبجد هوز"),
        "themeFontTitle": MessageLookupByLibrary.simpleMessage("الخط"),
        "themeLanguageSystem":
            MessageLookupByLibrary.simpleMessage("لغة الجهاز"),
        "themeLanguageTitle": MessageLookupByLibrary.simpleMessage("اللغة"),
        "themeLanguageTooltip":
            MessageLookupByLibrary.simpleMessage("تغيير اللغة"),
        "themeModeDark": MessageLookupByLibrary.simpleMessage("داكن"),
        "themeModeLight": MessageLookupByLibrary.simpleMessage("فاتح"),
        "themeModeSystem": MessageLookupByLibrary.simpleMessage("تلقائي"),
        "themeModeTitle": MessageLookupByLibrary.simpleMessage("وضع التطبيق"),
        "themePaletteAmber": MessageLookupByLibrary.simpleMessage("عنبري"),
        "themePaletteBlue": MessageLookupByLibrary.simpleMessage("أزرق"),
        "themePaletteCharcoal": MessageLookupByLibrary.simpleMessage("فحمي"),
        "themePaletteCrimson": MessageLookupByLibrary.simpleMessage("قرمزي"),
        "themePaletteCyan": MessageLookupByLibrary.simpleMessage("سماوي"),
        "themePaletteEmerald": MessageLookupByLibrary.simpleMessage("زمردي"),
        "themePaletteForest": MessageLookupByLibrary.simpleMessage("أخضر غابي"),
        "themePaletteGold": MessageLookupByLibrary.simpleMessage("ذهبي"),
        "themePaletteIndigo": MessageLookupByLibrary.simpleMessage("نيلي"),
        "themePaletteLime": MessageLookupByLibrary.simpleMessage("ليموني"),
        "themePaletteMagenta":
            MessageLookupByLibrary.simpleMessage("أرجواني زاهي"),
        "themePaletteMocha": MessageLookupByLibrary.simpleMessage("موكا"),
        "themePaletteOcean": MessageLookupByLibrary.simpleMessage("محيطي"),
        "themePaletteOlive": MessageLookupByLibrary.simpleMessage("زيتوني"),
        "themePaletteOrange": MessageLookupByLibrary.simpleMessage("برتقالي"),
        "themePalettePink": MessageLookupByLibrary.simpleMessage("زهري"),
        "themePalettePurple": MessageLookupByLibrary.simpleMessage("أرجواني"),
        "themePaletteRed": MessageLookupByLibrary.simpleMessage("أحمر"),
        "themePaletteRose": MessageLookupByLibrary.simpleMessage("وردي"),
        "themePaletteSand": MessageLookupByLibrary.simpleMessage("رملي"),
        "themePaletteSky": MessageLookupByLibrary.simpleMessage("سماوي فاتح"),
        "themePaletteSlate": MessageLookupByLibrary.simpleMessage("أردوازي"),
        "themePaletteTeal": MessageLookupByLibrary.simpleMessage("تركواز"),
        "themePaletteViolet": MessageLookupByLibrary.simpleMessage("بنفسجي"),
        "themeReset": MessageLookupByLibrary.simpleMessage("استعادة الافتراضي"),
        "themeToggleTooltip":
            MessageLookupByLibrary.simpleMessage("التبديل بين الفاتح والداكن"),
        "translationTab": MessageLookupByLibrary.simpleMessage("الترجمة"),
        "undoAction": MessageLookupByLibrary.simpleMessage("تراجع"),
        "updateNoteAction":
            MessageLookupByLibrary.simpleMessage("تحديث العلامة"),
        "verseRepeat": MessageLookupByLibrary.simpleMessage("تكرار الآية"),
        "viewEditNoteAction": MessageLookupByLibrary.simpleMessage(
            "عرض / تعديل العلامة المرجعية"),
        "voiceSearchAction":
            MessageLookupByLibrary.simpleMessage("البحث بالصوت"),
        "voiceSearchError": MessageLookupByLibrary.simpleMessage(
            "تعذر التعرف على التلاوة أو الوصول للميكروفون"),
        "voiceSearchListening": MessageLookupByLibrary.simpleMessage(
            "جاري الاستماع... اتلُ أي آية"),
        "voiceSearchPreparing": MessageLookupByLibrary.simpleMessage(
            "جاري تجهيز نموذج البحث الصوتي..."),
        "wordErrorDialogTitle":
            MessageLookupByLibrary.simpleMessage("تفاصيل الخطأ"),
        "yourRecitationLabel": MessageLookupByLibrary.simpleMessage("ما نطقته")
      };
}
