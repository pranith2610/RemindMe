// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserPreferencesTableTable extends UserPreferencesTable
    with TableInfo<$UserPreferencesTableTable, UserPreferencesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subtasksEnabledMeta =
      const VerificationMeta('subtasksEnabled');
  @override
  late final GeneratedColumn<bool> subtasksEnabled = GeneratedColumn<bool>(
      'subtasks_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("subtasks_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sleepModeEnabledMeta =
      const VerificationMeta('sleepModeEnabled');
  @override
  late final GeneratedColumn<bool> sleepModeEnabled = GeneratedColumn<bool>(
      'sleep_mode_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sleep_mode_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sleepStartTimeMeta =
      const VerificationMeta('sleepStartTime');
  @override
  late final GeneratedColumn<String> sleepStartTime = GeneratedColumn<String>(
      'sleep_start_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('22:30'));
  static const VerificationMeta _sleepEndTimeMeta =
      const VerificationMeta('sleepEndTime');
  @override
  late final GeneratedColumn<String> sleepEndTime = GeneratedColumn<String>(
      'sleep_end_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('07:00'));
  static const VerificationMeta _manualSleepActiveMeta =
      const VerificationMeta('manualSleepActive');
  @override
  late final GeneratedColumn<bool> manualSleepActive = GeneratedColumn<bool>(
      'manual_sleep_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("manual_sleep_active" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _timezoneMeta =
      const VerificationMeta('timezone');
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
      'timezone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('UTC'));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        userId,
        subtasksEnabled,
        sleepModeEnabled,
        sleepStartTime,
        sleepEndTime,
        manualSleepActive,
        timezone,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
      Insertable<UserPreferencesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('subtasks_enabled')) {
      context.handle(
          _subtasksEnabledMeta,
          subtasksEnabled.isAcceptableOrUnknown(
              data['subtasks_enabled']!, _subtasksEnabledMeta));
    }
    if (data.containsKey('sleep_mode_enabled')) {
      context.handle(
          _sleepModeEnabledMeta,
          sleepModeEnabled.isAcceptableOrUnknown(
              data['sleep_mode_enabled']!, _sleepModeEnabledMeta));
    }
    if (data.containsKey('sleep_start_time')) {
      context.handle(
          _sleepStartTimeMeta,
          sleepStartTime.isAcceptableOrUnknown(
              data['sleep_start_time']!, _sleepStartTimeMeta));
    }
    if (data.containsKey('sleep_end_time')) {
      context.handle(
          _sleepEndTimeMeta,
          sleepEndTime.isAcceptableOrUnknown(
              data['sleep_end_time']!, _sleepEndTimeMeta));
    }
    if (data.containsKey('manual_sleep_active')) {
      context.handle(
          _manualSleepActiveMeta,
          manualSleepActive.isAcceptableOrUnknown(
              data['manual_sleep_active']!, _manualSleepActiveMeta));
    }
    if (data.containsKey('timezone')) {
      context.handle(_timezoneMeta,
          timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserPreferencesTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreferencesTableData(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      subtasksEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}subtasks_enabled'])!,
      sleepModeEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}sleep_mode_enabled'])!,
      sleepStartTime: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}sleep_start_time'])!,
      sleepEndTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sleep_end_time'])!,
      manualSleepActive: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}manual_sleep_active'])!,
      timezone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}timezone'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserPreferencesTableTable createAlias(String alias) {
    return $UserPreferencesTableTable(attachedDatabase, alias);
  }
}

