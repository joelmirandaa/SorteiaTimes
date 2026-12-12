/// Retrato completo de uma pelada: o que entra no Resumo, no PDF, na
/// planilha e no histórico (docs/PROJETO.md, 3.10 e 3.11).
///
/// É uma cópia dos dados (nomes, cores, números), sem ligação com o estado
/// da tela: assim a pelada salva no histórico não muda depois.
library;

import '../../../app/theme/team_colors.dart';
import '../../match/domain/match_models.dart';
import '../../players/domain/player_stats.dart';

class ReportPlayer {
  const ReportPlayer({
    required this.name,
    this.isStar = false,
    this.isReserve = false,
    this.team,
    this.stats = PlayerStats.empty,
  });

  final String name;
  final bool isStar;

  /// Está no rodízio do time.
  final bool isReserve;

  /// Cor do time (nulo = fora do sorteio).
  final TeamColor? team;
  final PlayerStats stats;

  int get goals => stats.goals;
  int get yellowCards => stats.yellowCards;
  int get redCards => stats.redCards;
  int get totalCards => yellowCards + redCards;
  Payment get payment => stats.payment;
  Presence get presence => stats.presence;
  bool get isAbsent => stats.isAbsent;

  Map<String, Object?> toJson() => {
    'name': name,
    'star': isStar,
    'reserve': isReserve,
    'team': team?.name,
    'goals': goals,
    'yellow': yellowCards,
    'red': redCards,
    'payment': payment.name,
    'mark': stats.mark.name,
  };

  factory ReportPlayer.fromJson(Map<String, Object?> json) => ReportPlayer(
    name: json['name'] as String,
    isStar: json['star'] as bool? ?? false,
    isReserve: json['reserve'] as bool? ?? false,
    team: _teamColor(json['team']),
    stats: PlayerStats(
      goals: json['goals'] as int? ?? 0,
      yellowCards: json['yellow'] as int? ?? 0,
      redCards: json['red'] as int? ?? 0,
      payment: Payment.values.asNameMap()[json['payment']] ?? Payment.unpaid,
      mark: Presence.values.asNameMap()[json['mark']] ?? Presence.unmarked,
    ),
  );
}

class ReportTeam {
  const ReportTeam({
    required this.color,
    required this.players,
    this.isIncomplete = false,
  });

  final TeamColor color;

  /// Titulares e, no fim, o rodízio ([ReportPlayer.isReserve]).
  final List<ReportPlayer> players;
  final bool isIncomplete;

  String get name => 'Time ${color.label}';

  List<ReportPlayer> get starters => [
    for (final p in players)
      if (!p.isReserve) p,
  ];

  List<ReportPlayer> get reserves => [
    for (final p in players)
      if (p.isReserve) p,
  ];

  int get goals => players.fold(0, (sum, p) => sum + p.goals);

  Map<String, Object?> toJson() => {
    'color': color.name,
    'incomplete': isIncomplete,
    'players': [for (final p in players) p.toJson()],
  };

  factory ReportTeam.fromJson(Map<String, Object?> json) => ReportTeam(
    color: _teamColor(json['color']) ?? TeamColor.preto,
    isIncomplete: json['incomplete'] as bool? ?? false,
    players: [
      for (final p in json['players'] as List? ?? const [])
        ReportPlayer.fromJson((p as Map).cast<String, Object?>()),
    ],
  );
}

/// Partida encerrada: índices em [PeladaReport.teams].
class ReportMatch {
  const ReportMatch({
    required this.teamA,
    required this.teamB,
    required this.goalsA,
    required this.goalsB,
  });

  final int teamA;
  final int teamB;
  final int goalsA;
  final int goalsB;

  MatchRecord toRecord() => MatchRecord(
    teamA: teamA,
    teamB: teamB,
    startedAt: DateTime(2000),
    goals: [
      for (var i = 0; i < goalsA; i++) MatchGoal(teamIndex: teamA),
      for (var i = 0; i < goalsB; i++) MatchGoal(teamIndex: teamB),
    ],
  );

  Map<String, Object?> toJson() => {
    'a': teamA,
    'b': teamB,
    'goalsA': goalsA,
    'goalsB': goalsB,
  };

  factory ReportMatch.fromJson(Map<String, Object?> json) => ReportMatch(
    teamA: json['a'] as int,
    teamB: json['b'] as int,
    goalsA: json['goalsA'] as int? ?? 0,
    goalsB: json['goalsB'] as int? ?? 0,
  );
}

class PeladaReport {
  const PeladaReport({
    required this.id,
    required this.name,
    required this.date,
    this.pricePerPerson,
    this.teams = const [],
    this.outside = const [],
    this.matches = const [],
  });

  /// Identifica a pelada no histórico.
  final String id;
  final String name;
  final DateTime date;

  /// Valor por pessoa (opcional), em reais.
  final double? pricePerPerson;
  final List<ReportTeam> teams;

  /// Quem não entrou em nenhum time (faltou antes do sorteio, por exemplo).
  final List<ReportPlayer> outside;
  final List<ReportMatch> matches;

  List<ReportPlayer> get allPlayers => [
    for (final t in teams) ...t.players,
    ...outside,
  ];

  int get playersPerTeam => teams.isEmpty
      ? 0
      : teams.map((t) => t.starters.length).reduce((a, b) => a > b ? a : b);

