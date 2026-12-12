import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../report/domain/pelada_report.dart';

/// Linha da lista "Peladas anteriores" (sem abrir o retrato inteiro).
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.name,
    required this.date,
    required this.playerCount,
    required this.teamCount,
  });

  final String id;
  final String name;
  final DateTime date;
  final int playerCount;
  final int teamCount;
}

/// Histórico de peladas finalizadas (PROJETO 3.11).
abstract class HistoryRepository {
  Stream<List<HistoryEntry>> watchAll();
  Future<PeladaReport?> get(String id);
  Future<List<PeladaReport>> getAll();

  /// Salva ou atualiza (mesmo id = finalizou de novo).
  Future<void> save(PeladaReport report);
  Future<void> delete(String id);
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => DriftHistoryRepository(ref.watch(databaseProvider)),
);

/// Lista do histórico, da mais recente para a mais antiga.
final historyProvider = StreamProvider<List<HistoryEntry>>(
  (ref) => ref.watch(historyRepositoryProvider).watchAll(),
);

class DriftHistoryRepository implements HistoryRepository {
  DriftHistoryRepository(this._db);

  final AppDatabase _db;

  HistoryEntry _entry(SavedPelada row) => HistoryEntry(
    id: row.id,
    name: row.name,
    date: row.date,
    playerCount: row.playerCount,
    teamCount: row.teamCount,
  );

  PeladaReport _report(SavedPelada row) => PeladaReport.fromJson(
    (jsonDecode(row.snapshot) as Map).cast<String, Object?>(),
  );

  SimpleSelectStatement<$SavedPeladasTable, SavedPelada> _ordered() =>
      _db.select(_db.savedPeladas)..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.savedAt),
      ]);

  @override
  Stream<List<HistoryEntry>> watchAll() =>
      _ordered().watch().map((rows) => rows.map(_entry).toList());

  @override
  Future<PeladaReport?> get(String id) async {
    final row = await (_db.select(
      _db.savedPeladas,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _report(row);
  }

  @override
  Future<List<PeladaReport>> getAll() async =>
      (await _ordered().get()).map(_report).toList();

  @override
  Future<void> save(PeladaReport report) => _db
      .into(_db.savedPeladas)
      .insertOnConflictUpdate(
        SavedPeladasCompanion.insert(
          id: report.id,
          name: report.name,
          date: report.date,
          savedAt: DateTime.now(),
          playerCount: report.allPlayers.length,
          teamCount: report.teams.length,
          snapshot: jsonEncode(report.toJson()),
        ),
      );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.savedPeladas)..where((t) => t.id.equals(id))).go();
}
