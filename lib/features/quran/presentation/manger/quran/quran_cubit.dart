import 'package:bloc/bloc.dart';
import 'package:halaqa/features/quran/data/models/notes_model.dart';
import 'package:halaqa/features/quran/data/repos/quran_repo.dart';
import 'package:meta/meta.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

part 'quran_state.dart';

class QuranCubit extends Cubit<QuranState> {
  final QuranRepo quranRepo;

  QuranCubit({required this.quranRepo}) : super(QuranInitial());

  int currentPageIndex = 0;
  bool isTajweedMode = false;

  List<HighlightVerse> highlightVerses = [];
  List<NotesModel> notes = [];

  void _emitLoaded() {
    emit(
      QuranLoaded(
        currentPageIndex: currentPageIndex,
        isTajweedMode: isTajweedMode,
        notes: List<NotesModel>.unmodifiable(notes),
      ),
    );
  }

  Future<void> initQuran({int? initialPage}) async {
    emit(QuranLoading());

    try {
      final savedPage = await quranRepo.getQuranLastPage();
      final savedTajweed = await quranRepo.getIsTajweedMode();
      notes = await quranRepo.getNotes();

      currentPageIndex = initialPage ?? savedPage ?? 0;
      isTajweedMode = savedTajweed ?? false;

      _emitLoaded();
    } catch (e) {
      emit(QuranError(e.toString()));
    }
  }

  Future<void> saveQuranLastPage(int pageIndex) async {
    currentPageIndex = pageIndex;

    _emitLoaded();

    await quranRepo.saveQuranLastPage(pageIndex);
  }

  Future<void> addHighlightVerse(HighlightVerse verse) async {
    highlightVerses = [...highlightVerses, verse];
    _emitLoaded();
  }

  Future<void> removeHighlightVerse(HighlightVerse verse) async {
    highlightVerses = highlightVerses.where((v) => v != verse).toList();
    _emitLoaded();
  }

  Future<void> saveIsTajweedMode(bool value) async {
    isTajweedMode = value;

    _emitLoaded();

    await quranRepo.saveIsTajweedMode(value);
  }

  List<NotesModel> notesForAyah(int surah, int verse) {
    return notes
        .where((n) => n.surah == surah && n.verse == verse)
        .toList(growable: false);
  }

  Future<void> getNotes() async {
    notes = await quranRepo.getNotes();
    _emitLoaded();
  }

  Future<void> addNote(NotesModel note) async {
    await quranRepo.addNote(note);
    notes = await quranRepo.getNotes();
    _emitLoaded();
  }

  Future<void> updateNote(NotesModel note) async {
    await quranRepo.updateNote(note);
    notes = await quranRepo.getNotes();
    _emitLoaded();
  }

  Future<void> deleteNote(String id) async {
    await quranRepo.deleteNote(id);
    notes = await quranRepo.getNotes();
    _emitLoaded();
  }

  Future<void> deleteAllNotes() async {
    await quranRepo.deleteAllNotes();
    notes = [];
    _emitLoaded();
  }
}
