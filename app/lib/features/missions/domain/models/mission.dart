/// CEFR proficiency levels supported by the curriculum.
enum CefrLevel { a1, a2, b1 }

/// Status of a mission relative to the student's progress.
enum MissionStatus { locked, available, inProgress, completed }

/// A thematic unit containing a group of related missions.
class MissionUnit {
  const MissionUnit({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.cefrLevel,
    required this.missions,
    this.iconAsset,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final CefrLevel cefrLevel;
  final List<Mission> missions;
  final String? iconAsset;

  factory MissionUnit.fromJson(Map<String, dynamic> json) {
    return MissionUnit(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      descriptionKey: json['descriptionKey'] as String,
      cefrLevel: CefrLevel.values.byName(json['cefrLevel'] as String),
      iconAsset: json['iconAsset'] as String?,
      missions: (json['missions'] as List<dynamic>)
          .map((m) => Mission.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// A single learning mission within a unit.
class Mission {
  const Mission({
    required this.id,
    required this.unitId,
    required this.titleKey,
    required this.descriptionKey,
    required this.cefrLevel,
    required this.estimatedMinutes,
    required this.activities,
    required this.targetVocabulary,
    this.aiRole = 'English tutor',
    this.studentRole = 'student',
    this.scenario = '',
  });

  final String id;
  final String unitId;
  final String titleKey;
  final String descriptionKey;
  final CefrLevel cefrLevel;
  final int estimatedMinutes;
  final List<MissionActivity> activities;
  final List<VocabItem> targetVocabulary;
  final String aiRole;
  final String studentRole;
  final String scenario;

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      id: json['id'] as String,
      unitId: json['unitId'] as String,
      titleKey: json['titleKey'] as String,
      descriptionKey: json['descriptionKey'] as String,
      cefrLevel: CefrLevel.values.byName(json['cefrLevel'] as String),
      estimatedMinutes: json['estimatedMinutes'] as int,
      aiRole: json['aiRole'] as String? ?? 'English tutor',
      studentRole: json['studentRole'] as String? ?? 'student',
      scenario: json['scenario'] as String? ?? '',
      targetVocabulary: (json['targetVocabulary'] as List<dynamic>)
          .map((v) => VocabItem.fromJson(v as Map<String, dynamic>))
          .toList(),
      activities: (json['activities'] as List<dynamic>)
          .map((a) => MissionActivity.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// A vocabulary item taught in a mission.
class VocabItem {
  const VocabItem({
    required this.word,
    required this.meaningVi,
    required this.exampleEn,
    this.exampleVi,
    this.phonetic,
  });

  final String word;
  final String meaningVi;
  final String exampleEn;
  final String? exampleVi;
  final String? phonetic;

  factory VocabItem.fromJson(Map<String, dynamic> json) {
    return VocabItem(
      word: json['word'] as String,
      meaningVi: json['meaningVi'] as String,
      exampleEn: json['exampleEn'] as String,
      exampleVi: json['exampleVi'] as String?,
      phonetic: json['phonetic'] as String?,
    );
  }
}

/// Types of activities within a mission.
enum ActivityType {
  preTask,
  vocabWarmup,
  listenInput,
  roleplay,
  languageFocus,
  writePractice,
  reviewQuiz,
}

/// A common grammar error used in Language Focus activities.
class CommonError {
  const CommonError({
    required this.wrong,
    required this.correct,
    required this.explanationVi,
    required this.errorCategory,
  });

  /// The incorrect form students often produce.
  final String wrong;

  /// The correct form.
  final String correct;

  /// Vietnamese explanation of why the wrong form is incorrect.
  final String explanationVi;

  /// Maps to [ErrorCategory.storageKey] for memory tracking.
  final String errorCategory;

  factory CommonError.fromJson(Map<String, dynamic> json) {
    return CommonError(
      wrong: json['wrong'] as String,
      correct: json['correct'] as String,
      explanationVi: json['explanationVi'] as String,
      errorCategory: json['errorCategory'] as String,
    );
  }
}

/// Base class for mission activities.
sealed class MissionActivity {
  const MissionActivity({
    required this.id,
    required this.titleKey,
    required this.instructionKey,
    required this.type,
    required this.estimatedSeconds,
  });

  final String id;
  final String titleKey;
  final String instructionKey;
  final ActivityType type;
  final int estimatedSeconds;

  factory MissionActivity.fromJson(Map<String, dynamic> json) {
    final type = ActivityType.values.byName(json['type'] as String);
    return switch (type) {
      ActivityType.preTask => PreTaskActivity.fromJson(json),
      ActivityType.vocabWarmup => VocabWarmupActivity.fromJson(json),
      ActivityType.listenInput => ListenInputActivity.fromJson(json),
      ActivityType.roleplay => RoleplayActivity.fromJson(json),
      ActivityType.languageFocus => LanguageFocusActivity.fromJson(json),
      ActivityType.writePractice => WritePracticeActivity.fromJson(json),
      ActivityType.reviewQuiz => ReviewQuizActivity.fromJson(json),
    };
  }
}

/// Schema activation screen shown before the first activity.
final class PreTaskActivity extends MissionActivity {
  const PreTaskActivity({
    required super.id,
    required super.titleKey,
    required super.instructionKey,
    required super.estimatedSeconds,
    required this.activationQuestion,
    required this.scenarioContext,
    required this.missionGoal,
    required this.grammarPreview,
  }) : super(type: ActivityType.preTask);

  /// Vietnamese question to activate prior knowledge (e.g. "Em có hay đi chợ không?").
  final String activationQuestion;

  /// Vietnamese description of today's scenario.
  final String scenarioContext;

  /// Vietnamese description of what the student will learn.
  final String missionGoal;

  /// English key structure preview (e.g. "How much? / It costs...").
  final String grammarPreview;

  factory PreTaskActivity.fromJson(Map<String, dynamic> json) {
    return PreTaskActivity(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      instructionKey: json['instructionKey'] as String,
      estimatedSeconds: json['estimatedSeconds'] as int,
      activationQuestion: json['activationQuestion'] as String,
      scenarioContext: json['scenarioContext'] as String,
      missionGoal: json['missionGoal'] as String,
      grammarPreview: json['grammarPreview'] as String,
    );
  }
}

/// Flashcard-style vocabulary warm-up.
final class VocabWarmupActivity extends MissionActivity {
  const VocabWarmupActivity({
    required super.id,
    required super.titleKey,
    required super.instructionKey,
    required super.estimatedSeconds,
    required this.vocabItems,
  }) : super(type: ActivityType.vocabWarmup);

  final List<VocabItem> vocabItems;

  factory VocabWarmupActivity.fromJson(Map<String, dynamic> json) {
    return VocabWarmupActivity(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      instructionKey: json['instructionKey'] as String,
      estimatedSeconds: json['estimatedSeconds'] as int,
      vocabItems: (json['vocabItems'] as List<dynamic>)
          .map((v) => VocabItem.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Listen to audio and answer comprehension questions.
final class ListenInputActivity extends MissionActivity {
  const ListenInputActivity({
    required super.id,
    required super.titleKey,
    required super.instructionKey,
    required super.estimatedSeconds,
    required this.listenText,
    required this.questions,
    this.audioAsset,
  }) : super(type: ActivityType.listenInput);

  /// Text that will be spoken by TTS for the student to listen to.
  final String listenText;
  final List<QuizQuestion> questions;

  /// Pre-generated audio asset path, e.g. "assets/missions/a1/audio/a1_listen.wav".
  /// When non-null, played directly without invoking the on-device TTS model.
  final String? audioAsset;

  factory ListenInputActivity.fromJson(Map<String, dynamic> json) {
    return ListenInputActivity(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      instructionKey: json['instructionKey'] as String,
      estimatedSeconds: json['estimatedSeconds'] as int,
      listenText: json['listenText'] as String,
      audioAsset: json['audioAsset'] as String?,
      questions: (json['questions'] as List<dynamic>)
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Conversational roleplay with the AI.
final class RoleplayActivity extends MissionActivity {
  const RoleplayActivity({
    required super.id,
    required super.titleKey,
    required super.instructionKey,
    required super.estimatedSeconds,
    required this.aiRole,
    required this.studentRole,
    required this.scenario,
    required this.targetVocabulary,
    required this.minTurns,
    required this.maxTurns,
  }) : super(type: ActivityType.roleplay);

  final String aiRole;
  final String studentRole;
  final String scenario;
  final List<String> targetVocabulary;
  final int minTurns;
  final int maxTurns;

  factory RoleplayActivity.fromJson(Map<String, dynamic> json) {
    return RoleplayActivity(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      instructionKey: json['instructionKey'] as String,
      estimatedSeconds: json['estimatedSeconds'] as int,
      aiRole: json['aiRole'] as String,
      studentRole: json['studentRole'] as String,
      scenario: json['scenario'] as String,
      targetVocabulary: (json['targetVocabulary'] as List<dynamic>)
          .cast<String>(),
      minTurns: json['minTurns'] as int,
      maxTurns: json['maxTurns'] as int,
    );
  }
}

/// Writing practice exercises.
final class WritePracticeActivity extends MissionActivity {
  const WritePracticeActivity({
    required super.id,
    required super.titleKey,
    required super.instructionKey,
    required super.estimatedSeconds,
    required this.exercises,
  }) : super(type: ActivityType.writePractice);

  final List<WriteExercise> exercises;

  factory WritePracticeActivity.fromJson(Map<String, dynamic> json) {
    return WritePracticeActivity(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      instructionKey: json['instructionKey'] as String,
      estimatedSeconds: json['estimatedSeconds'] as int,
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => WriteExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Post-task grammar reflection shown after roleplay.
final class LanguageFocusActivity extends MissionActivity {
  const LanguageFocusActivity({
    required super.id,
    required super.titleKey,
    required super.instructionKey,
    required super.estimatedSeconds,
    required this.grammarPoint,
    required this.grammarPointVi,
    required this.examples,
    required this.commonErrors,
    required this.tip,
  }) : super(type: ActivityType.languageFocus);

  /// English grammar point name (e.g. "Present Simple — I am / My name is").
  final String grammarPoint;

  /// Vietnamese translation of the grammar point name.
  final String grammarPointVi;

  /// Short example sentences demonstrating correct usage.
  final List<String> examples;

  /// Common errors Vietnamese learners make with this structure.
  final List<CommonError> commonErrors;

  /// Vietnamese tip summarising the key rule.
  final String tip;

  factory LanguageFocusActivity.fromJson(Map<String, dynamic> json) {
    return LanguageFocusActivity(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      instructionKey: json['instructionKey'] as String,
      estimatedSeconds: json['estimatedSeconds'] as int,
      grammarPoint: json['grammarPoint'] as String,
      grammarPointVi: json['grammarPointVi'] as String,
      examples: (json['examples'] as List<dynamic>).cast<String>(),
      commonErrors: (json['commonErrors'] as List<dynamic>)
          .map((e) => CommonError.fromJson(e as Map<String, dynamic>))
          .toList(),
      tip: json['tip'] as String,
    );
  }
}

/// Review quiz at the end of a mission.
final class ReviewQuizActivity extends MissionActivity {
  const ReviewQuizActivity({
    required super.id,
    required super.titleKey,
    required super.instructionKey,
    required super.estimatedSeconds,
    required this.questions,
  }) : super(type: ActivityType.reviewQuiz);

  final List<QuizQuestion> questions;

  factory ReviewQuizActivity.fromJson(Map<String, dynamic> json) {
    return ReviewQuizActivity(
      id: json['id'] as String,
      titleKey: json['titleKey'] as String,
      instructionKey: json['instructionKey'] as String,
      estimatedSeconds: json['estimatedSeconds'] as int,
      questions: (json['questions'] as List<dynamic>)
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }
}

// -- Quiz question types --

/// Base class for quiz questions.
sealed class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.promptText,
    this.errorCategory,
  });

  final String id;
  final String promptText;

  /// Optional grammar error category key (maps to [ErrorCategory.storageKey]).
  /// When present and the student answers incorrectly, the error is recorded
  /// in long-term memory for adaptive review.
  final String? errorCategory;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final qType = json['questionType'] as String;
    return switch (qType) {
      'multipleChoice' => MultipleChoiceQuestion.fromJson(json),
      'typeAnswer' => TypeAnswerQuestion.fromJson(json),
      'sentenceOrder' => SentenceOrderQuestion.fromJson(json),
      _ => throw FormatException('Unknown question type: $qType'),
    };
  }
}

final class MultipleChoiceQuestion extends QuizQuestion {
  const MultipleChoiceQuestion({
    required super.id,
    required super.promptText,
    required this.options,
    required this.correctIndex,
    super.errorCategory,
  });

  final List<String> options;
  final int correctIndex;

  factory MultipleChoiceQuestion.fromJson(Map<String, dynamic> json) {
    return MultipleChoiceQuestion(
      id: json['id'] as String,
      promptText: json['promptText'] as String,
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctIndex: json['correctIndex'] as int,
      errorCategory: json['errorCategory'] as String?,
    );
  }
}

final class TypeAnswerQuestion extends QuizQuestion {
  const TypeAnswerQuestion({
    required super.id,
    required super.promptText,
    required this.acceptedAnswers,
    this.hintVi,
    super.errorCategory,
  });

  final List<String> acceptedAnswers;
  final String? hintVi;

  factory TypeAnswerQuestion.fromJson(Map<String, dynamic> json) {
    return TypeAnswerQuestion(
      id: json['id'] as String,
      promptText: json['promptText'] as String,
      acceptedAnswers:
          (json['acceptedAnswers'] as List<dynamic>).cast<String>(),
      hintVi: json['hintVi'] as String?,
      errorCategory: json['errorCategory'] as String?,
    );
  }
}

final class SentenceOrderQuestion extends QuizQuestion {
  const SentenceOrderQuestion({
    required super.id,
    required super.promptText,
    required this.shuffledWords,
    required this.correctOrder,
    super.errorCategory,
  });

  final List<String> shuffledWords;
  final List<int> correctOrder;

  factory SentenceOrderQuestion.fromJson(Map<String, dynamic> json) {
    return SentenceOrderQuestion(
      id: json['id'] as String,
      promptText: json['promptText'] as String,
      shuffledWords:
          (json['shuffledWords'] as List<dynamic>).cast<String>(),
      correctOrder:
          (json['correctOrder'] as List<dynamic>).cast<int>(),
      errorCategory: json['errorCategory'] as String?,
    );
  }
}

// -- Write exercise types --

/// Base class for writing exercises.
sealed class WriteExercise {
  const WriteExercise({
    required this.id,
    required this.instructionVi,
    this.errorCategory,
  });

  final String id;
  final String instructionVi;

  /// Optional grammar error category key (maps to [ErrorCategory.storageKey]).
  final String? errorCategory;

  factory WriteExercise.fromJson(Map<String, dynamic> json) {
    final wType = json['exerciseType'] as String;
    return switch (wType) {
      'sentenceReorder' => SentenceReorderExercise.fromJson(json),
      'fillBlank' => FillBlankExercise.fromJson(json),
      'translate' => TranslateExercise.fromJson(json),
      _ => throw FormatException('Unknown exercise type: $wType'),
    };
  }
}

final class SentenceReorderExercise extends WriteExercise {
  const SentenceReorderExercise({
    required super.id,
    required super.instructionVi,
    required this.words,
    required this.correctSentence,
    super.errorCategory,
  });

  final List<String> words;
  final String correctSentence;

  factory SentenceReorderExercise.fromJson(Map<String, dynamic> json) {
    return SentenceReorderExercise(
      id: json['id'] as String,
      instructionVi: json['instructionVi'] as String,
      words: (json['words'] as List<dynamic>).cast<String>(),
      correctSentence: json['correctSentence'] as String,
      errorCategory: json['errorCategory'] as String?,
    );
  }
}

final class FillBlankExercise extends WriteExercise {
  const FillBlankExercise({
    required super.id,
    required super.instructionVi,
    required this.sentence,
    required this.answer,
    this.hintVi,
    super.errorCategory,
  });

  final String sentence;
  final String answer;
  final String? hintVi;

  factory FillBlankExercise.fromJson(Map<String, dynamic> json) {
    return FillBlankExercise(
      id: json['id'] as String,
      instructionVi: json['instructionVi'] as String,
      sentence: json['sentence'] as String,
      answer: json['answer'] as String,
      hintVi: json['hintVi'] as String?,
      errorCategory: json['errorCategory'] as String?,
    );
  }
}

final class TranslateExercise extends WriteExercise {
  const TranslateExercise({
    required super.id,
    required super.instructionVi,
    required this.sourceVi,
    required this.acceptedAnswers,
    super.errorCategory,
  });

  final String sourceVi;
  final List<String> acceptedAnswers;

  factory TranslateExercise.fromJson(Map<String, dynamic> json) {
    return TranslateExercise(
      id: json['id'] as String,
      instructionVi: json['instructionVi'] as String,
      sourceVi: json['sourceVi'] as String,
      acceptedAnswers:
          (json['acceptedAnswers'] as List<dynamic>).cast<String>(),
      errorCategory: json['errorCategory'] as String?,
    );
  }
}
