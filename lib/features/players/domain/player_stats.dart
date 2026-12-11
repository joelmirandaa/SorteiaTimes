/// O que cada jogador fez na pelada (docs/PROJETO.md, seções 3.6, 3.8 e 3.9).
library;

enum Payment {
  unpaid('Não pago'),
  pix('Pix'),
  cash('Dinheiro');

  const Payment(this.label);

  final String label;

  bool get isPaid => this != unpaid;
}

/// Presença do jogador.
enum Presence {
  /// Estado inicial: o app não marca ninguém sozinho.
  unmarked('Sem marcação'),
  present('Presente'),
  absent('Faltou');

  const Presence(this.label);

  final String label;
}

enum CardType {
  yellow('Cartão amarelo'),
  red('Cartão vermelho');

  const CardType(this.label);

  final String label;
}

class PlayerStats {
  const PlayerStats({
    this.goals = 0,
    this.yellowCards = 0,
    this.redCards = 0,
    this.payment = Payment.unpaid,
    this.mark = Presence.unmarked,
  });

  static const empty = PlayerStats();

  final int goals;
  final int yellowCards;
  final int redCards;
  final Payment payment;

  /// Presença marcada na mão.
  final Presence mark;

  int cards(CardType type) => type == CardType.yellow ? yellowCards : redCards;

  /// Tem gol, cartão ou pagamento registrado.
  bool get hasActivity =>
      goals > 0 || yellowCards > 0 || redCards > 0 || payment.isPaid;

  /// Presença que aparece na lista.
  ///
  /// Faltou marcado na mão sempre vale (o app pergunta antes de trocar).
  /// Quem tem gol, cartão ou pagamento fica Presente sozinho.
  Presence get presence {
    if (mark == Presence.absent) return Presence.absent;
    if (mark == Presence.present || hasActivity) return Presence.present;
    return Presence.unmarked;
  }

  bool get isAbsent => presence == Presence.absent;

  PlayerStats copyWith({
    int? goals,
    int? yellowCards,
    int? redCards,
    Payment? payment,
    Presence? mark,
  }) => PlayerStats(
    goals: _nonNegative(goals ?? this.goals),
    yellowCards: _nonNegative(yellowCards ?? this.yellowCards),
    redCards: _nonNegative(redCards ?? this.redCards),
    payment: payment ?? this.payment,
    mark: mark ?? this.mark,
  );

  PlayerStats addGoals(int delta) => copyWith(goals: goals + delta);

  PlayerStats addCards(CardType type, int delta) => type == CardType.yellow
      ? copyWith(yellowCards: yellowCards + delta)
      : copyWith(redCards: redCards + delta);

  static int _nonNegative(int value) => value < 0 ? 0 : value;

  @override
  bool operator ==(Object other) =>
      other is PlayerStats &&
      other.goals == goals &&
      other.yellowCards == yellowCards &&
      other.redCards == redCards &&
      other.payment == payment &&
      other.mark == mark;

  @override
  int get hashCode => Object.hash(goals, yellowCards, redCards, payment, mark);
}

/// Fechamento da pelada (seção 3.9): quem ficou "Sem marcação" e não fez
/// nada é sugerido como falta, para conferir antes de salvar.
List<int> suggestAbsences(
  Iterable<int> playerIds,
  Map<int, PlayerStats> stats,
) {
  return [
    for (final id in playerIds)
      if ((stats[id] ?? PlayerStats.empty).presence == Presence.unmarked) id,
  ];
}
