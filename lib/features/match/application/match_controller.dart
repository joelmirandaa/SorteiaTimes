import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../draw/application/draw_controller.dart';
import '../../import_list/application/roster_controller.dart';
import '../domain/match_models.dart';

/// Partidas da pelada: a que está rolando e as encerradas.
class MatchSession {
  const MatchSession({this.finished = const [], this.current});

  final List<MatchRecord> finished;
  final MatchRecord? current;

  MatchSession copyWith({
    List<MatchRecord>? finished,
    MatchRecord? current,
    bool clearCurrent = false,
  }) => MatchSession(
    finished: finished ?? this.finished,
    current: clearCurrent ? null : (current ?? this.current),
  );
}

class MatchController extends Notifier<MatchSession> {
  // Lista nova (outros nomes) começa sem partidas.
  @override
  MatchSession build() {
    ref.watch(
      rosterProvider.select((players) => players.map((p) => p.name).join('\n')),
    );
    return const MatchSession();
  }

  /// Começa uma partida nova. Se já tinha uma rolando, ela é encerrada.
  void start(int teamA, int teamB) {
    if (teamA == teamB) return;
    final finished = [
      ...state.finished,
      if (state.current != null) state.current!.copyWith(endedAt: clock.now()),
    ];
    state = MatchSession(
      finished: finished,
      current: MatchRecord(teamA: teamA, teamB: teamB, startedAt: clock.now()),
    );
  }

  /// Encerra a partida que está rolando e guarda o placar.
  void finish() {
    final current = state.current;
    if (current == null) return;
    state = MatchSession(
      finished: [
        ...state.finished,
        current.copyWith(endedAt: clock.now()),
      ],
    );
  }

  /// Desiste da partida que está rolando, sem guardar.
  void cancel() => state = state.copyWith(clearCurrent: true);

  void removeFinished(int index) {
    if (index < 0 || index >= state.finished.length) return;
    state = state.copyWith(finished: [...state.finished]..removeAt(index));
  }

  /// Time do jogador no sorteio (o rodízio conta para o time onde está).
  int? teamOf(int playerId) {
    final result = ref.read(drawResultProvider);
    if (result == null) return null;
    for (final team in result.teams) {
      if (team.players.any((p) => p.id == playerId) ||
          team.reserves.any((p) => p.id == playerId)) {
        return team.index;
      }
    }
    return null;
  }

  /// Gol do jogador: soma no placar se o time dele está na partida.
  /// Devolve `true` se entrou no placar.
  bool addPlayerGoal(int playerId) {
    final current = state.current;
    final team = teamOf(playerId);
    if (current == null || team == null || !current.involves(team)) {
      return false;
    }
    state = state.copyWith(
      current: current.addGoal(MatchGoal(teamIndex: team, playerId: playerId)),
    );
    return true;
  }

  /// Tira o último gol do jogador do placar. Devolve `true` se tirou.
  bool removePlayerGoal(int playerId) {
    final current = state.current;
    if (current == null) return false;
    final updated = current.removeLastGoal((g) => g.playerId == playerId);
    if (identical(updated, current)) return false;
    state = state.copyWith(current: updated);
    return true;
  }

  /// Gol do time sem autor marcado.
  void addTeamGoal(int team) {
    final current = state.current;
    if (current == null || !current.involves(team)) return;
    state = state.copyWith(
      current: current.addGoal(MatchGoal(teamIndex: team)),
    );
  }

  /// Tira o último gol do time. Devolve o gol tirado (para descontar do
  /// jogador, se tinha autor).
  MatchGoal? removeTeamGoal(int team) {
    final current = state.current;
    if (current == null) return null;
    final index = current.goals.lastIndexWhere((g) => g.teamIndex == team);
    if (index < 0) return null;
    final goal = current.goals[index];
    state = state.copyWith(
      current: current.copyWith(goals: [...current.goals]..removeAt(index)),
    );
    return goal;
  }
}

final matchProvider = NotifierProvider<MatchController, MatchSession>(
  MatchController.new,
);

/// Classificação dos times com as partidas encerradas.
final standingsProvider = Provider<List<TeamStanding>>((ref) {
  final result = ref.watch(drawResultProvider);
  if (result == null) return const [];
  return standings(result.teams.length, ref.watch(matchProvider).finished);
});
