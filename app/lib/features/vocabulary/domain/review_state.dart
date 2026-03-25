import 'package:seedsower_ai/database/app_database.dart';

/// State machine for the morning harvest (spaced repetition review) session.
sealed class ReviewPhase {
  const ReviewPhase();
}

/// Loading words due for review.
final class ReviewLoading extends ReviewPhase {
  const ReviewLoading();
}

/// No words due for review today.
final class ReviewEmpty extends ReviewPhase {
  const ReviewEmpty();
}

/// Session ready to start — shows word count before beginning.
final class ReviewReady extends ReviewPhase {
  const ReviewReady({required this.words});
  final List<VocabularyTableData> words;
  int get totalWords => words.length;
}

/// Actively reviewing a word — shows front/back of flashcard.
final class ReviewInProgress extends ReviewPhase {
  const ReviewInProgress({
    required this.words,
    required this.currentIndex,
    required this.correctCount,
    this.showingAnswer = false,
  });
  final List<VocabularyTableData> words;
  final int currentIndex;
  final int correctCount;
  final bool showingAnswer;

  VocabularyTableData get currentWord => words[currentIndex];
  int get totalWords => words.length;

  ReviewInProgress copyWith({bool? showingAnswer, int? correctCount}) {
    return ReviewInProgress(
      words: words,
      currentIndex: currentIndex,
      correctCount: correctCount ?? this.correctCount,
      showingAnswer: showingAnswer ?? this.showingAnswer,
    );
  }
}

/// Session complete — shows summary with coins earned.
final class ReviewComplete extends ReviewPhase {
  const ReviewComplete({
    required this.wordsReviewed,
    required this.correctCount,
    required this.coinsEarned,
  });
  final int wordsReviewed;
  final int correctCount;
  final int coinsEarned;

  double get accuracy =>
      wordsReviewed == 0 ? 0 : correctCount / wordsReviewed;
}
