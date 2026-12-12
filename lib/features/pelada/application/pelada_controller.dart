import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../draw/application/draw_controller.dart';
import '../../import_list/application/roster_controller.dart';
import '../../match/application/match_controller.dart';
import '../../players/application/player_stats_controller.dart';
import '../../players/domain/player_stats.dart';
import '../../report/domain/pelada_report.dart';
import '../../teams/application/team_colors_controller.dart';

/// Dados da pelada atual: nome, data, valor por pessoa e se já foi
/// finalizada.
class PeladaInfo {
  const PeladaInfo({
    required this.id,
    required this.date,
    this.name = PeladaInfo.defaultName,
    this.pricePerPerson,
    this.finalized = false,
  });

  static const defaultName = 'Pelada';

  final String id;
  final String name;
  final DateTime date;
  final double? pricePerPerson;
  final bool finalized;

  PeladaInfo copyWith({
    String? name,
    double? pricePerPerson,
    bool clearPrice = false,
    bool? finalized,
  }) => PeladaInfo(
    id: id,
    date: date,
    name: name ?? this.name,
    pricePerPerson: clearPrice ? null : (pricePerPerson ?? this.pricePerPerson),
    finalized: finalized ?? this.finalized,
  );
}

class PeladaController extends Notifier<PeladaInfo> {
  // Lista nova (outros nomes) é outra pelada.
  @override
  PeladaInfo build() {
    ref.watch(
      rosterProvider.select((players) => players.map((p) => p.name).join('\n')),
    );
    final now = clock.now();
    return PeladaInfo(id: now.microsecondsSinceEpoch.toString(), date: now);
  }

  void rename(String name) {
    final clean = name.trim();
    state = state.copyWith(
      name: clean.isEmpty ? PeladaInfo.defaultName : clean,
    );
  }

  void setPrice(double? price) => state = price == null || price <= 0
      ? state.copyWith(clearPrice: true)
      : state.copyWith(pricePerPerson: price);

  /// Fechamento (PROJETO 3.9): a presença já está marcada na lista
  /// (todo mundo Presente, Faltou na mão); só trava a pelada como finalizada.
  void finalize() => state = state.copyWith(finalized: true);
}

final peladaProvider = NotifierProvider<PeladaController, PeladaInfo>(
  PeladaController.new,
);

/// Retrato da pelada atual (Resumo, PDF, planilha e histórico).
final currentReportProvider = Provider<PeladaReport>((ref) {
  final info = ref.watch(peladaProvider);
  final roster = ref.watch(rosterProvider);
  final stats = ref.watch(playerStatsProvider);
  final result = ref.watch(drawResultProvider);
  final colors = ref.watch(teamColorsProvider);
  final matches = ref.watch(matchProvider).finished;

  ReportPlayer player(int id, {bool reserve = false, int? team}) =>
      ReportPlayer(
        name: roster[id].name,
        isStar: roster[id].isStar,
        isReserve: reserve,
        team: team == null ? null : colors[team],
        stats: stats[id] ?? PlayerStats.empty,
      );

  final placed = <int>{};
  final teams = <ReportTeam>[];
  for (final team in result?.teams ?? const []) {
    final ids = [
      for (final p in team.players)
        if (p.id < roster.length) (p.id, false),
      for (final p in team.reserves)
        if (p.id < roster.length) (p.id, true),
    ];
    placed.addAll(ids.map((e) => e.$1));
    teams.add(
      ReportTeam(
        color: colors[team.index],
        isIncomplete: team.isIncomplete,
        players: [
          for (final (id, reserve) in ids)
            player(id, reserve: reserve, team: team.index),
        ],
      ),
    );
  }

  return PeladaReport(
    id: info.id,
    name: info.name,
    date: info.date,
    pricePerPerson: info.pricePerPerson,
    teams: teams,
    outside: [
      for (var i = 0; i < roster.length; i++)
        if (!placed.contains(i)) player(i),
    ],
    matches: [
      for (final m in matches)
        if (m.teamA < teams.length && m.teamB < teams.length)
          ReportMatch(
            teamA: m.teamA,
            teamB: m.teamB,
            goalsA: m.goalsA,
            goalsB: m.goalsB,
          ),
    ],
  );
});
