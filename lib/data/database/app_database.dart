import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Peladas finalizadas. Cada linha guarda o retrato completo da pelada
/// (`PeladaReport` em JSON) e algumas colunas soltas para listar e ordenar
/// sem abrir o JSON.
@DataClassName('SavedPelada')
class SavedPeladas extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get savedAt => dateTime()();
  IntColumn get playerCount => integer()();
  IntColumn get teamCount => integer()();
  TextColumn get snapshot => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [SavedPeladas])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'sorteiatime'));

  @override
  int get schemaVersion => 1;
}
