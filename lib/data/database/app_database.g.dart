// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SavedPeladasTable extends SavedPeladas
    with TableInfo<$SavedPeladasTable, SavedPelada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedPeladasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playerCountMeta = const VerificationMeta(
    'playerCount',
  );
  @override
  late final GeneratedColumn<int> playerCount = GeneratedColumn<int>(
    'player_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teamCountMeta = const VerificationMeta(
    'teamCount',
  );
  @override
  late final GeneratedColumn<int> teamCount = GeneratedColumn<int>(
    'team_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  @override
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    date,
    savedAt,
    playerCount,
    teamCount,
    snapshot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_peladas';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedPelada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('player_count')) {
      context.handle(
        _playerCountMeta,
        playerCount.isAcceptableOrUnknown(
          data['player_count']!,
          _playerCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_playerCountMeta);
    }
    if (data.containsKey('team_count')) {
      context.handle(
        _teamCountMeta,
        teamCount.isAcceptableOrUnknown(data['team_count']!, _teamCountMeta),
      );
    } else if (isInserting) {
      context.missing(_teamCountMeta);
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedPelada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedPelada(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
      playerCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_count'],
      )!,
      teamCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}team_count'],
      )!,
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      )!,
    );
  }

  @override
  $SavedPeladasTable createAlias(String alias) {
    return $SavedPeladasTable(attachedDatabase, alias);
  }
}

