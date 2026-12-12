import 'dart:math';

import 'draw_models.dart';

/// Times prontos (docs/PROJETO.md, 3.2): os times já vêm formados e o app
/// só sorteia, em cada time, quem começa jogando. Quem sobra fica no rodízio
/// do próprio time, na ordem sorteada de entrada (1º, 2º...).
class ReadyTeamsDrawer {
  ReadyTeamsDrawer([Random? random]) : _random = random ?? Random();

  final Random _random;

  DrawResult draw(List<List<DrawPlayer>> teams, int playersPerTeam) {
    final filled = teams.where((t) => t.isNotEmpty).length;
    if (filled < DrawConfig.minTeams) {
      throw ArgumentError('Precisa de pelo menos 2 times com jogadores.');
    }
    return DrawResult(
      config: DrawConfig(
        teamCount: teams.length,
        playersPerTeam: playersPerTeam,
        leftoverMode: LeftoverMode.rodizio,
      ),
      readyTeams: true,
      teams: [
        for (var i = 0; i < teams.length; i++)
          _team(i, [...teams[i]]..shuffle(_random), playersPerTeam),
      ],
    );
  }

  DrawnTeam _team(int index, List<DrawPlayer> shuffled, int perTeam) =>
      DrawnTeam(
        index: index,
        players: shuffled.take(perTeam).toList(),
        reserves: shuffled.skip(perTeam).toList(),
      );
}
