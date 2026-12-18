import 'package:halaqa/features/quran/data/models/notes_model.dart';

abstract class QuranRepo {
  Future<int?> getQuranLastPage();
  Future<void> saveQuranLastPage(int page);
  Future<bool?> getIsTajweedMode();
  Future<void> saveIsTajweedMode(bool isTajweedMode);

  Future<void> addNote(NotesModel note);
  Future<void> updateNote(NotesModel note);
  Future<void> deleteAllNotes();
  Future<void> deleteNote(String id);

  Future<List<NotesModel>> getNotes() ;
}