class SavedPelada extends DataClass implements Insertable<SavedPelada> {
  final String id;
  final String name;
  final DateTime date;
  final DateTime savedAt;
  final int playerCount;
  final int teamCount;
  final String snapshot;
  const SavedPelada({
    required this.id,
    required this.name,
    required this.date,
    required this.savedAt,
    required this.playerCount,
    required this.teamCount,
    required this.snapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['date'] = Variable<DateTime>(date);
    map['saved_at'] = Variable<DateTime>(savedAt);
    map['player_count'] = Variable<int>(playerCount);
    map['team_count'] = Variable<int>(teamCount);
    map['snapshot'] = Variable<String>(snapshot);
    return map;
  }

  SavedPeladasCompanion toCompanion(bool nullToAbsent) {
    return SavedPeladasCompanion(
      id: Value(id),
      name: Value(name),
      date: Value(date),
      savedAt: Value(savedAt),
      playerCount: Value(playerCount),
      teamCount: Value(teamCount),
      snapshot: Value(snapshot),
    );
  }

  factory SavedPelada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedPelada(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      date: serializer.fromJson<DateTime>(json['date']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      playerCount: serializer.fromJson<int>(json['playerCount']),
      teamCount: serializer.fromJson<int>(json['teamCount']),
      snapshot: serializer.fromJson<String>(json['snapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'date': serializer.toJson<DateTime>(date),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'playerCount': serializer.toJson<int>(playerCount),
      'teamCount': serializer.toJson<int>(teamCount),
      'snapshot': serializer.toJson<String>(snapshot),
    };
  }

  SavedPelada copyWith({
    String? id,
    String? name,
    DateTime? date,
    DateTime? savedAt,
    int? playerCount,
    int? teamCount,
    String? snapshot,
  }) => SavedPelada(
    id: id ?? this.id,
    name: name ?? this.name,
    date: date ?? this.date,
    savedAt: savedAt ?? this.savedAt,
    playerCount: playerCount ?? this.playerCount,
    teamCount: teamCount ?? this.teamCount,
    snapshot: snapshot ?? this.snapshot,
  );
  SavedPelada copyWithCompanion(SavedPeladasCompanion data) {
    return SavedPelada(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      date: data.date.present ? data.date.value : this.date,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      playerCount: data.playerCount.present
          ? data.playerCount.value
          : this.playerCount,
      teamCount: data.teamCount.present ? data.teamCount.value : this.teamCount,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedPelada(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('date: $date, ')
          ..write('savedAt: $savedAt, ')
          ..write('playerCount: $playerCount, ')
          ..write('teamCount: $teamCount, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, date, savedAt, playerCount, teamCount, snapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedPelada &&
          other.id == this.id &&
          other.name == this.name &&
          other.date == this.date &&
          other.savedAt == this.savedAt &&
          other.playerCount == this.playerCount &&
          other.teamCount == this.teamCount &&
          other.snapshot == this.snapshot);
}

class SavedPeladasCompanion extends UpdateCompanion<SavedPelada> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> date;
  final Value<DateTime> savedAt;
  final Value<int> playerCount;
  final Value<int> teamCount;
  final Value<String> snapshot;
  final Value<int> rowid;
  const SavedPeladasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.date = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.playerCount = const Value.absent(),
    this.teamCount = const Value.absent(),
    this.snapshot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedPeladasCompanion.insert({
    required String id,
    required String name,
    required DateTime date,
    required DateTime savedAt,
    required int playerCount,
    required int teamCount,
    required String snapshot,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       date = Value(date),
       savedAt = Value(savedAt),
       playerCount = Value(playerCount),
       teamCount = Value(teamCount),
       snapshot = Value(snapshot);
  static Insertable<SavedPelada> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? date,
    Expression<DateTime>? savedAt,
    Expression<int>? playerCount,
    Expression<int>? teamCount,
    Expression<String>? snapshot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (date != null) 'date': date,
      if (savedAt != null) 'saved_at': savedAt,
      if (playerCount != null) 'player_count': playerCount,
      if (teamCount != null) 'team_count': teamCount,
      if (snapshot != null) 'snapshot': snapshot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedPeladasCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? date,
    Value<DateTime>? savedAt,
    Value<int>? playerCount,
    Value<int>? teamCount,
    Value<String>? snapshot,
    Value<int>? rowid,
  }) {
    return SavedPeladasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      savedAt: savedAt ?? this.savedAt,
      playerCount: playerCount ?? this.playerCount,
      teamCount: teamCount ?? this.teamCount,
      snapshot: snapshot ?? this.snapshot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (playerCount.present) {
      map['player_count'] = Variable<int>(playerCount.value);
    }
    if (teamCount.present) {
      map['team_count'] = Variable<int>(teamCount.value);
    }
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedPeladasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('date: $date, ')
          ..write('savedAt: $savedAt, ')
          ..write('playerCount: $playerCount, ')
          ..write('teamCount: $teamCount, ')
          ..write('snapshot: $snapshot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SavedPeladasTable savedPeladas = $SavedPeladasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [savedPeladas];
}

typedef $$SavedPeladasTableCreateCompanionBuilder =
    SavedPeladasCompanion Function({
      required String id,
      required String name,
      required DateTime date,
      required DateTime savedAt,
      required int playerCount,
      required int teamCount,
      required String snapshot,
      Value<int> rowid,
    });
typedef $$SavedPeladasTableUpdateCompanionBuilder =
    SavedPeladasCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> date,
      Value<DateTime> savedAt,
      Value<int> playerCount,
      Value<int> teamCount,
      Value<String> snapshot,
      Value<int> rowid,
    });

class $$SavedPeladasTableFilterComposer
    extends Composer<_$AppDatabase, $SavedPeladasTable> {
  $$SavedPeladasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playerCount => $composableBuilder(
    column: $table.playerCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get teamCount => $composableBuilder(
    column: $table.teamCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedPeladasTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedPeladasTable> {
  $$SavedPeladasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playerCount => $composableBuilder(
    column: $table.playerCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get teamCount => $composableBuilder(
    column: $table.teamCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedPeladasTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedPeladasTable> {
  $$SavedPeladasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<int> get playerCount => $composableBuilder(
    column: $table.playerCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get teamCount =>
      $composableBuilder(column: $table.teamCount, builder: (column) => column);

  GeneratedColumn<String> get snapshot =>
      $composableBuilder(column: $table.snapshot, builder: (column) => column);
}

class $$SavedPeladasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedPeladasTable,
          SavedPelada,
          $$SavedPeladasTableFilterComposer,
          $$SavedPeladasTableOrderingComposer,
          $$SavedPeladasTableAnnotationComposer,
          $$SavedPeladasTableCreateCompanionBuilder,
          $$SavedPeladasTableUpdateCompanionBuilder,
          (
            SavedPelada,
            BaseReferences<_$AppDatabase, $SavedPeladasTable, SavedPelada>,
          ),
          SavedPelada,
          PrefetchHooks Function()
        > {
  $$SavedPeladasTableTableManager(_$AppDatabase db, $SavedPeladasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedPeladasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedPeladasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedPeladasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> playerCount = const Value.absent(),
                Value<int> teamCount = const Value.absent(),
                Value<String> snapshot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedPeladasCompanion(
                id: id,
                name: name,
                date: date,
                savedAt: savedAt,
                playerCount: playerCount,
                teamCount: teamCount,
                snapshot: snapshot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime date,
                required DateTime savedAt,
                required int playerCount,
                required int teamCount,
                required String snapshot,
                Value<int> rowid = const Value.absent(),
              }) => SavedPeladasCompanion.insert(
                id: id,
                name: name,
                date: date,
                savedAt: savedAt,
                playerCount: playerCount,
                teamCount: teamCount,
                snapshot: snapshot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedPeladasTable, SavedPelada>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedPeladasTable,
                    SavedPelada
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedPeladasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedPeladasTable,
      SavedPelada,
      $$SavedPeladasTableFilterComposer,
      $$SavedPeladasTableOrderingComposer,
      $$SavedPeladasTableAnnotationComposer,
      $$SavedPeladasTableCreateCompanionBuilder,
      $$SavedPeladasTableUpdateCompanionBuilder,
      (
        SavedPelada,
        BaseReferences<_$AppDatabase, $SavedPeladasTable, SavedPelada>,
      ),
      SavedPelada,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedPeladasTableTableManager get savedPeladas =>
      $$SavedPeladasTableTableManager(_db, _db.savedPeladas);
}
