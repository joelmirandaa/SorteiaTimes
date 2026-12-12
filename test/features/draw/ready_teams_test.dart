import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/draw/domain/draw_models.dart';
import 'package:sorteia_time/features/draw/domain/ready_teams_drawer.dart';
import 'package:sorteia_time/features/import_list/application/roster_controller.dart';
import 'package:sorteia_time/features/import_list/domain/list_parser.dart';
import 'package:sorteia_time/features/players/application/player_stats_controller.dart';

List<DrawPlayer> team(int from, int count) => [
  for (var i = from; i < from + count; i++) DrawPlayer(id: i, name: 'J$i'),
];

const twoTeams = '''
TIME 1
1. João Silva
2. Pedro Henrique
3. Lucas Oliveira
4. Gabriel Santos
5. Rafael Costa
6. Caio Souza

TIME 2
1. Matheus Almeida
2. Felipe Rodrigues
3. Bruno Martins
4. Gustavo Ferreira
5. André Carvalho
''';

void main() {
  group('ListParser: times na lista', () {
    const parser = ListParser();

    test('numeração que volta para o 1 começa outro time', () {
      final result = parser.parse('1. A\n2. B\n3. C\n1. D\n2. E');
      expect(result.groupCount, 2);
      expect(result.players.map((p) => p.group), [0, 0, 0, 1, 1]);
    });

    test('título "TIME 2" começa outro time', () {
      final result = parser.parse('1. A\n2. B\nTime Azul\n3. C\n4. D');
      expect(result.names, ['A', 'B', 'C', 'D']);
      expect(result.players.map((p) => p.group), [0, 0, 1, 1]);
    });

    test('lista com títulos de time e numeração reiniciada', () {
      final result = parser.parse(twoTeams);
      expect(result.players, hasLength(11));
      expect(result.groupCount, 2);
    });

    test('lista comum é um time só', () {
      expect(parser.parse('1. A\n2. B\n3. C').groupCount, 1);
      // Começar no 0 ou no -1 não é outro time.
      expect(parser.parse('-1. A\n0. B\n1. C\n2. D').groupCount, 1);
    });

    test('lista sem números com títulos de time', () {
      final result = parser.parse('Time A\nAna\nBia\nTime B\nCaio\nDavi');
      expect(result.names, ['Ana', 'Bia', 'Caio', 'Davi']);
      expect(result.players.map((p) => p.group), [0, 0, 1, 1]);
    });
  });

  group('ReadyTeamsDrawer', () {
    test('sorteia quem começa e o resto entra depois, no mesmo time', () {
      final result = ReadyTeamsDrawer(Random(1))
          .draw([team(0, 7), team(7, 5)], 5);
      expect(result.readyTeams, isTrue);
      expect(result.teams[0].players, hasLength(5));
      expect(result.teams[0].reserves, hasLength(2));
      expect(result.teams[1].players, hasLength(5));
      expect(result.teams[1].reserves, isEmpty);
      // Ninguém troca de time.
      final first = {
        ...result.teams[0].players,
        ...result.teams[0].reserves,
      }.map((p) => p.id);
      expect(first.toSet(), {0, 1, 2, 3, 4, 5, 6});
    });

    test('time com menos gente: todos começam', () {
      final result = ReadyTeamsDrawer(Random(2))
          .draw([team(0, 4), team(4, 6)], 5);
      expect(result.teams[0].players, hasLength(4));
      expect(result.teams[0].reserves, isEmpty);
      expect(result.teams[1].reserves, hasLength(1));
    });

    test('quem começa muda entre sorteios', () {
      final starters = {
        for (var seed = 0; seed < 20; seed++)
          ReadyTeamsDrawer(Random(seed))
              .draw([team(0, 7), team(7, 5)], 5)
              .teams[0]
              .reserves
              .map((p) => p.id)
              .join(','),
      };
      expect(starters.length, greaterThan(1));
    });

    test('precisa de 2 times com gente', () {
      expect(
        () => ReadyTeamsDrawer().draw([team(0, 5), const []], 5),
        throwsArgumentError,
      );
    });
  });

  group('Times prontos no app', () {
    late ProviderContainer c;
    setUp(() => c = ProviderContainer());
    tearDown(() => c.dispose());

    test('usa os times da lista e sorteia quem começa', () {
      c.read(rosterProvider.notifier).loadFromText(twoTeams);
      c.read(drawModeProvider.notifier).set(DrawMode.prontos);
      c.read(drawConfigProvider.notifier).setPlayersPerTeam(5);

      expect(c.read(listGroupCountProvider), 2);
      final teams = c.read(readyTeamPlayersProvider);
      expect(teams.map((t) => t.length), [6, 5]);

      expect(c.read(drawResultProvider.notifier).draw(), isTrue);
      final result = c.read(drawResultProvider)!;
      expect(result.readyTeams, isTrue);
      expect(result.teams[0].reserves, hasLength(1));
      expect(result.rotation, hasLength(1));
    });

    test('lista sem times divide no meio e dá para mover', () {
      c
          .read(rosterProvider.notifier)
          .loadFromText([for (var i = 1; i <= 10; i++) '$i. J$i'].join('\n'));
      expect(c.read(readyTeamPlayersProvider).map((t) => t.length), [5, 5]);
      c.read(readyTeamsProvider.notifier).move(0);
      expect(c.read(readyTeamPlayersProvider).map((t) => t.length), [4, 6]);
    });

    test('quem faltou fica fora dos times prontos', () {
      c.read(rosterProvider.notifier).loadFromText(twoTeams);
      c.read(playerStatsProvider.notifier).toggleAbsent(0);
      expect(c.read(readyTeamPlayersProvider).map((t) => t.length), [5, 5]);
    });

    test('menos times junta os jogadores no último', () {
      c.read(rosterProvider.notifier).loadFromText(twoTeams);
      c.read(readyTeamsProvider.notifier).setTeamCount(3);
      c.read(readyTeamsProvider.notifier).move(10); // 2º time -> 3º
      c.read(readyTeamsProvider.notifier).setTeamCount(2);
      expect(c.read(readyTeamPlayersProvider).map((t) => t.length), [6, 5]);
    });
  });
}
