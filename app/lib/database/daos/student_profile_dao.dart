import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:seedsower_ai/database/app_database.dart';
import 'package:seedsower_ai/database/tables/student_profile_table.dart';

part 'student_profile_dao.g.dart';

@DriftAccessor(tables: [StudentProfileTable])
class StudentProfileDao extends DatabaseAccessor<AppDatabase>
    with _$StudentProfileDaoMixin {
  StudentProfileDao(super.db);

  /// Returns the singleton profile row, creating it with defaults if absent.
  Future<StudentProfileTableData> getOrCreate() async {
    final existing = await (select(studentProfileTable)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (existing != null) return existing;

    final now = DateTime.now();
    await into(studentProfileTable).insert(
      StudentProfileTableCompanion.insert(
        createdAt: now,
        updatedAt: now,
      ),
    );
    return (select(studentProfileTable)..where((t) => t.id.equals(1)))
        .getSingle();
  }

  /// Updates any subset of profile fields. [interests] is encoded to JSON.
  Future<void> updateProfile({
    String? displayName,
    String? cefrLevel,
    List<String>? interests,
  }) async {
    await getOrCreate();
    await (update(studentProfileTable)..where((t) => t.id.equals(1))).write(
      StudentProfileTableCompanion(
        displayName: displayName == null ? const Value.absent() : Value(displayName),
        cefrLevel: cefrLevel == null ? const Value.absent() : Value(cefrLevel),
        interestsJson: interests == null
            ? const Value.absent()
            : Value(jsonEncode(interests.take(5).toList())),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Deletes the profile row entirely (used by parental reset).
  Future<void> clear() {
    return (delete(studentProfileTable)..where((t) => t.id.equals(1))).go();
  }
}