  List<TeamStanding> get standings =>
      computeStandings(teams.length, [for (final m in matches) m.toRecord()]);

  ReportHighlights get highlights => ReportHighlights.of(this);

  Map<String, Object?> toJson() => {
    'version': 1,
    'id': id,
    'name': name,
    'date': date.toIso8601String(),
    'price': pricePerPerson,
    'teams': [for (final t in teams) t.toJson()],
    'outside': [for (final p in outside) p.toJson()],
    'matches': [for (final m in matches) m.toJson()],
  };

  factory PeladaReport.fromJson(Map<String, Object?> json) => PeladaReport(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Pelada',
    date: DateTime.parse(json['date'] as String),
    pricePerPerson: (json['price'] as num?)?.toDouble(),
    teams: [
      for (final t in json['teams'] as List? ?? const [])
        ReportTeam.fromJson((t as Map).cast<String, Object?>()),
    ],
    outside: [
      for (final p in json['outside'] as List? ?? const [])
        ReportPlayer.fromJson((p as Map).cast<String, Object?>()),
    ],
    matches: [
      for (final m in json['matches'] as List? ?? const [])
        ReportMatch.fromJson((m as Map).cast<String, Object?>()),
    ],
  );
}

/// Atalho para não confundir com o getter de [PeladaReport].
List<TeamStanding> computeStandings(
  int teamCount,
  Iterable<MatchRecord> matches,
) => standings(teamCount, matches);

/// Destaques do dia (PDF, planilha e aba Resumo).
class ReportHighlights {
  const ReportHighlights({
    this.bestTeam,
    this.bestTeamWins = 0,
    this.bestTeamGoals = 0,
    this.bestTeamByWins = false,
    this.topScorers = const [],
    this.mostCards = const [],
    this.paid = 0,
    this.pix = 0,
    this.cash = 0,
    this.pending = const [],
    this.absent = const [],
    this.pricePerPerson,
  });

  /// Time com mais vitórias; sem partidas, o time com mais gols.
  final ReportTeam? bestTeam;
  final int bestTeamWins;
  final int bestTeamGoals;

  /// O time foi escolhido pelas vitórias (senão, pelos gols).
  final bool bestTeamByWins;

  /// Artilheiros (empatados, se for o caso).
  final List<ReportPlayer> topScorers;

  /// Quem levou mais cartões (empatados, se for o caso).
  final List<ReportPlayer> mostCards;

  final int paid;
  final int pix;
  final int cash;

  /// Quem foi e não pagou.
  final List<ReportPlayer> pending;
  final List<ReportPlayer> absent;
  final double? pricePerPerson;

  int get topGoals => topScorers.isEmpty ? 0 : topScorers.first.goals;

  double? get totalPix => pricePerPerson == null ? null : pix * pricePerPerson!;
  double? get totalCash =>
      pricePerPerson == null ? null : cash * pricePerPerson!;

  factory ReportHighlights.of(PeladaReport report) {
    final players = report.allPlayers;

    ReportTeam? bestTeam;
    var wins = 0;
    var byWins = false;
    if (report.teams.isNotEmpty) {
      final table = report.standings;
      final top = table.first;
      if (report.matches.isNotEmpty && top.played > 0) {
        bestTeam = report.teams[top.teamIndex];
        wins = top.wins;
        byWins = true;
      } else {
        final byGoals = [...report.teams]..sort((a, b) => b.goals - a.goals);
        if (byGoals.first.goals > 0) bestTeam = byGoals.first;
      }
    }
    final bestGoals = bestTeam == null
        ? 0
        : (byWins
              ? report.standings
                    .firstWhere((s) => report.teams[s.teamIndex] == bestTeam)
                    .goalsFor
              : bestTeam.goals);

    List<ReportPlayer> leaders(int Function(ReportPlayer p) value) {
      final best = players.fold(0, (m, p) => value(p) > m ? value(p) : m);
      if (best == 0) return const [];
      return [
        for (final p in players)
          if (value(p) == best) p,
      ];
    }

    return ReportHighlights(
      bestTeam: bestTeam,
      bestTeamWins: wins,
      bestTeamGoals: bestGoals,
      bestTeamByWins: byWins,
      topScorers: leaders((p) => p.goals),
      mostCards: leaders((p) => p.totalCards),
      paid: players.where((p) => p.payment.isPaid).length,
      pix: players.where((p) => p.payment == Payment.pix).length,
      cash: players.where((p) => p.payment == Payment.cash).length,
      pending: [
        for (final p in players)
          if (!p.isAbsent && !p.payment.isPaid) p,
      ],
      absent: [
        for (final p in players)
          if (p.isAbsent) p,
      ],
      pricePerPerson: report.pricePerPerson,
    );
  }
}

TeamColor? _teamColor(Object? name) =>
    name is String ? TeamColor.values.asNameMap()[name] : null;

/// "11/12/2026".
String formatDate(DateTime date) =>
    '${_two(date.day)}/${_two(date.month)}/${date.year}';

/// "SEXTA-FEIRA".
String weekdayName(DateTime date) => const [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
][date.weekday - 1];

/// "R$ 10,00".
String formatMoney(double value) {
  final cents = (value * 100).round();
  final reais = cents ~/ 100;
  final rest = (cents % 100).toString().padLeft(2, '0');
  final digits = reais.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'R\$ $buffer,$rest';
}

String _two(int n) => n.toString().padLeft(2, '0');
