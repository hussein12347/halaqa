import 'package:halaqa/core/constants.dart';
import 'package:halaqa/features/meeting/data/models/meeting_models.dart';
import 'package:halaqa/features/meeting/data/models/saved_html_model.dart';
import 'package:halaqa/features/meeting/data/models/saved_pdf_model.dart';
import 'package:halaqa/features/quran/data/models/notes_model.dart';
import 'package:halaqa/features/quran/data/models/tasmee_error_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Centralized Hive initialization and CRUD helper for local boxes.
class HiveHelper {
  HiveHelper._();

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(kNotesHiveId)) {
      Hive.registerAdapter(NotesModelAdapter());
    }
    if (!Hive.isAdapterRegistered(kErrorsHiveId)) {
      Hive.registerAdapter(TasmeeErrorModelAdapter());
    }
    if (!Hive.isAdapterRegistered(kMeetingHistoryHiveId)) {
      Hive.registerAdapter(MeetingHistoryModelAdapter());
    }
    if (!Hive.isAdapterRegistered(kMeetingScheduleHiveId)) {
      Hive.registerAdapter(MeetingScheduleModelAdapter());
    }
    if (!Hive.isAdapterRegistered(kSavedPdfHiveId)) {
      Hive.registerAdapter(SavedPdfModelAdapter());
    }
    if (!Hive.isAdapterRegistered(kSavedHtmlHiveId)) {
      Hive.registerAdapter(SavedHtmlModelAdapter());
    }
    if (!Hive.isBoxOpen(kNotesBoxName)) {
      await Hive.openBox<NotesModel>(kNotesBoxName);
    }
    if (!Hive.isBoxOpen(kErrorsBoxName)) {
      await Hive.openBox<TasmeeErrorModel>(kErrorsBoxName);
    }
    if (!Hive.isBoxOpen(kMeetingHistoryBoxName)) {
      await Hive.openBox<MeetingHistoryModel>(kMeetingHistoryBoxName);
    }
    if (!Hive.isBoxOpen(kMeetingScheduleBoxName)) {
      await Hive.openBox<MeetingScheduleModel>(kMeetingScheduleBoxName);
    }
    if (!Hive.isBoxOpen(kSavedPdfBoxName)) {
      await Hive.openBox<SavedPdfModel>(kSavedPdfBoxName);
    }
    if (!Hive.isBoxOpen(kSavedHtmlBoxName)) {
      await Hive.openBox<SavedHtmlModel>(kSavedHtmlBoxName);
    }
  }

  static Box<NotesModel> get notesBox => Hive.box<NotesModel>(kNotesBoxName);

  static Box<TasmeeErrorModel> get errorsBox =>
      Hive.box<TasmeeErrorModel>(kErrorsBoxName);

  static Box<MeetingHistoryModel> get meetingHistoryBox =>
      Hive.box<MeetingHistoryModel>(kMeetingHistoryBoxName);

  static Box<MeetingScheduleModel> get meetingScheduleBox =>
      Hive.box<MeetingScheduleModel>(kMeetingScheduleBoxName);

  static Box<SavedPdfModel> get savedPdfBox =>
      Hive.box<SavedPdfModel>(kSavedPdfBoxName);

  static Box<SavedHtmlModel> get savedHtmlBox =>
      Hive.box<SavedHtmlModel>(kSavedHtmlBoxName);

  static Future<void> addNote(NotesModel note) async {
    await notesBox.put(note.id, note);
  }

  static List<NotesModel> getAllNotes() {
    return notesBox.values.toList(growable: false);
  }

  static List<NotesModel> getNotesForAyah(int surah, int verse) {
    return notesBox.values
        .where((n) => n.surah == surah && n.verse == verse)
        .toList(growable: false);
  }

  static Future<void> updateNote(NotesModel note) async {
    await notesBox.put(note.id, note);
  }

  static Future<void> deleteNote(String id) async {
    await notesBox.delete(id);
  }

  static Future<void> clearNotes() async {
    await notesBox.clear();
  }

  static Future<void> addError(TasmeeErrorModel error) async {
    await errorsBox.put(error.id, error);
  }

  static Future<void> addAllErrors(List<TasmeeErrorModel> errors) async {
    final entries = <String, TasmeeErrorModel>{
      for (final e in errors) e.id: e,
    };
    await errorsBox.putAll(entries);
  }

  static List<TasmeeErrorModel> getAllErrors() {
    return errorsBox.values.toList(growable: false);
  }

  static Future<void> deleteError(String id) async {
    await errorsBox.delete(id);
  }

  static Future<void> clearErrors() async {
    await errorsBox.clear();
  }

  static Future<void> addMeetingHistory(MeetingHistoryModel item) async {
    await meetingHistoryBox.put(item.id, item);
  }

  static List<MeetingHistoryModel> getMeetingHistory() {
    final items = meetingHistoryBox.values.toList();
    items.sort((a, b) => b.joinedAt.compareTo(a.joinedAt));
    return items;
  }

  static Future<void> deleteMeetingHistory(String id) async {
    await meetingHistoryBox.delete(id);
  }

  static Future<void> clearMeetingHistory() async {
    await meetingHistoryBox.clear();
  }

  static Future<void> addMeetingSchedule(MeetingScheduleModel item) async {
    await meetingScheduleBox.put(item.id, item);
  }

  static List<MeetingScheduleModel> getMeetingSchedules() {
    return meetingScheduleBox.values.toList(growable: false);
  }

  static Future<void> deleteMeetingSchedule(String id) async {
    await meetingScheduleBox.delete(id);
  }

  static Future<void> savePdf(SavedPdfModel item) async {
    await savedPdfBox.put(item.id, item);
  }

  static SavedPdfModel? getSavedPdf(String id) {
    return savedPdfBox.get(id);
  }

  static List<SavedPdfModel> getAllSavedPdfs() {
    final items = savedPdfBox.values.toList();
    items.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return items;
  }

  static Future<void> deleteSavedPdf(String id) async {
    await savedPdfBox.delete(id);
  }

  static Future<void> saveHtml(SavedHtmlModel item) async {
    await savedHtmlBox.put(item.id, item);
  }

  static SavedHtmlModel? getSavedHtml(String id) {
    return savedHtmlBox.get(id);
  }

  static List<SavedHtmlModel> getAllSavedHtmls() {
    final items = savedHtmlBox.values.toList();
    items.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return items;
  }

  static Future<void> deleteSavedHtml(String id) async {
    await savedHtmlBox.delete(id);
  }
}
