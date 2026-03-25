import 'dart:math';

/// Implements the SM-2 spaced repetition algorithm.
///
/// Given the current state of a vocabulary item and the quality of the
/// student's recall (0-5), computes the next review date, new easiness
/// factor, new interval, and new repetition count.
///
/// Quality ratings:
///   5 — perfect response
///   4 — correct with hesitation
///   3 — correct with serious difficulty
///   2 — incorrect but close
///   1 — incorrect with some memory
///   0 — complete blackout
class Sm2Algorithm {
  const Sm2Algorithm._();

  /// Default easiness factor for new words.
  static const double defaultEasiness = 2.5;

  /// Minimum easiness factor (prevents intervals from shrinking too fast).
  static const double minEasiness = 1.3;

  /// Compute the next review schedule for a vocabulary item.
  static Sm2Result compute({
    required int quality,
    required int repetitions,
    required double easiness,
    required int intervalDays,
  }) {
    assert(quality >= 0 && quality <= 5, 'Quality must be 0-5');

    // If quality < 3, the answer was wrong — reset to beginning.
    if (quality < 3) {
      return Sm2Result(
        repetitions: 0,
        easiness: max(minEasiness, easiness - 0.2),
        intervalDays: 1,
        nextReview: DateTime.now().add(const Duration(days: 1)),
      );
    }

    // Correct answer: advance the interval.
    final newRepetitions = repetitions + 1;
    final newInterval = switch (newRepetitions) {
      1 => 1,
      2 => 6,
      _ => (intervalDays * easiness).round(),
    };

    // Update easiness factor.
    final newEasiness = max(
      minEasiness,
      easiness + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)),
    );

    return Sm2Result(
      repetitions: newRepetitions,
      easiness: newEasiness,
      intervalDays: newInterval,
      nextReview: DateTime.now().add(Duration(days: newInterval)),
    );
  }
}

/// Result of an SM-2 computation.
class Sm2Result {
  const Sm2Result({
    required this.repetitions,
    required this.easiness,
    required this.intervalDays,
    required this.nextReview,
  });

  final int repetitions;
  final double easiness;
  final int intervalDays;
  final DateTime nextReview;
}
