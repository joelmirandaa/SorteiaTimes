import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/data/database/app_database.dart';
import 'package:sorteia_time/features/history/application/history_repository.dart';
import 'package:sorteia_time/features/report/domain/pelada_report.dart';

import '../../support/sample_report.dart';

void main() {
  late AppDatabase db;
  late DriftHistoryRepository repo;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftHistoryRepository(db);
  });
  tearDown(() => db.close());

  PeladaReport copy(String id, DateTime date, {String name = 'Outra'}) =>
      PeladaReport.fromJson({
        ...sampleReport().toJson(),
        'id': id,
        'name': name,
        'date': date.toIso8601String(),
      });

  test('salva e lê o retrato inteiro de volta', () async {
    final report = sampleReport();
    await repo.save(report);
    final back = await repo.get(report.id);
    expect(back, isNotNull);
    expect(back!.toJson(), report.toJson());
    expect(back.highlights.topGoals, 3);
  });

  test('finalizar de novo atualiza em vez de duplicar', () async {
    await repo.save(sampleReport());
    await repo.save(copy('sample', DateTime(2026, 12, 11), name: 'Nova'));
    final all = await repo.getAll();
    expect(all, hasLength(1));
    expect(all.single.name, 'Nova');
  });

  test('lista da mais recente para a mais antiga e exclui', () async {
    await repo.save(copy('a', DateTime(2026, 11, 1)));
    await repo.save(copy('b', DateTime(2026, 12, 1)));
    var entries = await repo.watchAll().first;
    expect(entries.map((e) => e.id), ['b', 'a']);
    expect(entries.first.playerCount, sampleReport().allPlayers.length);
    expect(entries.first.teamCount, 3);

    await repo.delete('b');
    entries = await repo.watchAll().first;
    expect(entries.map((e) => e.id), ['a']);
    expect(await repo.get('b'), isNull);
  });
}
