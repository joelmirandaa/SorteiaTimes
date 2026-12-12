import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:sorteia_time/features/history/application/history_repository.dart';
import 'package:sorteia_time/features/report/domain/pelada_report.dart';

/// Histórico em memória (os testes de tela não abrem SQLite).
class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository([List<PeladaReport> initial = const []]) {
    for (final r in initial) {
      _saved[r.id] = r;
    }
  }

  final _saved = <String, PeladaReport>{};
  final _changes = StreamController<void>.broadcast();

  Map<String, PeladaReport> get saved => Map.unmodifiable(_saved);

  List<PeladaReport> _ordered() =>
      _saved.values.toList()..sort((a, b) => b.date.compareTo(a.date));

  List<HistoryEntry> _entries() => [
    for (final r in _ordered())
      HistoryEntry(
        id: r.id,
        name: r.name,
        date: r.date,
        playerCount: r.allPlayers.length,
        teamCount: r.teams.length,
      ),
  ];

  @override
  Stream<List<HistoryEntry>> watchAll() async* {
    yield _entries();
    await for (final _ in _changes.stream) {
      yield _entries();
    }
  }

  @override
  Future<PeladaReport?> get(String id) async => _saved[id];

  @override
  Future<List<PeladaReport>> getAll() async => _ordered();

  @override
  Future<void> save(PeladaReport report) async {
    _saved[report.id] = report;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _saved.remove(id);
    _changes.add(null);
  }
}

/// Override padrão dos testes que abrem o app inteiro.
Override fakeHistory([FakeHistoryRepository? repo]) => historyRepositoryProvider
    .overrideWithValue(repo ?? FakeHistoryRepository());
