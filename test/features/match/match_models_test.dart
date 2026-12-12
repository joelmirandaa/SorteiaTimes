import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/match/domain/match_models.dart';

MatchRecord game(int a, int b, int goalsA, int goalsB) => MatchRecord(
  teamA: a,
  teamB: b,
  startedAt: DateTime(2026, 12, 11, 20),
  goals: [
    for (var i = 0; i < goalsA; i++) MatchGoal(teamIndex: a),
    for (var i = 0; i < goalsB; i++) MatchGoal(teamIndex: b),
  ],
);

void main() {
  group('MatchRecord', () {
    test('placar, vencedor e empate', () {
      expect(game(0, 1, 2, 1).winner, 0);
      expect(game(0, 1, 0, 3).winner, 1);
      expect(game(0, 1, 1, 1).isDraw, isTrue);
      expect(game(0, 1, 1, 1).winner, isNull);
    });

    test('tira o último gol do jogador', () {
      final m = MatchRecord(
        teamA: 0,
        teamB: 1,
        startedAt: DateTime(2026),
        goals: const [
          MatchGoal(teamIndex: 0, playerId: 3),
          MatchGoal(teamIndex: 1, playerId: 7),
          MatchGoal(teamIndex: 0, playerId: 3),
        ],
      );
      final after = m.removeLastGoal((g) => g.playerId == 3);
      expect(after.goalsA, 1);
      expect(after.goalsB, 1);
      expect(identical(m.removeLastGoal((g) => g.playerId == 99), m), isTrue);
    });
  });

  group('standings', () {
    test('soma vitórias, empates, derrotas e gols', () {
      final table = standings(3, [
        game(0, 1, 2, 1),
        game(2, 0, 0, 0),
        game(1, 2, 3, 0),
      ]);
      final byTeam = {for (final s in table) s.teamIndex: s};
      expect(byTeam[0]!.wins, 1);
      expect(byTeam[0]!.draws, 1);
      expect(byTeam[0]!.goalsFor, 2);
      expect(byTeam[0]!.goalsAgainst, 1);
      expect(byTeam[1]!.wins, 1);
      expect(byTeam[1]!.losses, 1);
      expect(byTeam[2]!.played, 2);
      expect(byTeam[2]!.points, 1);
    });

    test('ordena por vitórias, depois pontos, saldo e gols', () {
      final table = standings(3, [
        game(0, 1, 1, 0),
        game(1, 2, 5, 0),
        game(2, 0, 1, 1),
      ]);
      // 0: 1V 1E (4 pts); 1: 1V 1D (3 pts); 2: 1E 1D.
      expect(table.map((s) => s.teamIndex), [0, 1, 2]);
    });

    test('sem partidas, todo mundo zerado na ordem dos times', () {
      final table = standings(2, const []);
      expect(table.map((s) => s.teamIndex), [0, 1]);
      expect(table.every((s) => s.played == 0), isTrue);
    });
  });
}
