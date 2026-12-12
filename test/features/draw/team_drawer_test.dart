import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/draw/domain/draw_models.dart';
import 'package:sorteia_time/features/draw/domain/team_drawer.dart';

List<DrawPlayer> players(int count, {Set<int> stars = const {}}) => [
  for (var i = 0; i < count; i++)
    DrawPlayer(id: i, name: 'Jogador $i', isStar: stars.contains(i)),
];

Set<int> idsOf(DrawResult r) => {
  for (final t in r.teams) ...[
    for (final p in t.players) p.id,
    for (final p in t.reserves) p.id,
  ],
};

void main() {
  group('DrawSummary', () {
    test('calcula quem sobra', () {
      const config = DrawConfig(teamCount: 3, playersPerTeam: 5);
      final summary = DrawSummary(totalPlayers: 17, config: config);
      expect(summary.leftover, 2);
      expect(summary.missing, 0);
      expect(summary.canDraw, isTrue);
    });

    test('calcula quem falta e sugere menos times', () {
      const config = DrawConfig(teamCount: 4, playersPerTeam: 5);
      final summary = DrawSummary(totalPlayers: 16, config: config);
      expect(summary.missing, 4);
      expect(summary.canDraw, isFalse);
      expect(summary.suggestion?.teamCount, 3);
      expect(summary.suggestion?.playersPerTeam, 5);
    });

    test('sugere times menores quando não dá nem 2 times', () {
      const config = DrawConfig(teamCount: 2, playersPerTeam: 5);
      final summary = DrawSummary(totalPlayers: 7, config: config);
      expect(summary.suggestion?.teamCount, 2);
      expect(summary.suggestion?.playersPerTeam, 3);
    });

    test('configuração sugerida usa times de 5', () {
      final config = DrawConfig.suggested(17);
      expect(config.teamCount, 3);
      expect(config.playersPerTeam, 5);
      expect(DrawConfig.suggested(4).teamCount, DrawConfig.minTeams);
    });

    test('copyWith respeita os limites', () {
      const config = DrawConfig(teamCount: 2, playersPerTeam: 1);
      expect(config.copyWith(teamCount: 1).teamCount, DrawConfig.minTeams);
      expect(
        config.copyWith(playersPerTeam: 0).playersPerTeam,
        DrawConfig.minPlayersPerTeam,
      );
      expect(config.copyWith(teamCount: 99).teamCount, DrawConfig.maxTeams);
    });
  });

  group('TeamDrawer', () {
    test('monta times completos sem repetir ninguém', () {
      final result = TeamDrawer(Random(1))
          .draw(players(15), const DrawConfig(teamCount: 3, playersPerTeam: 5));
      expect(result.teams, hasLength(3));
      expect(result.teams.every((t) => t.players.length == 5), isTrue);
      expect(idsOf(result), hasLength(15));
      expect(result.rotation, isEmpty);
    });

    test('rodízio: quem sobra vira reserva em times diferentes', () {
      final result = TeamDrawer(Random(2)).draw(
        players(17),
        const DrawConfig(
          teamCount: 3,
          playersPerTeam: 5,
          leftoverMode: LeftoverMode.rodizio,
        ),
      );
      expect(result.teams, hasLength(3));
      expect(result.teams.every((t) => t.players.length == 5), isTrue);
      expect(result.rotation, hasLength(2));
      expect(result.teams.where((t) => t.reserves.isNotEmpty), hasLength(2));
      expect(idsOf(result), hasLength(17));
    });

    test('rodízio com mais sobras que times distribui por igual', () {
      final result = TeamDrawer(Random(3)).draw(
        players(11),
        const DrawConfig(
          teamCount: 2,
          playersPerTeam: 3,
          leftoverMode: LeftoverMode.rodizio,
        ),
      );
      final sizes = result.teams.map((t) => t.reserves.length).toList()..sort();
      expect(sizes, [2, 3]);
    });

    test('time incompleto: quem sobra forma um time extra', () {
      final result = TeamDrawer(Random(4)).draw(
        players(17),
        const DrawConfig(
          teamCount: 3,
          playersPerTeam: 5,
          leftoverMode: LeftoverMode.timeIncompleto,
        ),
      );
      expect(result.teams, hasLength(4));
      expect(result.teams.last.isIncomplete, isTrue);
      expect(result.teams.last.players, hasLength(2));
      expect(result.teams.last.name, 'Time 4');
      expect(result.rotation, isEmpty);
      expect(idsOf(result), hasLength(17));
    });

    test('craques ficam em times diferentes', () {
      for (var seed = 0; seed < 50; seed++) {
        final result = TeamDrawer(Random(seed)).draw(
          players(15, stars: {0, 1, 2}),
          const DrawConfig(teamCount: 3, playersPerTeam: 5),
        );
        for (final team in result.teams) {
          expect(team.players.where((p) => p.isStar), hasLength(1));
        }
      }
    });

    test('mais craques que times: divide de forma equilibrada', () {
      final result = TeamDrawer(Random(5)).draw(
        players(10, stars: {0, 1, 2, 3, 4}),
        const DrawConfig(teamCount: 2, playersPerTeam: 5),
      );
      final stars =
          result.teams
              .map((t) => t.players.where((p) => p.isStar).length)
              .toList()
            ..sort();
      expect(stars, [2, 3]);
    });

    test('mesma semente, mesmo sorteio', () {
      const config = DrawConfig(teamCount: 2, playersPerTeam: 4);
      final a = TeamDrawer(Random(7)).draw(players(8), config);
      final b = TeamDrawer(Random(7)).draw(players(8), config);
      expect(
        a.teams.map((t) => t.players.map((p) => p.id).toList()).toList(),
        b.teams.map((t) => t.players.map((p) => p.id).toList()).toList(),
      );
    });

    test('recusa quando falta gente', () {
      expect(
        () => TeamDrawer().draw(
          players(8),
          const DrawConfig(teamCount: 2, playersPerTeam: 5),
        ),
        throwsArgumentError,
      );
    });
  });
}
