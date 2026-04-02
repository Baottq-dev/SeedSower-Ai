import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Writing practice view — fill-in-the-blank, reorder, or translate.
class WriteExerciseView extends StatefulWidget {
  const WriteExerciseView({
    super.key,
    required this.exercises,
    required this.state,
    required this.onAnswer,
  });

  final List<WriteExercise> exercises;
  final WritePracticeState state;
  final void Function(bool correct) onAnswer;

  @override
  State<WriteExerciseView> createState() => _WriteExerciseViewState();
}

class _WriteExerciseViewState extends State<WriteExerciseView> {
  String _answer = '';
  bool? _lastCorrect;

  @override
  void didUpdateWidget(covariant WriteExerciseView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.currentIndex != widget.state.currentIndex) {
      _answer = '';
      _lastCorrect = null;
    }
  }

  WriteExercise get _current =>
      widget.exercises[widget.state.currentIndex];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l10n.missionWritePractice} (${widget.state.currentIndex + 1}/${widget.state.totalExercises})',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 16),
          Text(
            _current.instructionVi,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildExerciseBody()),
          if (_lastCorrect != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _lastCorrect!
                    ? AppColors.successGreen.withAlpha(30)
                    : AppColors.errorRed.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _lastCorrect! ? l10n.missionCorrect : l10n.missionIncorrect,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _lastCorrect!
                      ? AppColors.successGreen
                      : AppColors.errorRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          ElevatedButton(
            onPressed: _lastCorrect == null ? _check : _next,
            child: Text(
              _lastCorrect == null ? l10n.missionCheck : l10n.missionNext,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseBody() {
    return switch (_current) {
      FillBlankExercise(:final sentence, :final hintVi) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sentence, style: Theme.of(context).textTheme.titleMedium),
            if (hintVi != null) ...[
              const SizedBox(height: 4),
              Text(hintVi, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            TextField(
              enabled: _lastCorrect == null,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              onChanged: (v) => _answer = v,
            ),
          ],
        ),
      TranslateExercise(:final sourceVi) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sourceVi, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              enabled: _lastCorrect == null,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              onChanged: (v) => _answer = v,
            ),
          ],
        ),
      SentenceReorderExercise(:final words) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: words.map((w) => ActionChip(label: Text(w), onPressed: () {})).toList(),
        ),
    };
  }

  void _check() {
    final exercise = _current;
    final correct = switch (exercise) {
      FillBlankExercise(:final answer) =>
        _answer.trim().toLowerCase() == answer.toLowerCase(),
      TranslateExercise(:final acceptedAnswers) => acceptedAnswers
          .any((a) => a.toLowerCase() == _answer.trim().toLowerCase()),
      SentenceReorderExercise() => false,
    };
    setState(() => _lastCorrect = correct);
  }

  void _next() {
    widget.onAnswer(_lastCorrect ?? false);
  }
}
