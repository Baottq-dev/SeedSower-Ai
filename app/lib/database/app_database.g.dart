// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MissionProgressTableTable extends MissionProgressTable
    with TableInfo<$MissionProgressTableTable, MissionProgressTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _missionIdMeta = const VerificationMeta(
    'missionId',
  );
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
    'mission_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _starsEarnedMeta = const VerificationMeta(
    'starsEarned',
  );
  @override
  late final GeneratedColumn<int> starsEarned = GeneratedColumn<int>(
    'stars_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _coinsEarnedMeta = const VerificationMeta(
    'coinsEarned',
  );
  @override
  late final GeneratedColumn<int> coinsEarned = GeneratedColumn<int>(
    'coins_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsCountMeta = const VerificationMeta(
    'attemptsCount',
  );
  @override
  late final GeneratedColumn<int> attemptsCount = GeneratedColumn<int>(
    'attempts_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bestScoreMeta = const VerificationMeta(
    'bestScore',
  );
  @override
  late final GeneratedColumn<double> bestScore = GeneratedColumn<double>(
    'best_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    missionId,
    unitId,
    status,
    starsEarned,
    coinsEarned,
    attemptsCount,
    bestScore,
    completedAt,
    lastAttemptAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mission_progress_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<MissionProgressTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mission_id')) {
      context.handle(
        _missionIdMeta,
        missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('stars_earned')) {
      context.handle(
        _starsEarnedMeta,
        starsEarned.isAcceptableOrUnknown(
          data['stars_earned']!,
          _starsEarnedMeta,
        ),
      );
    }
    if (data.containsKey('coins_earned')) {
      context.handle(
        _coinsEarnedMeta,
        coinsEarned.isAcceptableOrUnknown(
          data['coins_earned']!,
          _coinsEarnedMeta,
        ),
      );
    }
    if (data.containsKey('attempts_count')) {
      context.handle(
        _attemptsCountMeta,
        attemptsCount.isAcceptableOrUnknown(
          data['attempts_count']!,
          _attemptsCountMeta,
        ),
      );
    }
    if (data.containsKey('best_score')) {
      context.handle(
        _bestScoreMeta,
        bestScore.isAcceptableOrUnknown(data['best_score']!, _bestScoreMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {missionId},
  ];
  @override
  MissionProgressTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissionProgressTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      missionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mission_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      starsEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars_earned'],
      )!,
      coinsEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coins_earned'],
      )!,
      attemptsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts_count'],
      )!,
      bestScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}best_score'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
    );
  }

  @override
  $MissionProgressTableTable createAlias(String alias) {
    return $MissionProgressTableTable(attachedDatabase, alias);
  }
}

