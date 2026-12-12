/// Modelos do sorteio dos times (docs/PROJETO.md, seções 3.2 e 8).
library;

/// O que fazer com quem sobra depois de completar os times.
enum LeftoverMode {
  /// Quem sobra reveza entre os times.
  rodizio,

  /// Quem sobra forma um time extra, mesmo com menos jogadores.
  timeIncompleto,
}

/// Configuração escolhida pelo usuário.
class DrawConfig {
  const DrawConfig({
    required this.teamCount,
    required this.playersPerTeam,
    this.leftoverMode = LeftoverMode.timeIncompleto,
  });

  static const minTeams = 2;
  static const maxTeams = 10;
  static const minPlayersPerTeam = 1;
  static const maxPlayersPerTeam = 20;

  final int teamCount;
  final int playersPerTeam;
  final LeftoverMode leftoverMode;

  /// Configuração inicial: times de 5 e o máximo de times completos.
  factory DrawConfig.suggested(int totalPlayers) {
    const perTeam = 5;
    final teams = (totalPlayers ~/ perTeam).clamp(minTeams, maxTeams);
    return DrawConfig(teamCount: teams, playersPerTeam: perTeam);
  }

  int get slots => teamCount * playersPerTeam;

  DrawConfig copyWith({
    int? teamCount,
    int? playersPerTeam,
    LeftoverMode? leftoverMode,
  }) {
    return DrawConfig(
      teamCount: (teamCount ?? this.teamCount).clamp(minTeams, maxTeams),
      playersPerTeam: (playersPerTeam ?? this.playersPerTeam).clamp(
        minPlayersPerTeam,
        maxPlayersPerTeam,
      ),
      leftoverMode: leftoverMode ?? this.leftoverMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DrawConfig &&
      other.teamCount == teamCount &&
      other.playersPerTeam == playersPerTeam &&
      other.leftoverMode == leftoverMode;

  @override
  int get hashCode => Object.hash(teamCount, playersPerTeam, leftoverMode);
}

/// Conta de quantos jogam, quantos sobram e quantos faltam.
class DrawSummary {
  const DrawSummary({required this.totalPlayers, required this.config});

  final int totalPlayers;
  final DrawConfig config;

  /// Jogadores que sobram depois de completar os times.
  int get leftover =>
      totalPlayers > config.slots ? totalPlayers - config.slots : 0;

  /// Jogadores que faltam para completar os times.
  int get missing =>
      totalPlayers < config.slots ? config.slots - totalPlayers : 0;

  bool get canDraw => missing == 0 && totalPlayers > 0;

  /// Sugestão quando falta gente: mesmo tamanho de time, menos times;
  /// se não der nem 2 times, times menores.
  DrawConfig? get suggestion {
    if (missing == 0 || totalPlayers < DrawConfig.minTeams) return null;
    final teams = totalPlayers ~/ config.playersPerTeam;
    if (teams >= DrawConfig.minTeams) {
      return config.copyWith(teamCount: teams);
    }
    return config.copyWith(
      teamCount: DrawConfig.minTeams,
      playersPerTeam: totalPlayers ~/ DrawConfig.minTeams,
    );
  }
}

/// Jogador que entra no sorteio.
class DrawPlayer {
  const DrawPlayer({required this.id, required this.name, this.isStar = false});

  /// Identificador estável do jogador na pelada.
  final int id;
  final String name;

  /// Craque: fica em times diferentes dos outros craques (fase 3).
  final bool isStar;

  @override
  bool operator ==(Object other) => other is DrawPlayer && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'DrawPlayer($id, $name${isStar ? ', craque' : ''})';
}

/// Um time sorteado.
class DrawnTeam {
  const DrawnTeam({
    required this.index,
    required this.players,
    this.reserves = const [],
    this.isIncomplete = false,
  });

  /// Posição do time (0 = Time 1).
  final int index;
  final List<DrawPlayer> players;

  /// Jogadores do rodízio que entram neste time.
  final List<DrawPlayer> reserves;

  /// Time extra formado por quem sobrou.
  final bool isIncomplete;

  String get name => 'Time ${index + 1}';
}

/// Como os times são formados.
enum DrawMode {
  /// Principal: o app sorteia os times a partir da lista.
  sortear,

  /// Secundário: os times já vêm prontos; o app só sorteia quem começa
  /// jogando e a ordem em que os reservas entram.
  prontos,
}

/// Resultado do sorteio.
class DrawResult {
  const DrawResult({
    required this.config,
    required this.teams,
    this.readyTeams = false,
  });

  final DrawConfig config;

  /// Veio de "Times prontos": os reservas de cada time estão na ordem em
  /// que entram.
  final bool readyTeams;

  /// Times, incluindo o time incompleto quando houver.
  final List<DrawnTeam> teams;

  List<DrawPlayer> get rotation => [for (final t in teams) ...t.reserves];

  int get totalPlayers =>
      teams.fold(0, (sum, t) => sum + t.players.length + t.reserves.length);
}
