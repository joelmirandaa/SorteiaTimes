import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../import_list/application/roster_controller.dart';
import '../domain/draw_models.dart';
import '../domain/team_drawer.dart';

/// Jogadores da lista prontos para o sorteio.
final drawPlayersProvider = Provider<List<DrawPlayer>>((ref) {
  final roster = ref.watch(rosterProvider);
  return [
    for (var i = 0; i < roster.length; i++)
      DrawPlayer(id: i, name: roster[i].name),
  ];
});

/// Configuração do sorteio escolhida na tela.
class DrawConfigController extends Notifier<DrawConfig> {
  // Lista nova (outra quantidade de jogadores) volta para a sugestão.
  @override
  DrawConfig build() => DrawConfig.suggested(
    ref.watch(drawPlayersProvider.select((players) => players.length)),
  );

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

  // Mudou a lista, o sorteio anterior deixa de valer.
  @override
  DrawResult? build() {
    ref.watch(drawPlayersProvider);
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
