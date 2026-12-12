import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/app/theme/team_colors.dart';
import 'package:sorteia_time/features/players/domain/player_stats.dart';
import 'package:sorteia_time/features/report/domain/pelada_report.dart';

ReportPlayer p(
  String name, {
  int goals = 0,
  int yellow = 0,
  int red = 0,
  Payment payment = Payment.unpaid,
  Presence mark = Presence.unmarked,
  TeamColor? team,
  bool reserve = false,
  bool star = false,
}) => ReportPlayer(
  name: name,
  isStar: star,
  isReserve: reserve,
  team: team,
  stats: PlayerStats(
    goals: goals,
    yellowCards: yellow,
    redCards: red,
    payment: payment,
    mark: mark,
  ),
);

PeladaReport sample({List<ReportMatch> matches = const []}) => PeladaReport(
  id: '1',
  name: 'Associação Boleragem',
  date: DateTime(2026, 10, 30),
  pricePerPerson: 10,
  teams: [
    ReportTeam(
      color: TeamColor.vermelho,
      players: [
        p('Joel', goals: 2, payment: Payment.pix, star: true),
        p('Miguel', goals: 1, yellow: 1, payment: Payment.cash),
        p('Lucas', mark: Presence.absent),
        p('Renato', reserve: true, payment: Payment.pix),
      ],
    ),
    ReportTeam(
      color: TeamColor.amarelo,
      players: [
        p('Pedro', goals: 2, yellow: 1, red: 1),
        p('Gabriel', payment: Payment.pix),
        p('Davi', yellow: 1),
      ],
    ),
  ],
  outside: [p('Mike', mark: Presence.absent)],
  matches: matches,
);

void main() {
  group('ReportHighlights', () {
    test('artilheiros empatados, mais cartões, pagamentos e faltas', () {
      final h = sample().highlights;
      expect(h.topScorers.map((p) => p.name), ['Joel', 'Pedro']);
      expect(h.topGoals, 2);
      expect(h.mostCards.map((p) => p.name), ['Pedro']);
      expect(h.paid, 4);
      expect(h.pix, 3);
      expect(h.cash, 1);
      expect(h.totalPix, 30);
      expect(h.pending.map((p) => p.name), ['Pedro', 'Davi']);
      expect(h.absent.map((p) => p.name), ['Lucas', 'Mike']);
    });

    test('sem partidas, melhor time é o de mais gols', () {
      final h = sample().highlights;
      expect(h.bestTeam!.color, TeamColor.vermelho);
      expect(h.bestTeamByWins, isFalse);
      expect(h.bestTeamGoals, 3);
    });

    test('com partidas, melhor time é o de mais vitórias', () {
      final h = sample(
        matches: const [
          ReportMatch(teamA: 0, teamB: 1, goalsA: 0, goalsB: 1),
          ReportMatch(teamA: 1, teamB: 0, goalsA: 2, goalsB: 1),
        ],
      ).highlights;
      expect(h.bestTeam!.color, TeamColor.amarelo);
      expect(h.bestTeamByWins, isTrue);
      expect(h.bestTeamWins, 2);
      expect(h.bestTeamGoals, 3);
    });

    test('pelada sem gols nem cartões não inventa destaque', () {
      final empty = PeladaReport(
        id: '2',
        name: 'Pelada',
        date: DateTime(2026),
        teams: [
          ReportTeam(color: TeamColor.azul, players: [p('A'), p('B')]),
        ],
      );
      final h = empty.highlights;
      expect(h.bestTeam, isNull);
      expect(h.topScorers, isEmpty);
      expect(h.mostCards, isEmpty);
      expect(h.pending.length, 2);
    });
  });

  test('ida e volta em JSON não perde nada', () {
    final report = sample(
      matches: const [ReportMatch(teamA: 0, teamB: 1, goalsA: 3, goalsB: 2)],
    );
    final copy = PeladaReport.fromJson(report.toJson());
    expect(copy.name, report.name);
    expect(copy.date, report.date);
    expect(copy.pricePerPerson, 10);
    expect(copy.teams.length, 2);
    expect(copy.teams[0].color, TeamColor.vermelho);
    expect(copy.teams[0].players[0].isStar, isTrue);
    expect(copy.teams[0].players[3].isReserve, isTrue);
    expect(copy.teams[0].players[1].stats, report.teams[0].players[1].stats);
    expect(copy.outside.single.isAbsent, isTrue);
    expect(copy.matches.single.goalsA, 3);
  });

  test('formatos de data e dinheiro', () {
    expect(formatDate(DateTime(2026, 10, 3)), '03/10/2026');
    expect(weekdayName(DateTime(2026, 10, 30)), 'Sexta-feira');
    expect(formatMoney(10), r'R$ 10,00');
    expect(formatMoney(1234.5), r'R$ 1.234,50');
  });
}
