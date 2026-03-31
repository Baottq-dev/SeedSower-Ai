import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/features/farm/presentation/providers/farm_providers.dart';
import 'package:seedsower_ai/features/vocabulary/data/vocabulary_service.dart';
import 'package:seedsower_ai/features/vocabulary/domain/review_state.dart';
import 'package:seedsower_ai/features/vocabulary/presentation/providers/vocabulary_providers.dart';

/// Manages a morning harvest (SM-2 review) session.
class ReviewNotifier extends Notifier<ReviewPhase> {
  int _generation = 0;

  @override
  ReviewPhase build() {
    _loadWords();
    return const ReviewLoading();
  }

  VocabularyService get _service => ref.read(vocabularyServiceProvider);

  Future<void> _loadWords() async {
    final gen = ++_generation;
    final words = await _service.getWordsForReview();
    if (gen != _generation) return; // stale — provider was refreshed mid-load
    state = words.isEmpty ? const ReviewEmpty() : ReviewReady(words: words);
  }

  /// Transition from ReviewReady to first card.
  void startReview() {
    final current = state;
    if (current is! ReviewReady) return;

    state = ReviewInProgress(
      words: current.words,
      currentIndex: 0,
      correctCount: 0,
    );
  }

  /// Flip the current card to show the answer.
  void showAnswer() {
    final current = state;
    if (current is! ReviewInProgress) return;
    state = current.copyWith(showingAnswer: true);
  }

  /// Rate the current word and advance to the next.
  ///
  /// [quality] follows SM-2 scale: 0-2 = forgot, 3-4 = hard, 5 = easy.
  Future<void> rateWord(int quality) async {
    final current = state;
    if (current is! ReviewInProgress) return;

    await _service.reviewWord(current.currentWord.word, quality);

    final isCorrect = quality >= 3;
    final newCorrect = current.correctCount + (isCorrect ? 1 : 0);
    final nextIndex = current.currentIndex + 1;

    if (nextIndex < current.totalWords) {
      state = ReviewInProgress(
        words: current.words,
        currentIndex: nextIndex,
        correctCount: newCorrect,
      );
    } else {
      final coinsEarned = newCorrect * 2;
      final farmRepo = ref.read(farmRepositoryProvider);
      if (coinsEarned > 0) {
        await farmRepo.earnCoins(
          coinsEarned,
          'review',
          referenceId: 'review_${DateTime.now().millisecondsSinceEpoch}',
        );
      }
      // Always record activity so review sessions count toward daily streak.
      await farmRepo.recordActivity(words: current.totalWords);
      ref.invalidate(farmOverviewProvider);
      state = ReviewComplete(
        wordsReviewed: current.totalWords,
        correctCount: newCorrect,
        coinsEarned: coinsEarned,
      );
    }
  }
}

final reviewProvider = NotifierProvider<ReviewNotifier, ReviewPhase>(
  ReviewNotifier.new,
);
