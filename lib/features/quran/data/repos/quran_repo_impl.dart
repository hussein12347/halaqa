import 'package:halaqa/core/helpers/hive_helper.dart';
import 'package:halaqa/core/helpers/local_storage_helper.dart';
import 'package:halaqa/features/quran/data/models/notes_model.dart';
import 'package:halaqa/features/quran/data/repos/quran_repo.dart';

class QuranRepoImpl implements QuranRepo {
  @override
  Future<int?> getQuranLastPage() async {
    final page = await LocalStorageHelper.getQuranLastPage();
    return page;
  }

  @override
  Future<void> saveQuranLastPage(int page) async {
    await LocalStorageHelper.saveQuranLastPage(page);
  }

  @override
  Future<bool?> getIsTajweedMode() async {
    final isTajweedMode = await LocalStorageHelper.getIsTajweedMode();
    return isTajweedMode;
  }

  @override
  Future<void> saveIsTajweedMode(bool isTajweedMode) async {
    await LocalStorageHelper.saveIsTajweedMode(isTajweedMode);
  }

  @override
  Future<void> addNote(NotesModel note) async {
    await HiveHelper.addNote(note);
  }

  @override
  Future<void> deleteAllNotes() async {
    await HiveHelper.clearNotes();
  }

  @override
  Future<void> deleteNote(String id) async {
    await HiveHelper.deleteNote(id);
  }

  @override
  Future<void> updateNote(NotesModel note) async {
    await HiveHelper.updateNote(note);
  }

  @override
  Future<List<NotesModel>> getNotes() async {
    List<NotesModel> notes = await HiveHelper.getAllNotes();
    return notes;
  }
}
