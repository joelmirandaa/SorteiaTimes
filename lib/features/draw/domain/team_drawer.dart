import 'dart:math';

import 'draw_models.dart';

/// Sorteia os times (docs/PROJETO.md, seção 8).
///
/// 1. Embaralha craques e distribui um por time, sempre no time com menos
///    craques (assim eles nunca ficam juntos enquanto houver time sem craque).
/// 2. Embaralha os demais e completa os times, sempre no time com menos
///    jogadores.
/// 3. Quem sobra vai para o rodízio (reserva de cada time, em sequência) ou
///    forma um time incompleto.
class TeamDrawer {
  TeamDrawer([Random? random]) : _random = random ?? Random();

  final Random _random;

  DrawResult draw(List<DrawPlayer> players, DrawConfig config) {
    final summary = DrawSummary(totalPlayers: players.length, config: config);
    if (!summary.canDraw) {
      throw ArgumentError(
        'Faltam ${summary.missing} jogadores para '
        '${config.teamCount} times de ${config.playersPerTeam}.',
      );
    }

    final stars = [...players.where((p) => p.isStar)]..shuffle(_random);
    final others = [...players.where((p) => !p.isStar)]..shuffle(_random);

    final teams = List.generate(config.teamCount, (_) => <DrawPlayer>[]);
    final starCount = List.filled(config.teamCount, 0);
    final leftovers = <DrawPlayer>[];

    // Índice do time com menos itens; empate decidido no sorteio.
    int pick(List<int> Function() sizes, bool Function(int) available) {
      final counts = sizes();
      final candidates = [
        for (var i = 0; i < config.teamCount; i++)
          if (available(i)) i,
      ];
      if (candidates.isEmpty) return -1;
      final least = candidates.map((i) => counts[i]).reduce(min);
      final tied = candidates.where((i) => counts[i] == least).toList();
      return tied[_random.nextInt(tied.length)];
    }

    bool hasRoom(int i) => teams[i].length < config.playersPerTeam;

    for (final star in stars) {
      final i = pick(() => starCount, hasRoom);
      if (i < 0) {
        leftovers.add(star);
        continue;
      }
      teams[i].add(star);
      starCount[i]++;
    }

    for (final player in others) {
      final i = pick(() => [for (final t in teams) t.length], hasRoom);
      if (i < 0) {
        leftovers.add(player);
        continue;
      }
      teams[i].add(player);
    }

    final result = <DrawnTeam>[];
    if (leftovers.isEmpty ||
        config.leftoverMode == LeftoverMode.timeIncompleto) {
      for (var i = 0; i < teams.length; i++) {
        result.add(DrawnTeam(index: i, players: teams[i]));
      }
      if (leftovers.isNotEmpty) {
        result.add(
          DrawnTeam(
            index: teams.length,
            players: leftovers,
            isIncomplete: true,
          ),
        );
      }
    } else {
      // Rodízio: cada reserva entra num time, em sequência a partir de um
      // time sorteado, para dividir as trocas entre os times.
      final reserves = List.generate(config.teamCount, (_) => <DrawPlayer>[]);
      final start = _random.nextInt(config.teamCount);
      for (var k = 0; k < leftovers.length; k++) {
        reserves[(start + k) % config.teamCount].add(leftovers[k]);
      }
      for (var i = 0; i < teams.length; i++) {
        result.add(
          DrawnTeam(index: i, players: teams[i], reserves: reserves[i]),
        );
      }
    }

    return DrawResult(config: config, teams: result);
  }
}
