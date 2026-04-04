import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';

void main() {
  group('PreTaskActivity.fromJson', () {
    const baseJson = {
      'id': 'a1_pretask',
      'type': 'preTask',
      'titleKey': 'Get Ready',
      'instructionKey': 'Đọc và chuẩn bị',
      'estimatedSeconds': 60,
      'activationQuestion': 'Em đã từng chào hỏi người nước ngoài chưa?',
      'scenarioContext': 'Hôm nay du khách Tom ghé thăm làng em.',
      'missionGoal': 'Em sẽ học 5 từ vựng chào hỏi.',
      'grammarPreview': 'My name is ___. / I am ___.',
    };

    test('parses all fields correctly', () {
      final activity = MissionActivity.fromJson(baseJson) as PreTaskActivity;

      expect(activity.id, 'a1_pretask');
      expect(activity.type, ActivityType.preTask);
      expect(activity.titleKey, 'Get Ready');
      expect(activity.estimatedSeconds, 60);
      expect(activity.activationQuestion,
          'Em đã từng chào hỏi người nước ngoài chưa?');
      expect(activity.scenarioContext, 'Hôm nay du khách Tom ghé thăm làng em.');
      expect(activity.missionGoal, 'Em sẽ học 5 từ vựng chào hỏi.');
      expect(activity.grammarPreview, 'My name is ___. / I am ___.');
    });

    test('MissionActivity.fromJson dispatches to PreTaskActivity', () {
      final activity = MissionActivity.fromJson(baseJson);
      expect(activity, isA<PreTaskActivity>());
    });
  });

  group('LanguageFocusActivity.fromJson', () {
    const baseJson = {
      'id': 'a1_langfocus',
      'type': 'languageFocus',
      'titleKey': 'Grammar Focus',
      'instructionKey': 'Review the grammar',
      'estimatedSeconds': 90,
      'grammarPoint': 'Present Simple — I am / My name is',
      'grammarPointVi': 'Thì hiện tại đơn — tự giới thiệu',
      'examples': ['My name is Lan.', 'I am 12 years old.'],
      'commonErrors': [
        {
          'wrong': 'My name it\'s Lan.',
          'correct': 'My name is Lan.',
          'explanationVi': 'Không dùng "it\'s" khi chủ ngữ là "my name".',
          'errorCategory': 'verbForm',
        },
        {
          'wrong': 'I am have a sister.',
          'correct': 'I have a sister.',
          'explanationVi': '"am" không dùng trước động từ khác.',
          'errorCategory': 'verbForm',
        },
      ],
      'tip': 'Nhớ: "am" chỉ dùng với "I".',
    };

    test('parses all fields correctly', () {
      final activity =
          MissionActivity.fromJson(baseJson) as LanguageFocusActivity;

      expect(activity.id, 'a1_langfocus');
      expect(activity.type, ActivityType.languageFocus);
      expect(activity.grammarPoint, 'Present Simple — I am / My name is');
      expect(activity.grammarPointVi, 'Thì hiện tại đơn — tự giới thiệu');
      expect(activity.examples, ['My name is Lan.', 'I am 12 years old.']);
      expect(activity.commonErrors, hasLength(2));
      expect(activity.tip, 'Nhớ: "am" chỉ dùng với "I".');
    });

    test('parses CommonError fields correctly', () {
      final activity =
          MissionActivity.fromJson(baseJson) as LanguageFocusActivity;
      final error = activity.commonErrors.first;

      expect(error.wrong, "My name it's Lan.");
      expect(error.correct, 'My name is Lan.');
      expect(error.explanationVi, contains('it\'s'));
      expect(error.errorCategory, 'verbForm');
    });

    test('MissionActivity.fromJson dispatches to LanguageFocusActivity', () {
      final activity = MissionActivity.fromJson(baseJson);
      expect(activity, isA<LanguageFocusActivity>());
    });
  });

  group('CommonError.fromJson', () {
    test('parses all fields', () {
      final json = {
        'wrong': 'She live in Hanoi.',
        'correct': 'She lives in Hanoi.',
        'explanationVi': 'Ngôi 3 số ít cần thêm -s.',
        'errorCategory': 'thirdPersonS',
      };
      final error = CommonError.fromJson(json);

      expect(error.wrong, 'She live in Hanoi.');
      expect(error.correct, 'She lives in Hanoi.');
      expect(error.explanationVi, 'Ngôi 3 số ít cần thêm -s.');
      expect(error.errorCategory, 'thirdPersonS');
    });
  });
}
