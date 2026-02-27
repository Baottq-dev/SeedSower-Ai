import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/error/failures.dart';
import 'package:seedsower_ai/core/error/result.dart';

void main() {
  group('Result', () {
    test('Success contains value and isSuccess is true', () {
      const result = Success(42);
      expect(result.isSuccess, isTrue);
      expect(result.isError, isFalse);
      expect(result.value, 42);
    });

    test('Err contains failure and isError is true', () {
      const failure = NoConnection();
      const result = Err<int>(failure);
      expect(result.isSuccess, isFalse);
      expect(result.isError, isTrue);
      expect(result.failure, failure);
    });

    test('getOrElse returns value for Success, fallback for Err', () {
      const success = Success(42);
      const err = Err<int>(NoConnection());

      expect(success.getOrElse(0), 42);
      expect(err.getOrElse(0), 0);
    });

    test('map transforms value in Success, passes through Err', () {
      const Result<int> success = Success(21);
      const Result<int> err = Err(NoConnection());

      final mappedSuccess = success.map((v) => v * 2);
      final mappedErr = err.map((v) => v * 2);

      expect(mappedSuccess.getOrElse(0), 42);
      expect(mappedErr.isError, isTrue);
    });

    test('flatMap chains Result-returning operations', () {
      Result<int> doubleIfPositive(int value) {
        if (value > 0) return Success(value * 2);
        return const Err(ModelNotFound(modelName: 'test'));
      }

      const Result<int> success = Success(5);
      const Result<int> err = Err(NoConnection());

      final chainedSuccess = success.flatMap(doubleIfPositive);
      final chainedErr = err.flatMap(doubleIfPositive);

      expect(chainedSuccess.getOrElse(0), 10);
      expect(chainedErr.isError, isTrue);
    });

    test('Success equality', () {
      expect(const Success(42), equals(const Success(42)));
      expect(const Success(42), isNot(equals(const Success(43))));
    });

    test('Err equality', () {
      expect(
        const Err<int>(NoConnection()),
        equals(const Err<int>(NoConnection())),
      );
    });
  });
}
