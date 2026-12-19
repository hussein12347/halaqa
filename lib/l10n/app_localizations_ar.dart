// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get themeModeTitle => 'وضع التطبيق';

  @override
  String get themeModeSystem => 'تلقائي';

  @override
  String get themeModeLight => 'فاتح';

  @override
  String get themeModeDark => 'داكن';

  @override
  String get themeColorTitle => 'لون التطبيق';

  @override
  String get themeFontTitle => 'الخط';

  @override
  String get themeFontSample => 'أبجد هوز';

  @override
  String get themeLanguageTitle => 'اللغة';

  @override
  String get themeLanguageSystem => 'لغة الجهاز';

  @override
  String get themeLanguageTooltip => 'تغيير اللغة';

  @override
  String get themeAmoledTitle => 'الوضع الأسود العميق (AMOLED)';

  @override
  String get themeAmoledSubtitle => 'خلفية سوداء بالكامل في الوضع الداكن';

  @override
  String get themeReset => 'استعادة الافتراضي';

  @override
  String get themeToggleTooltip => 'التبديل بين الفاتح والداكن';

  @override
  String get themePaletteBlue => 'أزرق';

  @override
  String get themePaletteIndigo => 'نيلي';

  @override
  String get themePaletteViolet => 'بنفسجي';

  @override
  String get themePaletteRose => 'وردي';

  @override
  String get themePaletteRed => 'أحمر';

  @override
  String get themePaletteOrange => 'برتقالي';

  @override
  String get themePaletteGold => 'ذهبي';

  @override
  String get themePaletteEmerald => 'زمردي';

  @override
  String get themePaletteTeal => 'تركواز';

  @override
  String get themePaletteOcean => 'محيطي';

  @override
  String get themePaletteMocha => 'موكا';

  @override
  String get themePaletteSlate => 'أردوازي';

  @override
  String get themePaletteSky => 'سماوي فاتح';

  @override
  String get themePaletteCyan => 'سماوي';

  @override
  String get themePaletteForest => 'أخضر غابي';

  @override
  String get themePaletteOlive => 'زيتوني';

  @override
  String get themePaletteLime => 'ليموني';

  @override
  String get themePaletteAmber => 'عنبري';

  @override
  String get themePaletteCrimson => 'قرمزي';

  @override
  String get themePalettePink => 'زهري';

  @override
  String get themePaletteMagenta => 'أرجواني زاهي';

  @override
  String get themePalettePurple => 'أرجواني';

  @override
  String get themePaletteSand => 'رملي';

  @override
  String get themePaletteCharcoal => 'فحمي';

  @override
  String get navMain => 'الرئيسية';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navSetting => 'الإعدادات';

  @override
  String get appName => 'حلقة';

  @override
  String get appTagline => 'رفيقك لتلاوة القرآن الكريم وتدارسه';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSubtitle => 'خصّص المظهر والخطوط واللغة بما يناسبك';

  @override
  String get settingsAppearanceSection => 'المظهر';

  @override
  String get settingsTypographySection => 'الخطوط واللغة';

  @override
  String get settingsAboutSection => 'حول التطبيق';

  @override
  String get settingsVersionLabel => 'الإصدار';

  @override
  String get quranSearchHint => 'ابحث عن سورة بالاسم أو الرقم...';

  @override
  String get quranFilterAll => 'الكل (١١٤)';

  @override
  String get quranFilterMakki => 'مكية (٨٩)';

  @override
  String get quranFilterMadani => 'مدنية (٢٥)';

  @override
  String get quranMakki => 'مكية';

  @override
  String get quranMadani => 'مدنية';

  @override
  String quranAyahsCount(Object count) {
    return '$count آيات';
  }

  @override
  String quranPageLabel(Object page) {
    return 'صفحة $page';
  }

  @override
  String quranJuzLabel(Object juz) {
    return 'الجزء $juz';
  }

  @override
  String get quranNoResults => 'لم يتم العثور على سورة مطابقة';

  @override
  String get quranTabSurahs => 'السور';

  @override
  String get quranTabJuz => 'الأجزاء';

  @override
  String get quranTabQuarters => 'الأرباع';

  @override
  String quranHizbLabel(Object hizb) {
    return 'الحزب $hizb';
  }

  @override
  String quranQuarter1(Object hizb) {
    return 'ربع الحزب $hizb';
  }

  @override
  String quranQuarter2(Object hizb) {
    return 'نصف الحزب $hizb';
  }

  @override
  String quranQuarter3(Object hizb) {
    return 'ثلاثة أرباع الحزب $hizb';
  }

  @override
  String surahName(String name) {
    return 'سورة $name';
  }

  @override
  String ayahNumber(int number) {
    return 'الآية $number';
  }

  @override
  String get tafsir => 'التفسير';

  @override
  String get copyAyah => 'نسخ الآية';

  @override
  String get back => 'رجوع';

  @override
  String get addToFavorites => 'إضافة إلى المفضلة';

  @override
  String get recitation => 'تسميع';

  @override
  String get pauseHoldSettings => 'إيقاف مؤقت (اضغط مطولاً للإعدادات)';

  @override
  String get resumeHoldSettings => 'استئناف (اضغط مطولاً للإعدادات)';

  @override
  String get playRecitation => 'تشغيل التلاوة';

  @override
  String get selectReciter => 'اختر القارئ';

  @override
  String get stopRecitation => 'إيقاف التلاوة';

  @override
  String get tafsirAndTranslation => 'التفسير والترجمة';

  @override
  String get tadabburAndAction => 'التدبر والعمل';

  @override
  String get arabicTafsir => 'التفسير العربي';

  @override
  String get englishTafsir => 'التفسير الإنجليزي';

  @override
  String get englishTranslation => 'الترجمة الإنجليزية';

  @override
  String get arabicTafsirTab => 'التفسير';

  @override
  String get translationTab => 'الترجمة';

  @override
  String get englishTafsirTab => 'تفسير EN';

  @override
  String get previousAyah => 'الآية السابقة';

  @override
  String get nextAyah => 'الآية التالية';

  @override
  String get playAyah => 'تشغيل الآية';

  @override
  String get copyAction => 'نسخ';

  @override
  String get copiedMessage => 'تم النسخ';

  @override
  String tadabburPageTitle(int page) {
    return 'التدبر والعمل • صفحة $page';
  }

  @override
  String get tadabburTabStops => 'وقفات';

  @override
  String get tadabburTabGuidance => 'توجيهات';

  @override
  String get tadabburTabWorks => 'أعمال';

  @override
  String get tadabburTabMeanings => 'معاني';

  @override
  String tadabburAyahOnly(int ayah) {
    return 'تأملات الآية $ayah';
  }

  @override
  String get tadabburFullPage => 'تأملات الصفحة كاملة';

  @override
  String get tadabburEmptySection => 'لا توجد بيانات تدبر في هذا القسم';

  @override
  String get playbackSettingsTitle => 'إعدادات تشغيل التلاوة';

  @override
  String get playbackSettingsSubtitle =>
      'اختر القارئ والنطاق أو أدخل قيماً مخصصة';

  @override
  String get stopAction => 'إيقاف';

  @override
  String get recitationRange => 'نطاق التلاوة';

  @override
  String get presetAyah => 'الآية';

  @override
  String get presetPage => 'الصفحة';

  @override
  String get presetSurah => 'السورة';

  @override
  String get rangeFrom => 'من';

  @override
  String get rangeTo => 'إلى';

  @override
  String get verseRepeat => 'تكرار الآية';

  @override
  String get rangeRepeat => 'تكرار المقطع';

  @override
  String get pauseBetweenAyahs => 'الفاصل بين الآيات';

  @override
  String get sleepTimer => 'مؤقت النوم';

  @override
  String get noneOption => 'بدون';

  @override
  String get offOption => 'إيقاف';

  @override
  String get startRecitationNow => 'تشغيل التلاوة الآن';

  @override
  String get customValue => 'قيمة مخصصة';

  @override
  String exampleHint(String example) {
    return 'مثال: $example';
  }

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get applyAction => 'تطبيق';

  @override
  String get goAction => 'انتقال';

  @override
  String get searchSurahHint => 'ابحث عن سورة...';

  @override
  String get selectAyahTitle => 'اختر الآية';

  @override
  String enterAyahRangeHint(int min, int max) {
    return 'اكتب رقم الآية ($min - $max)';
  }

  @override
  String get pauseSecondsTitle => 'الفاصل بالثواني';

  @override
  String get sleepTimerMinTitle => 'مؤقت النوم (دقيقة)';

  @override
  String get goToPageTitle => 'الانتقال إلى صفحة';

  @override
  String get mushafAndAudioSection => 'المصحف والصوتيات';

  @override
  String get tajweedColoringTitle => 'تفعيل ألوان التجويد';

  @override
  String get tajweedColoringSubtitle => 'عرض آيات المصحف بألوان أحكام التجويد';

  @override
  String get manageAudioDownloadsTitle => 'إدارة تنزيل التلاوات';

  @override
  String get audioDownloadsSubtitle =>
      'تنزيل سور محددة أو القرآن كاملاً للاستماع بدون إنترنت';

  @override
  String downloadingProgress(String name, String percent) {
    return 'جاري التنزيل: $name ($percent%)';
  }

  @override
  String pausedReciter(String name) {
    return 'متوقف مؤقتاً: $name';
  }

  @override
  String get pauseAction => 'إيقاف مؤقت';

  @override
  String get resumeAction => 'استئناف';

  @override
  String get recitationAudioDownloadsTitle => 'تنزيل صوت التلاوات';

  @override
  String get searchReciterHint => 'ابحث عن قارئ...';

  @override
  String reciterAyahsProgress(String type, int downloaded, int total) {
    return '$type • $downloaded / $total آية';
  }

  @override
  String get downloadFullQuran => 'تنزيل القرآن كاملاً';

  @override
  String get deleteAllAction => 'حذف الكل';

  @override
  String get deleteAction => 'حذف';

  @override
  String get downloadSurahAction => 'تنزيل السورة';

  @override
  String get confirmDeleteTitle => 'تأكيد الحذف';

  @override
  String get confirmDeleteAllReciter => 'حذف جميع تلاوات هذا القارئ؟';

  @override
  String ayahProgressCount(int downloaded, int total) {
    return '$downloaded / $total آية';
  }

  @override
  String get notesTitle => 'العلامات المرجعية';

  @override
  String get addNoteAction => 'إضافة علامة مرجعية';

  @override
  String get viewEditNoteAction => 'عرض / تعديل العلامة المرجعية';

  @override
  String get noteContentHint =>
      'اكتب تعليقاً أو تذكيراً لهذه العلامة (اختياري)...';

  @override
  String get noteHighlightColor => 'لون التمييز';

  @override
  String get saveNoteAction => 'حفظ العلامة';

  @override
  String get updateNoteAction => 'تحديث العلامة';

  @override
  String get noteSavedMessage => 'تم حفظ العلامة المرجعية';

  @override
  String get noteUpdatedMessage => 'تم تحديث العلامة المرجعية';

  @override
  String get noteDeletedMessage => 'تم حذف العلامة المرجعية';

  @override
  String get noNotesYet => 'لا توجد علامات مرجعية بعد';

  @override
  String get noNotesSubtitle =>
      'اضغط مطولاً على أي آية أثناء القراءة لإضافة علامة مرجعية';

  @override
  String get confirmDeleteAllNotes => 'حذف جميع العلامات المرجعية المحفوظة؟';

  @override
  String get openInMushaf => 'فتح في المصحف';

  @override
  String get quranKareemTitle => 'القرآن الكريم';

  @override
  String get searchAyahTitle => 'البحث عن آية';

  @override
  String get searchAyahHint => 'ابحث بنص الآية أو الترجمة...';

  @override
  String get voiceSearchAction => 'البحث بالصوت';

  @override
  String get voiceSearchListening => 'جاري الاستماع... اتلُ أي آية';

  @override
  String get voiceSearchPreparing => 'جاري تجهيز نموذج البحث الصوتي...';

  @override
  String get voiceSearchError => 'تعذر التعرف على التلاوة أو الوصول للميكروفون';

  @override
  String searchResultsCount(int count) {
    return '$count نتيجة';
  }

  @override
  String get noSearchResults => 'لم يتم العثور على آيات مطابقة';

  @override
  String get startTypingToSearch =>
      'اكتب أي كلمة من القرآن أو اضغط على الميكروفون للبحث بالصوت';

  @override
  String get hideWordsAction => 'إخفاء الكلمات';

  @override
  String get showWordsAction => 'إظهار الكلمات';

  @override
  String get tajweedCheckEnabled => 'التجويد مفعّل';

  @override
  String get tajweedCheckDisabled => 'التجويد متوقف';

  @override
  String get tasmeePreparing => 'جاري تجهيز التسميع...';

  @override
  String get tasmeeListening => 'اتلُ الآن...';

  @override
  String get tasmeeConfigTitle => 'إعدادات التسميع';

  @override
  String get tasmeeConfigSubtitle => 'اختر ما تريد تسميعه وخيارات التسميع';

  @override
  String get startTasmeeNow => 'ابدأ التسميع';

  @override
  String get hideWordsSubtitle => 'إخفاء الكلمات حتى تقوم بتلاوتها';

  @override
  String get tajweedCheckSubtitle => 'فحص المد والغنة والقلقلة والتشكيل';

  @override
  String get tasmeeReportTitle => 'تقرير التسميع';

  @override
  String get tasmeeAccuracy => 'الدقة';

  @override
  String get tasmeeDuration => 'المدة';

  @override
  String get tasmeeCorrectWords => 'صحيح';

  @override
  String get tasmeeTajweedWarnings => 'تجويد';

  @override
  String get tasmeeMissedWords => 'أخطاء';

  @override
  String get tasmeeMistakesSection => 'الملاحظات المسجلة';

  @override
  String get tasmeeNoMistakes => 'أحسنت! لم تُسجَّل أخطاء في هذه الجلسة.';

  @override
  String get tasmeeSkippedWordLabel => 'كلمة متخطاة / غير مطابقة';

  @override
  String get tasmeeRetryAction => 'إعادة التسميع';

  @override
  String get closeAction => 'إغلاق';

  @override
  String get savedErrorsTab => 'الأخطاء المحفوظة';

  @override
  String get wordErrorDialogTitle => 'تفاصيل الخطأ';

  @override
  String get saveErrorAction => 'حفظ الخطأ';

  @override
  String get saveAllErrorsAction => 'حفظ كل الأخطاء';

  @override
  String get errorSavedMessage => 'تم حفظ الخطأ';

  @override
  String get allErrorsSavedMessage => 'تم حفظ جميع الأخطاء';

  @override
  String get errorDeletedMessage => 'تم حذف الخطأ';

  @override
  String get noSavedErrorsYet => 'لا توجد أخطاء محفوظة بعد';

  @override
  String get noSavedErrorsSubtitle =>
      'اضغط على أي كلمة ملونة أثناء التسميع أو احفظها من التقرير';

  @override
  String get confirmDeleteAllErrors => 'حذف جميع الأخطاء المحفوظة؟';

  @override
  String get yourRecitationLabel => 'ما نطقته';

  @override
  String get correctPronunciationLabel => 'النطق الصحيح';

  @override
  String get errorDetailsLabel => 'تفاصيل الخطأ';

  @override
  String get notRecitedLabel => 'لم تُنطق';

  @override
  String get skippedWordDetails =>
      'تم تخطي هذه الكلمة أو لم يتم نطقها بوضوح أثناء التسميع.';

  @override
  String get meetingHubTitle => 'لقاءات القرآن';

  @override
  String get meetingHubSubtitle =>
      'أنشئ اجتماعاً فورياً أو انضم عبر الرابط المختصر';

  @override
  String get createMeetingAction => 'إنشاء ميتنج';

  @override
  String get joinMeetingAction => 'انضمام لميتنج';

  @override
  String get meetingNameLabel => 'اسم الميتنج';

  @override
  String get meetingNameHint => 'مثال: حلقة الفجر';

  @override
  String get meetingLinkOrCodeHint =>
      'الصق الرابط المختصر أو الكود (مثل HLQ-...)';

  @override
  String get shortLinkCopied => 'تم نسخ رابط الميتنج المختصر';

  @override
  String get invalidMeetingLink => 'أدخل رابط أو كود ميتنج صحيحاً';

  @override
  String get meetingHistoryTab => 'السجل';

  @override
  String get meetingScheduleTab => 'الجدول';

  @override
  String get noMeetingHistory => 'لا يوجد سجل اجتماعات بعد';

  @override
  String get noMeetingHistorySubtitle =>
      'الاجتماعات التي تنشئها أو تنضم إليها ستظهر هنا';

  @override
  String get noScheduledMeetings => 'لا توجد مواعيد مجدولة';

  @override
  String get noScheduledMeetingsSubtitle =>
      'أضف جدولاً أسبوعياً أو شهرياً أو بأيام محددة في السنة';

  @override
  String get addScheduleAction => 'إضافة للجدول';

  @override
  String get rejoinAction => 'إعادة الدخول';

  @override
  String get startNowAction => 'بدء';

  @override
  String get copyLinkAction => 'نسخ الرابط';

  @override
  String get hostBadge => 'مضيف';

  @override
  String get guestBadge => 'مشارك';

  @override
  String get recurrenceWeekly => 'أسبوعي';

  @override
  String get recurrenceMonthly => 'شهري';

  @override
  String get recurrenceYearlyDates => 'أيام محددة في السنة';

  @override
  String get pickTimeLabel => 'الوقت';

  @override
  String get selectWeekdaysLabel => 'اختر أيام الأسبوع';

  @override
  String get selectMonthDaysLabel => 'اختر أيام الشهر';

  @override
  String get selectYearDatesLabel => 'اختر تواريخ في السنة';

  @override
  String get addDateAction => 'إضافة تاريخ';

  @override
  String get enterDisplayNameHint => 'اسمك';

  @override
  String get joinRoomAction => 'دخول الآن';

  @override
  String get micLabel => 'الميكروفون';

  @override
  String get cameraLabel => 'الكاميرا';

  @override
  String get mushafTasmeeAction => 'المصحف والتسميع';

  @override
  String get closeMushafAction => 'إغلاق المصحف';

  @override
  String get saveScheduleAction => 'حفظ في الجدول';

  @override
  String get scheduleValidationError =>
      'يرجى إدخال الاسم واختيار يوم أو تاريخ واحد على الأقل';

  @override
  String get teacherToolsTitle => 'أدوات المعلم القرآنية';

  @override
  String get teacherToolsSubtitle => 'اختر الأداة المناسبة للجلسة الحالية';

  @override
  String get teacherRecitationTool => 'تتبع تسميع الطالب والملاحظات';

  @override
  String get teacherRecitationToolDesc =>
      'متابعة التسميع المباشر وحفظ العلامات المرجعية في مصحف الطلاب';

  @override
  String get interactiveMushafTool => 'الشرح التفاعلي على المصحف';

  @override
  String get interactiveMushafToolDesc =>
      'قلم وتظليل وأستيكة وتقليب الصفحات — يُعرض مباشرة للجميع';

  @override
  String get selectStudentLabel => 'الطالب';

  @override
  String get noStudentsYet => 'لم ينضم طلاب بعد — يمكنك التجربة محلياً';

  @override
  String get penToolLabel => 'قلم';

  @override
  String get highlighterToolLabel => 'تظليل';

  @override
  String get eraserToolLabel => 'أستيكة';

  @override
  String get undoAction => 'تراجع';

  @override
  String get clearPageAction => 'مسح';

  @override
  String get fullscreenAction => 'ملء الشاشة';

  @override
  String get selfPracticeLabel => 'نفسي (محلي)';

  @override
  String get studentNoteSent => 'تم إرسال العلامة المرجعية للطالب';

  @override
  String get sharePdfTool => 'مشاركة ملف PDF تفاعلي';

  @override
  String get sharePdfToolDesc =>
      'اختر ملف PDF للشرح والرسم والتظليل ومزامنته مع الطلاب';

  @override
  String get savedPdfsLibraryTitle => 'ملفات PDF المحفوظة';

  @override
  String get savedPdfsLibrarySubtitle =>
      'افتح الملفات المشتركة في أي وقت بدون إنترنت';

  @override
  String get noSavedPdfsYet => 'لا توجد ملفات PDF محفوظة بعد';

  @override
  String get noSavedPdfsSubtitle =>
      'الملفات التي يشاركها المعلم تُحفظ هنا تلقائياً لفتحها في أي وقت';

  @override
  String get saveAnnotationsAction => 'حفظ التفاعل';

  @override
  String get annotationsSavedBadge => 'التفاعل محفوظ';

  @override
  String get annotationsSavedMessage => 'تم حفظ تفاعل المعلم على ملف الـ PDF';

  @override
  String get annotationsRemovedMessage => 'تم إلغاء حفظ التفاعل';

  @override
  String get receivingPdfLabel => 'جاري استلام الملف...';

  @override
  String get pdfCachedMessage => 'تم الفتح من النسخة المحفوظة';

  @override
  String get pdfSavedLocallyMessage => 'تم حفظ الملف محلياً لفتحه في أي وقت';

  @override
  String get deletePdfConfirm => 'حذف ملف الـ PDF هذا من المكتبة؟';

  @override
  String get openPdfAction => 'فتح';

  @override
  String get redoAction => 'استرجاع';

  @override
  String get shareHtmlTool => 'مشاركة صفحة HTML تفاعلية';

  @override
  String get shareHtmlToolDesc =>
      'اختر ملف HTML أو أعد استخدام المحفوظ — التمرير والضغط يتزامن للطرفين';

  @override
  String get savedLibraryTitle => 'الملفات المحفوظة';

  @override
  String get savedLibrarySubtitle =>
      'افتح ملفات PDF وصفحات HTML المشتركة في أي وقت';

  @override
  String get savedPdfsTab => 'ملفات PDF';

  @override
  String get savedHtmlsTab => 'صفحات HTML';

  @override
  String get noSavedHtmlsYet => 'لا توجد صفحات HTML محفوظة بعد';

  @override
  String get noSavedHtmlsSubtitle =>
      'الصفحات التي تشاركها أو تستلمها تُحفظ هنا لإعادة استخدامها فوراً';

  @override
  String get pickNewFileAction => 'اختيار ملف جديد';

  @override
  String get savedFilesQuickReuseTitle => 'الملفات المستخدمة سابقاً';

  @override
  String get receivingHtmlLabel => 'جاري استلام الصفحة...';

  @override
  String get coBrowsingActiveBadge => 'تفاعل مشترك مباشر';
}