class UserPreferencesTableData extends DataClass
    implements Insertable<UserPreferencesTableData> {
  final String userId;
  final bool subtasksEnabled;
  final bool sleepModeEnabled;
  final String sleepStartTime;
  final String sleepEndTime;
  final bool manualSleepActive;
  final String timezone;
  final DateTime updatedAt;
  const UserPreferencesTableData(
      {required this.userId,
      required this.subtasksEnabled,
      required this.sleepModeEnabled,
      required this.sleepStartTime,
      required this.sleepEndTime,
      required this.manualSleepActive,
      required this.timezone,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['subtasks_enabled'] = Variable<bool>(subtasksEnabled);
    map['sleep_mode_enabled'] = Variable<bool>(sleepModeEnabled);
    map['sleep_start_time'] = Variable<String>(sleepStartTime);
    map['sleep_end_time'] = Variable<String>(sleepEndTime);
    map['manual_sleep_active'] = Variable<bool>(manualSleepActive);
    map['timezone'] = Variable<String>(timezone);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserPreferencesTableCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesTableCompanion(
      userId: Value(userId),
      subtasksEnabled: Value(subtasksEnabled),
      sleepModeEnabled: Value(sleepModeEnabled),
      sleepStartTime: Value(sleepStartTime),
      sleepEndTime: Value(sleepEndTime),
      manualSleepActive: Value(manualSleepActive),
      timezone: Value(timezone),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserPreferencesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreferencesTableData(
      userId: serializer.fromJson<String>(json['userId']),
      subtasksEnabled: serializer.fromJson<bool>(json['subtasksEnabled']),
      sleepModeEnabled: serializer.fromJson<bool>(json['sleepModeEnabled']),
      sleepStartTime: serializer.fromJson<String>(json['sleepStartTime']),
      sleepEndTime: serializer.fromJson<String>(json['sleepEndTime']),
      manualSleepActive: serializer.fromJson<bool>(json['manualSleepActive']),
      timezone: serializer.fromJson<String>(json['timezone']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'subtasksEnabled': serializer.toJson<bool>(subtasksEnabled),
      'sleepModeEnabled': serializer.toJson<bool>(sleepModeEnabled),
      'sleepStartTime': serializer.toJson<String>(sleepStartTime),
      'sleepEndTime': serializer.toJson<String>(sleepEndTime),
      'manualSleepActive': serializer.toJson<bool>(manualSleepActive),
      'timezone': serializer.toJson<String>(timezone),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserPreferencesTableData copyWith(
          {String? userId,
          bool? subtasksEnabled,
          bool? sleepModeEnabled,
          String? sleepStartTime,
          String? sleepEndTime,
          bool? manualSleepActive,
          String? timezone,
          DateTime? updatedAt}) =>
      UserPreferencesTableData(
        userId: userId ?? this.userId,
        subtasksEnabled: subtasksEnabled ?? this.subtasksEnabled,
        sleepModeEnabled: sleepModeEnabled ?? this.sleepModeEnabled,
        sleepStartTime: sleepStartTime ?? this.sleepStartTime,
        sleepEndTime: sleepEndTime ?? this.sleepEndTime,
        manualSleepActive: manualSleepActive ?? this.manualSleepActive,
        timezone: timezone ?? this.timezone,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserPreferencesTableData copyWithCompanion(
      UserPreferencesTableCompanion data) {
    return UserPreferencesTableData(
      userId: data.userId.present ? data.userId.value : this.userId,
      subtasksEnabled: data.subtasksEnabled.present
          ? data.subtasksEnabled.value
          : this.subtasksEnabled,
      sleepModeEnabled: data.sleepModeEnabled.present
          ? data.sleepModeEnabled.value
          : this.sleepModeEnabled,
      sleepStartTime: data.sleepStartTime.present
          ? data.sleepStartTime.value
          : this.sleepStartTime,
      sleepEndTime: data.sleepEndTime.present
          ? data.sleepEndTime.value
          : this.sleepEndTime,
      manualSleepActive: data.manualSleepActive.present
          ? data.manualSleepActive.value
          : this.manualSleepActive,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesTableData(')
          ..write('userId: $userId, ')
          ..write('subtasksEnabled: $subtasksEnabled, ')
          ..write('sleepModeEnabled: $sleepModeEnabled, ')
          ..write('sleepStartTime: $sleepStartTime, ')
          ..write('sleepEndTime: $sleepEndTime, ')
          ..write('manualSleepActive: $manualSleepActive, ')
          ..write('timezone: $timezone, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, subtasksEnabled, sleepModeEnabled,
      sleepStartTime, sleepEndTime, manualSleepActive, timezone, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferencesTableData &&
          other.userId == this.userId &&
          other.subtasksEnabled == this.subtasksEnabled &&
          other.sleepModeEnabled == this.sleepModeEnabled &&
          other.sleepStartTime == this.sleepStartTime &&
          other.sleepEndTime == this.sleepEndTime &&
          other.manualSleepActive == this.manualSleepActive &&
          other.timezone == this.timezone &&
          other.updatedAt == this.updatedAt);
}

class UserPreferencesTableCompanion
    extends UpdateCompanion<UserPreferencesTableData> {
  final Value<String> userId;
  final Value<bool> subtasksEnabled;
  final Value<bool> sleepModeEnabled;
  final Value<String> sleepStartTime;
  final Value<String> sleepEndTime;
  final Value<bool> manualSleepActive;
  final Value<String> timezone;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserPreferencesTableCompanion({
    this.userId = const Value.absent(),
    this.subtasksEnabled = const Value.absent(),
    this.sleepModeEnabled = const Value.absent(),
    this.sleepStartTime = const Value.absent(),
    this.sleepEndTime = const Value.absent(),
    this.manualSleepActive = const Value.absent(),
    this.timezone = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesTableCompanion.insert({
    required String userId,
    this.subtasksEnabled = const Value.absent(),
    this.sleepModeEnabled = const Value.absent(),
    this.sleepStartTime = const Value.absent(),
    this.sleepEndTime = const Value.absent(),
    this.manualSleepActive = const Value.absent(),
    this.timezone = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        updatedAt = Value(updatedAt);
  static Insertable<UserPreferencesTableData> custom({
    Expression<String>? userId,
    Expression<bool>? subtasksEnabled,
    Expression<bool>? sleepModeEnabled,
    Expression<String>? sleepStartTime,
    Expression<String>? sleepEndTime,
    Expression<bool>? manualSleepActive,
    Expression<String>? timezone,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (subtasksEnabled != null) 'subtasks_enabled': subtasksEnabled,
      if (sleepModeEnabled != null) 'sleep_mode_enabled': sleepModeEnabled,
      if (sleepStartTime != null) 'sleep_start_time': sleepStartTime,
      if (sleepEndTime != null) 'sleep_end_time': sleepEndTime,
      if (manualSleepActive != null) 'manual_sleep_active': manualSleepActive,
      if (timezone != null) 'timezone': timezone,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesTableCompanion copyWith(
      {Value<String>? userId,
      Value<bool>? subtasksEnabled,
      Value<bool>? sleepModeEnabled,
      Value<String>? sleepStartTime,
      Value<String>? sleepEndTime,
      Value<bool>? manualSleepActive,
      Value<String>? timezone,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return UserPreferencesTableCompanion(
      userId: userId ?? this.userId,
      subtasksEnabled: subtasksEnabled ?? this.subtasksEnabled,
      sleepModeEnabled: sleepModeEnabled ?? this.sleepModeEnabled,
      sleepStartTime: sleepStartTime ?? this.sleepStartTime,
      sleepEndTime: sleepEndTime ?? this.sleepEndTime,
      manualSleepActive: manualSleepActive ?? this.manualSleepActive,
      timezone: timezone ?? this.timezone,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (subtasksEnabled.present) {
      map['subtasks_enabled'] = Variable<bool>(subtasksEnabled.value);
    }
    if (sleepModeEnabled.present) {
      map['sleep_mode_enabled'] = Variable<bool>(sleepModeEnabled.value);
    }
    if (sleepStartTime.present) {
      map['sleep_start_time'] = Variable<String>(sleepStartTime.value);
    }
    if (sleepEndTime.present) {
      map['sleep_end_time'] = Variable<String>(sleepEndTime.value);
    }
    if (manualSleepActive.present) {
      map['manual_sleep_active'] = Variable<bool>(manualSleepActive.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesTableCompanion(')
          ..write('userId: $userId, ')
          ..write('subtasksEnabled: $subtasksEnabled, ')
          ..write('sleepModeEnabled: $sleepModeEnabled, ')
          ..write('sleepStartTime: $sleepStartTime, ')
          ..write('sleepEndTime: $sleepEndTime, ')
          ..write('manualSleepActive: $manualSleepActive, ')
          ..write('timezone: $timezone, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MissionsTable extends Missions with TableInfo<$MissionsTable, Mission> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _deadlineAtMeta =
      const VerificationMeta('deadlineAt');
  @override
  late final GeneratedColumn<DateTime> deadlineAt = GeneratedColumn<DateTime>(
      'deadline_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _consecutiveNoCountMeta =
      const VerificationMeta('consecutiveNoCount');
  @override
  late final GeneratedColumn<int> consecutiveNoCount = GeneratedColumn<int>(
      'consecutive_no_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _consecutiveSkipCountMeta =
      const VerificationMeta('consecutiveSkipCount');
  @override
  late final GeneratedColumn<int> consecutiveSkipCount = GeneratedColumn<int>(
      'consecutive_skip_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextReminderAtMeta =
      const VerificationMeta('nextReminderAt');
  @override
  late final GeneratedColumn<DateTime> nextReminderAt =
      GeneratedColumn<DateTime>('next_reminder_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _remainingCountdownMsMeta =
      const VerificationMeta('remainingCountdownMs');
  @override
  late final GeneratedColumn<int> remainingCountdownMs = GeneratedColumn<int>(
      'remaining_countdown_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        name,
        status,
        deadlineAt,
        consecutiveNoCount,
        consecutiveSkipCount,
        nextReminderAt,
        remainingCountdownMs,
        createdAt,
        updatedAt,
        completedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'missions';
  @override
  VerificationContext validateIntegrity(Insertable<Mission> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('deadline_at')) {
      context.handle(
          _deadlineAtMeta,
          deadlineAt.isAcceptableOrUnknown(
              data['deadline_at']!, _deadlineAtMeta));
    }
    if (data.containsKey('consecutive_no_count')) {
      context.handle(
          _consecutiveNoCountMeta,
          consecutiveNoCount.isAcceptableOrUnknown(
              data['consecutive_no_count']!, _consecutiveNoCountMeta));
    }
    if (data.containsKey('consecutive_skip_count')) {
      context.handle(
          _consecutiveSkipCountMeta,
          consecutiveSkipCount.isAcceptableOrUnknown(
              data['consecutive_skip_count']!, _consecutiveSkipCountMeta));
    }
    if (data.containsKey('next_reminder_at')) {
      context.handle(
          _nextReminderAtMeta,
          nextReminderAt.isAcceptableOrUnknown(
              data['next_reminder_at']!, _nextReminderAtMeta));
    }
    if (data.containsKey('remaining_countdown_ms')) {
      context.handle(
          _remainingCountdownMsMeta,
          remainingCountdownMs.isAcceptableOrUnknown(
              data['remaining_countdown_ms']!, _remainingCountdownMsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mission map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mission(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      deadlineAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deadline_at']),
      consecutiveNoCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}consecutive_no_count'])!,
      consecutiveSkipCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}consecutive_skip_count'])!,
      nextReminderAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_reminder_at']),
      remainingCountdownMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}remaining_countdown_ms']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $MissionsTable createAlias(String alias) {
    return $MissionsTable(attachedDatabase, alias);
  }
}

class Mission extends DataClass implements Insertable<Mission> {
  final String id;
  final String userId;
  final String name;
  final String status;
  final DateTime? deadlineAt;
  final int consecutiveNoCount;
  final int consecutiveSkipCount;
  final DateTime? nextReminderAt;
  final int? remainingCountdownMs;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? deletedAt;
  const Mission(
      {required this.id,
      required this.userId,
      required this.name,
      required this.status,
      this.deadlineAt,
      required this.consecutiveNoCount,
      required this.consecutiveSkipCount,
      this.nextReminderAt,
      this.remainingCountdownMs,
      required this.createdAt,
      required this.updatedAt,
      this.completedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || deadlineAt != null) {
      map['deadline_at'] = Variable<DateTime>(deadlineAt);
    }
    map['consecutive_no_count'] = Variable<int>(consecutiveNoCount);
    map['consecutive_skip_count'] = Variable<int>(consecutiveSkipCount);
    if (!nullToAbsent || nextReminderAt != null) {
      map['next_reminder_at'] = Variable<DateTime>(nextReminderAt);
    }
    if (!nullToAbsent || remainingCountdownMs != null) {
      map['remaining_countdown_ms'] = Variable<int>(remainingCountdownMs);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  MissionsCompanion toCompanion(bool nullToAbsent) {
    return MissionsCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      status: Value(status),
      deadlineAt: deadlineAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineAt),
      consecutiveNoCount: Value(consecutiveNoCount),
      consecutiveSkipCount: Value(consecutiveSkipCount),
      nextReminderAt: nextReminderAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReminderAt),
      remainingCountdownMs: remainingCountdownMs == null && nullToAbsent
          ? const Value.absent()
          : Value(remainingCountdownMs),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Mission.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mission(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      status: serializer.fromJson<String>(json['status']),
      deadlineAt: serializer.fromJson<DateTime?>(json['deadlineAt']),
      consecutiveNoCount: serializer.fromJson<int>(json['consecutiveNoCount']),
      consecutiveSkipCount:
          serializer.fromJson<int>(json['consecutiveSkipCount']),
      nextReminderAt: serializer.fromJson<DateTime?>(json['nextReminderAt']),
      remainingCountdownMs:
          serializer.fromJson<int?>(json['remainingCountdownMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'status': serializer.toJson<String>(status),
      'deadlineAt': serializer.toJson<DateTime?>(deadlineAt),
      'consecutiveNoCount': serializer.toJson<int>(consecutiveNoCount),
      'consecutiveSkipCount': serializer.toJson<int>(consecutiveSkipCount),
      'nextReminderAt': serializer.toJson<DateTime?>(nextReminderAt),
      'remainingCountdownMs': serializer.toJson<int?>(remainingCountdownMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Mission copyWith(
          {String? id,
          String? userId,
          String? name,
          String? status,
          Value<DateTime?> deadlineAt = const Value.absent(),
          int? consecutiveNoCount,
          int? consecutiveSkipCount,
          Value<DateTime?> nextReminderAt = const Value.absent(),
          Value<int?> remainingCountdownMs = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> completedAt = const Value.absent(),
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      Mission(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        status: status ?? this.status,
        deadlineAt: deadlineAt.present ? deadlineAt.value : this.deadlineAt,
        consecutiveNoCount: consecutiveNoCount ?? this.consecutiveNoCount,
        consecutiveSkipCount: consecutiveSkipCount ?? this.consecutiveSkipCount,
        nextReminderAt:
            nextReminderAt.present ? nextReminderAt.value : this.nextReminderAt,
        remainingCountdownMs: remainingCountdownMs.present
            ? remainingCountdownMs.value
            : this.remainingCountdownMs,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  Mission copyWithCompanion(MissionsCompanion data) {
    return Mission(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      status: data.status.present ? data.status.value : this.status,
      deadlineAt:
          data.deadlineAt.present ? data.deadlineAt.value : this.deadlineAt,
      consecutiveNoCount: data.consecutiveNoCount.present
          ? data.consecutiveNoCount.value
          : this.consecutiveNoCount,
      consecutiveSkipCount: data.consecutiveSkipCount.present
          ? data.consecutiveSkipCount.value
          : this.consecutiveSkipCount,
      nextReminderAt: data.nextReminderAt.present
          ? data.nextReminderAt.value
          : this.nextReminderAt,
      remainingCountdownMs: data.remainingCountdownMs.present
          ? data.remainingCountdownMs.value
          : this.remainingCountdownMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mission(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('deadlineAt: $deadlineAt, ')
          ..write('consecutiveNoCount: $consecutiveNoCount, ')
          ..write('consecutiveSkipCount: $consecutiveSkipCount, ')
          ..write('nextReminderAt: $nextReminderAt, ')
          ..write('remainingCountdownMs: $remainingCountdownMs, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      name,
      status,
      deadlineAt,
      consecutiveNoCount,
      consecutiveSkipCount,
      nextReminderAt,
      remainingCountdownMs,
      createdAt,
      updatedAt,
      completedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mission &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.status == this.status &&
          other.deadlineAt == this.deadlineAt &&
          other.consecutiveNoCount == this.consecutiveNoCount &&
          other.consecutiveSkipCount == this.consecutiveSkipCount &&
          other.nextReminderAt == this.nextReminderAt &&
          other.remainingCountdownMs == this.remainingCountdownMs &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt &&
          other.deletedAt == this.deletedAt);
}

class MissionsCompanion extends UpdateCompanion<Mission> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String> status;
  final Value<DateTime?> deadlineAt;
  final Value<int> consecutiveNoCount;
  final Value<int> consecutiveSkipCount;
  final Value<DateTime?> nextReminderAt;
  final Value<int?> remainingCountdownMs;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const MissionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.status = const Value.absent(),
    this.deadlineAt = const Value.absent(),
    this.consecutiveNoCount = const Value.absent(),
    this.consecutiveSkipCount = const Value.absent(),
    this.nextReminderAt = const Value.absent(),
    this.remainingCountdownMs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissionsCompanion.insert({
    required String id,
    required String userId,
    required String name,
    this.status = const Value.absent(),
    this.deadlineAt = const Value.absent(),
    this.consecutiveNoCount = const Value.absent(),
    this.consecutiveSkipCount = const Value.absent(),
    this.nextReminderAt = const Value.absent(),
    this.remainingCountdownMs = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.completedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        name = Value(name),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Mission> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? status,
    Expression<DateTime>? deadlineAt,
    Expression<int>? consecutiveNoCount,
    Expression<int>? consecutiveSkipCount,
    Expression<DateTime>? nextReminderAt,
    Expression<int>? remainingCountdownMs,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (status != null) 'status': status,
      if (deadlineAt != null) 'deadline_at': deadlineAt,
      if (consecutiveNoCount != null)
        'consecutive_no_count': consecutiveNoCount,
      if (consecutiveSkipCount != null)
        'consecutive_skip_count': consecutiveSkipCount,
      if (nextReminderAt != null) 'next_reminder_at': nextReminderAt,
      if (remainingCountdownMs != null)
        'remaining_countdown_ms': remainingCountdownMs,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? name,
      Value<String>? status,
      Value<DateTime?>? deadlineAt,
      Value<int>? consecutiveNoCount,
      Value<int>? consecutiveSkipCount,
      Value<DateTime?>? nextReminderAt,
      Value<int?>? remainingCountdownMs,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? completedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return MissionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      status: status ?? this.status,
      deadlineAt: deadlineAt ?? this.deadlineAt,
      consecutiveNoCount: consecutiveNoCount ?? this.consecutiveNoCount,
      consecutiveSkipCount: consecutiveSkipCount ?? this.consecutiveSkipCount,
      nextReminderAt: nextReminderAt ?? this.nextReminderAt,
      remainingCountdownMs: remainingCountdownMs ?? this.remainingCountdownMs,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (deadlineAt.present) {
      map['deadline_at'] = Variable<DateTime>(deadlineAt.value);
    }
    if (consecutiveNoCount.present) {
      map['consecutive_no_count'] = Variable<int>(consecutiveNoCount.value);
    }
    if (consecutiveSkipCount.present) {
      map['consecutive_skip_count'] = Variable<int>(consecutiveSkipCount.value);
    }
    if (nextReminderAt.present) {
      map['next_reminder_at'] = Variable<DateTime>(nextReminderAt.value);
    }
    if (remainingCountdownMs.present) {
      map['remaining_countdown_ms'] = Variable<int>(remainingCountdownMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('deadlineAt: $deadlineAt, ')
          ..write('consecutiveNoCount: $consecutiveNoCount, ')
          ..write('consecutiveSkipCount: $consecutiveSkipCount, ')
          ..write('nextReminderAt: $nextReminderAt, ')
          ..write('remainingCountdownMs: $remainingCountdownMs, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MissionSettingsTableTable extends MissionSettingsTable
    with TableInfo<$MissionSettingsTableTable, MissionSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _missionIdMeta =
      const VerificationMeta('missionId');
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
      'mission_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reminderIntervalSecondsMeta =
      const VerificationMeta('reminderIntervalSeconds');
  @override
  late final GeneratedColumn<int> reminderIntervalSeconds =
      GeneratedColumn<int>('reminder_interval_seconds', aliasedName, false,
          type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _retryIntervalSecondsMeta =
      const VerificationMeta('retryIntervalSeconds');
  @override
  late final GeneratedColumn<int> retryIntervalSeconds = GeneratedColumn<int>(
      'retry_interval_seconds', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _maxRetriesMeta =
      const VerificationMeta('maxRetries');
  @override
  late final GeneratedColumn<int> maxRetries = GeneratedColumn<int>(
      'max_retries', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _pauseOnConsecutiveNoMeta =
      const VerificationMeta('pauseOnConsecutiveNo');
  @override
  late final GeneratedColumn<int> pauseOnConsecutiveNo = GeneratedColumn<int>(
      'pause_on_consecutive_no', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _pauseOnConsecutiveSkipMeta =
      const VerificationMeta('pauseOnConsecutiveSkip');
  @override
  late final GeneratedColumn<int> pauseOnConsecutiveSkip = GeneratedColumn<int>(
      'pause_on_consecutive_skip', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        missionId,
        reminderIntervalSeconds,
        retryIntervalSeconds,
        maxRetries,
        pauseOnConsecutiveNo,
        pauseOnConsecutiveSkip,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mission_settings';
  @override
  VerificationContext validateIntegrity(
      Insertable<MissionSettingsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mission_id')) {
      context.handle(_missionIdMeta,
          missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta));
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('reminder_interval_seconds')) {
      context.handle(
          _reminderIntervalSecondsMeta,
          reminderIntervalSeconds.isAcceptableOrUnknown(
              data['reminder_interval_seconds']!,
              _reminderIntervalSecondsMeta));
    } else if (isInserting) {
      context.missing(_reminderIntervalSecondsMeta);
    }
    if (data.containsKey('retry_interval_seconds')) {
      context.handle(
          _retryIntervalSecondsMeta,
          retryIntervalSeconds.isAcceptableOrUnknown(
              data['retry_interval_seconds']!, _retryIntervalSecondsMeta));
    } else if (isInserting) {
      context.missing(_retryIntervalSecondsMeta);
    }
    if (data.containsKey('max_retries')) {
      context.handle(
          _maxRetriesMeta,
          maxRetries.isAcceptableOrUnknown(
              data['max_retries']!, _maxRetriesMeta));
    }
    if (data.containsKey('pause_on_consecutive_no')) {
      context.handle(
          _pauseOnConsecutiveNoMeta,
          pauseOnConsecutiveNo.isAcceptableOrUnknown(
              data['pause_on_consecutive_no']!, _pauseOnConsecutiveNoMeta));
    }
    if (data.containsKey('pause_on_consecutive_skip')) {
      context.handle(
          _pauseOnConsecutiveSkipMeta,
          pauseOnConsecutiveSkip.isAcceptableOrUnknown(
              data['pause_on_consecutive_skip']!, _pauseOnConsecutiveSkipMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {missionId};
  @override
  MissionSettingsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissionSettingsTableData(
      missionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mission_id'])!,
      reminderIntervalSeconds: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}reminder_interval_seconds'])!,
      retryIntervalSeconds: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}retry_interval_seconds'])!,
      maxRetries: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_retries'])!,
      pauseOnConsecutiveNo: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pause_on_consecutive_no'])!,
      pauseOnConsecutiveSkip: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}pause_on_consecutive_skip'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MissionSettingsTableTable createAlias(String alias) {
    return $MissionSettingsTableTable(attachedDatabase, alias);
  }
}

class MissionSettingsTableData extends DataClass
    implements Insertable<MissionSettingsTableData> {
  final String missionId;
  final int reminderIntervalSeconds;
  final int retryIntervalSeconds;
  final int maxRetries;
  final int pauseOnConsecutiveNo;
  final int pauseOnConsecutiveSkip;
  final DateTime updatedAt;
  const MissionSettingsTableData(
      {required this.missionId,
      required this.reminderIntervalSeconds,
      required this.retryIntervalSeconds,
      required this.maxRetries,
      required this.pauseOnConsecutiveNo,
      required this.pauseOnConsecutiveSkip,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mission_id'] = Variable<String>(missionId);
    map['reminder_interval_seconds'] = Variable<int>(reminderIntervalSeconds);
    map['retry_interval_seconds'] = Variable<int>(retryIntervalSeconds);
    map['max_retries'] = Variable<int>(maxRetries);
    map['pause_on_consecutive_no'] = Variable<int>(pauseOnConsecutiveNo);
    map['pause_on_consecutive_skip'] = Variable<int>(pauseOnConsecutiveSkip);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MissionSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return MissionSettingsTableCompanion(
      missionId: Value(missionId),
      reminderIntervalSeconds: Value(reminderIntervalSeconds),
      retryIntervalSeconds: Value(retryIntervalSeconds),
      maxRetries: Value(maxRetries),
      pauseOnConsecutiveNo: Value(pauseOnConsecutiveNo),
      pauseOnConsecutiveSkip: Value(pauseOnConsecutiveSkip),
      updatedAt: Value(updatedAt),
    );
  }

  factory MissionSettingsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissionSettingsTableData(
      missionId: serializer.fromJson<String>(json['missionId']),
      reminderIntervalSeconds:
          serializer.fromJson<int>(json['reminderIntervalSeconds']),
      retryIntervalSeconds:
          serializer.fromJson<int>(json['retryIntervalSeconds']),
      maxRetries: serializer.fromJson<int>(json['maxRetries']),
      pauseOnConsecutiveNo:
          serializer.fromJson<int>(json['pauseOnConsecutiveNo']),
      pauseOnConsecutiveSkip:
          serializer.fromJson<int>(json['pauseOnConsecutiveSkip']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'missionId': serializer.toJson<String>(missionId),
      'reminderIntervalSeconds':
          serializer.toJson<int>(reminderIntervalSeconds),
      'retryIntervalSeconds': serializer.toJson<int>(retryIntervalSeconds),
      'maxRetries': serializer.toJson<int>(maxRetries),
      'pauseOnConsecutiveNo': serializer.toJson<int>(pauseOnConsecutiveNo),
      'pauseOnConsecutiveSkip': serializer.toJson<int>(pauseOnConsecutiveSkip),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MissionSettingsTableData copyWith(
          {String? missionId,
          int? reminderIntervalSeconds,
          int? retryIntervalSeconds,
          int? maxRetries,
          int? pauseOnConsecutiveNo,
          int? pauseOnConsecutiveSkip,
          DateTime? updatedAt}) =>
      MissionSettingsTableData(
        missionId: missionId ?? this.missionId,
        reminderIntervalSeconds:
            reminderIntervalSeconds ?? this.reminderIntervalSeconds,
        retryIntervalSeconds: retryIntervalSeconds ?? this.retryIntervalSeconds,
        maxRetries: maxRetries ?? this.maxRetries,
        pauseOnConsecutiveNo: pauseOnConsecutiveNo ?? this.pauseOnConsecutiveNo,
        pauseOnConsecutiveSkip:
            pauseOnConsecutiveSkip ?? this.pauseOnConsecutiveSkip,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MissionSettingsTableData copyWithCompanion(
      MissionSettingsTableCompanion data) {
    return MissionSettingsTableData(
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      reminderIntervalSeconds: data.reminderIntervalSeconds.present
          ? data.reminderIntervalSeconds.value
          : this.reminderIntervalSeconds,
      retryIntervalSeconds: data.retryIntervalSeconds.present
          ? data.retryIntervalSeconds.value
          : this.retryIntervalSeconds,
      maxRetries:
          data.maxRetries.present ? data.maxRetries.value : this.maxRetries,
      pauseOnConsecutiveNo: data.pauseOnConsecutiveNo.present
          ? data.pauseOnConsecutiveNo.value
          : this.pauseOnConsecutiveNo,
      pauseOnConsecutiveSkip: data.pauseOnConsecutiveSkip.present
          ? data.pauseOnConsecutiveSkip.value
          : this.pauseOnConsecutiveSkip,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissionSettingsTableData(')
          ..write('missionId: $missionId, ')
          ..write('reminderIntervalSeconds: $reminderIntervalSeconds, ')
          ..write('retryIntervalSeconds: $retryIntervalSeconds, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('pauseOnConsecutiveNo: $pauseOnConsecutiveNo, ')
          ..write('pauseOnConsecutiveSkip: $pauseOnConsecutiveSkip, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      missionId,
      reminderIntervalSeconds,
      retryIntervalSeconds,
      maxRetries,
      pauseOnConsecutiveNo,
      pauseOnConsecutiveSkip,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissionSettingsTableData &&
          other.missionId == this.missionId &&
          other.reminderIntervalSeconds == this.reminderIntervalSeconds &&
          other.retryIntervalSeconds == this.retryIntervalSeconds &&
          other.maxRetries == this.maxRetries &&
          other.pauseOnConsecutiveNo == this.pauseOnConsecutiveNo &&
          other.pauseOnConsecutiveSkip == this.pauseOnConsecutiveSkip &&
          other.updatedAt == this.updatedAt);
}

class MissionSettingsTableCompanion
    extends UpdateCompanion<MissionSettingsTableData> {
  final Value<String> missionId;
  final Value<int> reminderIntervalSeconds;
  final Value<int> retryIntervalSeconds;
  final Value<int> maxRetries;
  final Value<int> pauseOnConsecutiveNo;
  final Value<int> pauseOnConsecutiveSkip;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MissionSettingsTableCompanion({
    this.missionId = const Value.absent(),
    this.reminderIntervalSeconds = const Value.absent(),
    this.retryIntervalSeconds = const Value.absent(),
    this.maxRetries = const Value.absent(),
    this.pauseOnConsecutiveNo = const Value.absent(),
    this.pauseOnConsecutiveSkip = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissionSettingsTableCompanion.insert({
    required String missionId,
    required int reminderIntervalSeconds,
    required int retryIntervalSeconds,
    this.maxRetries = const Value.absent(),
    this.pauseOnConsecutiveNo = const Value.absent(),
    this.pauseOnConsecutiveSkip = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : missionId = Value(missionId),
        reminderIntervalSeconds = Value(reminderIntervalSeconds),
        retryIntervalSeconds = Value(retryIntervalSeconds),
        updatedAt = Value(updatedAt);
  static Insertable<MissionSettingsTableData> custom({
    Expression<String>? missionId,
    Expression<int>? reminderIntervalSeconds,
    Expression<int>? retryIntervalSeconds,
    Expression<int>? maxRetries,
    Expression<int>? pauseOnConsecutiveNo,
    Expression<int>? pauseOnConsecutiveSkip,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (missionId != null) 'mission_id': missionId,
      if (reminderIntervalSeconds != null)
        'reminder_interval_seconds': reminderIntervalSeconds,
      if (retryIntervalSeconds != null)
        'retry_interval_seconds': retryIntervalSeconds,
      if (maxRetries != null) 'max_retries': maxRetries,
      if (pauseOnConsecutiveNo != null)
        'pause_on_consecutive_no': pauseOnConsecutiveNo,
      if (pauseOnConsecutiveSkip != null)
        'pause_on_consecutive_skip': pauseOnConsecutiveSkip,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissionSettingsTableCompanion copyWith(
      {Value<String>? missionId,
      Value<int>? reminderIntervalSeconds,
      Value<int>? retryIntervalSeconds,
      Value<int>? maxRetries,
      Value<int>? pauseOnConsecutiveNo,
      Value<int>? pauseOnConsecutiveSkip,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return MissionSettingsTableCompanion(
      missionId: missionId ?? this.missionId,
      reminderIntervalSeconds:
          reminderIntervalSeconds ?? this.reminderIntervalSeconds,
      retryIntervalSeconds: retryIntervalSeconds ?? this.retryIntervalSeconds,
      maxRetries: maxRetries ?? this.maxRetries,
      pauseOnConsecutiveNo: pauseOnConsecutiveNo ?? this.pauseOnConsecutiveNo,
      pauseOnConsecutiveSkip:
          pauseOnConsecutiveSkip ?? this.pauseOnConsecutiveSkip,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (reminderIntervalSeconds.present) {
      map['reminder_interval_seconds'] =
          Variable<int>(reminderIntervalSeconds.value);
    }
    if (retryIntervalSeconds.present) {
      map['retry_interval_seconds'] = Variable<int>(retryIntervalSeconds.value);
    }
    if (maxRetries.present) {
      map['max_retries'] = Variable<int>(maxRetries.value);
    }
    if (pauseOnConsecutiveNo.present) {
      map['pause_on_consecutive_no'] =
          Variable<int>(pauseOnConsecutiveNo.value);
    }
    if (pauseOnConsecutiveSkip.present) {
      map['pause_on_consecutive_skip'] =
          Variable<int>(pauseOnConsecutiveSkip.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionSettingsTableCompanion(')
          ..write('missionId: $missionId, ')
          ..write('reminderIntervalSeconds: $reminderIntervalSeconds, ')
          ..write('retryIntervalSeconds: $retryIntervalSeconds, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('pauseOnConsecutiveNo: $pauseOnConsecutiveNo, ')
          ..write('pauseOnConsecutiveSkip: $pauseOnConsecutiveSkip, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _missionIdMeta =
      const VerificationMeta('missionId');
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
      'mission_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _parentTaskIdMeta =
      const VerificationMeta('parentTaskId');
  @override
  late final GeneratedColumn<String> parentTaskId = GeneratedColumn<String>(
      'parent_task_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _skippedAtMeta =
      const VerificationMeta('skippedAt');
  @override
  late final GeneratedColumn<DateTime> skippedAt = GeneratedColumn<DateTime>(
      'skipped_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        missionId,
        userId,
        parentTaskId,
        title,
        notes,
        position,
        status,
        createdAt,
        updatedAt,
        completedAt,
        skippedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(Insertable<Task> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(_missionIdMeta,
          missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta));
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('parent_task_id')) {
      context.handle(
          _parentTaskIdMeta,
          parentTaskId.isAcceptableOrUnknown(
              data['parent_task_id']!, _parentTaskIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('skipped_at')) {
      context.handle(_skippedAtMeta,
          skippedAt.isAcceptableOrUnknown(data['skipped_at']!, _skippedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      missionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mission_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      parentTaskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_task_id']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      skippedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}skipped_at']),
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final String missionId;
  final String userId;
  final String? parentTaskId;
  final String title;
  final String? notes;
  final int position;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? skippedAt;
  final DateTime? deletedAt;
  const Task(
      {required this.id,
      required this.missionId,
      required this.userId,
      this.parentTaskId,
      required this.title,
      this.notes,
      required this.position,
      required this.status,
      required this.createdAt,
      required this.updatedAt,
      this.completedAt,
      this.skippedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mission_id'] = Variable<String>(missionId);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || parentTaskId != null) {
      map['parent_task_id'] = Variable<String>(parentTaskId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['position'] = Variable<int>(position);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || skippedAt != null) {
      map['skipped_at'] = Variable<DateTime>(skippedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      missionId: Value(missionId),
      userId: Value(userId),
      parentTaskId: parentTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentTaskId),
      title: Value(title),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      position: Value(position),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      skippedAt: skippedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(skippedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Task.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      missionId: serializer.fromJson<String>(json['missionId']),
      userId: serializer.fromJson<String>(json['userId']),
      parentTaskId: serializer.fromJson<String?>(json['parentTaskId']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      position: serializer.fromJson<int>(json['position']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      skippedAt: serializer.fromJson<DateTime?>(json['skippedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'missionId': serializer.toJson<String>(missionId),
      'userId': serializer.toJson<String>(userId),
      'parentTaskId': serializer.toJson<String?>(parentTaskId),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String?>(notes),
      'position': serializer.toJson<int>(position),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'skippedAt': serializer.toJson<DateTime?>(skippedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Task copyWith(
          {String? id,
          String? missionId,
          String? userId,
          Value<String?> parentTaskId = const Value.absent(),
          String? title,
          Value<String?> notes = const Value.absent(),
          int? position,
          String? status,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> completedAt = const Value.absent(),
          Value<DateTime?> skippedAt = const Value.absent(),
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      Task(
        id: id ?? this.id,
        missionId: missionId ?? this.missionId,
        userId: userId ?? this.userId,
        parentTaskId:
            parentTaskId.present ? parentTaskId.value : this.parentTaskId,
        title: title ?? this.title,
        notes: notes.present ? notes.value : this.notes,
        position: position ?? this.position,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        skippedAt: skippedAt.present ? skippedAt.value : this.skippedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      userId: data.userId.present ? data.userId.value : this.userId,
      parentTaskId: data.parentTaskId.present
          ? data.parentTaskId.value
          : this.parentTaskId,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      position: data.position.present ? data.position.value : this.position,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      skippedAt: data.skippedAt.present ? data.skippedAt.value : this.skippedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('userId: $userId, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('position: $position, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skippedAt: $skippedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      missionId,
      userId,
      parentTaskId,
      title,
      notes,
      position,
      status,
      createdAt,
      updatedAt,
      completedAt,
      skippedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.missionId == this.missionId &&
          other.userId == this.userId &&
          other.parentTaskId == this.parentTaskId &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.position == this.position &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt &&
          other.skippedAt == this.skippedAt &&
          other.deletedAt == this.deletedAt);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<String> missionId;
  final Value<String> userId;
  final Value<String?> parentTaskId;
  final Value<String> title;
  final Value<String?> notes;
  final Value<int> position;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> skippedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    this.userId = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.position = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.skippedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String missionId,
    required String userId,
    this.parentTaskId = const Value.absent(),
    required String title,
    this.notes = const Value.absent(),
    this.position = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.completedAt = const Value.absent(),
    this.skippedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        missionId = Value(missionId),
        userId = Value(userId),
        title = Value(title),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<String>? missionId,
    Expression<String>? userId,
    Expression<String>? parentTaskId,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<int>? position,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? skippedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (missionId != null) 'mission_id': missionId,
      if (userId != null) 'user_id': userId,
      if (parentTaskId != null) 'parent_task_id': parentTaskId,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (position != null) 'position': position,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (skippedAt != null) 'skipped_at': skippedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? missionId,
      Value<String>? userId,
      Value<String?>? parentTaskId,
      Value<String>? title,
      Value<String?>? notes,
      Value<int>? position,
      Value<String>? status,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? completedAt,
      Value<DateTime?>? skippedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return TasksCompanion(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      userId: userId ?? this.userId,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      position: position ?? this.position,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      skippedAt: skippedAt ?? this.skippedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (parentTaskId.present) {
      map['parent_task_id'] = Variable<String>(parentTaskId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (skippedAt.present) {
      map['skipped_at'] = Variable<DateTime>(skippedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('userId: $userId, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('position: $position, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skippedAt: $skippedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskCompletionHistoryTable extends TaskCompletionHistory
    with TableInfo<$TaskCompletionHistoryTable, TaskCompletionHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskCompletionHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
      'task_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _missionIdMeta =
      const VerificationMeta('missionId');
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
      'mission_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _occurredAtMeta =
      const VerificationMeta('occurredAt');
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
      'occurred_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, taskId, missionId, userId, action, source, occurredAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_completion_history';
  @override
  VerificationContext validateIntegrity(
      Insertable<TaskCompletionHistoryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta,
          taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(_missionIdMeta,
          missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta));
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
          _occurredAtMeta,
          occurredAt.isAcceptableOrUnknown(
              data['occurred_at']!, _occurredAtMeta));
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskCompletionHistoryData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskCompletionHistoryData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      taskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}task_id'])!,
      missionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mission_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      occurredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}occurred_at'])!,
    );
  }

  @override
  $TaskCompletionHistoryTable createAlias(String alias) {
    return $TaskCompletionHistoryTable(attachedDatabase, alias);
  }
}

class TaskCompletionHistoryData extends DataClass
    implements Insertable<TaskCompletionHistoryData> {
  final String id;
  final String taskId;
  final String missionId;
  final String userId;
  final String action;
  final String source;
  final DateTime occurredAt;
  const TaskCompletionHistoryData(
      {required this.id,
      required this.taskId,
      required this.missionId,
      required this.userId,
      required this.action,
      required this.source,
      required this.occurredAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['mission_id'] = Variable<String>(missionId);
    map['user_id'] = Variable<String>(userId);
    map['action'] = Variable<String>(action);
    map['source'] = Variable<String>(source);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    return map;
  }

  TaskCompletionHistoryCompanion toCompanion(bool nullToAbsent) {
    return TaskCompletionHistoryCompanion(
      id: Value(id),
      taskId: Value(taskId),
      missionId: Value(missionId),
      userId: Value(userId),
      action: Value(action),
      source: Value(source),
      occurredAt: Value(occurredAt),
    );
  }

  factory TaskCompletionHistoryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskCompletionHistoryData(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      missionId: serializer.fromJson<String>(json['missionId']),
      userId: serializer.fromJson<String>(json['userId']),
      action: serializer.fromJson<String>(json['action']),
      source: serializer.fromJson<String>(json['source']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskId': serializer.toJson<String>(taskId),
      'missionId': serializer.toJson<String>(missionId),
      'userId': serializer.toJson<String>(userId),
      'action': serializer.toJson<String>(action),
      'source': serializer.toJson<String>(source),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
    };
  }

  TaskCompletionHistoryData copyWith(
          {String? id,
          String? taskId,
          String? missionId,
          String? userId,
          String? action,
          String? source,
          DateTime? occurredAt}) =>
      TaskCompletionHistoryData(
        id: id ?? this.id,
        taskId: taskId ?? this.taskId,
        missionId: missionId ?? this.missionId,
        userId: userId ?? this.userId,
        action: action ?? this.action,
        source: source ?? this.source,
        occurredAt: occurredAt ?? this.occurredAt,
      );
  TaskCompletionHistoryData copyWithCompanion(
      TaskCompletionHistoryCompanion data) {
    return TaskCompletionHistoryData(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      userId: data.userId.present ? data.userId.value : this.userId,
      action: data.action.present ? data.action.value : this.action,
      source: data.source.present ? data.source.value : this.source,
      occurredAt:
          data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskCompletionHistoryData(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('missionId: $missionId, ')
          ..write('userId: $userId, ')
          ..write('action: $action, ')
          ..write('source: $source, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, taskId, missionId, userId, action, source, occurredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskCompletionHistoryData &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.missionId == this.missionId &&
          other.userId == this.userId &&
          other.action == this.action &&
          other.source == this.source &&
          other.occurredAt == this.occurredAt);
}

class TaskCompletionHistoryCompanion
    extends UpdateCompanion<TaskCompletionHistoryData> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<String> missionId;
  final Value<String> userId;
  final Value<String> action;
  final Value<String> source;
  final Value<DateTime> occurredAt;
  final Value<int> rowid;
  const TaskCompletionHistoryCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.missionId = const Value.absent(),
    this.userId = const Value.absent(),
    this.action = const Value.absent(),
    this.source = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskCompletionHistoryCompanion.insert({
    required String id,
    required String taskId,
    required String missionId,
    required String userId,
    required String action,
    required String source,
    required DateTime occurredAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        taskId = Value(taskId),
        missionId = Value(missionId),
        userId = Value(userId),
        action = Value(action),
        source = Value(source),
        occurredAt = Value(occurredAt);
  static Insertable<TaskCompletionHistoryData> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<String>? missionId,
    Expression<String>? userId,
    Expression<String>? action,
    Expression<String>? source,
    Expression<DateTime>? occurredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (missionId != null) 'mission_id': missionId,
      if (userId != null) 'user_id': userId,
      if (action != null) 'action': action,
      if (source != null) 'source': source,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskCompletionHistoryCompanion copyWith(
      {Value<String>? id,
      Value<String>? taskId,
      Value<String>? missionId,
      Value<String>? userId,
      Value<String>? action,
      Value<String>? source,
      Value<DateTime>? occurredAt,
      Value<int>? rowid}) {
    return TaskCompletionHistoryCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      missionId: missionId ?? this.missionId,
      userId: userId ?? this.userId,
      action: action ?? this.action,
      source: source ?? this.source,
      occurredAt: occurredAt ?? this.occurredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskCompletionHistoryCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('missionId: $missionId, ')
          ..write('userId: $userId, ')
          ..write('action: $action, ')
          ..write('source: $source, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationHistoryTable extends NotificationHistory
    with TableInfo<$NotificationHistoryTable, NotificationHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _missionIdMeta =
      const VerificationMeta('missionId');
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
      'mission_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
      'task_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notificationTypeMeta =
      const VerificationMeta('notificationType');
  @override
  late final GeneratedColumn<String> notificationType = GeneratedColumn<String>(
      'notification_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scheduledForMeta =
      const VerificationMeta('scheduledFor');
  @override
  late final GeneratedColumn<DateTime> scheduledFor = GeneratedColumn<DateTime>(
      'scheduled_for', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deliveredAtMeta =
      const VerificationMeta('deliveredAt');
  @override
  late final GeneratedColumn<DateTime> deliveredAt = GeneratedColumn<DateTime>(
      'delivered_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _actionTakenMeta =
      const VerificationMeta('actionTaken');
  @override
  late final GeneratedColumn<String> actionTaken = GeneratedColumn<String>(
      'action_taken', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _actedAtMeta =
      const VerificationMeta('actedAt');
  @override
  late final GeneratedColumn<DateTime> actedAt = GeneratedColumn<DateTime>(
      'acted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        missionId,
        taskId,
        userId,
        notificationType,
        scheduledFor,
        deliveredAt,
        actionTaken,
        actedAt,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_history';
  @override
  VerificationContext validateIntegrity(
      Insertable<NotificationHistoryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(_missionIdMeta,
          missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta));
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta,
          taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('notification_type')) {
      context.handle(
          _notificationTypeMeta,
          notificationType.isAcceptableOrUnknown(
              data['notification_type']!, _notificationTypeMeta));
    } else if (isInserting) {
      context.missing(_notificationTypeMeta);
    }
    if (data.containsKey('scheduled_for')) {
      context.handle(
          _scheduledForMeta,
          scheduledFor.isAcceptableOrUnknown(
              data['scheduled_for']!, _scheduledForMeta));
    } else if (isInserting) {
      context.missing(_scheduledForMeta);
    }
    if (data.containsKey('delivered_at')) {
      context.handle(
          _deliveredAtMeta,
          deliveredAt.isAcceptableOrUnknown(
              data['delivered_at']!, _deliveredAtMeta));
    }
    if (data.containsKey('action_taken')) {
      context.handle(
          _actionTakenMeta,
          actionTaken.isAcceptableOrUnknown(
              data['action_taken']!, _actionTakenMeta));
    }
    if (data.containsKey('acted_at')) {
      context.handle(_actedAtMeta,
          actedAt.isAcceptableOrUnknown(data['acted_at']!, _actedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationHistoryData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationHistoryData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      missionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mission_id'])!,
      taskId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}task_id']),
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      notificationType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}notification_type'])!,
      scheduledFor: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}scheduled_for'])!,
      deliveredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}delivered_at']),
      actionTaken: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_taken'])!,
      actedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}acted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $NotificationHistoryTable createAlias(String alias) {
    return $NotificationHistoryTable(attachedDatabase, alias);
  }
}

class NotificationHistoryData extends DataClass
    implements Insertable<NotificationHistoryData> {
  final String id;
  final String missionId;
  final String? taskId;
  final String userId;
  final String notificationType;
  final DateTime scheduledFor;
  final DateTime? deliveredAt;
  final String actionTaken;
  final DateTime? actedAt;
  final DateTime createdAt;
  const NotificationHistoryData(
      {required this.id,
      required this.missionId,
      this.taskId,
      required this.userId,
      required this.notificationType,
      required this.scheduledFor,
      this.deliveredAt,
      required this.actionTaken,
      this.actedAt,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mission_id'] = Variable<String>(missionId);
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    map['user_id'] = Variable<String>(userId);
    map['notification_type'] = Variable<String>(notificationType);
    map['scheduled_for'] = Variable<DateTime>(scheduledFor);
    if (!nullToAbsent || deliveredAt != null) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt);
    }
    map['action_taken'] = Variable<String>(actionTaken);
    if (!nullToAbsent || actedAt != null) {
      map['acted_at'] = Variable<DateTime>(actedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  NotificationHistoryCompanion toCompanion(bool nullToAbsent) {
    return NotificationHistoryCompanion(
      id: Value(id),
      missionId: Value(missionId),
      taskId:
          taskId == null && nullToAbsent ? const Value.absent() : Value(taskId),
      userId: Value(userId),
      notificationType: Value(notificationType),
      scheduledFor: Value(scheduledFor),
      deliveredAt: deliveredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredAt),
      actionTaken: Value(actionTaken),
      actedAt: actedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(actedAt),
      createdAt: Value(createdAt),
    );
  }

  factory NotificationHistoryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationHistoryData(
      id: serializer.fromJson<String>(json['id']),
      missionId: serializer.fromJson<String>(json['missionId']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      userId: serializer.fromJson<String>(json['userId']),
      notificationType: serializer.fromJson<String>(json['notificationType']),
      scheduledFor: serializer.fromJson<DateTime>(json['scheduledFor']),
      deliveredAt: serializer.fromJson<DateTime?>(json['deliveredAt']),
      actionTaken: serializer.fromJson<String>(json['actionTaken']),
      actedAt: serializer.fromJson<DateTime?>(json['actedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'missionId': serializer.toJson<String>(missionId),
      'taskId': serializer.toJson<String?>(taskId),
      'userId': serializer.toJson<String>(userId),
      'notificationType': serializer.toJson<String>(notificationType),
      'scheduledFor': serializer.toJson<DateTime>(scheduledFor),
      'deliveredAt': serializer.toJson<DateTime?>(deliveredAt),
      'actionTaken': serializer.toJson<String>(actionTaken),
      'actedAt': serializer.toJson<DateTime?>(actedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  NotificationHistoryData copyWith(
          {String? id,
          String? missionId,
          Value<String?> taskId = const Value.absent(),
          String? userId,
          String? notificationType,
          DateTime? scheduledFor,
          Value<DateTime?> deliveredAt = const Value.absent(),
          String? actionTaken,
          Value<DateTime?> actedAt = const Value.absent(),
          DateTime? createdAt}) =>
      NotificationHistoryData(
        id: id ?? this.id,
        missionId: missionId ?? this.missionId,
        taskId: taskId.present ? taskId.value : this.taskId,
        userId: userId ?? this.userId,
        notificationType: notificationType ?? this.notificationType,
        scheduledFor: scheduledFor ?? this.scheduledFor,
        deliveredAt: deliveredAt.present ? deliveredAt.value : this.deliveredAt,
        actionTaken: actionTaken ?? this.actionTaken,
        actedAt: actedAt.present ? actedAt.value : this.actedAt,
        createdAt: createdAt ?? this.createdAt,
      );
  NotificationHistoryData copyWithCompanion(NotificationHistoryCompanion data) {
    return NotificationHistoryData(
      id: data.id.present ? data.id.value : this.id,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      userId: data.userId.present ? data.userId.value : this.userId,
      notificationType: data.notificationType.present
          ? data.notificationType.value
          : this.notificationType,
      scheduledFor: data.scheduledFor.present
          ? data.scheduledFor.value
          : this.scheduledFor,
      deliveredAt:
          data.deliveredAt.present ? data.deliveredAt.value : this.deliveredAt,
      actionTaken:
          data.actionTaken.present ? data.actionTaken.value : this.actionTaken,
      actedAt: data.actedAt.present ? data.actedAt.value : this.actedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationHistoryData(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('taskId: $taskId, ')
          ..write('userId: $userId, ')
          ..write('notificationType: $notificationType, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('actionTaken: $actionTaken, ')
          ..write('actedAt: $actedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      missionId,
      taskId,
      userId,
      notificationType,
      scheduledFor,
      deliveredAt,
      actionTaken,
      actedAt,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationHistoryData &&
          other.id == this.id &&
          other.missionId == this.missionId &&
          other.taskId == this.taskId &&
          other.userId == this.userId &&
          other.notificationType == this.notificationType &&
          other.scheduledFor == this.scheduledFor &&
          other.deliveredAt == this.deliveredAt &&
          other.actionTaken == this.actionTaken &&
          other.actedAt == this.actedAt &&
          other.createdAt == this.createdAt);
}

class NotificationHistoryCompanion
    extends UpdateCompanion<NotificationHistoryData> {
  final Value<String> id;
  final Value<String> missionId;
  final Value<String?> taskId;
  final Value<String> userId;
  final Value<String> notificationType;
  final Value<DateTime> scheduledFor;
  final Value<DateTime?> deliveredAt;
  final Value<String> actionTaken;
  final Value<DateTime?> actedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const NotificationHistoryCompanion({
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.userId = const Value.absent(),
    this.notificationType = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.actionTaken = const Value.absent(),
    this.actedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationHistoryCompanion.insert({
    required String id,
    required String missionId,
    this.taskId = const Value.absent(),
    required String userId,
    required String notificationType,
    required DateTime scheduledFor,
    this.deliveredAt = const Value.absent(),
    this.actionTaken = const Value.absent(),
    this.actedAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        missionId = Value(missionId),
        userId = Value(userId),
        notificationType = Value(notificationType),
        scheduledFor = Value(scheduledFor),
        createdAt = Value(createdAt);
  static Insertable<NotificationHistoryData> custom({
    Expression<String>? id,
    Expression<String>? missionId,
    Expression<String>? taskId,
    Expression<String>? userId,
    Expression<String>? notificationType,
    Expression<DateTime>? scheduledFor,
    Expression<DateTime>? deliveredAt,
    Expression<String>? actionTaken,
    Expression<DateTime>? actedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (missionId != null) 'mission_id': missionId,
      if (taskId != null) 'task_id': taskId,
      if (userId != null) 'user_id': userId,
      if (notificationType != null) 'notification_type': notificationType,
      if (scheduledFor != null) 'scheduled_for': scheduledFor,
      if (deliveredAt != null) 'delivered_at': deliveredAt,
      if (actionTaken != null) 'action_taken': actionTaken,
      if (actedAt != null) 'acted_at': actedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationHistoryCompanion copyWith(
      {Value<String>? id,
      Value<String>? missionId,
      Value<String?>? taskId,
      Value<String>? userId,
      Value<String>? notificationType,
      Value<DateTime>? scheduledFor,
      Value<DateTime?>? deliveredAt,
      Value<String>? actionTaken,
      Value<DateTime?>? actedAt,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return NotificationHistoryCompanion(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      taskId: taskId ?? this.taskId,
      userId: userId ?? this.userId,
      notificationType: notificationType ?? this.notificationType,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      actionTaken: actionTaken ?? this.actionTaken,
      actedAt: actedAt ?? this.actedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (notificationType.present) {
      map['notification_type'] = Variable<String>(notificationType.value);
    }
    if (scheduledFor.present) {
      map['scheduled_for'] = Variable<DateTime>(scheduledFor.value);
    }
    if (deliveredAt.present) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt.value);
    }
    if (actionTaken.present) {
      map['action_taken'] = Variable<String>(actionTaken.value);
    }
    if (actedAt.present) {
      map['acted_at'] = Variable<DateTime>(actedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationHistoryCompanion(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('taskId: $taskId, ')
          ..write('userId: $userId, ')
          ..write('notificationType: $notificationType, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('actionTaken: $actionTaken, ')
          ..write('actedAt: $actedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingSyncOpsTable extends PendingSyncOps
    with TableInfo<$PendingSyncOpsTable, PendingSyncOp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSyncOpsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta =
      const VerificationMeta('operationId');
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
      'operation_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _clientUpdatedAtMeta =
      const VerificationMeta('clientUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> clientUpdatedAt =
      GeneratedColumn<DateTime>('client_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        operationId,
        userId,
        entityType,
        entityId,
        action,
        payloadJson,
        clientUpdatedAt,
        syncStatus,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_sync_ops';
  @override
  VerificationContext validateIntegrity(Insertable<PendingSyncOp> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
          _operationIdMeta,
          operationId.isAcceptableOrUnknown(
              data['operation_id']!, _operationIdMeta));
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('client_updated_at')) {
      context.handle(
          _clientUpdatedAtMeta,
          clientUpdatedAt.isAcceptableOrUnknown(
              data['client_updated_at']!, _clientUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  PendingSyncOp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingSyncOp(
      operationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      clientUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}client_updated_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PendingSyncOpsTable createAlias(String alias) {
    return $PendingSyncOpsTable(attachedDatabase, alias);
  }
}

class PendingSyncOp extends DataClass implements Insertable<PendingSyncOp> {
  final String operationId;
  final String userId;
  final String entityType;
  final String entityId;
  final String action;
  final String payloadJson;
  final DateTime clientUpdatedAt;
  final String syncStatus;
  final DateTime createdAt;
  const PendingSyncOp(
      {required this.operationId,
      required this.userId,
      required this.entityType,
      required this.entityId,
      required this.action,
      required this.payloadJson,
      required this.clientUpdatedAt,
      required this.syncStatus,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['user_id'] = Variable<String>(userId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['action'] = Variable<String>(action);
    map['payload_json'] = Variable<String>(payloadJson);
    map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingSyncOpsCompanion toCompanion(bool nullToAbsent) {
    return PendingSyncOpsCompanion(
      operationId: Value(operationId),
      userId: Value(userId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      action: Value(action),
      payloadJson: Value(payloadJson),
      clientUpdatedAt: Value(clientUpdatedAt),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
    );
  }

  factory PendingSyncOp.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingSyncOp(
      operationId: serializer.fromJson<String>(json['operationId']),
      userId: serializer.fromJson<String>(json['userId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      action: serializer.fromJson<String>(json['action']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      clientUpdatedAt: serializer.fromJson<DateTime>(json['clientUpdatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'userId': serializer.toJson<String>(userId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'action': serializer.toJson<String>(action),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'clientUpdatedAt': serializer.toJson<DateTime>(clientUpdatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingSyncOp copyWith(
          {String? operationId,
          String? userId,
          String? entityType,
          String? entityId,
          String? action,
          String? payloadJson,
          DateTime? clientUpdatedAt,
          String? syncStatus,
          DateTime? createdAt}) =>
      PendingSyncOp(
        operationId: operationId ?? this.operationId,
        userId: userId ?? this.userId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        action: action ?? this.action,
        payloadJson: payloadJson ?? this.payloadJson,
        clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
      );
  PendingSyncOp copyWithCompanion(PendingSyncOpsCompanion data) {
    return PendingSyncOp(
      operationId:
          data.operationId.present ? data.operationId.value : this.operationId,
      userId: data.userId.present ? data.userId.value : this.userId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      clientUpdatedAt: data.clientUpdatedAt.present
          ? data.clientUpdatedAt.value
          : this.clientUpdatedAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncOp(')
          ..write('operationId: $operationId, ')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(operationId, userId, entityType, entityId,
      action, payloadJson, clientUpdatedAt, syncStatus, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingSyncOp &&
          other.operationId == this.operationId &&
          other.userId == this.userId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.payloadJson == this.payloadJson &&
          other.clientUpdatedAt == this.clientUpdatedAt &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt);
}

class PendingSyncOpsCompanion extends UpdateCompanion<PendingSyncOp> {
  final Value<String> operationId;
  final Value<String> userId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> action;
  final Value<String> payloadJson;
  final Value<DateTime> clientUpdatedAt;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PendingSyncOpsCompanion({
    this.operationId = const Value.absent(),
    this.userId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.clientUpdatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingSyncOpsCompanion.insert({
    required String operationId,
    required String userId,
    required String entityType,
    required String entityId,
    required String action,
    required String payloadJson,
    required DateTime clientUpdatedAt,
    this.syncStatus = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : operationId = Value(operationId),
        userId = Value(userId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        action = Value(action),
        payloadJson = Value(payloadJson),
        clientUpdatedAt = Value(clientUpdatedAt),
        createdAt = Value(createdAt);
  static Insertable<PendingSyncOp> custom({
    Expression<String>? operationId,
    Expression<String>? userId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? action,
    Expression<String>? payloadJson,
    Expression<DateTime>? clientUpdatedAt,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (userId != null) 'user_id': userId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (action != null) 'action': action,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (clientUpdatedAt != null) 'client_updated_at': clientUpdatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingSyncOpsCompanion copyWith(
      {Value<String>? operationId,
      Value<String>? userId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? action,
      Value<String>? payloadJson,
      Value<DateTime>? clientUpdatedAt,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return PendingSyncOpsCompanion(
      operationId: operationId ?? this.operationId,
      userId: userId ?? this.userId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      payloadJson: payloadJson ?? this.payloadJson,
      clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (clientUpdatedAt.present) {
      map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncOpsCompanion(')
          ..write('operationId: $operationId, ')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserPreferencesTableTable userPreferencesTable =
      $UserPreferencesTableTable(this);
  late final $MissionsTable missions = $MissionsTable(this);
  late final $MissionSettingsTableTable missionSettingsTable =
      $MissionSettingsTableTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $TaskCompletionHistoryTable taskCompletionHistory =
      $TaskCompletionHistoryTable(this);
  late final $NotificationHistoryTable notificationHistory =
      $NotificationHistoryTable(this);
  late final $PendingSyncOpsTable pendingSyncOps = $PendingSyncOpsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        userPreferencesTable,
        missions,
        missionSettingsTable,
        tasks,
        taskCompletionHistory,
        notificationHistory,
        pendingSyncOps
      ];
}

typedef $$UserPreferencesTableTableCreateCompanionBuilder
    = UserPreferencesTableCompanion Function({
  required String userId,
  Value<bool> subtasksEnabled,
  Value<bool> sleepModeEnabled,
  Value<String> sleepStartTime,
  Value<String> sleepEndTime,
  Value<bool> manualSleepActive,
  Value<String> timezone,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$UserPreferencesTableTableUpdateCompanionBuilder
    = UserPreferencesTableCompanion Function({
  Value<String> userId,
  Value<bool> subtasksEnabled,
  Value<bool> sleepModeEnabled,
  Value<String> sleepStartTime,
  Value<String> sleepEndTime,
  Value<bool> manualSleepActive,
  Value<String> timezone,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UserPreferencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get subtasksEnabled => $composableBuilder(
      column: $table.subtasksEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sleepModeEnabled => $composableBuilder(
      column: $table.sleepModeEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sleepStartTime => $composableBuilder(
      column: $table.sleepStartTime,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sleepEndTime => $composableBuilder(
      column: $table.sleepEndTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get manualSleepActive => $composableBuilder(
      column: $table.manualSleepActive,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezone => $composableBuilder(
      column: $table.timezone, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserPreferencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get subtasksEnabled => $composableBuilder(
      column: $table.subtasksEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sleepModeEnabled => $composableBuilder(
      column: $table.sleepModeEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sleepStartTime => $composableBuilder(
      column: $table.sleepStartTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sleepEndTime => $composableBuilder(
      column: $table.sleepEndTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get manualSleepActive => $composableBuilder(
      column: $table.manualSleepActive,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezone => $composableBuilder(
      column: $table.timezone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserPreferencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<bool> get subtasksEnabled => $composableBuilder(
      column: $table.subtasksEnabled, builder: (column) => column);

  GeneratedColumn<bool> get sleepModeEnabled => $composableBuilder(
      column: $table.sleepModeEnabled, builder: (column) => column);

  GeneratedColumn<String> get sleepStartTime => $composableBuilder(
      column: $table.sleepStartTime, builder: (column) => column);

  GeneratedColumn<String> get sleepEndTime => $composableBuilder(
      column: $table.sleepEndTime, builder: (column) => column);

  GeneratedColumn<bool> get manualSleepActive => $composableBuilder(
      column: $table.manualSleepActive, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserPreferencesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserPreferencesTableTable,
    UserPreferencesTableData,
    $$UserPreferencesTableTableFilterComposer,
    $$UserPreferencesTableTableOrderingComposer,
    $$UserPreferencesTableTableAnnotationComposer,
    $$UserPreferencesTableTableCreateCompanionBuilder,
    $$UserPreferencesTableTableUpdateCompanionBuilder,
    (
      UserPreferencesTableData,
      BaseReferences<_$AppDatabase, $UserPreferencesTableTable,
          UserPreferencesTableData>
    ),
    UserPreferencesTableData,
    PrefetchHooks Function()> {
  $$UserPreferencesTableTableTableManager(
      _$AppDatabase db, $UserPreferencesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<bool> subtasksEnabled = const Value.absent(),
            Value<bool> sleepModeEnabled = const Value.absent(),
            Value<String> sleepStartTime = const Value.absent(),
            Value<String> sleepEndTime = const Value.absent(),
            Value<bool> manualSleepActive = const Value.absent(),
            Value<String> timezone = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesTableCompanion(
            userId: userId,
            subtasksEnabled: subtasksEnabled,
            sleepModeEnabled: sleepModeEnabled,
            sleepStartTime: sleepStartTime,
            sleepEndTime: sleepEndTime,
            manualSleepActive: manualSleepActive,
            timezone: timezone,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            Value<bool> subtasksEnabled = const Value.absent(),
            Value<bool> sleepModeEnabled = const Value.absent(),
            Value<String> sleepStartTime = const Value.absent(),
            Value<String> sleepEndTime = const Value.absent(),
            Value<bool> manualSleepActive = const Value.absent(),
            Value<String> timezone = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesTableCompanion.insert(
            userId: userId,
            subtasksEnabled: subtasksEnabled,
            sleepModeEnabled: sleepModeEnabled,
            sleepStartTime: sleepStartTime,
            sleepEndTime: sleepEndTime,
            manualSleepActive: manualSleepActive,
            timezone: timezone,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$UserPreferencesTableTable,
                        UserPreferencesTableData>(table),
                    BaseReferences<_$AppDatabase, $UserPreferencesTableTable,
                        UserPreferencesTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserPreferencesTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $UserPreferencesTableTable,
        UserPreferencesTableData,
        $$UserPreferencesTableTableFilterComposer,
        $$UserPreferencesTableTableOrderingComposer,
        $$UserPreferencesTableTableAnnotationComposer,
        $$UserPreferencesTableTableCreateCompanionBuilder,
        $$UserPreferencesTableTableUpdateCompanionBuilder,
        (
          UserPreferencesTableData,
          BaseReferences<_$AppDatabase, $UserPreferencesTableTable,
              UserPreferencesTableData>
        ),
        UserPreferencesTableData,
        PrefetchHooks Function()>;
typedef $$MissionsTableCreateCompanionBuilder = MissionsCompanion Function({
  required String id,
  required String userId,
  required String name,
  Value<String> status,
  Value<DateTime?> deadlineAt,
  Value<int> consecutiveNoCount,
  Value<int> consecutiveSkipCount,
  Value<DateTime?> nextReminderAt,
  Value<int?> remainingCountdownMs,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> completedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$MissionsTableUpdateCompanionBuilder = MissionsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> name,
  Value<String> status,
  Value<DateTime?> deadlineAt,
  Value<int> consecutiveNoCount,
  Value<int> consecutiveSkipCount,
  Value<DateTime?> nextReminderAt,
  Value<int?> remainingCountdownMs,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> completedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$MissionsTableFilterComposer
    extends Composer<_$AppDatabase, $MissionsTable> {
  $$MissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deadlineAt => $composableBuilder(
      column: $table.deadlineAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get consecutiveNoCount => $composableBuilder(
      column: $table.consecutiveNoCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get consecutiveSkipCount => $composableBuilder(
      column: $table.consecutiveSkipCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextReminderAt => $composableBuilder(
      column: $table.nextReminderAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get remainingCountdownMs => $composableBuilder(
      column: $table.remainingCountdownMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$MissionsTableOrderingComposer
    extends Composer<_$AppDatabase, $MissionsTable> {
  $$MissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deadlineAt => $composableBuilder(
      column: $table.deadlineAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get consecutiveNoCount => $composableBuilder(
      column: $table.consecutiveNoCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get consecutiveSkipCount => $composableBuilder(
      column: $table.consecutiveSkipCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextReminderAt => $composableBuilder(
      column: $table.nextReminderAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get remainingCountdownMs => $composableBuilder(
      column: $table.remainingCountdownMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$MissionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MissionsTable> {
  $$MissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get deadlineAt => $composableBuilder(
      column: $table.deadlineAt, builder: (column) => column);

  GeneratedColumn<int> get consecutiveNoCount => $composableBuilder(
      column: $table.consecutiveNoCount, builder: (column) => column);

  GeneratedColumn<int> get consecutiveSkipCount => $composableBuilder(
      column: $table.consecutiveSkipCount, builder: (column) => column);

  GeneratedColumn<DateTime> get nextReminderAt => $composableBuilder(
      column: $table.nextReminderAt, builder: (column) => column);

  GeneratedColumn<int> get remainingCountdownMs => $composableBuilder(
      column: $table.remainingCountdownMs, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$MissionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MissionsTable,
    Mission,
    $$MissionsTableFilterComposer,
    $$MissionsTableOrderingComposer,
    $$MissionsTableAnnotationComposer,
    $$MissionsTableCreateCompanionBuilder,
    $$MissionsTableUpdateCompanionBuilder,
    (Mission, BaseReferences<_$AppDatabase, $MissionsTable, Mission>),
    Mission,
    PrefetchHooks Function()> {
  $$MissionsTableTableManager(_$AppDatabase db, $MissionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MissionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MissionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> deadlineAt = const Value.absent(),
            Value<int> consecutiveNoCount = const Value.absent(),
            Value<int> consecutiveSkipCount = const Value.absent(),
            Value<DateTime?> nextReminderAt = const Value.absent(),
            Value<int?> remainingCountdownMs = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MissionsCompanion(
            id: id,
            userId: userId,
            name: name,
            status: status,
            deadlineAt: deadlineAt,
            consecutiveNoCount: consecutiveNoCount,
            consecutiveSkipCount: consecutiveSkipCount,
            nextReminderAt: nextReminderAt,
            remainingCountdownMs: remainingCountdownMs,
            createdAt: createdAt,
            updatedAt: updatedAt,
            completedAt: completedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String name,
            Value<String> status = const Value.absent(),
            Value<DateTime?> deadlineAt = const Value.absent(),
            Value<int> consecutiveNoCount = const Value.absent(),
            Value<int> consecutiveSkipCount = const Value.absent(),
            Value<DateTime?> nextReminderAt = const Value.absent(),
            Value<int?> remainingCountdownMs = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MissionsCompanion.insert(
            id: id,
            userId: userId,
            name: name,
            status: status,
            deadlineAt: deadlineAt,
            consecutiveNoCount: consecutiveNoCount,
            consecutiveSkipCount: consecutiveSkipCount,
            nextReminderAt: nextReminderAt,
            remainingCountdownMs: remainingCountdownMs,
            createdAt: createdAt,
            updatedAt: updatedAt,
            completedAt: completedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MissionsTable, Mission>(table),
                    BaseReferences<_$AppDatabase, $MissionsTable, Mission>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MissionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MissionsTable,
    Mission,
    $$MissionsTableFilterComposer,
    $$MissionsTableOrderingComposer,
    $$MissionsTableAnnotationComposer,
    $$MissionsTableCreateCompanionBuilder,
    $$MissionsTableUpdateCompanionBuilder,
    (Mission, BaseReferences<_$AppDatabase, $MissionsTable, Mission>),
    Mission,
    PrefetchHooks Function()>;
typedef $$MissionSettingsTableTableCreateCompanionBuilder
    = MissionSettingsTableCompanion Function({
  required String missionId,
  required int reminderIntervalSeconds,
  required int retryIntervalSeconds,
  Value<int> maxRetries,
  Value<int> pauseOnConsecutiveNo,
  Value<int> pauseOnConsecutiveSkip,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$MissionSettingsTableTableUpdateCompanionBuilder
    = MissionSettingsTableCompanion Function({
  Value<String> missionId,
  Value<int> reminderIntervalSeconds,
  Value<int> retryIntervalSeconds,
  Value<int> maxRetries,
  Value<int> pauseOnConsecutiveNo,
  Value<int> pauseOnConsecutiveSkip,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$MissionSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MissionSettingsTableTable> {
  $$MissionSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderIntervalSeconds => $composableBuilder(
      column: $table.reminderIntervalSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryIntervalSeconds => $composableBuilder(
      column: $table.retryIntervalSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pauseOnConsecutiveNo => $composableBuilder(
      column: $table.pauseOnConsecutiveNo,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pauseOnConsecutiveSkip => $composableBuilder(
      column: $table.pauseOnConsecutiveSkip,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$MissionSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MissionSettingsTableTable> {
  $$MissionSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderIntervalSeconds => $composableBuilder(
      column: $table.reminderIntervalSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryIntervalSeconds => $composableBuilder(
      column: $table.retryIntervalSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pauseOnConsecutiveNo => $composableBuilder(
      column: $table.pauseOnConsecutiveNo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pauseOnConsecutiveSkip => $composableBuilder(
      column: $table.pauseOnConsecutiveSkip,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$MissionSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MissionSettingsTableTable> {
  $$MissionSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<int> get reminderIntervalSeconds => $composableBuilder(
      column: $table.reminderIntervalSeconds, builder: (column) => column);

  GeneratedColumn<int> get retryIntervalSeconds => $composableBuilder(
      column: $table.retryIntervalSeconds, builder: (column) => column);

  GeneratedColumn<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => column);

  GeneratedColumn<int> get pauseOnConsecutiveNo => $composableBuilder(
      column: $table.pauseOnConsecutiveNo, builder: (column) => column);

  GeneratedColumn<int> get pauseOnConsecutiveSkip => $composableBuilder(
      column: $table.pauseOnConsecutiveSkip, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MissionSettingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MissionSettingsTableTable,
    MissionSettingsTableData,
    $$MissionSettingsTableTableFilterComposer,
    $$MissionSettingsTableTableOrderingComposer,
    $$MissionSettingsTableTableAnnotationComposer,
    $$MissionSettingsTableTableCreateCompanionBuilder,
    $$MissionSettingsTableTableUpdateCompanionBuilder,
    (
      MissionSettingsTableData,
      BaseReferences<_$AppDatabase, $MissionSettingsTableTable,
          MissionSettingsTableData>
    ),
    MissionSettingsTableData,
    PrefetchHooks Function()> {
  $$MissionSettingsTableTableTableManager(
      _$AppDatabase db, $MissionSettingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissionSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MissionSettingsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MissionSettingsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> missionId = const Value.absent(),
            Value<int> reminderIntervalSeconds = const Value.absent(),
            Value<int> retryIntervalSeconds = const Value.absent(),
            Value<int> maxRetries = const Value.absent(),
            Value<int> pauseOnConsecutiveNo = const Value.absent(),
            Value<int> pauseOnConsecutiveSkip = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MissionSettingsTableCompanion(
            missionId: missionId,
            reminderIntervalSeconds: reminderIntervalSeconds,
            retryIntervalSeconds: retryIntervalSeconds,
            maxRetries: maxRetries,
            pauseOnConsecutiveNo: pauseOnConsecutiveNo,
            pauseOnConsecutiveSkip: pauseOnConsecutiveSkip,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String missionId,
            required int reminderIntervalSeconds,
            required int retryIntervalSeconds,
            Value<int> maxRetries = const Value.absent(),
            Value<int> pauseOnConsecutiveNo = const Value.absent(),
            Value<int> pauseOnConsecutiveSkip = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              MissionSettingsTableCompanion.insert(
            missionId: missionId,
            reminderIntervalSeconds: reminderIntervalSeconds,
            retryIntervalSeconds: retryIntervalSeconds,
            maxRetries: maxRetries,
            pauseOnConsecutiveNo: pauseOnConsecutiveNo,
            pauseOnConsecutiveSkip: pauseOnConsecutiveSkip,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MissionSettingsTableTable,
                        MissionSettingsTableData>(table),
                    BaseReferences<_$AppDatabase, $MissionSettingsTableTable,
                        MissionSettingsTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MissionSettingsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $MissionSettingsTableTable,
        MissionSettingsTableData,
        $$MissionSettingsTableTableFilterComposer,
        $$MissionSettingsTableTableOrderingComposer,
        $$MissionSettingsTableTableAnnotationComposer,
        $$MissionSettingsTableTableCreateCompanionBuilder,
        $$MissionSettingsTableTableUpdateCompanionBuilder,
        (
          MissionSettingsTableData,
          BaseReferences<_$AppDatabase, $MissionSettingsTableTable,
              MissionSettingsTableData>
        ),
        MissionSettingsTableData,
        PrefetchHooks Function()>;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String missionId,
  required String userId,
  Value<String?> parentTaskId,
  required String title,
  Value<String?> notes,
  Value<int> position,
  Value<String> status,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> completedAt,
  Value<DateTime?> skippedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> missionId,
  Value<String> userId,
  Value<String?> parentTaskId,
  Value<String> title,
  Value<String?> notes,
  Value<int> position,
  Value<String> status,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> completedAt,
  Value<DateTime?> skippedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parentTaskId => $composableBuilder(
      column: $table.parentTaskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get skippedAt => $composableBuilder(
      column: $table.skippedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parentTaskId => $composableBuilder(
      column: $table.parentTaskId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get skippedAt => $composableBuilder(
      column: $table.skippedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get parentTaskId => $composableBuilder(
      column: $table.parentTaskId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get skippedAt =>
      $composableBuilder(column: $table.skippedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TasksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TasksTable,
    Task,
    $$TasksTableFilterComposer,
    $$TasksTableOrderingComposer,
    $$TasksTableAnnotationComposer,
    $$TasksTableCreateCompanionBuilder,
    $$TasksTableUpdateCompanionBuilder,
    (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
    Task,
    PrefetchHooks Function()> {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> missionId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String?> parentTaskId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> skippedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TasksCompanion(
            id: id,
            missionId: missionId,
            userId: userId,
            parentTaskId: parentTaskId,
            title: title,
            notes: notes,
            position: position,
            status: status,
            createdAt: createdAt,
            updatedAt: updatedAt,
            completedAt: completedAt,
            skippedAt: skippedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String missionId,
            required String userId,
            Value<String?> parentTaskId = const Value.absent(),
            required String title,
            Value<String?> notes = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> status = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> skippedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TasksCompanion.insert(
            id: id,
            missionId: missionId,
            userId: userId,
            parentTaskId: parentTaskId,
            title: title,
            notes: notes,
            position: position,
            status: status,
            createdAt: createdAt,
            updatedAt: updatedAt,
            completedAt: completedAt,
            skippedAt: skippedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TasksTable, Task>(table),
                    BaseReferences<_$AppDatabase, $TasksTable, Task>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TasksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TasksTable,
    Task,
    $$TasksTableFilterComposer,
    $$TasksTableOrderingComposer,
    $$TasksTableAnnotationComposer,
    $$TasksTableCreateCompanionBuilder,
    $$TasksTableUpdateCompanionBuilder,
    (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
    Task,
    PrefetchHooks Function()>;
typedef $$TaskCompletionHistoryTableCreateCompanionBuilder
    = TaskCompletionHistoryCompanion Function({
  required String id,
  required String taskId,
  required String missionId,
  required String userId,
  required String action,
  required String source,
  required DateTime occurredAt,
  Value<int> rowid,
});
typedef $$TaskCompletionHistoryTableUpdateCompanionBuilder
    = TaskCompletionHistoryCompanion Function({
  Value<String> id,
  Value<String> taskId,
  Value<String> missionId,
  Value<String> userId,
  Value<String> action,
  Value<String> source,
  Value<DateTime> occurredAt,
  Value<int> rowid,
});

class $$TaskCompletionHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $TaskCompletionHistoryTable> {
  $$TaskCompletionHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnFilters(column));
}

class $$TaskCompletionHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskCompletionHistoryTable> {
  $$TaskCompletionHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnOrderings(column));
}

class $$TaskCompletionHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskCompletionHistoryTable> {
  $$TaskCompletionHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => column);
}

class $$TaskCompletionHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TaskCompletionHistoryTable,
    TaskCompletionHistoryData,
    $$TaskCompletionHistoryTableFilterComposer,
    $$TaskCompletionHistoryTableOrderingComposer,
    $$TaskCompletionHistoryTableAnnotationComposer,
    $$TaskCompletionHistoryTableCreateCompanionBuilder,
    $$TaskCompletionHistoryTableUpdateCompanionBuilder,
    (
      TaskCompletionHistoryData,
      BaseReferences<_$AppDatabase, $TaskCompletionHistoryTable,
          TaskCompletionHistoryData>
    ),
    TaskCompletionHistoryData,
    PrefetchHooks Function()> {
  $$TaskCompletionHistoryTableTableManager(
      _$AppDatabase db, $TaskCompletionHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskCompletionHistoryTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskCompletionHistoryTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskCompletionHistoryTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> taskId = const Value.absent(),
            Value<String> missionId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> occurredAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TaskCompletionHistoryCompanion(
            id: id,
            taskId: taskId,
            missionId: missionId,
            userId: userId,
            action: action,
            source: source,
            occurredAt: occurredAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String taskId,
            required String missionId,
            required String userId,
            required String action,
            required String source,
            required DateTime occurredAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TaskCompletionHistoryCompanion.insert(
            id: id,
            taskId: taskId,
            missionId: missionId,
            userId: userId,
            action: action,
            source: source,
            occurredAt: occurredAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TaskCompletionHistoryTable,
                        TaskCompletionHistoryData>(table),
                    BaseReferences<_$AppDatabase, $TaskCompletionHistoryTable,
                        TaskCompletionHistoryData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TaskCompletionHistoryTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $TaskCompletionHistoryTable,
        TaskCompletionHistoryData,
        $$TaskCompletionHistoryTableFilterComposer,
        $$TaskCompletionHistoryTableOrderingComposer,
        $$TaskCompletionHistoryTableAnnotationComposer,
        $$TaskCompletionHistoryTableCreateCompanionBuilder,
        $$TaskCompletionHistoryTableUpdateCompanionBuilder,
        (
          TaskCompletionHistoryData,
          BaseReferences<_$AppDatabase, $TaskCompletionHistoryTable,
              TaskCompletionHistoryData>
        ),
        TaskCompletionHistoryData,
        PrefetchHooks Function()>;
typedef $$NotificationHistoryTableCreateCompanionBuilder
    = NotificationHistoryCompanion Function({
  required String id,
  required String missionId,
  Value<String?> taskId,
  required String userId,
  required String notificationType,
  required DateTime scheduledFor,
  Value<DateTime?> deliveredAt,
  Value<String> actionTaken,
  Value<DateTime?> actedAt,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$NotificationHistoryTableUpdateCompanionBuilder
    = NotificationHistoryCompanion Function({
  Value<String> id,
  Value<String> missionId,
  Value<String?> taskId,
  Value<String> userId,
  Value<String> notificationType,
  Value<DateTime> scheduledFor,
  Value<DateTime?> deliveredAt,
  Value<String> actionTaken,
  Value<DateTime?> actedAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$NotificationHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationHistoryTable> {
  $$NotificationHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notificationType => $composableBuilder(
      column: $table.notificationType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get scheduledFor => $composableBuilder(
      column: $table.scheduledFor, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deliveredAt => $composableBuilder(
      column: $table.deliveredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionTaken => $composableBuilder(
      column: $table.actionTaken, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get actedAt => $composableBuilder(
      column: $table.actedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$NotificationHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationHistoryTable> {
  $$NotificationHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get missionId => $composableBuilder(
      column: $table.missionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId => $composableBuilder(
      column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notificationType => $composableBuilder(
      column: $table.notificationType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get scheduledFor => $composableBuilder(
      column: $table.scheduledFor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deliveredAt => $composableBuilder(
      column: $table.deliveredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionTaken => $composableBuilder(
      column: $table.actionTaken, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get actedAt => $composableBuilder(
      column: $table.actedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$NotificationHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationHistoryTable> {
  $$NotificationHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get notificationType => $composableBuilder(
      column: $table.notificationType, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledFor => $composableBuilder(
      column: $table.scheduledFor, builder: (column) => column);

  GeneratedColumn<DateTime> get deliveredAt => $composableBuilder(
      column: $table.deliveredAt, builder: (column) => column);

  GeneratedColumn<String> get actionTaken => $composableBuilder(
      column: $table.actionTaken, builder: (column) => column);

  GeneratedColumn<DateTime> get actedAt =>
      $composableBuilder(column: $table.actedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$NotificationHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationHistoryTable,
    NotificationHistoryData,
    $$NotificationHistoryTableFilterComposer,
    $$NotificationHistoryTableOrderingComposer,
    $$NotificationHistoryTableAnnotationComposer,
    $$NotificationHistoryTableCreateCompanionBuilder,
    $$NotificationHistoryTableUpdateCompanionBuilder,
    (
      NotificationHistoryData,
      BaseReferences<_$AppDatabase, $NotificationHistoryTable,
          NotificationHistoryData>
    ),
    NotificationHistoryData,
    PrefetchHooks Function()> {
  $$NotificationHistoryTableTableManager(
      _$AppDatabase db, $NotificationHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationHistoryTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationHistoryTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> missionId = const Value.absent(),
            Value<String?> taskId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> notificationType = const Value.absent(),
            Value<DateTime> scheduledFor = const Value.absent(),
            Value<DateTime?> deliveredAt = const Value.absent(),
            Value<String> actionTaken = const Value.absent(),
            Value<DateTime?> actedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationHistoryCompanion(
            id: id,
            missionId: missionId,
            taskId: taskId,
            userId: userId,
            notificationType: notificationType,
            scheduledFor: scheduledFor,
            deliveredAt: deliveredAt,
            actionTaken: actionTaken,
            actedAt: actedAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String missionId,
            Value<String?> taskId = const Value.absent(),
            required String userId,
            required String notificationType,
            required DateTime scheduledFor,
            Value<DateTime?> deliveredAt = const Value.absent(),
            Value<String> actionTaken = const Value.absent(),
            Value<DateTime?> actedAt = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationHistoryCompanion.insert(
            id: id,
            missionId: missionId,
            taskId: taskId,
            userId: userId,
            notificationType: notificationType,
            scheduledFor: scheduledFor,
            deliveredAt: deliveredAt,
            actionTaken: actionTaken,
            actedAt: actedAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$NotificationHistoryTable,
                        NotificationHistoryData>(table),
                    BaseReferences<_$AppDatabase, $NotificationHistoryTable,
                        NotificationHistoryData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NotificationHistoryTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NotificationHistoryTable,
    NotificationHistoryData,
    $$NotificationHistoryTableFilterComposer,
    $$NotificationHistoryTableOrderingComposer,
    $$NotificationHistoryTableAnnotationComposer,
    $$NotificationHistoryTableCreateCompanionBuilder,
    $$NotificationHistoryTableUpdateCompanionBuilder,
    (
      NotificationHistoryData,
      BaseReferences<_$AppDatabase, $NotificationHistoryTable,
          NotificationHistoryData>
    ),
    NotificationHistoryData,
    PrefetchHooks Function()>;
typedef $$PendingSyncOpsTableCreateCompanionBuilder = PendingSyncOpsCompanion
    Function({
  required String operationId,
  required String userId,
  required String entityType,
  required String entityId,
  required String action,
  required String payloadJson,
  required DateTime clientUpdatedAt,
  Value<String> syncStatus,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$PendingSyncOpsTableUpdateCompanionBuilder = PendingSyncOpsCompanion
    Function({
  Value<String> operationId,
  Value<String> userId,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> action,
  Value<String> payloadJson,
  Value<DateTime> clientUpdatedAt,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$PendingSyncOpsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get clientUpdatedAt => $composableBuilder(
      column: $table.clientUpdatedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$PendingSyncOpsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get clientUpdatedAt => $composableBuilder(
      column: $table.clientUpdatedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PendingSyncOpsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<DateTime> get clientUpdatedAt => $composableBuilder(
      column: $table.clientUpdatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingSyncOpsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PendingSyncOpsTable,
    PendingSyncOp,
    $$PendingSyncOpsTableFilterComposer,
    $$PendingSyncOpsTableOrderingComposer,
    $$PendingSyncOpsTableAnnotationComposer,
    $$PendingSyncOpsTableCreateCompanionBuilder,
    $$PendingSyncOpsTableUpdateCompanionBuilder,
    (
      PendingSyncOp,
      BaseReferences<_$AppDatabase, $PendingSyncOpsTable, PendingSyncOp>
    ),
    PendingSyncOp,
    PrefetchHooks Function()> {
  $$PendingSyncOpsTableTableManager(
      _$AppDatabase db, $PendingSyncOpsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSyncOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSyncOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingSyncOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> operationId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<DateTime> clientUpdatedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingSyncOpsCompanion(
            operationId: operationId,
            userId: userId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            payloadJson: payloadJson,
            clientUpdatedAt: clientUpdatedAt,
            syncStatus: syncStatus,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String operationId,
            required String userId,
            required String entityType,
            required String entityId,
            required String action,
            required String payloadJson,
            required DateTime clientUpdatedAt,
            Value<String> syncStatus = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingSyncOpsCompanion.insert(
            operationId: operationId,
            userId: userId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            payloadJson: payloadJson,
            clientUpdatedAt: clientUpdatedAt,
            syncStatus: syncStatus,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PendingSyncOpsTable, PendingSyncOp>(table),
                    BaseReferences<_$AppDatabase, $PendingSyncOpsTable,
                        PendingSyncOp>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PendingSyncOpsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PendingSyncOpsTable,
    PendingSyncOp,
    $$PendingSyncOpsTableFilterComposer,
    $$PendingSyncOpsTableOrderingComposer,
    $$PendingSyncOpsTableAnnotationComposer,
    $$PendingSyncOpsTableCreateCompanionBuilder,
    $$PendingSyncOpsTableUpdateCompanionBuilder,
    (
      PendingSyncOp,
      BaseReferences<_$AppDatabase, $PendingSyncOpsTable, PendingSyncOp>
    ),
    PendingSyncOp,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserPreferencesTableTableTableManager get userPreferencesTable =>
      $$UserPreferencesTableTableTableManager(_db, _db.userPreferencesTable);
  $$MissionsTableTableManager get missions =>
      $$MissionsTableTableManager(_db, _db.missions);
  $$MissionSettingsTableTableTableManager get missionSettingsTable =>
      $$MissionSettingsTableTableTableManager(_db, _db.missionSettingsTable);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$TaskCompletionHistoryTableTableManager get taskCompletionHistory =>
      $$TaskCompletionHistoryTableTableManager(_db, _db.taskCompletionHistory);
  $$NotificationHistoryTableTableManager get notificationHistory =>
      $$NotificationHistoryTableTableManager(_db, _db.notificationHistory);
  $$PendingSyncOpsTableTableManager get pendingSyncOps =>
      $$PendingSyncOpsTableTableManager(_db, _db.pendingSyncOps);
}
