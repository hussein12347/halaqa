part of 'quran_cubit.dart';

@immutable
abstract class QuranState {}

class QuranInitial extends QuranState {}

class QuranLoading extends QuranState {}

class QuranLoaded extends QuranState {
  final int currentPageIndex;
  final bool isTajweedMode;
  final List<NotesModel> notes;

  QuranLoaded({
    required this.currentPageIndex,
    required this.isTajweedMode,
    this.notes = const [],
  });
}

class QuranError extends QuranState {
  final String message;

  QuranError(this.message);
}