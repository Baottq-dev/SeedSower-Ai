import 'package:flutter/material.dart';
import 'package:seedsower_ai/core/theme/app_theme.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission_play_state.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Displays one quiz question at a time — MCQ, type answer, or sentence order.
class QuizQuestionView extends StatefulWidget {
  const QuizQuestionView({
    super.key,
    required this.questions,
    required this.state,
    required this.onAnswer,
  });

  final List<QuizQuestion> questions;
  final ReviewQuizState state;
  final void Function(bool correct) onAnswer;

  @override
  State<QuizQuestionView> createState() => _QuizQuestionViewState();
}

class _QuizQuestionViewState extends State<QuizQuestionView> {
  int? _selectedIndex;
  String _typedAnswer = '';
  bool? _lastAnswerCorrect;

  @override
  void didUpdateWidget(covariant QuizQuestionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.currentIndex != widget.state.currentIndex) {
      _selectedIndex = null;
      _typedAnswer = '';
      _lastAnswerCorrect = null;
    }
  }

  QuizQuestion get _currentQuestion =>
      widget.questions[widget.state.currentIndex];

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
            '${l10n.missionQuiz} (${widget.state.currentIndex + 1}/${widget.state.totalQuestions})',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 24),
          Text(
            _currentQuestion.promptText,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          Expanded(child: _buildQuestionBody()),
          if (_lastAnswerCorrect != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _lastAnswerCorrect!
                    ? AppColors.successGreen.withAlpha(30)
                    : AppColors.errorRed.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _lastAnswerCorrect! ? l10n.missionCorrect : l10n.missionIncorrect,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _lastAnswerCorrect!
                      ? AppColors.successGreen
                      : AppColors.errorRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _lastAnswerCorrect == null ? _submit : _continue,
            child: Text(
              _lastAnswerCorrect == null ? l10n.missionCheck : l10n.missionNext,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionBody() {
    final question = _currentQuestion;
    return switch (question) {
      MultipleChoiceQuestion(:final options) => ListView.builder(
          itemCount: options.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChoiceChip(
              label: Text(options[index]),
              selected: _selectedIndex == index,
              onSelected: _lastAnswerCorrect == null
                  ? (_) => setState(() => _selectedIndex = index)
                  : null,
            ),
          ),
        ),
      TypeAnswerQuestion(:final hintVi) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hintVi != null) ...[
              Text(hintVi, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
            ],
            TextField(
              enabled: _lastAnswerCorrect == null,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).typeMessage,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => _typedAnswer = v,
            ),
          ],
        ),
      SentenceOrderQuestion(:final shuffledWords) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: shuffledWords.asMap().entries.map((e) {
            return ActionChip(
              label: Text(e.value),
              onPressed: _lastAnswerCorrect == null ? () {} : null,
            );
          }).toList(),
        ),
    };
  }

  void _submit() {
    final question = _currentQuestion;
    final correct = switch (question) {
      MultipleChoiceQuestion(:final correctIndex) =>
        _selectedIndex == correctIndex,
      TypeAnswerQuestion(:final acceptedAnswers) => acceptedAnswers
          .any((a) => a.toLowerCase() == _typedAnswer.trim().toLowerCase()),
      SentenceOrderQuestion() => false,
    };
    setState(() => _lastAnswerCorrect = correct);
  }

  void _continue() {
    widget.onAnswer(_lastAnswerCorrect ?? false);
  }
}