class MissionProgressTableData extends DataClass
    implements Insertable<MissionProgressTableData> {
  final int id;
  final String missionId;
  final String unitId;

  /// 0=locked, 1=available, 2=inProgress, 3=completed.
  final int status;
  final int starsEarned;
  final int coinsEarned;
  final int attemptsCount;
  final double bestScore;
  final DateTime? completedAt;
  final DateTime? lastAttemptAt;
  const MissionProgressTableData({
    required this.id,
    required this.missionId,
    required this.unitId,
    required this.status,
    required this.starsEarned,
    required this.coinsEarned,
    required this.attemptsCount,
    required this.bestScore,
    this.completedAt,
    this.lastAttemptAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mission_id'] = Variable<String>(missionId);
    map['unit_id'] = Variable<String>(unitId);
    map['status'] = Variable<int>(status);
    map['stars_earned'] = Variable<int>(starsEarned);
    map['coins_earned'] = Variable<int>(coinsEarned);
    map['attempts_count'] = Variable<int>(attemptsCount);
    map['best_score'] = Variable<double>(bestScore);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    return map;
  }

  MissionProgressTableCompanion toCompanion(bool nullToAbsent) {
    return MissionProgressTableCompanion(
      id: Value(id),
      missionId: Value(missionId),
      unitId: Value(unitId),
      status: Value(status),
      starsEarned: Value(starsEarned),
      coinsEarned: Value(coinsEarned),
      attemptsCount: Value(attemptsCount),
      bestScore: Value(bestScore),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
    );
  }

  factory MissionProgressTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissionProgressTableData(
      id: serializer.fromJson<int>(json['id']),
      missionId: serializer.fromJson<String>(json['missionId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      status: serializer.fromJson<int>(json['status']),
      starsEarned: serializer.fromJson<int>(json['starsEarned']),
      coinsEarned: serializer.fromJson<int>(json['coinsEarned']),
      attemptsCount: serializer.fromJson<int>(json['attemptsCount']),
      bestScore: serializer.fromJson<double>(json['bestScore']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'missionId': serializer.toJson<String>(missionId),
      'unitId': serializer.toJson<String>(unitId),
      'status': serializer.toJson<int>(status),
      'starsEarned': serializer.toJson<int>(starsEarned),
      'coinsEarned': serializer.toJson<int>(coinsEarned),
      'attemptsCount': serializer.toJson<int>(attemptsCount),
      'bestScore': serializer.toJson<double>(bestScore),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
    };
  }

  MissionProgressTableData copyWith({
    int? id,
    String? missionId,
    String? unitId,
    int? status,
    int? starsEarned,
    int? coinsEarned,
    int? attemptsCount,
    double? bestScore,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> lastAttemptAt = const Value.absent(),
  }) => MissionProgressTableData(
    id: id ?? this.id,
    missionId: missionId ?? this.missionId,
    unitId: unitId ?? this.unitId,
    status: status ?? this.status,
    starsEarned: starsEarned ?? this.starsEarned,
    coinsEarned: coinsEarned ?? this.coinsEarned,
    attemptsCount: attemptsCount ?? this.attemptsCount,
    bestScore: bestScore ?? this.bestScore,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
  );
  MissionProgressTableData copyWithCompanion(
    MissionProgressTableCompanion data,
  ) {
    return MissionProgressTableData(
      id: data.id.present ? data.id.value : this.id,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      status: data.status.present ? data.status.value : this.status,
      starsEarned: data.starsEarned.present
          ? data.starsEarned.value
          : this.starsEarned,
      coinsEarned: data.coinsEarned.present
          ? data.coinsEarned.value
          : this.coinsEarned,
      attemptsCount: data.attemptsCount.present
          ? data.attemptsCount.value
          : this.attemptsCount,
      bestScore: data.bestScore.present ? data.bestScore.value : this.bestScore,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissionProgressTableData(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('unitId: $unitId, ')
          ..write('status: $status, ')
          ..write('starsEarned: $starsEarned, ')
          ..write('coinsEarned: $coinsEarned, ')
          ..write('attemptsCount: $attemptsCount, ')
          ..write('bestScore: $bestScore, ')
          ..write('completedAt: $completedAt, ')
          ..write('lastAttemptAt: $lastAttemptAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    missionId,
    unitId,
    status,
    starsEarned,
    coinsEarned,
    attemptsCount,
    bestScore,
    completedAt,
    lastAttemptAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissionProgressTableData &&
          other.id == this.id &&
          other.missionId == this.missionId &&
          other.unitId == this.unitId &&
          other.status == this.status &&
          other.starsEarned == this.starsEarned &&
          other.coinsEarned == this.coinsEarned &&
          other.attemptsCount == this.attemptsCount &&
          other.bestScore == this.bestScore &&
          other.completedAt == this.completedAt &&
          other.lastAttemptAt == this.lastAttemptAt);
}

class MissionProgressTableCompanion
    extends UpdateCompanion<MissionProgressTableData> {
  final Value<int> id;
  final Value<String> missionId;
  final Value<String> unitId;
  final Value<int> status;
  final Value<int> starsEarned;
  final Value<int> coinsEarned;
  final Value<int> attemptsCount;
  final Value<double> bestScore;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> lastAttemptAt;
  const MissionProgressTableCompanion({
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.status = const Value.absent(),
    this.starsEarned = const Value.absent(),
    this.coinsEarned = const Value.absent(),
    this.attemptsCount = const Value.absent(),
    this.bestScore = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
  });
  MissionProgressTableCompanion.insert({
    this.id = const Value.absent(),
    required String missionId,
    required String unitId,
    this.status = const Value.absent(),
    this.starsEarned = const Value.absent(),
    this.coinsEarned = const Value.absent(),
    this.attemptsCount = const Value.absent(),
    this.bestScore = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
  }) : missionId = Value(missionId),
       unitId = Value(unitId);
  static Insertable<MissionProgressTableData> custom({
    Expression<int>? id,
    Expression<String>? missionId,
    Expression<String>? unitId,
    Expression<int>? status,
    Expression<int>? starsEarned,
    Expression<int>? coinsEarned,
    Expression<int>? attemptsCount,
    Expression<double>? bestScore,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? lastAttemptAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (missionId != null) 'mission_id': missionId,
      if (unitId != null) 'unit_id': unitId,
      if (status != null) 'status': status,
      if (starsEarned != null) 'stars_earned': starsEarned,
      if (coinsEarned != null) 'coins_earned': coinsEarned,
      if (attemptsCount != null) 'attempts_count': attemptsCount,
      if (bestScore != null) 'best_score': bestScore,
      if (completedAt != null) 'completed_at': completedAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
    });
  }

  MissionProgressTableCompanion copyWith({
    Value<int>? id,
    Value<String>? missionId,
    Value<String>? unitId,
    Value<int>? status,
    Value<int>? starsEarned,
    Value<int>? coinsEarned,
    Value<int>? attemptsCount,
    Value<double>? bestScore,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? lastAttemptAt,
  }) {
    return MissionProgressTableCompanion(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      unitId: unitId ?? this.unitId,
      status: status ?? this.status,
      starsEarned: starsEarned ?? this.starsEarned,
      coinsEarned: coinsEarned ?? this.coinsEarned,
      attemptsCount: attemptsCount ?? this.attemptsCount,
      bestScore: bestScore ?? this.bestScore,
      completedAt: completedAt ?? this.completedAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (starsEarned.present) {
      map['stars_earned'] = Variable<int>(starsEarned.value);
    }
    if (coinsEarned.present) {
      map['coins_earned'] = Variable<int>(coinsEarned.value);
    }
    if (attemptsCount.present) {
      map['attempts_count'] = Variable<int>(attemptsCount.value);
    }
    if (bestScore.present) {
      map['best_score'] = Variable<double>(bestScore.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionProgressTableCompanion(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('unitId: $unitId, ')
          ..write('status: $status, ')
          ..write('starsEarned: $starsEarned, ')
          ..write('coinsEarned: $coinsEarned, ')
          ..write('attemptsCount: $attemptsCount, ')
          ..write('bestScore: $bestScore, ')
          ..write('completedAt: $completedAt, ')
          ..write('lastAttemptAt: $lastAttemptAt')
          ..write(')'))
        .toString();
  }
}

class $VocabularyTableTable extends VocabularyTable
    with TableInfo<$VocabularyTableTable, VocabularyTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabularyTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleSentenceMeta = const VerificationMeta(
    'exampleSentence',
  );
  @override
  late final GeneratedColumn<String> exampleSentence = GeneratedColumn<String>(
    'example_sentence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneticMeta = const VerificationMeta(
    'phonetic',
  );
  @override
  late final GeneratedColumn<String> phonetic = GeneratedColumn<String>(
    'phonetic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMissionIdMeta = const VerificationMeta(
    'sourceMissionId',
  );
  @override
  late final GeneratedColumn<String> sourceMissionId = GeneratedColumn<String>(
    'source_mission_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sm2RepetitionsMeta = const VerificationMeta(
    'sm2Repetitions',
  );
  @override
  late final GeneratedColumn<int> sm2Repetitions = GeneratedColumn<int>(
    'sm2_repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sm2EaseFactorMeta = const VerificationMeta(
    'sm2EaseFactor',
  );
  @override
  late final GeneratedColumn<double> sm2EaseFactor = GeneratedColumn<double>(
    'sm2_ease_factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _sm2IntervalDaysMeta = const VerificationMeta(
    'sm2IntervalDays',
  );
  @override
  late final GeneratedColumn<int> sm2IntervalDays = GeneratedColumn<int>(
    'sm2_interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nextReviewAtMeta = const VerificationMeta(
    'nextReviewAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextReviewAt = GeneratedColumn<DateTime>(
    'next_review_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    word,
    meaning,
    exampleSentence,
    phonetic,
    sourceMissionId,
    sm2Repetitions,
    sm2EaseFactor,
    sm2IntervalDays,
    nextReviewAt,
    lastReviewedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocabulary_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<VocabularyTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('example_sentence')) {
      context.handle(
        _exampleSentenceMeta,
        exampleSentence.isAcceptableOrUnknown(
          data['example_sentence']!,
          _exampleSentenceMeta,
        ),
      );
    }
    if (data.containsKey('phonetic')) {
      context.handle(
        _phoneticMeta,
        phonetic.isAcceptableOrUnknown(data['phonetic']!, _phoneticMeta),
      );
    }
    if (data.containsKey('source_mission_id')) {
      context.handle(
        _sourceMissionIdMeta,
        sourceMissionId.isAcceptableOrUnknown(
          data['source_mission_id']!,
          _sourceMissionIdMeta,
        ),
      );
    }
    if (data.containsKey('sm2_repetitions')) {
      context.handle(
        _sm2RepetitionsMeta,
        sm2Repetitions.isAcceptableOrUnknown(
          data['sm2_repetitions']!,
          _sm2RepetitionsMeta,
        ),
      );
    }
    if (data.containsKey('sm2_ease_factor')) {
      context.handle(
        _sm2EaseFactorMeta,
        sm2EaseFactor.isAcceptableOrUnknown(
          data['sm2_ease_factor']!,
          _sm2EaseFactorMeta,
        ),
      );
    }
    if (data.containsKey('sm2_interval_days')) {
      context.handle(
        _sm2IntervalDaysMeta,
        sm2IntervalDays.isAcceptableOrUnknown(
          data['sm2_interval_days']!,
          _sm2IntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('next_review_at')) {
      context.handle(
        _nextReviewAtMeta,
        nextReviewAt.isAcceptableOrUnknown(
          data['next_review_at']!,
          _nextReviewAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextReviewAtMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {word},
  ];
  @override
  VocabularyTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabularyTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      exampleSentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_sentence'],
      ),
      phonetic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic'],
      ),
      sourceMissionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_mission_id'],
      ),
      sm2Repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sm2_repetitions'],
      )!,
      sm2EaseFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sm2_ease_factor'],
      )!,
      sm2IntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sm2_interval_days'],
      )!,
      nextReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_review_at'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VocabularyTableTable createAlias(String alias) {
    return $VocabularyTableTable(attachedDatabase, alias);
  }
}

class VocabularyTableData extends DataClass
    implements Insertable<VocabularyTableData> {
  final int id;
  final String word;
  final String meaning;
  final String? exampleSentence;
  final String? phonetic;
  final String? sourceMissionId;
  final int sm2Repetitions;
  final double sm2EaseFactor;
  final int sm2IntervalDays;
  final DateTime nextReviewAt;
  final DateTime? lastReviewedAt;
  final DateTime createdAt;
  const VocabularyTableData({
    required this.id,
    required this.word,
    required this.meaning,
    this.exampleSentence,
    this.phonetic,
    this.sourceMissionId,
    required this.sm2Repetitions,
    required this.sm2EaseFactor,
    required this.sm2IntervalDays,
    required this.nextReviewAt,
    this.lastReviewedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word'] = Variable<String>(word);
    map['meaning'] = Variable<String>(meaning);
    if (!nullToAbsent || exampleSentence != null) {
      map['example_sentence'] = Variable<String>(exampleSentence);
    }
    if (!nullToAbsent || phonetic != null) {
      map['phonetic'] = Variable<String>(phonetic);
    }
    if (!nullToAbsent || sourceMissionId != null) {
      map['source_mission_id'] = Variable<String>(sourceMissionId);
    }
    map['sm2_repetitions'] = Variable<int>(sm2Repetitions);
    map['sm2_ease_factor'] = Variable<double>(sm2EaseFactor);
    map['sm2_interval_days'] = Variable<int>(sm2IntervalDays);
    map['next_review_at'] = Variable<DateTime>(nextReviewAt);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  VocabularyTableCompanion toCompanion(bool nullToAbsent) {
    return VocabularyTableCompanion(
      id: Value(id),
      word: Value(word),
      meaning: Value(meaning),
      exampleSentence: exampleSentence == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleSentence),
      phonetic: phonetic == null && nullToAbsent
          ? const Value.absent()
          : Value(phonetic),
      sourceMissionId: sourceMissionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceMissionId),
      sm2Repetitions: Value(sm2Repetitions),
      sm2EaseFactor: Value(sm2EaseFactor),
      sm2IntervalDays: Value(sm2IntervalDays),
      nextReviewAt: Value(nextReviewAt),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      createdAt: Value(createdAt),
    );
  }

  factory VocabularyTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabularyTableData(
      id: serializer.fromJson<int>(json['id']),
      word: serializer.fromJson<String>(json['word']),
      meaning: serializer.fromJson<String>(json['meaning']),
      exampleSentence: serializer.fromJson<String?>(json['exampleSentence']),
      phonetic: serializer.fromJson<String?>(json['phonetic']),
      sourceMissionId: serializer.fromJson<String?>(json['sourceMissionId']),
      sm2Repetitions: serializer.fromJson<int>(json['sm2Repetitions']),
      sm2EaseFactor: serializer.fromJson<double>(json['sm2EaseFactor']),
      sm2IntervalDays: serializer.fromJson<int>(json['sm2IntervalDays']),
      nextReviewAt: serializer.fromJson<DateTime>(json['nextReviewAt']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'word': serializer.toJson<String>(word),
      'meaning': serializer.toJson<String>(meaning),
      'exampleSentence': serializer.toJson<String?>(exampleSentence),
      'phonetic': serializer.toJson<String?>(phonetic),
      'sourceMissionId': serializer.toJson<String?>(sourceMissionId),
      'sm2Repetitions': serializer.toJson<int>(sm2Repetitions),
      'sm2EaseFactor': serializer.toJson<double>(sm2EaseFactor),
      'sm2IntervalDays': serializer.toJson<int>(sm2IntervalDays),
      'nextReviewAt': serializer.toJson<DateTime>(nextReviewAt),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  VocabularyTableData copyWith({
    int? id,
    String? word,
    String? meaning,
    Value<String?> exampleSentence = const Value.absent(),
    Value<String?> phonetic = const Value.absent(),
    Value<String?> sourceMissionId = const Value.absent(),
    int? sm2Repetitions,
    double? sm2EaseFactor,
    int? sm2IntervalDays,
    DateTime? nextReviewAt,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    DateTime? createdAt,
  }) => VocabularyTableData(
    id: id ?? this.id,
    word: word ?? this.word,
    meaning: meaning ?? this.meaning,
    exampleSentence: exampleSentence.present
        ? exampleSentence.value
        : this.exampleSentence,
    phonetic: phonetic.present ? phonetic.value : this.phonetic,
    sourceMissionId: sourceMissionId.present
        ? sourceMissionId.value
        : this.sourceMissionId,
    sm2Repetitions: sm2Repetitions ?? this.sm2Repetitions,
    sm2EaseFactor: sm2EaseFactor ?? this.sm2EaseFactor,
    sm2IntervalDays: sm2IntervalDays ?? this.sm2IntervalDays,
    nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  VocabularyTableData copyWithCompanion(VocabularyTableCompanion data) {
    return VocabularyTableData(
      id: data.id.present ? data.id.value : this.id,
      word: data.word.present ? data.word.value : this.word,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      exampleSentence: data.exampleSentence.present
          ? data.exampleSentence.value
          : this.exampleSentence,
      phonetic: data.phonetic.present ? data.phonetic.value : this.phonetic,
      sourceMissionId: data.sourceMissionId.present
          ? data.sourceMissionId.value
          : this.sourceMissionId,
      sm2Repetitions: data.sm2Repetitions.present
          ? data.sm2Repetitions.value
          : this.sm2Repetitions,
      sm2EaseFactor: data.sm2EaseFactor.present
          ? data.sm2EaseFactor.value
          : this.sm2EaseFactor,
      sm2IntervalDays: data.sm2IntervalDays.present
          ? data.sm2IntervalDays.value
          : this.sm2IntervalDays,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabularyTableData(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('meaning: $meaning, ')
          ..write('exampleSentence: $exampleSentence, ')
          ..write('phonetic: $phonetic, ')
          ..write('sourceMissionId: $sourceMissionId, ')
          ..write('sm2Repetitions: $sm2Repetitions, ')
          ..write('sm2EaseFactor: $sm2EaseFactor, ')
          ..write('sm2IntervalDays: $sm2IntervalDays, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    word,
    meaning,
    exampleSentence,
    phonetic,
    sourceMissionId,
    sm2Repetitions,
    sm2EaseFactor,
    sm2IntervalDays,
    nextReviewAt,
    lastReviewedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabularyTableData &&
          other.id == this.id &&
          other.word == this.word &&
          other.meaning == this.meaning &&
          other.exampleSentence == this.exampleSentence &&
          other.phonetic == this.phonetic &&
          other.sourceMissionId == this.sourceMissionId &&
          other.sm2Repetitions == this.sm2Repetitions &&
          other.sm2EaseFactor == this.sm2EaseFactor &&
          other.sm2IntervalDays == this.sm2IntervalDays &&
          other.nextReviewAt == this.nextReviewAt &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.createdAt == this.createdAt);
}

class VocabularyTableCompanion extends UpdateCompanion<VocabularyTableData> {
  final Value<int> id;
  final Value<String> word;
  final Value<String> meaning;
  final Value<String?> exampleSentence;
  final Value<String?> phonetic;
  final Value<String?> sourceMissionId;
  final Value<int> sm2Repetitions;
  final Value<double> sm2EaseFactor;
  final Value<int> sm2IntervalDays;
  final Value<DateTime> nextReviewAt;
  final Value<DateTime?> lastReviewedAt;
  final Value<DateTime> createdAt;
  const VocabularyTableCompanion({
    this.id = const Value.absent(),
    this.word = const Value.absent(),
    this.meaning = const Value.absent(),
    this.exampleSentence = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.sourceMissionId = const Value.absent(),
    this.sm2Repetitions = const Value.absent(),
    this.sm2EaseFactor = const Value.absent(),
    this.sm2IntervalDays = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  VocabularyTableCompanion.insert({
    this.id = const Value.absent(),
    required String word,
    required String meaning,
    this.exampleSentence = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.sourceMissionId = const Value.absent(),
    this.sm2Repetitions = const Value.absent(),
    this.sm2EaseFactor = const Value.absent(),
    this.sm2IntervalDays = const Value.absent(),
    required DateTime nextReviewAt,
    this.lastReviewedAt = const Value.absent(),
    required DateTime createdAt,
  }) : word = Value(word),
       meaning = Value(meaning),
       nextReviewAt = Value(nextReviewAt),
       createdAt = Value(createdAt);
  static Insertable<VocabularyTableData> custom({
    Expression<int>? id,
    Expression<String>? word,
    Expression<String>? meaning,
    Expression<String>? exampleSentence,
    Expression<String>? phonetic,
    Expression<String>? sourceMissionId,
    Expression<int>? sm2Repetitions,
    Expression<double>? sm2EaseFactor,
    Expression<int>? sm2IntervalDays,
    Expression<DateTime>? nextReviewAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (word != null) 'word': word,
      if (meaning != null) 'meaning': meaning,
      if (exampleSentence != null) 'example_sentence': exampleSentence,
      if (phonetic != null) 'phonetic': phonetic,
      if (sourceMissionId != null) 'source_mission_id': sourceMissionId,
      if (sm2Repetitions != null) 'sm2_repetitions': sm2Repetitions,
      if (sm2EaseFactor != null) 'sm2_ease_factor': sm2EaseFactor,
      if (sm2IntervalDays != null) 'sm2_interval_days': sm2IntervalDays,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  VocabularyTableCompanion copyWith({
    Value<int>? id,
    Value<String>? word,
    Value<String>? meaning,
    Value<String?>? exampleSentence,
    Value<String?>? phonetic,
    Value<String?>? sourceMissionId,
    Value<int>? sm2Repetitions,
    Value<double>? sm2EaseFactor,
    Value<int>? sm2IntervalDays,
    Value<DateTime>? nextReviewAt,
    Value<DateTime?>? lastReviewedAt,
    Value<DateTime>? createdAt,
  }) {
    return VocabularyTableCompanion(
      id: id ?? this.id,
      word: word ?? this.word,
      meaning: meaning ?? this.meaning,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      phonetic: phonetic ?? this.phonetic,
      sourceMissionId: sourceMissionId ?? this.sourceMissionId,
      sm2Repetitions: sm2Repetitions ?? this.sm2Repetitions,
      sm2EaseFactor: sm2EaseFactor ?? this.sm2EaseFactor,
      sm2IntervalDays: sm2IntervalDays ?? this.sm2IntervalDays,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (exampleSentence.present) {
      map['example_sentence'] = Variable<String>(exampleSentence.value);
    }
    if (phonetic.present) {
      map['phonetic'] = Variable<String>(phonetic.value);
    }
    if (sourceMissionId.present) {
      map['source_mission_id'] = Variable<String>(sourceMissionId.value);
    }
    if (sm2Repetitions.present) {
      map['sm2_repetitions'] = Variable<int>(sm2Repetitions.value);
    }
    if (sm2EaseFactor.present) {
      map['sm2_ease_factor'] = Variable<double>(sm2EaseFactor.value);
    }
    if (sm2IntervalDays.present) {
      map['sm2_interval_days'] = Variable<int>(sm2IntervalDays.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabularyTableCompanion(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('meaning: $meaning, ')
          ..write('exampleSentence: $exampleSentence, ')
          ..write('phonetic: $phonetic, ')
          ..write('sourceMissionId: $sourceMissionId, ')
          ..write('sm2Repetitions: $sm2Repetitions, ')
          ..write('sm2EaseFactor: $sm2EaseFactor, ')
          ..write('sm2IntervalDays: $sm2IntervalDays, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReviewScheduleTableTable extends ReviewScheduleTable
    with TableInfo<$ReviewScheduleTableTable, ReviewScheduleTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewScheduleTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vocabularyIdMeta = const VerificationMeta(
    'vocabularyId',
  );
  @override
  late final GeneratedColumn<int> vocabularyId = GeneratedColumn<int>(
    'vocabulary_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vocabulary_table (id)',
    ),
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<int> quality = GeneratedColumn<int>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vocabularyId,
    scheduledAt,
    quality,
    completed,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_schedule_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewScheduleTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vocabulary_id')) {
      context.handle(
        _vocabularyIdMeta,
        vocabularyId.isAcceptableOrUnknown(
          data['vocabulary_id']!,
          _vocabularyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vocabularyIdMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewScheduleTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewScheduleTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vocabularyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vocabulary_id'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $ReviewScheduleTableTable createAlias(String alias) {
    return $ReviewScheduleTableTable(attachedDatabase, alias);
  }
}

class ReviewScheduleTableData extends DataClass
    implements Insertable<ReviewScheduleTableData> {
  final int id;
  final int vocabularyId;
  final DateTime scheduledAt;

  /// SM-2 quality rating 0-5, set after the student rates difficulty.
  final int? quality;
  final bool completed;
  final DateTime? completedAt;
  const ReviewScheduleTableData({
    required this.id,
    required this.vocabularyId,
    required this.scheduledAt,
    this.quality,
    required this.completed,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vocabulary_id'] = Variable<int>(vocabularyId);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<int>(quality);
    }
    map['completed'] = Variable<bool>(completed);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  ReviewScheduleTableCompanion toCompanion(bool nullToAbsent) {
    return ReviewScheduleTableCompanion(
      id: Value(id),
      vocabularyId: Value(vocabularyId),
      scheduledAt: Value(scheduledAt),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
      completed: Value(completed),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory ReviewScheduleTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewScheduleTableData(
      id: serializer.fromJson<int>(json['id']),
      vocabularyId: serializer.fromJson<int>(json['vocabularyId']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      quality: serializer.fromJson<int?>(json['quality']),
      completed: serializer.fromJson<bool>(json['completed']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vocabularyId': serializer.toJson<int>(vocabularyId),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'quality': serializer.toJson<int?>(quality),
      'completed': serializer.toJson<bool>(completed),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  ReviewScheduleTableData copyWith({
    int? id,
    int? vocabularyId,
    DateTime? scheduledAt,
    Value<int?> quality = const Value.absent(),
    bool? completed,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => ReviewScheduleTableData(
    id: id ?? this.id,
    vocabularyId: vocabularyId ?? this.vocabularyId,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    quality: quality.present ? quality.value : this.quality,
    completed: completed ?? this.completed,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  ReviewScheduleTableData copyWithCompanion(ReviewScheduleTableCompanion data) {
    return ReviewScheduleTableData(
      id: data.id.present ? data.id.value : this.id,
      vocabularyId: data.vocabularyId.present
          ? data.vocabularyId.value
          : this.vocabularyId,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      quality: data.quality.present ? data.quality.value : this.quality,
      completed: data.completed.present ? data.completed.value : this.completed,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewScheduleTableData(')
          ..write('id: $id, ')
          ..write('vocabularyId: $vocabularyId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('quality: $quality, ')
          ..write('completed: $completed, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vocabularyId,
    scheduledAt,
    quality,
    completed,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewScheduleTableData &&
          other.id == this.id &&
          other.vocabularyId == this.vocabularyId &&
          other.scheduledAt == this.scheduledAt &&
          other.quality == this.quality &&
          other.completed == this.completed &&
          other.completedAt == this.completedAt);
}

class ReviewScheduleTableCompanion
    extends UpdateCompanion<ReviewScheduleTableData> {
  final Value<int> id;
  final Value<int> vocabularyId;
  final Value<DateTime> scheduledAt;
  final Value<int?> quality;
  final Value<bool> completed;
  final Value<DateTime?> completedAt;
  const ReviewScheduleTableCompanion({
    this.id = const Value.absent(),
    this.vocabularyId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.quality = const Value.absent(),
    this.completed = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  ReviewScheduleTableCompanion.insert({
    this.id = const Value.absent(),
    required int vocabularyId,
    required DateTime scheduledAt,
    this.quality = const Value.absent(),
    this.completed = const Value.absent(),
    this.completedAt = const Value.absent(),
  }) : vocabularyId = Value(vocabularyId),
       scheduledAt = Value(scheduledAt);
  static Insertable<ReviewScheduleTableData> custom({
    Expression<int>? id,
    Expression<int>? vocabularyId,
    Expression<DateTime>? scheduledAt,
    Expression<int>? quality,
    Expression<bool>? completed,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vocabularyId != null) 'vocabulary_id': vocabularyId,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (quality != null) 'quality': quality,
      if (completed != null) 'completed': completed,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  ReviewScheduleTableCompanion copyWith({
    Value<int>? id,
    Value<int>? vocabularyId,
    Value<DateTime>? scheduledAt,
    Value<int?>? quality,
    Value<bool>? completed,
    Value<DateTime?>? completedAt,
  }) {
    return ReviewScheduleTableCompanion(
      id: id ?? this.id,
      vocabularyId: vocabularyId ?? this.vocabularyId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      quality: quality ?? this.quality,
      completed: completed ?? this.completed,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vocabularyId.present) {
      map['vocabulary_id'] = Variable<int>(vocabularyId.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(quality.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewScheduleTableCompanion(')
          ..write('id: $id, ')
          ..write('vocabularyId: $vocabularyId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('quality: $quality, ')
          ..write('completed: $completed, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $FarmStateTableTable extends FarmStateTable
    with TableInfo<$FarmStateTableTable, FarmStateTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FarmStateTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _totalCoinsMeta = const VerificationMeta(
    'totalCoins',
  );
  @override
  late final GeneratedColumn<int> totalCoins = GeneratedColumn<int>(
    'total_coins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currentStreakMeta = const VerificationMeta(
    'currentStreak',
  );
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
    'current_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _longestStreakMeta = const VerificationMeta(
    'longestStreak',
  );
  @override
  late final GeneratedColumn<int> longestStreak = GeneratedColumn<int>(
    'longest_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalMissionsCompletedMeta =
      const VerificationMeta('totalMissionsCompleted');
  @override
  late final GeneratedColumn<int> totalMissionsCompleted = GeneratedColumn<int>(
    'total_missions_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalWordsLearnedMeta = const VerificationMeta(
    'totalWordsLearned',
  );
  @override
  late final GeneratedColumn<int> totalWordsLearned = GeneratedColumn<int>(
    'total_words_learned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _farmLevelMeta = const VerificationMeta(
    'farmLevel',
  );
  @override
  late final GeneratedColumn<int> farmLevel = GeneratedColumn<int>(
    'farm_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _unlockedItemsMeta = const VerificationMeta(
    'unlockedItems',
  );
  @override
  late final GeneratedColumn<String> unlockedItems = GeneratedColumn<String>(
    'unlocked_items',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _lastActiveDateMeta = const VerificationMeta(
    'lastActiveDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastActiveDate =
      GeneratedColumn<DateTime>(
        'last_active_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    totalCoins,
    currentStreak,
    longestStreak,
    totalMissionsCompleted,
    totalWordsLearned,
    farmLevel,
    unlockedItems,
    lastActiveDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farm_state_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<FarmStateTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('total_coins')) {
      context.handle(
        _totalCoinsMeta,
        totalCoins.isAcceptableOrUnknown(data['total_coins']!, _totalCoinsMeta),
      );
    }
    if (data.containsKey('current_streak')) {
      context.handle(
        _currentStreakMeta,
        currentStreak.isAcceptableOrUnknown(
          data['current_streak']!,
          _currentStreakMeta,
        ),
      );
    }
    if (data.containsKey('longest_streak')) {
      context.handle(
        _longestStreakMeta,
        longestStreak.isAcceptableOrUnknown(
          data['longest_streak']!,
          _longestStreakMeta,
        ),
      );
    }
    if (data.containsKey('total_missions_completed')) {
      context.handle(
        _totalMissionsCompletedMeta,
        totalMissionsCompleted.isAcceptableOrUnknown(
          data['total_missions_completed']!,
          _totalMissionsCompletedMeta,
        ),
      );
    }
    if (data.containsKey('total_words_learned')) {
      context.handle(
        _totalWordsLearnedMeta,
        totalWordsLearned.isAcceptableOrUnknown(
          data['total_words_learned']!,
          _totalWordsLearnedMeta,
        ),
      );
    }
    if (data.containsKey('farm_level')) {
      context.handle(
        _farmLevelMeta,
        farmLevel.isAcceptableOrUnknown(data['farm_level']!, _farmLevelMeta),
      );
    }
    if (data.containsKey('unlocked_items')) {
      context.handle(
        _unlockedItemsMeta,
        unlockedItems.isAcceptableOrUnknown(
          data['unlocked_items']!,
          _unlockedItemsMeta,
        ),
      );
    }
    if (data.containsKey('last_active_date')) {
      context.handle(
        _lastActiveDateMeta,
        lastActiveDate.isAcceptableOrUnknown(
          data['last_active_date']!,
          _lastActiveDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FarmStateTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FarmStateTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      totalCoins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_coins'],
      )!,
      currentStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak'],
      )!,
      longestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}longest_streak'],
      )!,
      totalMissionsCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_missions_completed'],
      )!,
      totalWordsLearned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_words_learned'],
      )!,
      farmLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}farm_level'],
      )!,
      unlockedItems: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unlocked_items'],
      )!,
      lastActiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_active_date'],
      ),
    );
  }

  @override
  $FarmStateTableTable createAlias(String alias) {
    return $FarmStateTableTable(attachedDatabase, alias);
  }
}

class FarmStateTableData extends DataClass
    implements Insertable<FarmStateTableData> {
  final int id;
  final int totalCoins;
  final int currentStreak;
  final int longestStreak;
  final int totalMissionsCompleted;
  final int totalWordsLearned;
  final int farmLevel;

  /// JSON-encoded list of unlocked item IDs.
  final String unlockedItems;
  final DateTime? lastActiveDate;
  const FarmStateTableData({
    required this.id,
    required this.totalCoins,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalMissionsCompleted,
    required this.totalWordsLearned,
    required this.farmLevel,
    required this.unlockedItems,
    this.lastActiveDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['total_coins'] = Variable<int>(totalCoins);
    map['current_streak'] = Variable<int>(currentStreak);
    map['longest_streak'] = Variable<int>(longestStreak);
    map['total_missions_completed'] = Variable<int>(totalMissionsCompleted);
    map['total_words_learned'] = Variable<int>(totalWordsLearned);
    map['farm_level'] = Variable<int>(farmLevel);
    map['unlocked_items'] = Variable<String>(unlockedItems);
    if (!nullToAbsent || lastActiveDate != null) {
      map['last_active_date'] = Variable<DateTime>(lastActiveDate);
    }
    return map;
  }

  FarmStateTableCompanion toCompanion(bool nullToAbsent) {
    return FarmStateTableCompanion(
      id: Value(id),
      totalCoins: Value(totalCoins),
      currentStreak: Value(currentStreak),
      longestStreak: Value(longestStreak),
      totalMissionsCompleted: Value(totalMissionsCompleted),
      totalWordsLearned: Value(totalWordsLearned),
      farmLevel: Value(farmLevel),
      unlockedItems: Value(unlockedItems),
      lastActiveDate: lastActiveDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActiveDate),
    );
  }

  factory FarmStateTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FarmStateTableData(
      id: serializer.fromJson<int>(json['id']),
      totalCoins: serializer.fromJson<int>(json['totalCoins']),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      longestStreak: serializer.fromJson<int>(json['longestStreak']),
      totalMissionsCompleted: serializer.fromJson<int>(
        json['totalMissionsCompleted'],
      ),
      totalWordsLearned: serializer.fromJson<int>(json['totalWordsLearned']),
      farmLevel: serializer.fromJson<int>(json['farmLevel']),
      unlockedItems: serializer.fromJson<String>(json['unlockedItems']),
      lastActiveDate: serializer.fromJson<DateTime?>(json['lastActiveDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'totalCoins': serializer.toJson<int>(totalCoins),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'longestStreak': serializer.toJson<int>(longestStreak),
      'totalMissionsCompleted': serializer.toJson<int>(totalMissionsCompleted),
      'totalWordsLearned': serializer.toJson<int>(totalWordsLearned),
      'farmLevel': serializer.toJson<int>(farmLevel),
      'unlockedItems': serializer.toJson<String>(unlockedItems),
      'lastActiveDate': serializer.toJson<DateTime?>(lastActiveDate),
    };
  }

  FarmStateTableData copyWith({
    int? id,
    int? totalCoins,
    int? currentStreak,
    int? longestStreak,
    int? totalMissionsCompleted,
    int? totalWordsLearned,
    int? farmLevel,
    String? unlockedItems,
    Value<DateTime?> lastActiveDate = const Value.absent(),
  }) => FarmStateTableData(
    id: id ?? this.id,
    totalCoins: totalCoins ?? this.totalCoins,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    totalMissionsCompleted:
        totalMissionsCompleted ?? this.totalMissionsCompleted,
    totalWordsLearned: totalWordsLearned ?? this.totalWordsLearned,
    farmLevel: farmLevel ?? this.farmLevel,
    unlockedItems: unlockedItems ?? this.unlockedItems,
    lastActiveDate: lastActiveDate.present
        ? lastActiveDate.value
        : this.lastActiveDate,
  );
  FarmStateTableData copyWithCompanion(FarmStateTableCompanion data) {
    return FarmStateTableData(
      id: data.id.present ? data.id.value : this.id,
      totalCoins: data.totalCoins.present
          ? data.totalCoins.value
          : this.totalCoins,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      longestStreak: data.longestStreak.present
          ? data.longestStreak.value
          : this.longestStreak,
      totalMissionsCompleted: data.totalMissionsCompleted.present
          ? data.totalMissionsCompleted.value
          : this.totalMissionsCompleted,
      totalWordsLearned: data.totalWordsLearned.present
          ? data.totalWordsLearned.value
          : this.totalWordsLearned,
      farmLevel: data.farmLevel.present ? data.farmLevel.value : this.farmLevel,
      unlockedItems: data.unlockedItems.present
          ? data.unlockedItems.value
          : this.unlockedItems,
      lastActiveDate: data.lastActiveDate.present
          ? data.lastActiveDate.value
          : this.lastActiveDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FarmStateTableData(')
          ..write('id: $id, ')
          ..write('totalCoins: $totalCoins, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('totalMissionsCompleted: $totalMissionsCompleted, ')
          ..write('totalWordsLearned: $totalWordsLearned, ')
          ..write('farmLevel: $farmLevel, ')
          ..write('unlockedItems: $unlockedItems, ')
          ..write('lastActiveDate: $lastActiveDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    totalCoins,
    currentStreak,
    longestStreak,
    totalMissionsCompleted,
    totalWordsLearned,
    farmLevel,
    unlockedItems,
    lastActiveDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FarmStateTableData &&
          other.id == this.id &&
          other.totalCoins == this.totalCoins &&
          other.currentStreak == this.currentStreak &&
          other.longestStreak == this.longestStreak &&
          other.totalMissionsCompleted == this.totalMissionsCompleted &&
          other.totalWordsLearned == this.totalWordsLearned &&
          other.farmLevel == this.farmLevel &&
          other.unlockedItems == this.unlockedItems &&
          other.lastActiveDate == this.lastActiveDate);
}

class FarmStateTableCompanion extends UpdateCompanion<FarmStateTableData> {
  final Value<int> id;
  final Value<int> totalCoins;
  final Value<int> currentStreak;
  final Value<int> longestStreak;
  final Value<int> totalMissionsCompleted;
  final Value<int> totalWordsLearned;
  final Value<int> farmLevel;
  final Value<String> unlockedItems;
  final Value<DateTime?> lastActiveDate;
  const FarmStateTableCompanion({
    this.id = const Value.absent(),
    this.totalCoins = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.totalMissionsCompleted = const Value.absent(),
    this.totalWordsLearned = const Value.absent(),
    this.farmLevel = const Value.absent(),
    this.unlockedItems = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
  });
  FarmStateTableCompanion.insert({
    this.id = const Value.absent(),
    this.totalCoins = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.totalMissionsCompleted = const Value.absent(),
    this.totalWordsLearned = const Value.absent(),
    this.farmLevel = const Value.absent(),
    this.unlockedItems = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
  });
  static Insertable<FarmStateTableData> custom({
    Expression<int>? id,
    Expression<int>? totalCoins,
    Expression<int>? currentStreak,
    Expression<int>? longestStreak,
    Expression<int>? totalMissionsCompleted,
    Expression<int>? totalWordsLearned,
    Expression<int>? farmLevel,
    Expression<String>? unlockedItems,
    Expression<DateTime>? lastActiveDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (totalCoins != null) 'total_coins': totalCoins,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (longestStreak != null) 'longest_streak': longestStreak,
      if (totalMissionsCompleted != null)
        'total_missions_completed': totalMissionsCompleted,
      if (totalWordsLearned != null) 'total_words_learned': totalWordsLearned,
      if (farmLevel != null) 'farm_level': farmLevel,
      if (unlockedItems != null) 'unlocked_items': unlockedItems,
      if (lastActiveDate != null) 'last_active_date': lastActiveDate,
    });
  }

  FarmStateTableCompanion copyWith({
    Value<int>? id,
    Value<int>? totalCoins,
    Value<int>? currentStreak,
    Value<int>? longestStreak,
    Value<int>? totalMissionsCompleted,
    Value<int>? totalWordsLearned,
    Value<int>? farmLevel,
    Value<String>? unlockedItems,
    Value<DateTime?>? lastActiveDate,
  }) {
    return FarmStateTableCompanion(
      id: id ?? this.id,
      totalCoins: totalCoins ?? this.totalCoins,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalMissionsCompleted:
          totalMissionsCompleted ?? this.totalMissionsCompleted,
      totalWordsLearned: totalWordsLearned ?? this.totalWordsLearned,
      farmLevel: farmLevel ?? this.farmLevel,
      unlockedItems: unlockedItems ?? this.unlockedItems,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (totalCoins.present) {
      map['total_coins'] = Variable<int>(totalCoins.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (longestStreak.present) {
      map['longest_streak'] = Variable<int>(longestStreak.value);
    }
    if (totalMissionsCompleted.present) {
      map['total_missions_completed'] = Variable<int>(
        totalMissionsCompleted.value,
      );
    }
    if (totalWordsLearned.present) {
      map['total_words_learned'] = Variable<int>(totalWordsLearned.value);
    }
    if (farmLevel.present) {
      map['farm_level'] = Variable<int>(farmLevel.value);
    }
    if (unlockedItems.present) {
      map['unlocked_items'] = Variable<String>(unlockedItems.value);
    }
    if (lastActiveDate.present) {
      map['last_active_date'] = Variable<DateTime>(lastActiveDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FarmStateTableCompanion(')
          ..write('id: $id, ')
          ..write('totalCoins: $totalCoins, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('totalMissionsCompleted: $totalMissionsCompleted, ')
          ..write('totalWordsLearned: $totalWordsLearned, ')
          ..write('farmLevel: $farmLevel, ')
          ..write('unlockedItems: $unlockedItems, ')
          ..write('lastActiveDate: $lastActiveDate')
          ..write(')'))
        .toString();
  }
}

class $StreakTableTable extends StreakTable
    with TableInfo<$StreakTableTable, StreakTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreakTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activeDateMeta = const VerificationMeta(
    'activeDate',
  );
  @override
  late final GeneratedColumn<DateTime> activeDate = GeneratedColumn<DateTime>(
    'active_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionsCountMeta = const VerificationMeta(
    'sessionsCount',
  );
  @override
  late final GeneratedColumn<int> sessionsCount = GeneratedColumn<int>(
    'sessions_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _minutesLearnedMeta = const VerificationMeta(
    'minutesLearned',
  );
  @override
  late final GeneratedColumn<int> minutesLearned = GeneratedColumn<int>(
    'minutes_learned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wordsReviewedMeta = const VerificationMeta(
    'wordsReviewed',
  );
  @override
  late final GeneratedColumn<int> wordsReviewed = GeneratedColumn<int>(
    'words_reviewed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _missionsCompletedMeta = const VerificationMeta(
    'missionsCompleted',
  );
  @override
  late final GeneratedColumn<int> missionsCompleted = GeneratedColumn<int>(
    'missions_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activeDate,
    sessionsCount,
    minutesLearned,
    wordsReviewed,
    missionsCompleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streak_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<StreakTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('active_date')) {
      context.handle(
        _activeDateMeta,
        activeDate.isAcceptableOrUnknown(data['active_date']!, _activeDateMeta),
      );
    } else if (isInserting) {
      context.missing(_activeDateMeta);
    }
    if (data.containsKey('sessions_count')) {
      context.handle(
        _sessionsCountMeta,
        sessionsCount.isAcceptableOrUnknown(
          data['sessions_count']!,
          _sessionsCountMeta,
        ),
      );
    }
    if (data.containsKey('minutes_learned')) {
      context.handle(
        _minutesLearnedMeta,
        minutesLearned.isAcceptableOrUnknown(
          data['minutes_learned']!,
          _minutesLearnedMeta,
        ),
      );
    }
    if (data.containsKey('words_reviewed')) {
      context.handle(
        _wordsReviewedMeta,
        wordsReviewed.isAcceptableOrUnknown(
          data['words_reviewed']!,
          _wordsReviewedMeta,
        ),
      );
    }
    if (data.containsKey('missions_completed')) {
      context.handle(
        _missionsCompletedMeta,
        missionsCompleted.isAcceptableOrUnknown(
          data['missions_completed']!,
          _missionsCompletedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {activeDate},
  ];
  @override
  StreakTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreakTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activeDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}active_date'],
      )!,
      sessionsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sessions_count'],
      )!,
      minutesLearned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes_learned'],
      )!,
      wordsReviewed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words_reviewed'],
      )!,
      missionsCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}missions_completed'],
      )!,
    );
  }

  @override
  $StreakTableTable createAlias(String alias) {
    return $StreakTableTable(attachedDatabase, alias);
  }
}

class StreakTableData extends DataClass implements Insertable<StreakTableData> {
  final int id;

  /// Date-only component (time portion should be midnight UTC).
  final DateTime activeDate;
  final int sessionsCount;
  final int minutesLearned;
  final int wordsReviewed;
  final int missionsCompleted;
  const StreakTableData({
    required this.id,
    required this.activeDate,
    required this.sessionsCount,
    required this.minutesLearned,
    required this.wordsReviewed,
    required this.missionsCompleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['active_date'] = Variable<DateTime>(activeDate);
    map['sessions_count'] = Variable<int>(sessionsCount);
    map['minutes_learned'] = Variable<int>(minutesLearned);
    map['words_reviewed'] = Variable<int>(wordsReviewed);
    map['missions_completed'] = Variable<int>(missionsCompleted);
    return map;
  }

  StreakTableCompanion toCompanion(bool nullToAbsent) {
    return StreakTableCompanion(
      id: Value(id),
      activeDate: Value(activeDate),
      sessionsCount: Value(sessionsCount),
      minutesLearned: Value(minutesLearned),
      wordsReviewed: Value(wordsReviewed),
      missionsCompleted: Value(missionsCompleted),
    );
  }

  factory StreakTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreakTableData(
      id: serializer.fromJson<int>(json['id']),
      activeDate: serializer.fromJson<DateTime>(json['activeDate']),
      sessionsCount: serializer.fromJson<int>(json['sessionsCount']),
      minutesLearned: serializer.fromJson<int>(json['minutesLearned']),
      wordsReviewed: serializer.fromJson<int>(json['wordsReviewed']),
      missionsCompleted: serializer.fromJson<int>(json['missionsCompleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activeDate': serializer.toJson<DateTime>(activeDate),
      'sessionsCount': serializer.toJson<int>(sessionsCount),
      'minutesLearned': serializer.toJson<int>(minutesLearned),
      'wordsReviewed': serializer.toJson<int>(wordsReviewed),
      'missionsCompleted': serializer.toJson<int>(missionsCompleted),
    };
  }

  StreakTableData copyWith({
    int? id,
    DateTime? activeDate,
    int? sessionsCount,
    int? minutesLearned,
    int? wordsReviewed,
    int? missionsCompleted,
  }) => StreakTableData(
    id: id ?? this.id,
    activeDate: activeDate ?? this.activeDate,
    sessionsCount: sessionsCount ?? this.sessionsCount,
    minutesLearned: minutesLearned ?? this.minutesLearned,
    wordsReviewed: wordsReviewed ?? this.wordsReviewed,
    missionsCompleted: missionsCompleted ?? this.missionsCompleted,
  );
  StreakTableData copyWithCompanion(StreakTableCompanion data) {
    return StreakTableData(
      id: data.id.present ? data.id.value : this.id,
      activeDate: data.activeDate.present
          ? data.activeDate.value
          : this.activeDate,
      sessionsCount: data.sessionsCount.present
          ? data.sessionsCount.value
          : this.sessionsCount,
      minutesLearned: data.minutesLearned.present
          ? data.minutesLearned.value
          : this.minutesLearned,
      wordsReviewed: data.wordsReviewed.present
          ? data.wordsReviewed.value
          : this.wordsReviewed,
      missionsCompleted: data.missionsCompleted.present
          ? data.missionsCompleted.value
          : this.missionsCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreakTableData(')
          ..write('id: $id, ')
          ..write('activeDate: $activeDate, ')
          ..write('sessionsCount: $sessionsCount, ')
          ..write('minutesLearned: $minutesLearned, ')
          ..write('wordsReviewed: $wordsReviewed, ')
          ..write('missionsCompleted: $missionsCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activeDate,
    sessionsCount,
    minutesLearned,
    wordsReviewed,
    missionsCompleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreakTableData &&
          other.id == this.id &&
          other.activeDate == this.activeDate &&
          other.sessionsCount == this.sessionsCount &&
          other.minutesLearned == this.minutesLearned &&
          other.wordsReviewed == this.wordsReviewed &&
          other.missionsCompleted == this.missionsCompleted);
}

class StreakTableCompanion extends UpdateCompanion<StreakTableData> {
  final Value<int> id;
  final Value<DateTime> activeDate;
  final Value<int> sessionsCount;
  final Value<int> minutesLearned;
  final Value<int> wordsReviewed;
  final Value<int> missionsCompleted;
  const StreakTableCompanion({
    this.id = const Value.absent(),
    this.activeDate = const Value.absent(),
    this.sessionsCount = const Value.absent(),
    this.minutesLearned = const Value.absent(),
    this.wordsReviewed = const Value.absent(),
    this.missionsCompleted = const Value.absent(),
  });
  StreakTableCompanion.insert({
    this.id = const Value.absent(),
    required DateTime activeDate,
    this.sessionsCount = const Value.absent(),
    this.minutesLearned = const Value.absent(),
    this.wordsReviewed = const Value.absent(),
    this.missionsCompleted = const Value.absent(),
  }) : activeDate = Value(activeDate);
  static Insertable<StreakTableData> custom({
    Expression<int>? id,
    Expression<DateTime>? activeDate,
    Expression<int>? sessionsCount,
    Expression<int>? minutesLearned,
    Expression<int>? wordsReviewed,
    Expression<int>? missionsCompleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activeDate != null) 'active_date': activeDate,
      if (sessionsCount != null) 'sessions_count': sessionsCount,
      if (minutesLearned != null) 'minutes_learned': minutesLearned,
      if (wordsReviewed != null) 'words_reviewed': wordsReviewed,
      if (missionsCompleted != null) 'missions_completed': missionsCompleted,
    });
  }

  StreakTableCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? activeDate,
    Value<int>? sessionsCount,
    Value<int>? minutesLearned,
    Value<int>? wordsReviewed,
    Value<int>? missionsCompleted,
  }) {
    return StreakTableCompanion(
      id: id ?? this.id,
      activeDate: activeDate ?? this.activeDate,
      sessionsCount: sessionsCount ?? this.sessionsCount,
      minutesLearned: minutesLearned ?? this.minutesLearned,
      wordsReviewed: wordsReviewed ?? this.wordsReviewed,
      missionsCompleted: missionsCompleted ?? this.missionsCompleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activeDate.present) {
      map['active_date'] = Variable<DateTime>(activeDate.value);
    }
    if (sessionsCount.present) {
      map['sessions_count'] = Variable<int>(sessionsCount.value);
    }
    if (minutesLearned.present) {
      map['minutes_learned'] = Variable<int>(minutesLearned.value);
    }
    if (wordsReviewed.present) {
      map['words_reviewed'] = Variable<int>(wordsReviewed.value);
    }
    if (missionsCompleted.present) {
      map['missions_completed'] = Variable<int>(missionsCompleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreakTableCompanion(')
          ..write('id: $id, ')
          ..write('activeDate: $activeDate, ')
          ..write('sessionsCount: $sessionsCount, ')
          ..write('minutesLearned: $minutesLearned, ')
          ..write('wordsReviewed: $wordsReviewed, ')
          ..write('missionsCompleted: $missionsCompleted')
          ..write(')'))
        .toString();
  }
}

class $CoinTransactionTableTable extends CoinTransactionTable
    with TableInfo<$CoinTransactionTableTable, CoinTransactionTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoinTransactionTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    reason,
    referenceId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coin_transaction_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CoinTransactionTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CoinTransactionTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CoinTransactionTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CoinTransactionTableTable createAlias(String alias) {
    return $CoinTransactionTableTable(attachedDatabase, alias);
  }
}

class CoinTransactionTableData extends DataClass
    implements Insertable<CoinTransactionTableData> {
  final int id;
  final int amount;

  /// One of: mission_complete, review_complete, streak_bonus, daily_dew,
  /// achievement_unlock, spend.
  final String reason;

  /// Optional reference to missionId, achievementId, etc.
  final String? referenceId;
  final DateTime createdAt;
  const CoinTransactionTableData({
    required this.id,
    required this.amount,
    required this.reason,
    this.referenceId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<String>(referenceId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CoinTransactionTableCompanion toCompanion(bool nullToAbsent) {
    return CoinTransactionTableCompanion(
      id: Value(id),
      amount: Value(amount),
      reason: Value(reason),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      createdAt: Value(createdAt),
    );
  }

  factory CoinTransactionTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CoinTransactionTableData(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      reason: serializer.fromJson<String>(json['reason']),
      referenceId: serializer.fromJson<String?>(json['referenceId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'reason': serializer.toJson<String>(reason),
      'referenceId': serializer.toJson<String?>(referenceId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CoinTransactionTableData copyWith({
    int? id,
    int? amount,
    String? reason,
    Value<String?> referenceId = const Value.absent(),
    DateTime? createdAt,
  }) => CoinTransactionTableData(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    reason: reason ?? this.reason,
    referenceId: referenceId.present ? referenceId.value : this.referenceId,
    createdAt: createdAt ?? this.createdAt,
  );
  CoinTransactionTableData copyWithCompanion(
    CoinTransactionTableCompanion data,
  ) {
    return CoinTransactionTableData(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CoinTransactionTableData(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, amount, reason, referenceId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CoinTransactionTableData &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.referenceId == this.referenceId &&
          other.createdAt == this.createdAt);
}

class CoinTransactionTableCompanion
    extends UpdateCompanion<CoinTransactionTableData> {
  final Value<int> id;
  final Value<int> amount;
  final Value<String> reason;
  final Value<String?> referenceId;
  final Value<DateTime> createdAt;
  const CoinTransactionTableCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CoinTransactionTableCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required String reason,
    this.referenceId = const Value.absent(),
    required DateTime createdAt,
  }) : amount = Value(amount),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<CoinTransactionTableData> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<String>? reason,
    Expression<String>? referenceId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (referenceId != null) 'reference_id': referenceId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CoinTransactionTableCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<String>? reason,
    Value<String?>? referenceId,
    Value<DateTime>? createdAt,
  }) {
    return CoinTransactionTableCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      referenceId: referenceId ?? this.referenceId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoinTransactionTableCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AchievementTableTable extends AchievementTable
    with TableInfo<$AchievementTableTable, AchievementTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedMeta = const VerificationMeta(
    'unlocked',
  );
  @override
  late final GeneratedColumn<bool> unlocked = GeneratedColumn<bool>(
    'unlocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unlocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    achievementId,
    unlocked,
    progress,
    target,
    unlockedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievement_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('unlocked')) {
      context.handle(
        _unlockedMeta,
        unlocked.isAcceptableOrUnknown(data['unlocked']!, _unlockedMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {achievementId},
  ];
  @override
  AchievementTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      unlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unlocked'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      ),
    );
  }

  @override
  $AchievementTableTable createAlias(String alias) {
    return $AchievementTableTable(attachedDatabase, alias);
  }
}

class AchievementTableData extends DataClass
    implements Insertable<AchievementTableData> {
  final int id;
  final String achievementId;
  final bool unlocked;
  final int progress;
  final int target;
  final DateTime? unlockedAt;
  const AchievementTableData({
    required this.id,
    required this.achievementId,
    required this.unlocked,
    required this.progress,
    required this.target,
    this.unlockedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['achievement_id'] = Variable<String>(achievementId);
    map['unlocked'] = Variable<bool>(unlocked);
    map['progress'] = Variable<int>(progress);
    map['target'] = Variable<int>(target);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    }
    return map;
  }

  AchievementTableCompanion toCompanion(bool nullToAbsent) {
    return AchievementTableCompanion(
      id: Value(id),
      achievementId: Value(achievementId),
      unlocked: Value(unlocked),
      progress: Value(progress),
      target: Value(target),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
    );
  }

  factory AchievementTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementTableData(
      id: serializer.fromJson<int>(json['id']),
      achievementId: serializer.fromJson<String>(json['achievementId']),
      unlocked: serializer.fromJson<bool>(json['unlocked']),
      progress: serializer.fromJson<int>(json['progress']),
      target: serializer.fromJson<int>(json['target']),
      unlockedAt: serializer.fromJson<DateTime?>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'achievementId': serializer.toJson<String>(achievementId),
      'unlocked': serializer.toJson<bool>(unlocked),
      'progress': serializer.toJson<int>(progress),
      'target': serializer.toJson<int>(target),
      'unlockedAt': serializer.toJson<DateTime?>(unlockedAt),
    };
  }

  AchievementTableData copyWith({
    int? id,
    String? achievementId,
    bool? unlocked,
    int? progress,
    int? target,
    Value<DateTime?> unlockedAt = const Value.absent(),
  }) => AchievementTableData(
    id: id ?? this.id,
    achievementId: achievementId ?? this.achievementId,
    unlocked: unlocked ?? this.unlocked,
    progress: progress ?? this.progress,
    target: target ?? this.target,
    unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
  );
  AchievementTableData copyWithCompanion(AchievementTableCompanion data) {
    return AchievementTableData(
      id: data.id.present ? data.id.value : this.id,
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      unlocked: data.unlocked.present ? data.unlocked.value : this.unlocked,
      progress: data.progress.present ? data.progress.value : this.progress,
      target: data.target.present ? data.target.value : this.target,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementTableData(')
          ..write('id: $id, ')
          ..write('achievementId: $achievementId, ')
          ..write('unlocked: $unlocked, ')
          ..write('progress: $progress, ')
          ..write('target: $target, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, achievementId, unlocked, progress, target, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementTableData &&
          other.id == this.id &&
          other.achievementId == this.achievementId &&
          other.unlocked == this.unlocked &&
          other.progress == this.progress &&
          other.target == this.target &&
          other.unlockedAt == this.unlockedAt);
}

class AchievementTableCompanion extends UpdateCompanion<AchievementTableData> {
  final Value<int> id;
  final Value<String> achievementId;
  final Value<bool> unlocked;
  final Value<int> progress;
  final Value<int> target;
  final Value<DateTime?> unlockedAt;
  const AchievementTableCompanion({
    this.id = const Value.absent(),
    this.achievementId = const Value.absent(),
    this.unlocked = const Value.absent(),
    this.progress = const Value.absent(),
    this.target = const Value.absent(),
    this.unlockedAt = const Value.absent(),
  });
  AchievementTableCompanion.insert({
    this.id = const Value.absent(),
    required String achievementId,
    this.unlocked = const Value.absent(),
    this.progress = const Value.absent(),
    required int target,
    this.unlockedAt = const Value.absent(),
  }) : achievementId = Value(achievementId),
       target = Value(target);
  static Insertable<AchievementTableData> custom({
    Expression<int>? id,
    Expression<String>? achievementId,
    Expression<bool>? unlocked,
    Expression<int>? progress,
    Expression<int>? target,
    Expression<DateTime>? unlockedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (achievementId != null) 'achievement_id': achievementId,
      if (unlocked != null) 'unlocked': unlocked,
      if (progress != null) 'progress': progress,
      if (target != null) 'target': target,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
    });
  }

  AchievementTableCompanion copyWith({
    Value<int>? id,
    Value<String>? achievementId,
    Value<bool>? unlocked,
    Value<int>? progress,
    Value<int>? target,
    Value<DateTime?>? unlockedAt,
  }) {
    return AchievementTableCompanion(
      id: id ?? this.id,
      achievementId: achievementId ?? this.achievementId,
      unlocked: unlocked ?? this.unlocked,
      progress: progress ?? this.progress,
      target: target ?? this.target,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (unlocked.present) {
      map['unlocked'] = Variable<bool>(unlocked.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementTableCompanion(')
          ..write('id: $id, ')
          ..write('achievementId: $achievementId, ')
          ..write('unlocked: $unlocked, ')
          ..write('progress: $progress, ')
          ..write('target: $target, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }
}

class $StudentProfileTableTable extends StudentProfileTable
    with TableInfo<$StudentProfileTableTable, StudentProfileTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentProfileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 40),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cefrLevelMeta = const VerificationMeta(
    'cefrLevel',
  );
  @override
  late final GeneratedColumn<String> cefrLevel = GeneratedColumn<String>(
    'cefr_level',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('A1'),
  );
  static const VerificationMeta _interestsJsonMeta = const VerificationMeta(
    'interestsJson',
  );
  @override
  late final GeneratedColumn<String> interestsJson = GeneratedColumn<String>(
    'interests_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    cefrLevel,
    interestsJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'student_profile_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentProfileTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('cefr_level')) {
      context.handle(
        _cefrLevelMeta,
        cefrLevel.isAcceptableOrUnknown(data['cefr_level']!, _cefrLevelMeta),
      );
    }
    if (data.containsKey('interests_json')) {
      context.handle(
        _interestsJsonMeta,
        interestsJson.isAcceptableOrUnknown(
          data['interests_json']!,
          _interestsJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudentProfileTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentProfileTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      cefrLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cefr_level'],
      )!,
      interestsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interests_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StudentProfileTableTable createAlias(String alias) {
    return $StudentProfileTableTable(attachedDatabase, alias);
  }
}

class StudentProfileTableData extends DataClass
    implements Insertable<StudentProfileTableData> {
  final int id;

  /// Optional opt-in name. Null by default.
  final String? displayName;

  /// CEFR level: A1, A2, B1, B2. Defaults to A1 at first launch; updated
  /// as the student completes missions at higher levels.
  final String cefrLevel;

  /// JSON-encoded list of ≤5 interest keywords, e.g. `["animals","football"]`.
  final String interestsJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const StudentProfileTableData({
    required this.id,
    this.displayName,
    required this.cefrLevel,
    required this.interestsJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['cefr_level'] = Variable<String>(cefrLevel);
    map['interests_json'] = Variable<String>(interestsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StudentProfileTableCompanion toCompanion(bool nullToAbsent) {
    return StudentProfileTableCompanion(
      id: Value(id),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      cefrLevel: Value(cefrLevel),
      interestsJson: Value(interestsJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory StudentProfileTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentProfileTableData(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      cefrLevel: serializer.fromJson<String>(json['cefrLevel']),
      interestsJson: serializer.fromJson<String>(json['interestsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String?>(displayName),
      'cefrLevel': serializer.toJson<String>(cefrLevel),
      'interestsJson': serializer.toJson<String>(interestsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StudentProfileTableData copyWith({
    int? id,
    Value<String?> displayName = const Value.absent(),
    String? cefrLevel,
    String? interestsJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => StudentProfileTableData(
    id: id ?? this.id,
    displayName: displayName.present ? displayName.value : this.displayName,
    cefrLevel: cefrLevel ?? this.cefrLevel,
    interestsJson: interestsJson ?? this.interestsJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StudentProfileTableData copyWithCompanion(StudentProfileTableCompanion data) {
    return StudentProfileTableData(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      cefrLevel: data.cefrLevel.present ? data.cefrLevel.value : this.cefrLevel,
      interestsJson: data.interestsJson.present
          ? data.interestsJson.value
          : this.interestsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentProfileTableData(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('interestsJson: $interestsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    cefrLevel,
    interestsJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentProfileTableData &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.cefrLevel == this.cefrLevel &&
          other.interestsJson == this.interestsJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StudentProfileTableCompanion
    extends UpdateCompanion<StudentProfileTableData> {
  final Value<int> id;
  final Value<String?> displayName;
  final Value<String> cefrLevel;
  final Value<String> interestsJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const StudentProfileTableCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.interestsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StudentProfileTableCompanion.insert({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.interestsJson = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<StudentProfileTableData> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<String>? cefrLevel,
    Expression<String>? interestsJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (cefrLevel != null) 'cefr_level': cefrLevel,
      if (interestsJson != null) 'interests_json': interestsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StudentProfileTableCompanion copyWith({
    Value<int>? id,
    Value<String?>? displayName,
    Value<String>? cefrLevel,
    Value<String>? interestsJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return StudentProfileTableCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      interestsJson: interestsJson ?? this.interestsJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (cefrLevel.present) {
      map['cefr_level'] = Variable<String>(cefrLevel.value);
    }
    if (interestsJson.present) {
      map['interests_json'] = Variable<String>(interestsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentProfileTableCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('interestsJson: $interestsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ErrorPatternTableTable extends ErrorPatternTable
    with TableInfo<$ErrorPatternTableTable, ErrorPatternTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ErrorPatternTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _exampleWrongMeta = const VerificationMeta(
    'exampleWrong',
  );
  @override
  late final GeneratedColumn<String> exampleWrong = GeneratedColumn<String>(
    'example_wrong',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 80),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleRightMeta = const VerificationMeta(
    'exampleRight',
  );
  @override
  late final GeneratedColumn<String> exampleRight = GeneratedColumn<String>(
    'example_right',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 80),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    count,
    exampleWrong,
    exampleRight,
    lastSeenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'error_pattern_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ErrorPatternTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    if (data.containsKey('example_wrong')) {
      context.handle(
        _exampleWrongMeta,
        exampleWrong.isAcceptableOrUnknown(
          data['example_wrong']!,
          _exampleWrongMeta,
        ),
      );
    }
    if (data.containsKey('example_right')) {
      context.handle(
        _exampleRightMeta,
        exampleRight.isAcceptableOrUnknown(
          data['example_right']!,
          _exampleRightMeta,
        ),
      );
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {category},
  ];
  @override
  ErrorPatternTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ErrorPatternTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      exampleWrong: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_wrong'],
      ),
      exampleRight: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_right'],
      ),
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      )!,
    );
  }

  @override
  $ErrorPatternTableTable createAlias(String alias) {
    return $ErrorPatternTableTable(attachedDatabase, alias);
  }
}

class ErrorPatternTableData extends DataClass
    implements Insertable<ErrorPatternTableData> {
  final int id;

  /// One of [ErrorCategory] names, stored as text to keep Drift migrations
  /// resilient to future enum additions.
  final String category;
  final int count;

  /// Most recent wrong form (≤80 chars, sanitized before insert).
  final String? exampleWrong;

  /// Most recent correction (≤80 chars, sanitized before insert).
  final String? exampleRight;
  final DateTime lastSeenAt;
  const ErrorPatternTableData({
    required this.id,
    required this.category,
    required this.count,
    this.exampleWrong,
    this.exampleRight,
    required this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['count'] = Variable<int>(count);
    if (!nullToAbsent || exampleWrong != null) {
      map['example_wrong'] = Variable<String>(exampleWrong);
    }
    if (!nullToAbsent || exampleRight != null) {
      map['example_right'] = Variable<String>(exampleRight);
    }
    map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    return map;
  }

  ErrorPatternTableCompanion toCompanion(bool nullToAbsent) {
    return ErrorPatternTableCompanion(
      id: Value(id),
      category: Value(category),
      count: Value(count),
      exampleWrong: exampleWrong == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleWrong),
      exampleRight: exampleRight == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleRight),
      lastSeenAt: Value(lastSeenAt),
    );
  }

  factory ErrorPatternTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ErrorPatternTableData(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      count: serializer.fromJson<int>(json['count']),
      exampleWrong: serializer.fromJson<String?>(json['exampleWrong']),
      exampleRight: serializer.fromJson<String?>(json['exampleRight']),
      lastSeenAt: serializer.fromJson<DateTime>(json['lastSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'count': serializer.toJson<int>(count),
      'exampleWrong': serializer.toJson<String?>(exampleWrong),
      'exampleRight': serializer.toJson<String?>(exampleRight),
      'lastSeenAt': serializer.toJson<DateTime>(lastSeenAt),
    };
  }

  ErrorPatternTableData copyWith({
    int? id,
    String? category,
    int? count,
    Value<String?> exampleWrong = const Value.absent(),
    Value<String?> exampleRight = const Value.absent(),
    DateTime? lastSeenAt,
  }) => ErrorPatternTableData(
    id: id ?? this.id,
    category: category ?? this.category,
    count: count ?? this.count,
    exampleWrong: exampleWrong.present ? exampleWrong.value : this.exampleWrong,
    exampleRight: exampleRight.present ? exampleRight.value : this.exampleRight,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
  );
  ErrorPatternTableData copyWithCompanion(ErrorPatternTableCompanion data) {
    return ErrorPatternTableData(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      count: data.count.present ? data.count.value : this.count,
      exampleWrong: data.exampleWrong.present
          ? data.exampleWrong.value
          : this.exampleWrong,
      exampleRight: data.exampleRight.present
          ? data.exampleRight.value
          : this.exampleRight,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ErrorPatternTableData(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('count: $count, ')
          ..write('exampleWrong: $exampleWrong, ')
          ..write('exampleRight: $exampleRight, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, category, count, exampleWrong, exampleRight, lastSeenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ErrorPatternTableData &&
          other.id == this.id &&
          other.category == this.category &&
          other.count == this.count &&
          other.exampleWrong == this.exampleWrong &&
          other.exampleRight == this.exampleRight &&
          other.lastSeenAt == this.lastSeenAt);
}

class ErrorPatternTableCompanion
    extends UpdateCompanion<ErrorPatternTableData> {
  final Value<int> id;
  final Value<String> category;
  final Value<int> count;
  final Value<String?> exampleWrong;
  final Value<String?> exampleRight;
  final Value<DateTime> lastSeenAt;
  const ErrorPatternTableCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.count = const Value.absent(),
    this.exampleWrong = const Value.absent(),
    this.exampleRight = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
  });
  ErrorPatternTableCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    this.count = const Value.absent(),
    this.exampleWrong = const Value.absent(),
    this.exampleRight = const Value.absent(),
    required DateTime lastSeenAt,
  }) : category = Value(category),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<ErrorPatternTableData> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<int>? count,
    Expression<String>? exampleWrong,
    Expression<String>? exampleRight,
    Expression<DateTime>? lastSeenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (count != null) 'count': count,
      if (exampleWrong != null) 'example_wrong': exampleWrong,
      if (exampleRight != null) 'example_right': exampleRight,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
    });
  }

  ErrorPatternTableCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<int>? count,
    Value<String?>? exampleWrong,
    Value<String?>? exampleRight,
    Value<DateTime>? lastSeenAt,
  }) {
    return ErrorPatternTableCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      count: count ?? this.count,
      exampleWrong: exampleWrong ?? this.exampleWrong,
      exampleRight: exampleRight ?? this.exampleRight,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (exampleWrong.present) {
      map['example_wrong'] = Variable<String>(exampleWrong.value);
    }
    if (exampleRight.present) {
      map['example_right'] = Variable<String>(exampleRight.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ErrorPatternTableCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('count: $count, ')
          ..write('exampleWrong: $exampleWrong, ')
          ..write('exampleRight: $exampleRight, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }
}

class $SessionSummaryTableTable extends SessionSummaryTable
    with TableInfo<$SessionSummaryTableTable, SessionSummaryTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionSummaryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _missionIdMeta = const VerificationMeta(
    'missionId',
  );
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
    'mission_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topicKeywordsJsonMeta = const VerificationMeta(
    'topicKeywordsJson',
  );
  @override
  late final GeneratedColumn<String> topicKeywordsJson =
      GeneratedColumn<String>(
        'topic_keywords_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _turnCountMeta = const VerificationMeta(
    'turnCount',
  );
  @override
  late final GeneratedColumn<int> turnCount = GeneratedColumn<int>(
    'turn_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorCountTotalMeta = const VerificationMeta(
    'errorCountTotal',
  );
  @override
  late final GeneratedColumn<int> errorCountTotal = GeneratedColumn<int>(
    'error_count_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    endedAt,
    mode,
    missionId,
    topicKeywordsJson,
    turnCount,
    errorCountTotal,
    title,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_summary_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionSummaryTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(
        _missionIdMeta,
        missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta),
      );
    }
    if (data.containsKey('topic_keywords_json')) {
      context.handle(
        _topicKeywordsJsonMeta,
        topicKeywordsJson.isAcceptableOrUnknown(
          data['topic_keywords_json']!,
          _topicKeywordsJsonMeta,
        ),
      );
    }
    if (data.containsKey('turn_count')) {
      context.handle(
        _turnCountMeta,
        turnCount.isAcceptableOrUnknown(data['turn_count']!, _turnCountMeta),
      );
    }
    if (data.containsKey('error_count_total')) {
      context.handle(
        _errorCountTotalMeta,
        errorCountTotal.isAcceptableOrUnknown(
          data['error_count_total']!,
          _errorCountTotalMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionSummaryTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionSummaryTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      missionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mission_id'],
      ),
      topicKeywordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_keywords_json'],
      )!,
      turnCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}turn_count'],
      )!,
      errorCountTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}error_count_total'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
    );
  }

  @override
  $SessionSummaryTableTable createAlias(String alias) {
    return $SessionSummaryTableTable(attachedDatabase, alias);
  }
}

class SessionSummaryTableData extends DataClass
    implements Insertable<SessionSummaryTableData> {
  final int id;
  final DateTime startedAt;
  final DateTime? endedAt;

  /// One of [SessionMode] names: `freeChat`, `mission`, `scan`.
  final String mode;

  /// Mission id if [mode] = `mission`.
  final String? missionId;

  /// JSON-encoded ≤5 topic keywords extracted by [DeterministicSummarizer].
  final String topicKeywordsJson;
  final int turnCount;
  final int errorCountTotal;

  /// Human-readable chat title. Auto-generated from the first student message;
  /// editable by the user via the chat history drawer.
  final String? title;
  const SessionSummaryTableData({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.mode,
    this.missionId,
    required this.topicKeywordsJson,
    required this.turnCount,
    required this.errorCountTotal,
    this.title,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || missionId != null) {
      map['mission_id'] = Variable<String>(missionId);
    }
    map['topic_keywords_json'] = Variable<String>(topicKeywordsJson);
    map['turn_count'] = Variable<int>(turnCount);
    map['error_count_total'] = Variable<int>(errorCountTotal);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    return map;
  }

  SessionSummaryTableCompanion toCompanion(bool nullToAbsent) {
    return SessionSummaryTableCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      mode: Value(mode),
      missionId: missionId == null && nullToAbsent
          ? const Value.absent()
          : Value(missionId),
      topicKeywordsJson: Value(topicKeywordsJson),
      turnCount: Value(turnCount),
      errorCountTotal: Value(errorCountTotal),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
    );
  }

  factory SessionSummaryTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionSummaryTableData(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      mode: serializer.fromJson<String>(json['mode']),
      missionId: serializer.fromJson<String?>(json['missionId']),
      topicKeywordsJson: serializer.fromJson<String>(json['topicKeywordsJson']),
      turnCount: serializer.fromJson<int>(json['turnCount']),
      errorCountTotal: serializer.fromJson<int>(json['errorCountTotal']),
      title: serializer.fromJson<String?>(json['title']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'mode': serializer.toJson<String>(mode),
      'missionId': serializer.toJson<String?>(missionId),
      'topicKeywordsJson': serializer.toJson<String>(topicKeywordsJson),
      'turnCount': serializer.toJson<int>(turnCount),
      'errorCountTotal': serializer.toJson<int>(errorCountTotal),
      'title': serializer.toJson<String?>(title),
    };
  }

  SessionSummaryTableData copyWith({
    int? id,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    String? mode,
    Value<String?> missionId = const Value.absent(),
    String? topicKeywordsJson,
    int? turnCount,
    int? errorCountTotal,
    Value<String?> title = const Value.absent(),
  }) => SessionSummaryTableData(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    mode: mode ?? this.mode,
    missionId: missionId.present ? missionId.value : this.missionId,
    topicKeywordsJson: topicKeywordsJson ?? this.topicKeywordsJson,
    turnCount: turnCount ?? this.turnCount,
    errorCountTotal: errorCountTotal ?? this.errorCountTotal,
    title: title.present ? title.value : this.title,
  );
  SessionSummaryTableData copyWithCompanion(SessionSummaryTableCompanion data) {
    return SessionSummaryTableData(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      mode: data.mode.present ? data.mode.value : this.mode,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      topicKeywordsJson: data.topicKeywordsJson.present
          ? data.topicKeywordsJson.value
          : this.topicKeywordsJson,
      turnCount: data.turnCount.present ? data.turnCount.value : this.turnCount,
      errorCountTotal: data.errorCountTotal.present
          ? data.errorCountTotal.value
          : this.errorCountTotal,
      title: data.title.present ? data.title.value : this.title,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionSummaryTableData(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode, ')
          ..write('missionId: $missionId, ')
          ..write('topicKeywordsJson: $topicKeywordsJson, ')
          ..write('turnCount: $turnCount, ')
          ..write('errorCountTotal: $errorCountTotal, ')
          ..write('title: $title')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    endedAt,
    mode,
    missionId,
    topicKeywordsJson,
    turnCount,
    errorCountTotal,
    title,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionSummaryTableData &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.mode == this.mode &&
          other.missionId == this.missionId &&
          other.topicKeywordsJson == this.topicKeywordsJson &&
          other.turnCount == this.turnCount &&
          other.errorCountTotal == this.errorCountTotal &&
          other.title == this.title);
}

class SessionSummaryTableCompanion
    extends UpdateCompanion<SessionSummaryTableData> {
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String> mode;
  final Value<String?> missionId;
  final Value<String> topicKeywordsJson;
  final Value<int> turnCount;
  final Value<int> errorCountTotal;
  final Value<String?> title;
  const SessionSummaryTableCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.mode = const Value.absent(),
    this.missionId = const Value.absent(),
    this.topicKeywordsJson = const Value.absent(),
    this.turnCount = const Value.absent(),
    this.errorCountTotal = const Value.absent(),
    this.title = const Value.absent(),
  });
  SessionSummaryTableCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required String mode,
    this.missionId = const Value.absent(),
    this.topicKeywordsJson = const Value.absent(),
    this.turnCount = const Value.absent(),
    this.errorCountTotal = const Value.absent(),
    this.title = const Value.absent(),
  }) : startedAt = Value(startedAt),
       mode = Value(mode);
  static Insertable<SessionSummaryTableData> custom({
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? mode,
    Expression<String>? missionId,
    Expression<String>? topicKeywordsJson,
    Expression<int>? turnCount,
    Expression<int>? errorCountTotal,
    Expression<String>? title,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (mode != null) 'mode': mode,
      if (missionId != null) 'mission_id': missionId,
      if (topicKeywordsJson != null) 'topic_keywords_json': topicKeywordsJson,
      if (turnCount != null) 'turn_count': turnCount,
      if (errorCountTotal != null) 'error_count_total': errorCountTotal,
      if (title != null) 'title': title,
    });
  }

  SessionSummaryTableCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String>? mode,
    Value<String?>? missionId,
    Value<String>? topicKeywordsJson,
    Value<int>? turnCount,
    Value<int>? errorCountTotal,
    Value<String?>? title,
  }) {
    return SessionSummaryTableCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      mode: mode ?? this.mode,
      missionId: missionId ?? this.missionId,
      topicKeywordsJson: topicKeywordsJson ?? this.topicKeywordsJson,
      turnCount: turnCount ?? this.turnCount,
      errorCountTotal: errorCountTotal ?? this.errorCountTotal,
      title: title ?? this.title,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (topicKeywordsJson.present) {
      map['topic_keywords_json'] = Variable<String>(topicKeywordsJson.value);
    }
    if (turnCount.present) {
      map['turn_count'] = Variable<int>(turnCount.value);
    }
    if (errorCountTotal.present) {
      map['error_count_total'] = Variable<int>(errorCountTotal.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionSummaryTableCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode, ')
          ..write('missionId: $missionId, ')
          ..write('topicKeywordsJson: $topicKeywordsJson, ')
          ..write('turnCount: $turnCount, ')
          ..write('errorCountTotal: $errorCountTotal, ')
          ..write('title: $title')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTableTable extends ChatMessagesTable
    with TableInfo<$ChatMessagesTableTable, ChatMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES session_summary_table(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFilteredMeta = const VerificationMeta(
    'isFiltered',
  );
  @override
  late final GeneratedColumn<bool> isFiltered = GeneratedColumn<bool>(
    'is_filtered',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_filtered" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    role,
    content,
    isFiltered,
    audioPath,
    imagePath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('is_filtered')) {
      context.handle(
        _isFilteredMeta,
        isFiltered.isAcceptableOrUnknown(data['is_filtered']!, _isFilteredMeta),
      );
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      isFiltered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_filtered'],
      )!,
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChatMessagesTableTable createAlias(String alias) {
    return $ChatMessagesTableTable(attachedDatabase, alias);
  }
}

class ChatMessageRow extends DataClass implements Insertable<ChatMessageRow> {
  final int id;

  /// FK to session_summary_table(id). Cascade-delete on session removal.
  final int sessionId;

  /// Message sender: 'student' or 'ai'.
  final String role;

  /// Full message content (student utterance or AI response).
  final String content;

  /// True if the AI response was partially content-filtered.
  final bool isFiltered;

  /// Path to the TTS audio file (AI messages only). Null until synthesis
  /// completes, or for student/system messages.
  final String? audioPath;

  /// Path to a captured image (student messages only). Null for text/voice
  /// messages.
  final String? imagePath;

  /// When the message was added to the conversation.
  final DateTime createdAt;
  const ChatMessageRow({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.isFiltered,
    this.audioPath,
    this.imagePath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['is_filtered'] = Variable<bool>(isFiltered);
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatMessagesTableCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesTableCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      role: Value(role),
      content: Value(content),
      isFiltered: Value(isFiltered),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      createdAt: Value(createdAt),
    );
  }

  factory ChatMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessageRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      isFiltered: serializer.fromJson<bool>(json['isFiltered']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'isFiltered': serializer.toJson<bool>(isFiltered),
      'audioPath': serializer.toJson<String?>(audioPath),
      'imagePath': serializer.toJson<String?>(imagePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatMessageRow copyWith({
    int? id,
    int? sessionId,
    String? role,
    String? content,
    bool? isFiltered,
    Value<String?> audioPath = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    DateTime? createdAt,
  }) => ChatMessageRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    role: role ?? this.role,
    content: content ?? this.content,
    isFiltered: isFiltered ?? this.isFiltered,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    createdAt: createdAt ?? this.createdAt,
  );
  ChatMessageRow copyWithCompanion(ChatMessagesTableCompanion data) {
    return ChatMessageRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      isFiltered: data.isFiltered.present
          ? data.isFiltered.value
          : this.isFiltered,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessageRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('isFiltered: $isFiltered, ')
          ..write('audioPath: $audioPath, ')
          ..write('imagePath: $imagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    role,
    content,
    isFiltered,
    audioPath,
    imagePath,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessageRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.role == this.role &&
          other.content == this.content &&
          other.isFiltered == this.isFiltered &&
          other.audioPath == this.audioPath &&
          other.imagePath == this.imagePath &&
          other.createdAt == this.createdAt);
}

class ChatMessagesTableCompanion extends UpdateCompanion<ChatMessageRow> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<String> role;
  final Value<String> content;
  final Value<bool> isFiltered;
  final Value<String?> audioPath;
  final Value<String?> imagePath;
  final Value<DateTime> createdAt;
  const ChatMessagesTableCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.isFiltered = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChatMessagesTableCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required String role,
    required String content,
    this.isFiltered = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.imagePath = const Value.absent(),
    required DateTime createdAt,
  }) : sessionId = Value(sessionId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<ChatMessageRow> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<bool>? isFiltered,
    Expression<String>? audioPath,
    Expression<String>? imagePath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (isFiltered != null) 'is_filtered': isFiltered,
      if (audioPath != null) 'audio_path': audioPath,
      if (imagePath != null) 'image_path': imagePath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChatMessagesTableCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<String>? role,
    Value<String>? content,
    Value<bool>? isFiltered,
    Value<String?>? audioPath,
    Value<String?>? imagePath,
    Value<DateTime>? createdAt,
  }) {
    return ChatMessagesTableCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      role: role ?? this.role,
      content: content ?? this.content,
      isFiltered: isFiltered ?? this.isFiltered,
      audioPath: audioPath ?? this.audioPath,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (isFiltered.present) {
      map['is_filtered'] = Variable<bool>(isFiltered.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesTableCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('isFiltered: $isFiltered, ')
          ..write('audioPath: $audioPath, ')
          ..write('imagePath: $imagePath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  _$AppDatabase.connect(DatabaseConnection c) : super.connect(c);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MissionProgressTableTable missionProgressTable =
      $MissionProgressTableTable(this);
  late final $VocabularyTableTable vocabularyTable = $VocabularyTableTable(
    this,
  );
  late final $ReviewScheduleTableTable reviewScheduleTable =
      $ReviewScheduleTableTable(this);
  late final $FarmStateTableTable farmStateTable = $FarmStateTableTable(this);
  late final $StreakTableTable streakTable = $StreakTableTable(this);
  late final $CoinTransactionTableTable coinTransactionTable =
      $CoinTransactionTableTable(this);
  late final $AchievementTableTable achievementTable = $AchievementTableTable(
    this,
  );
  late final $StudentProfileTableTable studentProfileTable =
      $StudentProfileTableTable(this);
  late final $ErrorPatternTableTable errorPatternTable =
      $ErrorPatternTableTable(this);
  late final $SessionSummaryTableTable sessionSummaryTable =
      $SessionSummaryTableTable(this);
  late final $ChatMessagesTableTable chatMessagesTable =
      $ChatMessagesTableTable(this);
  late final MissionProgressDao missionProgressDao = MissionProgressDao(
    this as AppDatabase,
  );
  late final VocabularyDao vocabularyDao = VocabularyDao(this as AppDatabase);
  late final ReviewScheduleDao reviewScheduleDao = ReviewScheduleDao(
    this as AppDatabase,
  );
  late final FarmStateDao farmStateDao = FarmStateDao(this as AppDatabase);
  late final StreakDao streakDao = StreakDao(this as AppDatabase);
  late final StudentProfileDao studentProfileDao = StudentProfileDao(
    this as AppDatabase,
  );
  late final ErrorPatternDao errorPatternDao = ErrorPatternDao(
    this as AppDatabase,
  );
  late final SessionSummaryDao sessionSummaryDao = SessionSummaryDao(
    this as AppDatabase,
  );
  late final ChatMessagesDao chatMessagesDao = ChatMessagesDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    missionProgressTable,
    vocabularyTable,
    reviewScheduleTable,
    farmStateTable,
    streakTable,
    coinTransactionTable,
    achievementTable,
    studentProfileTable,
    errorPatternTable,
    sessionSummaryTable,
    chatMessagesTable,
  ];
}

typedef $$MissionProgressTableTableCreateCompanionBuilder =
    MissionProgressTableCompanion Function({
      Value<int> id,
      required String missionId,
      required String unitId,
      Value<int> status,
      Value<int> starsEarned,
      Value<int> coinsEarned,
      Value<int> attemptsCount,
      Value<double> bestScore,
      Value<DateTime?> completedAt,
      Value<DateTime?> lastAttemptAt,
    });
typedef $$MissionProgressTableTableUpdateCompanionBuilder =
    MissionProgressTableCompanion Function({
      Value<int> id,
      Value<String> missionId,
      Value<String> unitId,
      Value<int> status,
      Value<int> starsEarned,
      Value<int> coinsEarned,
      Value<int> attemptsCount,
      Value<double> bestScore,
      Value<DateTime?> completedAt,
      Value<DateTime?> lastAttemptAt,
    });

class $$MissionProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $MissionProgressTableTable> {
  $$MissionProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coinsEarned => $composableBuilder(
    column: $table.coinsEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bestScore => $composableBuilder(
    column: $table.bestScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MissionProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MissionProgressTableTable> {
  $$MissionProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinsEarned => $composableBuilder(
    column: $table.coinsEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bestScore => $composableBuilder(
    column: $table.bestScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MissionProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MissionProgressTableTable> {
  $$MissionProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get starsEarned => $composableBuilder(
    column: $table.starsEarned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get coinsEarned => $composableBuilder(
    column: $table.coinsEarned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bestScore =>
      $composableBuilder(column: $table.bestScore, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );
}

class $$MissionProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MissionProgressTableTable,
          MissionProgressTableData,
          $$MissionProgressTableTableFilterComposer,
          $$MissionProgressTableTableOrderingComposer,
          $$MissionProgressTableTableAnnotationComposer,
          $$MissionProgressTableTableCreateCompanionBuilder,
          $$MissionProgressTableTableUpdateCompanionBuilder,
          (
            MissionProgressTableData,
            BaseReferences<
              _$AppDatabase,
              $MissionProgressTableTable,
              MissionProgressTableData
            >,
          ),
          MissionProgressTableData,
          PrefetchHooks Function()
        > {
  $$MissionProgressTableTableTableManager(
    _$AppDatabase db,
    $MissionProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissionProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MissionProgressTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MissionProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> missionId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<int> starsEarned = const Value.absent(),
                Value<int> coinsEarned = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
                Value<double> bestScore = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
              }) => MissionProgressTableCompanion(
                id: id,
                missionId: missionId,
                unitId: unitId,
                status: status,
                starsEarned: starsEarned,
                coinsEarned: coinsEarned,
                attemptsCount: attemptsCount,
                bestScore: bestScore,
                completedAt: completedAt,
                lastAttemptAt: lastAttemptAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String missionId,
                required String unitId,
                Value<int> status = const Value.absent(),
                Value<int> starsEarned = const Value.absent(),
                Value<int> coinsEarned = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
                Value<double> bestScore = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
              }) => MissionProgressTableCompanion.insert(
                id: id,
                missionId: missionId,
                unitId: unitId,
                status: status,
                starsEarned: starsEarned,
                coinsEarned: coinsEarned,
                attemptsCount: attemptsCount,
                bestScore: bestScore,
                completedAt: completedAt,
                lastAttemptAt: lastAttemptAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MissionProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MissionProgressTableTable,
      MissionProgressTableData,
      $$MissionProgressTableTableFilterComposer,
      $$MissionProgressTableTableOrderingComposer,
      $$MissionProgressTableTableAnnotationComposer,
      $$MissionProgressTableTableCreateCompanionBuilder,
      $$MissionProgressTableTableUpdateCompanionBuilder,
      (
        MissionProgressTableData,
        BaseReferences<
          _$AppDatabase,
          $MissionProgressTableTable,
          MissionProgressTableData
        >,
      ),
      MissionProgressTableData,
      PrefetchHooks Function()
    >;
typedef $$VocabularyTableTableCreateCompanionBuilder =
    VocabularyTableCompanion Function({
      Value<int> id,
      required String word,
      required String meaning,
      Value<String?> exampleSentence,
      Value<String?> phonetic,
      Value<String?> sourceMissionId,
      Value<int> sm2Repetitions,
      Value<double> sm2EaseFactor,
      Value<int> sm2IntervalDays,
      required DateTime nextReviewAt,
      Value<DateTime?> lastReviewedAt,
      required DateTime createdAt,
    });
typedef $$VocabularyTableTableUpdateCompanionBuilder =
    VocabularyTableCompanion Function({
      Value<int> id,
      Value<String> word,
      Value<String> meaning,
      Value<String?> exampleSentence,
      Value<String?> phonetic,
      Value<String?> sourceMissionId,
      Value<int> sm2Repetitions,
      Value<double> sm2EaseFactor,
      Value<int> sm2IntervalDays,
      Value<DateTime> nextReviewAt,
      Value<DateTime?> lastReviewedAt,
      Value<DateTime> createdAt,
    });

final class $$VocabularyTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VocabularyTableTable,
          VocabularyTableData
        > {
  $$VocabularyTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $ReviewScheduleTableTable,
    List<ReviewScheduleTableData>
  >
  _reviewScheduleTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reviewScheduleTable,
        aliasName: $_aliasNameGenerator(
          db.vocabularyTable.id,
          db.reviewScheduleTable.vocabularyId,
        ),
      );

  $$ReviewScheduleTableTableProcessedTableManager get reviewScheduleTableRefs {
    final manager = $$ReviewScheduleTableTableTableManager(
      $_db,
      $_db.reviewScheduleTable,
    ).filter((f) => f.vocabularyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reviewScheduleTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VocabularyTableTableFilterComposer
    extends Composer<_$AppDatabase, $VocabularyTableTable> {
  $$VocabularyTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleSentence => $composableBuilder(
    column: $table.exampleSentence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceMissionId => $composableBuilder(
    column: $table.sourceMissionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sm2Repetitions => $composableBuilder(
    column: $table.sm2Repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sm2EaseFactor => $composableBuilder(
    column: $table.sm2EaseFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sm2IntervalDays => $composableBuilder(
    column: $table.sm2IntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> reviewScheduleTableRefs(
    Expression<bool> Function($$ReviewScheduleTableTableFilterComposer f) f,
  ) {
    final $$ReviewScheduleTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewScheduleTable,
      getReferencedColumn: (t) => t.vocabularyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewScheduleTableTableFilterComposer(
            $db: $db,
            $table: $db.reviewScheduleTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VocabularyTableTableOrderingComposer
    extends Composer<_$AppDatabase, $VocabularyTableTable> {
  $$VocabularyTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleSentence => $composableBuilder(
    column: $table.exampleSentence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceMissionId => $composableBuilder(
    column: $table.sourceMissionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sm2Repetitions => $composableBuilder(
    column: $table.sm2Repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sm2EaseFactor => $composableBuilder(
    column: $table.sm2EaseFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sm2IntervalDays => $composableBuilder(
    column: $table.sm2IntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VocabularyTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $VocabularyTableTable> {
  $$VocabularyTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get exampleSentence => $composableBuilder(
    column: $table.exampleSentence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phonetic =>
      $composableBuilder(column: $table.phonetic, builder: (column) => column);

  GeneratedColumn<String> get sourceMissionId => $composableBuilder(
    column: $table.sourceMissionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sm2Repetitions => $composableBuilder(
    column: $table.sm2Repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sm2EaseFactor => $composableBuilder(
    column: $table.sm2EaseFactor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sm2IntervalDays => $composableBuilder(
    column: $table.sm2IntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> reviewScheduleTableRefs<T extends Object>(
    Expression<T> Function($$ReviewScheduleTableTableAnnotationComposer a) f,
  ) {
    final $$ReviewScheduleTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reviewScheduleTable,
          getReferencedColumn: (t) => t.vocabularyId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReviewScheduleTableTableAnnotationComposer(
                $db: $db,
                $table: $db.reviewScheduleTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VocabularyTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VocabularyTableTable,
          VocabularyTableData,
          $$VocabularyTableTableFilterComposer,
          $$VocabularyTableTableOrderingComposer,
          $$VocabularyTableTableAnnotationComposer,
          $$VocabularyTableTableCreateCompanionBuilder,
          $$VocabularyTableTableUpdateCompanionBuilder,
          (VocabularyTableData, $$VocabularyTableTableReferences),
          VocabularyTableData,
          PrefetchHooks Function({bool reviewScheduleTableRefs})
        > {
  $$VocabularyTableTableTableManager(
    _$AppDatabase db,
    $VocabularyTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VocabularyTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VocabularyTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VocabularyTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String?> exampleSentence = const Value.absent(),
                Value<String?> phonetic = const Value.absent(),
                Value<String?> sourceMissionId = const Value.absent(),
                Value<int> sm2Repetitions = const Value.absent(),
                Value<double> sm2EaseFactor = const Value.absent(),
                Value<int> sm2IntervalDays = const Value.absent(),
                Value<DateTime> nextReviewAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => VocabularyTableCompanion(
                id: id,
                word: word,
                meaning: meaning,
                exampleSentence: exampleSentence,
                phonetic: phonetic,
                sourceMissionId: sourceMissionId,
                sm2Repetitions: sm2Repetitions,
                sm2EaseFactor: sm2EaseFactor,
                sm2IntervalDays: sm2IntervalDays,
                nextReviewAt: nextReviewAt,
                lastReviewedAt: lastReviewedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String word,
                required String meaning,
                Value<String?> exampleSentence = const Value.absent(),
                Value<String?> phonetic = const Value.absent(),
                Value<String?> sourceMissionId = const Value.absent(),
                Value<int> sm2Repetitions = const Value.absent(),
                Value<double> sm2EaseFactor = const Value.absent(),
                Value<int> sm2IntervalDays = const Value.absent(),
                required DateTime nextReviewAt,
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                required DateTime createdAt,
              }) => VocabularyTableCompanion.insert(
                id: id,
                word: word,
                meaning: meaning,
                exampleSentence: exampleSentence,
                phonetic: phonetic,
                sourceMissionId: sourceMissionId,
                sm2Repetitions: sm2Repetitions,
                sm2EaseFactor: sm2EaseFactor,
                sm2IntervalDays: sm2IntervalDays,
                nextReviewAt: nextReviewAt,
                lastReviewedAt: lastReviewedAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$VocabularyTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reviewScheduleTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (reviewScheduleTableRefs) db.reviewScheduleTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reviewScheduleTableRefs)
                    await $_getPrefetchedData<
                      VocabularyTableData,
                      $VocabularyTableTable,
                      ReviewScheduleTableData
                    >(
                      currentTable: table,
                      referencedTable: $$VocabularyTableTableReferences
                          ._reviewScheduleTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$VocabularyTableTableReferences(
                            db,
                            table,
                            p0,
                          ).reviewScheduleTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.vocabularyId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$VocabularyTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VocabularyTableTable,
      VocabularyTableData,
      $$VocabularyTableTableFilterComposer,
      $$VocabularyTableTableOrderingComposer,
      $$VocabularyTableTableAnnotationComposer,
      $$VocabularyTableTableCreateCompanionBuilder,
      $$VocabularyTableTableUpdateCompanionBuilder,
      (VocabularyTableData, $$VocabularyTableTableReferences),
      VocabularyTableData,
      PrefetchHooks Function({bool reviewScheduleTableRefs})
    >;
typedef $$ReviewScheduleTableTableCreateCompanionBuilder =
    ReviewScheduleTableCompanion Function({
      Value<int> id,
      required int vocabularyId,
      required DateTime scheduledAt,
      Value<int?> quality,
      Value<bool> completed,
      Value<DateTime?> completedAt,
    });
typedef $$ReviewScheduleTableTableUpdateCompanionBuilder =
    ReviewScheduleTableCompanion Function({
      Value<int> id,
      Value<int> vocabularyId,
      Value<DateTime> scheduledAt,
      Value<int?> quality,
      Value<bool> completed,
      Value<DateTime?> completedAt,
    });

final class $$ReviewScheduleTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReviewScheduleTableTable,
          ReviewScheduleTableData
        > {
  $$ReviewScheduleTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VocabularyTableTable _vocabularyIdTable(_$AppDatabase db) =>
      db.vocabularyTable.createAlias(
        $_aliasNameGenerator(
          db.reviewScheduleTable.vocabularyId,
          db.vocabularyTable.id,
        ),
      );

  $$VocabularyTableTableProcessedTableManager get vocabularyId {
    final $_column = $_itemColumn<int>('vocabulary_id')!;

    final manager = $$VocabularyTableTableTableManager(
      $_db,
      $_db.vocabularyTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vocabularyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewScheduleTableTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewScheduleTableTable> {
  $$ReviewScheduleTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VocabularyTableTableFilterComposer get vocabularyId {
    final $$VocabularyTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vocabularyId,
      referencedTable: $db.vocabularyTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VocabularyTableTableFilterComposer(
            $db: $db,
            $table: $db.vocabularyTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewScheduleTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewScheduleTableTable> {
  $$ReviewScheduleTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VocabularyTableTableOrderingComposer get vocabularyId {
    final $$VocabularyTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vocabularyId,
      referencedTable: $db.vocabularyTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VocabularyTableTableOrderingComposer(
            $db: $db,
            $table: $db.vocabularyTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewScheduleTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewScheduleTableTable> {
  $$ReviewScheduleTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$VocabularyTableTableAnnotationComposer get vocabularyId {
    final $$VocabularyTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vocabularyId,
      referencedTable: $db.vocabularyTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VocabularyTableTableAnnotationComposer(
            $db: $db,
            $table: $db.vocabularyTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewScheduleTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewScheduleTableTable,
          ReviewScheduleTableData,
          $$ReviewScheduleTableTableFilterComposer,
          $$ReviewScheduleTableTableOrderingComposer,
          $$ReviewScheduleTableTableAnnotationComposer,
          $$ReviewScheduleTableTableCreateCompanionBuilder,
          $$ReviewScheduleTableTableUpdateCompanionBuilder,
          (ReviewScheduleTableData, $$ReviewScheduleTableTableReferences),
          ReviewScheduleTableData,
          PrefetchHooks Function({bool vocabularyId})
        > {
  $$ReviewScheduleTableTableTableManager(
    _$AppDatabase db,
    $ReviewScheduleTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewScheduleTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewScheduleTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReviewScheduleTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vocabularyId = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<int?> quality = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => ReviewScheduleTableCompanion(
                id: id,
                vocabularyId: vocabularyId,
                scheduledAt: scheduledAt,
                quality: quality,
                completed: completed,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vocabularyId,
                required DateTime scheduledAt,
                Value<int?> quality = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => ReviewScheduleTableCompanion.insert(
                id: id,
                vocabularyId: vocabularyId,
                scheduledAt: scheduledAt,
                quality: quality,
                completed: completed,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReviewScheduleTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vocabularyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vocabularyId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vocabularyId,
                                referencedTable:
                                    $$ReviewScheduleTableTableReferences
                                        ._vocabularyIdTable(db),
                                referencedColumn:
                                    $$ReviewScheduleTableTableReferences
                                        ._vocabularyIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewScheduleTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewScheduleTableTable,
      ReviewScheduleTableData,
      $$ReviewScheduleTableTableFilterComposer,
      $$ReviewScheduleTableTableOrderingComposer,
      $$ReviewScheduleTableTableAnnotationComposer,
      $$ReviewScheduleTableTableCreateCompanionBuilder,
      $$ReviewScheduleTableTableUpdateCompanionBuilder,
      (ReviewScheduleTableData, $$ReviewScheduleTableTableReferences),
      ReviewScheduleTableData,
      PrefetchHooks Function({bool vocabularyId})
    >;
typedef $$FarmStateTableTableCreateCompanionBuilder =
    FarmStateTableCompanion Function({
      Value<int> id,
      Value<int> totalCoins,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<int> totalMissionsCompleted,
      Value<int> totalWordsLearned,
      Value<int> farmLevel,
      Value<String> unlockedItems,
      Value<DateTime?> lastActiveDate,
    });
typedef $$FarmStateTableTableUpdateCompanionBuilder =
    FarmStateTableCompanion Function({
      Value<int> id,
      Value<int> totalCoins,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<int> totalMissionsCompleted,
      Value<int> totalWordsLearned,
      Value<int> farmLevel,
      Value<String> unlockedItems,
      Value<DateTime?> lastActiveDate,
    });

class $$FarmStateTableTableFilterComposer
    extends Composer<_$AppDatabase, $FarmStateTableTable> {
  $$FarmStateTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCoins => $composableBuilder(
    column: $table.totalCoins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMissionsCompleted => $composableBuilder(
    column: $table.totalMissionsCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalWordsLearned => $composableBuilder(
    column: $table.totalWordsLearned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get farmLevel => $composableBuilder(
    column: $table.farmLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unlockedItems => $composableBuilder(
    column: $table.unlockedItems,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FarmStateTableTableOrderingComposer
    extends Composer<_$AppDatabase, $FarmStateTableTable> {
  $$FarmStateTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCoins => $composableBuilder(
    column: $table.totalCoins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMissionsCompleted => $composableBuilder(
    column: $table.totalMissionsCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalWordsLearned => $composableBuilder(
    column: $table.totalWordsLearned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get farmLevel => $composableBuilder(
    column: $table.farmLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unlockedItems => $composableBuilder(
    column: $table.unlockedItems,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FarmStateTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $FarmStateTableTable> {
  $$FarmStateTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get totalCoins => $composableBuilder(
    column: $table.totalCoins,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalMissionsCompleted => $composableBuilder(
    column: $table.totalMissionsCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalWordsLearned => $composableBuilder(
    column: $table.totalWordsLearned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get farmLevel =>
      $composableBuilder(column: $table.farmLevel, builder: (column) => column);

  GeneratedColumn<String> get unlockedItems => $composableBuilder(
    column: $table.unlockedItems,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => column,
  );
}

class $$FarmStateTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FarmStateTableTable,
          FarmStateTableData,
          $$FarmStateTableTableFilterComposer,
          $$FarmStateTableTableOrderingComposer,
          $$FarmStateTableTableAnnotationComposer,
          $$FarmStateTableTableCreateCompanionBuilder,
          $$FarmStateTableTableUpdateCompanionBuilder,
          (
            FarmStateTableData,
            BaseReferences<
              _$AppDatabase,
              $FarmStateTableTable,
              FarmStateTableData
            >,
          ),
          FarmStateTableData,
          PrefetchHooks Function()
        > {
  $$FarmStateTableTableTableManager(
    _$AppDatabase db,
    $FarmStateTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FarmStateTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FarmStateTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FarmStateTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> totalCoins = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<int> totalMissionsCompleted = const Value.absent(),
                Value<int> totalWordsLearned = const Value.absent(),
                Value<int> farmLevel = const Value.absent(),
                Value<String> unlockedItems = const Value.absent(),
                Value<DateTime?> lastActiveDate = const Value.absent(),
              }) => FarmStateTableCompanion(
                id: id,
                totalCoins: totalCoins,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                totalMissionsCompleted: totalMissionsCompleted,
                totalWordsLearned: totalWordsLearned,
                farmLevel: farmLevel,
                unlockedItems: unlockedItems,
                lastActiveDate: lastActiveDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> totalCoins = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<int> totalMissionsCompleted = const Value.absent(),
                Value<int> totalWordsLearned = const Value.absent(),
                Value<int> farmLevel = const Value.absent(),
                Value<String> unlockedItems = const Value.absent(),
                Value<DateTime?> lastActiveDate = const Value.absent(),
              }) => FarmStateTableCompanion.insert(
                id: id,
                totalCoins: totalCoins,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                totalMissionsCompleted: totalMissionsCompleted,
                totalWordsLearned: totalWordsLearned,
                farmLevel: farmLevel,
                unlockedItems: unlockedItems,
                lastActiveDate: lastActiveDate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FarmStateTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FarmStateTableTable,
      FarmStateTableData,
      $$FarmStateTableTableFilterComposer,
      $$FarmStateTableTableOrderingComposer,
      $$FarmStateTableTableAnnotationComposer,
      $$FarmStateTableTableCreateCompanionBuilder,
      $$FarmStateTableTableUpdateCompanionBuilder,
      (
        FarmStateTableData,
        BaseReferences<_$AppDatabase, $FarmStateTableTable, FarmStateTableData>,
      ),
      FarmStateTableData,
      PrefetchHooks Function()
    >;
typedef $$StreakTableTableCreateCompanionBuilder =
    StreakTableCompanion Function({
      Value<int> id,
      required DateTime activeDate,
      Value<int> sessionsCount,
      Value<int> minutesLearned,
      Value<int> wordsReviewed,
      Value<int> missionsCompleted,
    });
typedef $$StreakTableTableUpdateCompanionBuilder =
    StreakTableCompanion Function({
      Value<int> id,
      Value<DateTime> activeDate,
      Value<int> sessionsCount,
      Value<int> minutesLearned,
      Value<int> wordsReviewed,
      Value<int> missionsCompleted,
    });

class $$StreakTableTableFilterComposer
    extends Composer<_$AppDatabase, $StreakTableTable> {
  $$StreakTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activeDate => $composableBuilder(
    column: $table.activeDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionsCount => $composableBuilder(
    column: $table.sessionsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutesLearned => $composableBuilder(
    column: $table.minutesLearned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordsReviewed => $composableBuilder(
    column: $table.wordsReviewed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get missionsCompleted => $composableBuilder(
    column: $table.missionsCompleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StreakTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StreakTableTable> {
  $$StreakTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activeDate => $composableBuilder(
    column: $table.activeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionsCount => $composableBuilder(
    column: $table.sessionsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutesLearned => $composableBuilder(
    column: $table.minutesLearned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordsReviewed => $composableBuilder(
    column: $table.wordsReviewed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get missionsCompleted => $composableBuilder(
    column: $table.missionsCompleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StreakTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StreakTableTable> {
  $$StreakTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get activeDate => $composableBuilder(
    column: $table.activeDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionsCount => $composableBuilder(
    column: $table.sessionsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutesLearned => $composableBuilder(
    column: $table.minutesLearned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordsReviewed => $composableBuilder(
    column: $table.wordsReviewed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get missionsCompleted => $composableBuilder(
    column: $table.missionsCompleted,
    builder: (column) => column,
  );
}

class $$StreakTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StreakTableTable,
          StreakTableData,
          $$StreakTableTableFilterComposer,
          $$StreakTableTableOrderingComposer,
          $$StreakTableTableAnnotationComposer,
          $$StreakTableTableCreateCompanionBuilder,
          $$StreakTableTableUpdateCompanionBuilder,
          (
            StreakTableData,
            BaseReferences<_$AppDatabase, $StreakTableTable, StreakTableData>,
          ),
          StreakTableData,
          PrefetchHooks Function()
        > {
  $$StreakTableTableTableManager(_$AppDatabase db, $StreakTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreakTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreakTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreakTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> activeDate = const Value.absent(),
                Value<int> sessionsCount = const Value.absent(),
                Value<int> minutesLearned = const Value.absent(),
                Value<int> wordsReviewed = const Value.absent(),
                Value<int> missionsCompleted = const Value.absent(),
              }) => StreakTableCompanion(
                id: id,
                activeDate: activeDate,
                sessionsCount: sessionsCount,
                minutesLearned: minutesLearned,
                wordsReviewed: wordsReviewed,
                missionsCompleted: missionsCompleted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime activeDate,
                Value<int> sessionsCount = const Value.absent(),
                Value<int> minutesLearned = const Value.absent(),
                Value<int> wordsReviewed = const Value.absent(),
                Value<int> missionsCompleted = const Value.absent(),
              }) => StreakTableCompanion.insert(
                id: id,
                activeDate: activeDate,
                sessionsCount: sessionsCount,
                minutesLearned: minutesLearned,
                wordsReviewed: wordsReviewed,
                missionsCompleted: missionsCompleted,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StreakTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StreakTableTable,
      StreakTableData,
      $$StreakTableTableFilterComposer,
      $$StreakTableTableOrderingComposer,
      $$StreakTableTableAnnotationComposer,
      $$StreakTableTableCreateCompanionBuilder,
      $$StreakTableTableUpdateCompanionBuilder,
      (
        StreakTableData,
        BaseReferences<_$AppDatabase, $StreakTableTable, StreakTableData>,
      ),
      StreakTableData,
      PrefetchHooks Function()
    >;
typedef $$CoinTransactionTableTableCreateCompanionBuilder =
    CoinTransactionTableCompanion Function({
      Value<int> id,
      required int amount,
      required String reason,
      Value<String?> referenceId,
      required DateTime createdAt,
    });
typedef $$CoinTransactionTableTableUpdateCompanionBuilder =
    CoinTransactionTableCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<String> reason,
      Value<String?> referenceId,
      Value<DateTime> createdAt,
    });

class $$CoinTransactionTableTableFilterComposer
    extends Composer<_$AppDatabase, $CoinTransactionTableTable> {
  $$CoinTransactionTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CoinTransactionTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CoinTransactionTableTable> {
  $$CoinTransactionTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CoinTransactionTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoinTransactionTableTable> {
  $$CoinTransactionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CoinTransactionTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoinTransactionTableTable,
          CoinTransactionTableData,
          $$CoinTransactionTableTableFilterComposer,
          $$CoinTransactionTableTableOrderingComposer,
          $$CoinTransactionTableTableAnnotationComposer,
          $$CoinTransactionTableTableCreateCompanionBuilder,
          $$CoinTransactionTableTableUpdateCompanionBuilder,
          (
            CoinTransactionTableData,
            BaseReferences<
              _$AppDatabase,
              $CoinTransactionTableTable,
              CoinTransactionTableData
            >,
          ),
          CoinTransactionTableData,
          PrefetchHooks Function()
        > {
  $$CoinTransactionTableTableTableManager(
    _$AppDatabase db,
    $CoinTransactionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoinTransactionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoinTransactionTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CoinTransactionTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CoinTransactionTableCompanion(
                id: id,
                amount: amount,
                reason: reason,
                referenceId: referenceId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required String reason,
                Value<String?> referenceId = const Value.absent(),
                required DateTime createdAt,
              }) => CoinTransactionTableCompanion.insert(
                id: id,
                amount: amount,
                reason: reason,
                referenceId: referenceId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CoinTransactionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoinTransactionTableTable,
      CoinTransactionTableData,
      $$CoinTransactionTableTableFilterComposer,
      $$CoinTransactionTableTableOrderingComposer,
      $$CoinTransactionTableTableAnnotationComposer,
      $$CoinTransactionTableTableCreateCompanionBuilder,
      $$CoinTransactionTableTableUpdateCompanionBuilder,
      (
        CoinTransactionTableData,
        BaseReferences<
          _$AppDatabase,
          $CoinTransactionTableTable,
          CoinTransactionTableData
        >,
      ),
      CoinTransactionTableData,
      PrefetchHooks Function()
    >;
typedef $$AchievementTableTableCreateCompanionBuilder =
    AchievementTableCompanion Function({
      Value<int> id,
      required String achievementId,
      Value<bool> unlocked,
      Value<int> progress,
      required int target,
      Value<DateTime?> unlockedAt,
    });
typedef $$AchievementTableTableUpdateCompanionBuilder =
    AchievementTableCompanion Function({
      Value<int> id,
      Value<String> achievementId,
      Value<bool> unlocked,
      Value<int> progress,
      Value<int> target,
      Value<DateTime?> unlockedAt,
    });

class $$AchievementTableTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementTableTable> {
  $$AchievementTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unlocked => $composableBuilder(
    column: $table.unlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementTableTable> {
  $$AchievementTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unlocked => $composableBuilder(
    column: $table.unlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementTableTable> {
  $$AchievementTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unlocked =>
      $composableBuilder(column: $table.unlocked, builder: (column) => column);

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );
}

class $$AchievementTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementTableTable,
          AchievementTableData,
          $$AchievementTableTableFilterComposer,
          $$AchievementTableTableOrderingComposer,
          $$AchievementTableTableAnnotationComposer,
          $$AchievementTableTableCreateCompanionBuilder,
          $$AchievementTableTableUpdateCompanionBuilder,
          (
            AchievementTableData,
            BaseReferences<
              _$AppDatabase,
              $AchievementTableTable,
              AchievementTableData
            >,
          ),
          AchievementTableData,
          PrefetchHooks Function()
        > {
  $$AchievementTableTableTableManager(
    _$AppDatabase db,
    $AchievementTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> achievementId = const Value.absent(),
                Value<bool> unlocked = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<DateTime?> unlockedAt = const Value.absent(),
              }) => AchievementTableCompanion(
                id: id,
                achievementId: achievementId,
                unlocked: unlocked,
                progress: progress,
                target: target,
                unlockedAt: unlockedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String achievementId,
                Value<bool> unlocked = const Value.absent(),
                Value<int> progress = const Value.absent(),
                required int target,
                Value<DateTime?> unlockedAt = const Value.absent(),
              }) => AchievementTableCompanion.insert(
                id: id,
                achievementId: achievementId,
                unlocked: unlocked,
                progress: progress,
                target: target,
                unlockedAt: unlockedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementTableTable,
      AchievementTableData,
      $$AchievementTableTableFilterComposer,
      $$AchievementTableTableOrderingComposer,
      $$AchievementTableTableAnnotationComposer,
      $$AchievementTableTableCreateCompanionBuilder,
      $$AchievementTableTableUpdateCompanionBuilder,
      (
        AchievementTableData,
        BaseReferences<
          _$AppDatabase,
          $AchievementTableTable,
          AchievementTableData
        >,
      ),
      AchievementTableData,
      PrefetchHooks Function()
    >;
typedef $$StudentProfileTableTableCreateCompanionBuilder =
    StudentProfileTableCompanion Function({
      Value<int> id,
      Value<String?> displayName,
      Value<String> cefrLevel,
      Value<String> interestsJson,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$StudentProfileTableTableUpdateCompanionBuilder =
    StudentProfileTableCompanion Function({
      Value<int> id,
      Value<String?> displayName,
      Value<String> cefrLevel,
      Value<String> interestsJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$StudentProfileTableTableFilterComposer
    extends Composer<_$AppDatabase, $StudentProfileTableTable> {
  $$StudentProfileTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get interestsJson => $composableBuilder(
    column: $table.interestsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudentProfileTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentProfileTableTable> {
  $$StudentProfileTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interestsJson => $composableBuilder(
    column: $table.interestsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudentProfileTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentProfileTableTable> {
  $$StudentProfileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cefrLevel =>
      $composableBuilder(column: $table.cefrLevel, builder: (column) => column);

  GeneratedColumn<String> get interestsJson => $composableBuilder(
    column: $table.interestsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StudentProfileTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentProfileTableTable,
          StudentProfileTableData,
          $$StudentProfileTableTableFilterComposer,
          $$StudentProfileTableTableOrderingComposer,
          $$StudentProfileTableTableAnnotationComposer,
          $$StudentProfileTableTableCreateCompanionBuilder,
          $$StudentProfileTableTableUpdateCompanionBuilder,
          (
            StudentProfileTableData,
            BaseReferences<
              _$AppDatabase,
              $StudentProfileTableTable,
              StudentProfileTableData
            >,
          ),
          StudentProfileTableData,
          PrefetchHooks Function()
        > {
  $$StudentProfileTableTableTableManager(
    _$AppDatabase db,
    $StudentProfileTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentProfileTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentProfileTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StudentProfileTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> cefrLevel = const Value.absent(),
                Value<String> interestsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StudentProfileTableCompanion(
                id: id,
                displayName: displayName,
                cefrLevel: cefrLevel,
                interestsJson: interestsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> cefrLevel = const Value.absent(),
                Value<String> interestsJson = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => StudentProfileTableCompanion.insert(
                id: id,
                displayName: displayName,
                cefrLevel: cefrLevel,
                interestsJson: interestsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudentProfileTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentProfileTableTable,
      StudentProfileTableData,
      $$StudentProfileTableTableFilterComposer,
      $$StudentProfileTableTableOrderingComposer,
      $$StudentProfileTableTableAnnotationComposer,
      $$StudentProfileTableTableCreateCompanionBuilder,
      $$StudentProfileTableTableUpdateCompanionBuilder,
      (
        StudentProfileTableData,
        BaseReferences<
          _$AppDatabase,
          $StudentProfileTableTable,
          StudentProfileTableData
        >,
      ),
      StudentProfileTableData,
      PrefetchHooks Function()
    >;
typedef $$ErrorPatternTableTableCreateCompanionBuilder =
    ErrorPatternTableCompanion Function({
      Value<int> id,
      required String category,
      Value<int> count,
      Value<String?> exampleWrong,
      Value<String?> exampleRight,
      required DateTime lastSeenAt,
    });
typedef $$ErrorPatternTableTableUpdateCompanionBuilder =
    ErrorPatternTableCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<int> count,
      Value<String?> exampleWrong,
      Value<String?> exampleRight,
      Value<DateTime> lastSeenAt,
    });

class $$ErrorPatternTableTableFilterComposer
    extends Composer<_$AppDatabase, $ErrorPatternTableTable> {
  $$ErrorPatternTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleWrong => $composableBuilder(
    column: $table.exampleWrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleRight => $composableBuilder(
    column: $table.exampleRight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ErrorPatternTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ErrorPatternTableTable> {
  $$ErrorPatternTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleWrong => $composableBuilder(
    column: $table.exampleWrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleRight => $composableBuilder(
    column: $table.exampleRight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ErrorPatternTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ErrorPatternTableTable> {
  $$ErrorPatternTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<String> get exampleWrong => $composableBuilder(
    column: $table.exampleWrong,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleRight => $composableBuilder(
    column: $table.exampleRight,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );
}

class $$ErrorPatternTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ErrorPatternTableTable,
          ErrorPatternTableData,
          $$ErrorPatternTableTableFilterComposer,
          $$ErrorPatternTableTableOrderingComposer,
          $$ErrorPatternTableTableAnnotationComposer,
          $$ErrorPatternTableTableCreateCompanionBuilder,
          $$ErrorPatternTableTableUpdateCompanionBuilder,
          (
            ErrorPatternTableData,
            BaseReferences<
              _$AppDatabase,
              $ErrorPatternTableTable,
              ErrorPatternTableData
            >,
          ),
          ErrorPatternTableData,
          PrefetchHooks Function()
        > {
  $$ErrorPatternTableTableTableManager(
    _$AppDatabase db,
    $ErrorPatternTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ErrorPatternTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ErrorPatternTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ErrorPatternTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<String?> exampleWrong = const Value.absent(),
                Value<String?> exampleRight = const Value.absent(),
                Value<DateTime> lastSeenAt = const Value.absent(),
              }) => ErrorPatternTableCompanion(
                id: id,
                category: category,
                count: count,
                exampleWrong: exampleWrong,
                exampleRight: exampleRight,
                lastSeenAt: lastSeenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                Value<int> count = const Value.absent(),
                Value<String?> exampleWrong = const Value.absent(),
                Value<String?> exampleRight = const Value.absent(),
                required DateTime lastSeenAt,
              }) => ErrorPatternTableCompanion.insert(
                id: id,
                category: category,
                count: count,
                exampleWrong: exampleWrong,
                exampleRight: exampleRight,
                lastSeenAt: lastSeenAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ErrorPatternTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ErrorPatternTableTable,
      ErrorPatternTableData,
      $$ErrorPatternTableTableFilterComposer,
      $$ErrorPatternTableTableOrderingComposer,
      $$ErrorPatternTableTableAnnotationComposer,
      $$ErrorPatternTableTableCreateCompanionBuilder,
      $$ErrorPatternTableTableUpdateCompanionBuilder,
      (
        ErrorPatternTableData,
        BaseReferences<
          _$AppDatabase,
          $ErrorPatternTableTable,
          ErrorPatternTableData
        >,
      ),
      ErrorPatternTableData,
      PrefetchHooks Function()
    >;
typedef $$SessionSummaryTableTableCreateCompanionBuilder =
    SessionSummaryTableCompanion Function({
      Value<int> id,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      required String mode,
      Value<String?> missionId,
      Value<String> topicKeywordsJson,
      Value<int> turnCount,
      Value<int> errorCountTotal,
      Value<String?> title,
    });
typedef $$SessionSummaryTableTableUpdateCompanionBuilder =
    SessionSummaryTableCompanion Function({
      Value<int> id,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<String> mode,
      Value<String?> missionId,
      Value<String> topicKeywordsJson,
      Value<int> turnCount,
      Value<int> errorCountTotal,
      Value<String?> title,
    });

class $$SessionSummaryTableTableFilterComposer
    extends Composer<_$AppDatabase, $SessionSummaryTableTable> {
  $$SessionSummaryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicKeywordsJson => $composableBuilder(
    column: $table.topicKeywordsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get turnCount => $composableBuilder(
    column: $table.turnCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errorCountTotal => $composableBuilder(
    column: $table.errorCountTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionSummaryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionSummaryTableTable> {
  $$SessionSummaryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicKeywordsJson => $composableBuilder(
    column: $table.topicKeywordsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get turnCount => $composableBuilder(
    column: $table.turnCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errorCountTotal => $composableBuilder(
    column: $table.errorCountTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionSummaryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionSummaryTableTable> {
  $$SessionSummaryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<String> get topicKeywordsJson => $composableBuilder(
    column: $table.topicKeywordsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get turnCount =>
      $composableBuilder(column: $table.turnCount, builder: (column) => column);

  GeneratedColumn<int> get errorCountTotal => $composableBuilder(
    column: $table.errorCountTotal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);
}

class $$SessionSummaryTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionSummaryTableTable,
          SessionSummaryTableData,
          $$SessionSummaryTableTableFilterComposer,
          $$SessionSummaryTableTableOrderingComposer,
          $$SessionSummaryTableTableAnnotationComposer,
          $$SessionSummaryTableTableCreateCompanionBuilder,
          $$SessionSummaryTableTableUpdateCompanionBuilder,
          (
            SessionSummaryTableData,
            BaseReferences<
              _$AppDatabase,
              $SessionSummaryTableTable,
              SessionSummaryTableData
            >,
          ),
          SessionSummaryTableData,
          PrefetchHooks Function()
        > {
  $$SessionSummaryTableTableTableManager(
    _$AppDatabase db,
    $SessionSummaryTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionSummaryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionSummaryTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SessionSummaryTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> missionId = const Value.absent(),
                Value<String> topicKeywordsJson = const Value.absent(),
                Value<int> turnCount = const Value.absent(),
                Value<int> errorCountTotal = const Value.absent(),
                Value<String?> title = const Value.absent(),
              }) => SessionSummaryTableCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
                missionId: missionId,
                topicKeywordsJson: topicKeywordsJson,
                turnCount: turnCount,
                errorCountTotal: errorCountTotal,
                title: title,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required String mode,
                Value<String?> missionId = const Value.absent(),
                Value<String> topicKeywordsJson = const Value.absent(),
                Value<int> turnCount = const Value.absent(),
                Value<int> errorCountTotal = const Value.absent(),
                Value<String?> title = const Value.absent(),
              }) => SessionSummaryTableCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
                missionId: missionId,
                topicKeywordsJson: topicKeywordsJson,
                turnCount: turnCount,
                errorCountTotal: errorCountTotal,
                title: title,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionSummaryTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionSummaryTableTable,
      SessionSummaryTableData,
      $$SessionSummaryTableTableFilterComposer,
      $$SessionSummaryTableTableOrderingComposer,
      $$SessionSummaryTableTableAnnotationComposer,
      $$SessionSummaryTableTableCreateCompanionBuilder,
      $$SessionSummaryTableTableUpdateCompanionBuilder,
      (
        SessionSummaryTableData,
        BaseReferences<
          _$AppDatabase,
          $SessionSummaryTableTable,
          SessionSummaryTableData
        >,
      ),
      SessionSummaryTableData,
      PrefetchHooks Function()
    >;
typedef $$ChatMessagesTableTableCreateCompanionBuilder =
    ChatMessagesTableCompanion Function({
      Value<int> id,
      required int sessionId,
      required String role,
      required String content,
      Value<bool> isFiltered,
      Value<String?> audioPath,
      Value<String?> imagePath,
      required DateTime createdAt,
    });
typedef $$ChatMessagesTableTableUpdateCompanionBuilder =
    ChatMessagesTableCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<String> role,
      Value<String> content,
      Value<bool> isFiltered,
      Value<String?> audioPath,
      Value<String?> imagePath,
      Value<DateTime> createdAt,
    });

class $$ChatMessagesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTableTable> {
  $$ChatMessagesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFiltered => $composableBuilder(
    column: $table.isFiltered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatMessagesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTableTable> {
  $$ChatMessagesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFiltered => $composableBuilder(
    column: $table.isFiltered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatMessagesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTableTable> {
  $$ChatMessagesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get isFiltered => $composableBuilder(
    column: $table.isFiltered,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChatMessagesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessagesTableTable,
          ChatMessageRow,
          $$ChatMessagesTableTableFilterComposer,
          $$ChatMessagesTableTableOrderingComposer,
          $$ChatMessagesTableTableAnnotationComposer,
          $$ChatMessagesTableTableCreateCompanionBuilder,
          $$ChatMessagesTableTableUpdateCompanionBuilder,
          (
            ChatMessageRow,
            BaseReferences<
              _$AppDatabase,
              $ChatMessagesTableTable,
              ChatMessageRow
            >,
          ),
          ChatMessageRow,
          PrefetchHooks Function()
        > {
  $$ChatMessagesTableTableTableManager(
    _$AppDatabase db,
    $ChatMessagesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> isFiltered = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatMessagesTableCompanion(
                id: id,
                sessionId: sessionId,
                role: role,
                content: content,
                isFiltered: isFiltered,
                audioPath: audioPath,
                imagePath: imagePath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required String role,
                required String content,
                Value<bool> isFiltered = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                required DateTime createdAt,
              }) => ChatMessagesTableCompanion.insert(
                id: id,
                sessionId: sessionId,
                role: role,
                content: content,
                isFiltered: isFiltered,
                audioPath: audioPath,
                imagePath: imagePath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatMessagesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessagesTableTable,
      ChatMessageRow,
      $$ChatMessagesTableTableFilterComposer,
      $$ChatMessagesTableTableOrderingComposer,
      $$ChatMessagesTableTableAnnotationComposer,
      $$ChatMessagesTableTableCreateCompanionBuilder,
      $$ChatMessagesTableTableUpdateCompanionBuilder,
      (
        ChatMessageRow,
        BaseReferences<_$AppDatabase, $ChatMessagesTableTable, ChatMessageRow>,
      ),
      ChatMessageRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MissionProgressTableTableTableManager get missionProgressTable =>
      $$MissionProgressTableTableTableManager(_db, _db.missionProgressTable);
  $$VocabularyTableTableTableManager get vocabularyTable =>
      $$VocabularyTableTableTableManager(_db, _db.vocabularyTable);
  $$ReviewScheduleTableTableTableManager get reviewScheduleTable =>
      $$ReviewScheduleTableTableTableManager(_db, _db.reviewScheduleTable);
  $$FarmStateTableTableTableManager get farmStateTable =>
      $$FarmStateTableTableTableManager(_db, _db.farmStateTable);
  $$StreakTableTableTableManager get streakTable =>
      $$StreakTableTableTableManager(_db, _db.streakTable);
  $$CoinTransactionTableTableTableManager get coinTransactionTable =>
      $$CoinTransactionTableTableTableManager(_db, _db.coinTransactionTable);
  $$AchievementTableTableTableManager get achievementTable =>
      $$AchievementTableTableTableManager(_db, _db.achievementTable);
  $$StudentProfileTableTableTableManager get studentProfileTable =>
      $$StudentProfileTableTableTableManager(_db, _db.studentProfileTable);
  $$ErrorPatternTableTableTableManager get errorPatternTable =>
      $$ErrorPatternTableTableTableManager(_db, _db.errorPatternTable);
  $$SessionSummaryTableTableTableManager get sessionSummaryTable =>
      $$SessionSummaryTableTableTableManager(_db, _db.sessionSummaryTable);
  $$ChatMessagesTableTableTableManager get chatMessagesTable =>
      $$ChatMessagesTableTableTableManager(_db, _db.chatMessagesTable);
}
