import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../import_list/application/roster_controller.dart';
import '../../players/application/player_stats_controller.dart';
import '../domain/draw_models.dart';
import '../domain/ready_teams_drawer.dart';
import '../domain/team_drawer.dart';

/// Jogadores da lista prontos para o sorteio. Quem faltou fica de fora.
final drawPlayersProvider = Provider<List<DrawPlayer>>((ref) {
  final roster = ref.watch(rosterProvider);
  final absent = ref.watch(absentIdsProvider);
  return [
    for (var i = 0; i < roster.length; i++)
      if (!absent.contains(i))
        DrawPlayer(id: i, name: roster[i].name, isStar: roster[i].isStar),
  ];
});

/// Configuração do sorteio escolhida na tela.
class DrawConfigController extends Notifier<DrawConfig> {
  // Lista nova (outra quantidade de jogadores) volta para a sugestão.
  // Marcar falta não mexe no que foi escolhido: só o resumo muda.
  @override
  DrawConfig build() {
    ref.watch(rosterProvider.select((players) => players.length));
    return DrawConfig.suggested(ref.read(drawPlayersProvider).length);
  }

  void setTeamCount(int value) => state = state.copyWith(teamCount: value);

  void setPlayersPerTeam(int value) =>
      state = state.copyWith(playersPerTeam: value);

  void setLeftoverMode(LeftoverMode mode) =>
      state = state.copyWith(leftoverMode: mode);

  void apply(DrawConfig config) => state = config;
}

final drawConfigProvider = NotifierProvider<DrawConfigController, DrawConfig>(
  DrawConfigController.new,
);

/// Conta de sobras e faltas para a configuração atual.
final drawSummaryProvider = Provider<DrawSummary>((ref) {
  return DrawSummary(
    totalPlayers: ref.watch(drawPlayersProvider).length,
    config: ref.watch(drawConfigProvider),
  );
});

/// Sortear times (principal) ou Times prontos (secundário).
class DrawModeController extends Notifier<DrawMode> {
  // Lista nova volta para o sorteio normal.
  @override
  DrawMode build() {
    ref.watch(rosterProvider.select((players) => players.length));
    return DrawMode.sortear;
  }

  void set(DrawMode mode) => state = mode;
}

final drawModeProvider = NotifierProvider<DrawModeController, DrawMode>(
  DrawModeController.new,
);

/// Times prontos: em que time está cada jogador da lista (pela posição).
class ReadyTeams {
  const ReadyTeams({required this.teamCount, required this.teamOf});

  final int teamCount;

  /// Índice do time de cada jogador, na ordem da lista.
  final List<int> teamOf;
}

class ReadyTeamsController extends Notifier<ReadyTeams> {
  // Começa com os blocos da lista colada ("TIME 1", "TIME 2" ou numeração
  // que volta para o 1). Sem blocos, divide a lista no meio.
  @override
  ReadyTeams build() {
    ref.watch(
      rosterProvider.select(
        (players) => players.map((p) => '${p.group}|${p.name}').join('\n'),
      ),
    );
    final roster = ref.read(rosterProvider);
    final groups = roster.isEmpty
        ? 0
        : roster.map((p) => p.group).reduce((a, b) => a > b ? a : b) + 1;
    if (groups >= DrawConfig.minTeams) {
      final count = groups.clamp(DrawConfig.minTeams, DrawConfig.maxTeams);
      return ReadyTeams(
        teamCount: count,
        teamOf: [for (final p in roster) p.group.clamp(0, count - 1)],
      );
    }
    final half = (roster.length + 1) ~/ 2;
    return ReadyTeams(
      teamCount: DrawConfig.minTeams,
      teamOf: [for (var i = 0; i < roster.length; i++) i < half ? 0 : 1],
    );
  }

  /// Passa o jogador para o próximo time.
  void move(int id) {
    if (id < 0 || id >= state.teamOf.length) return;
    final teamOf = [...state.teamOf];
    teamOf[id] = (teamOf[id] + 1) % state.teamCount;
    state = ReadyTeams(teamCount: state.teamCount, teamOf: teamOf);
  }

  /// Muda a quantidade de times. Quem estava num time que sumiu vai para o
  /// último.
  void setTeamCount(int value) {
    final count = value.clamp(DrawConfig.minTeams, DrawConfig.maxTeams);
    state = ReadyTeams(
      teamCount: count,
      teamOf: [for (final t in state.teamOf) t < count ? t : count - 1],
    );
  }
}

final readyTeamsProvider = NotifierProvider<ReadyTeamsController, ReadyTeams>(
  ReadyTeamsController.new,
);

/// Quantos blocos (times) a lista colada tinha.
final listGroupCountProvider = Provider<int>((ref) {
  final roster = ref.watch(rosterProvider);
  if (roster.isEmpty) return 0;
  return roster.map((p) => p.group).reduce((a, b) => a > b ? a : b) + 1;
});

/// Jogadores de cada time pronto. Quem faltou fica de fora.
final readyTeamPlayersProvider = Provider<List<List<DrawPlayer>>>((ref) {
  final ready = ref.watch(readyTeamsProvider);
  final teams = List.generate(ready.teamCount, (_) => <DrawPlayer>[]);
  for (final player in ref.watch(drawPlayersProvider)) {
    if (player.id < ready.teamOf.length) {
      teams[ready.teamOf[player.id]].add(player);
    }
  }
  return teams;
});

/// Dá para sortear com os times prontos: pelo menos 2 times com gente.
final canDrawReadyProvider = Provider<bool>((ref) {
  final teams = ref.watch(readyTeamPlayersProvider);
  return teams.where((t) => t.isNotEmpty).length >= DrawConfig.minTeams;
});

/// Resultado do último sorteio.
class DrawResultController extends Notifier<DrawResult?> {
  final TeamDrawer _drawer = TeamDrawer();
  final ReadyTeamsDrawer _readyDrawer = ReadyTeamsDrawer();

  // Mudou a lista (nomes ou quantidade), o sorteio anterior deixa de valer.
  // Marcar craque não apaga o sorteio: vale no próximo "Sortear de novo".
  @override
  DrawResult? build() {
    ref.watch(
      rosterProvider.select((players) => players.map((p) => p.name).join('\n')),
    );
    return null;
  }

  /// Sorteia com a configuração atual. Devolve `false` se faltar gente.
  /// Em Times prontos, sorteia quem começa em cada time.
  bool draw() {
    if (ref.read(drawModeProvider) == DrawMode.prontos) {
      if (!ref.read(canDrawReadyProvider)) return false;
      state = _readyDrawer.draw(
        ref.read(readyTeamPlayersProvider),
        ref.read(drawConfigProvider).playersPerTeam,
      );
      return true;
    }
    final summary = ref.read(drawSummaryProvider);
    if (!summary.canDraw) return false;
    state = _drawer.draw(ref.read(drawPlayersProvider), summary.config);
    return true;
  }

  void clear() => state = null;
}

final drawResultProvider = NotifierProvider<DrawResultController, DrawResult?>(
  DrawResultController.new,
);
