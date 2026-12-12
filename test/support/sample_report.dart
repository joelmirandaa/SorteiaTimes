import 'package:sorteia_time/app/theme/team_colors.dart';
import 'package:sorteia_time/features/players/domain/player_stats.dart';
import 'package:sorteia_time/features/report/domain/pelada_report.dart';

/// Pelada de exemplo: 3 times de 5, 2 no rodízio e 1 fora do sorteio.
PeladaReport sampleReport() {
  ReportPlayer p(
    String name,
    TeamColor team, {
    int goals = 0,
    int yellow = 0,
    int red = 0,
    Payment pay = Payment.unpaid,
    Presence mark = Presence.unmarked,
    bool star = false,
    bool reserve = false,
  }) => ReportPlayer(
    name: name,
    team: team,
    isStar: star,
    isReserve: reserve,
    stats: PlayerStats(
      goals: goals,
      yellowCards: yellow,
      redCards: red,
      payment: pay,
      mark: mark,
    ),
  );

  const v = TeamColor.vermelho;
  const a = TeamColor.amarelo;
  const z = TeamColor.azul;
  return PeladaReport(
    id: 'sample',
    name: 'Associação Boleragem',
    date: DateTime(2026, 12, 11),
    pricePerPerson: 10,
    teams: [
      ReportTeam(
        color: v,
        players: [
          p('Joel Marcel Miranda', v, goals: 3, pay: Payment.pix, star: true),
          p('Miguel', v, goals: 1, pay: Payment.cash),
          p('Arthur', v, yellow: 1, pay: Payment.pix),
          p('Pedro Henrique', v, pay: Payment.pix),
          p('Lucas', v, mark: Presence.absent),
          p('Thiago', v, reserve: true, pay: Payment.cash),
        ],
      ),
      ReportTeam(
        color: a,
        players: [
          p('Gabriel', a, goals: 2, pay: Payment.pix, star: true),
          p('Rafael', a, yellow: 1, red: 1, pay: Payment.cash),
          p('Matheus', a, goals: 1),
          p('Bruno', a, pay: Payment.pix),
          p('Felipe', a, mark: Presence.present),
        ],
      ),
      ReportTeam(
        color: z,
        players: [
          p('Diego', z, goals: 3, pay: Payment.pix),
          p('Renato', z, pay: Payment.pix),
          p('Igor', z, goals: 1, pay: Payment.cash),
          p('Caio', z, yellow: 1),
          p('Vinícius', z, reserve: true, mark: Presence.absent),
        ],
        isIncomplete: true,
      ),
    ],
    outside: const [ReportPlayer(name: 'Leandro')],
    matches: const [
      ReportMatch(teamA: 0, teamB: 1, goalsA: 2, goalsB: 1),
      ReportMatch(teamA: 2, teamB: 0, goalsA: 1, goalsB: 1),
      ReportMatch(teamA: 1, teamB: 2, goalsA: 2, goalsB: 3),
    ],
  );
}
