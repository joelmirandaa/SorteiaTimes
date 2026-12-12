/// Partidas da pelada e classificação dos times (docs/PROJETO.md, 3.7).
library;

/// Um gol na partida. [playerId] nulo = gol sem autor marcado.
class MatchGoal {
  const MatchGoal({required this.teamIndex, this.playerId});

  final int teamIndex;
  final int? playerId;
}

/// Uma partida: Time A × Time B (índices dos times do sorteio).
class MatchRecord {
  const MatchRecord({
    required this.teamA,
    required this.teamB,
    required this.startedAt,
    this.goals = const [],
    this.endedAt,
  });

  final int teamA;
  final int teamB;
  final List<MatchGoal> goals;
  final DateTime startedAt;
  final DateTime? endedAt;

  int goalsOf(int team) => goals.where((g) => g.teamIndex == team).length;

  int get goalsA => goalsOf(teamA);
  int get goalsB => goalsOf(teamB);

  bool involves(int team) => team == teamA || team == teamB;

  bool get isDraw => goalsA == goalsB;

  /// Índice do time vencedor, ou nulo no empate.
  int? get winner => isDraw ? null : (goalsA > goalsB ? teamA : teamB);

  MatchRecord copyWith({List<MatchGoal>? goals, DateTime? endedAt}) =>
      MatchRecord(
        teamA: teamA,
        teamB: teamB,
        startedAt: startedAt,
        goals: goals ?? this.goals,
        endedAt: endedAt ?? this.endedAt,
      );

  MatchRecord addGoal(MatchGoal goal) => copyWith(goals: [...goals, goal]);

  /// Tira o último gol que bate com o filtro. Devolve a mesma partida se
  /// não achar nenhum.
  MatchRecord removeLastGoal(bool Function(MatchGoal goal) test) {
    final index = goals.lastIndexWhere(test);
    if (index < 0) return this;
    return copyWith(goals: [...goals]..removeAt(index));
  }
}

/// Linha da classificação de um time.
class TeamStanding {
  const TeamStanding({
    required this.teamIndex,
    this.played = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.goalsFor = 0,
    this.goalsAgainst = 0,
  });

  final int teamIndex;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;

  /// 3 por vitória, 1 por empate.
  int get points => wins * 3 + draws;

  int get goalDifference => goalsFor - goalsAgainst;

  TeamStanding _add({required int scored, required int conceded}) =>
      TeamStanding(
        teamIndex: teamIndex,
        played: played + 1,
        wins: wins + (scored > conceded ? 1 : 0),
        draws: draws + (scored == conceded ? 1 : 0),
        losses: losses + (scored < conceded ? 1 : 0),
        goalsFor: goalsFor + scored,
        goalsAgainst: goalsAgainst + conceded,
      );
}

/// Classificação dos times: mais vitórias, depois pontos, saldo e gols.
List<TeamStanding> standings(int teamCount, Iterable<MatchRecord> matches) {
  final table = [
    for (var i = 0; i < teamCount; i++) TeamStanding(teamIndex: i),
  ];
  for (final m in matches) {
    if (m.teamA >= teamCount || m.teamB >= teamCount) continue;
    table[m.teamA] = table[m.teamA]._add(scored: m.goalsA, conceded: m.goalsB);
    table[m.teamB] = table[m.teamB]._add(scored: m.goalsB, conceded: m.goalsA);
  }
  table.sort(compareStandings);
  return table;
}

int compareStandings(TeamStanding a, TeamStanding b) {
  for (final diff in [
    b.wins - a.wins,
    b.points - a.points,
    b.goalDifference - a.goalDifference,
    b.goalsFor - a.goalsFor,
  ]) {
    if (diff != 0) return diff;
  }
  return a.teamIndex - b.teamIndex;
}
