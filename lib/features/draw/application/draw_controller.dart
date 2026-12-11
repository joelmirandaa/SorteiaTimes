import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../import_list/application/roster_controller.dart';
import '../../players/application/player_stats_controller.dart';
import '../domain/draw_models.dart';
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

/// Resultado do último sorteio.
class DrawResultController extends Notifier<DrawResult?> {
  final TeamDrawer _drawer = TeamDrawer();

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
  bool draw() {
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
