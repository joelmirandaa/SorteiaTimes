import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/players/domain/player_stats.dart';

void main() {
  group('PlayerStats', () {
    test('começa sem marcação e sem nada', () {
      expect(PlayerStats.empty.presence, Presence.unmarked);
      expect(PlayerStats.empty.hasActivity, isFalse);
      expect(PlayerStats.empty.payment, Payment.unpaid);
    });

    test('gol, cartão ou pagamento deixam presente sozinho', () {
      expect(PlayerStats.empty.addGoals(1).presence, Presence.present);
      expect(
        PlayerStats.empty.addCards(CardType.yellow, 1).presence,
        Presence.present,
      );
      expect(
        PlayerStats.empty.addCards(CardType.red, 1).presence,
        Presence.present,
      );
      expect(
        PlayerStats.empty.copyWith(payment: Payment.pix).presence,
        Presence.present,
      );
    });

    test('presente também pode ser marcado na mão', () {
      final stats = PlayerStats.empty.copyWith(mark: Presence.present);
      expect(stats.presence, Presence.present);
    });

    test('faltou marcado na mão vale mesmo com gol', () {
      final stats = PlayerStats.empty
          .copyWith(mark: Presence.absent)
          .addGoals(1);
      expect(stats.presence, Presence.absent);
      expect(stats.isAbsent, isTrue);
    });

    test('tirar a falta volta para o automático', () {
      final stats = PlayerStats.empty
          .copyWith(mark: Presence.absent, payment: Payment.cash)
          .copyWith(mark: Presence.unmarked);
      expect(stats.presence, Presence.present);
    });

    test('contadores não ficam negativos', () {
      final stats = PlayerStats.empty
          .addGoals(-1)
          .addCards(CardType.yellow, -3)
          .addCards(CardType.red, -1);
      expect(stats.goals, 0);
      expect(stats.yellowCards, 0);
      expect(stats.redCards, 0);
    });

    test('soma cartões separados por cor', () {
      final stats = PlayerStats.empty
          .addCards(CardType.yellow, 1)
          .addCards(CardType.yellow, 1)
          .addCards(CardType.red, 1);
      expect(stats.cards(CardType.yellow), 2);
      expect(stats.cards(CardType.red), 1);
    });
  });

  group('suggestAbsences', () {
    test('sugere falta só para quem ficou sem marcação e sem nada', () {
      final stats = {
        0: PlayerStats.empty.addGoals(2), // jogou e fez gol
        1: PlayerStats.empty.copyWith(payment: Payment.pix), // pagou
        2: PlayerStats.empty.copyWith(mark: Presence.present), // na mão
        3: PlayerStats.empty.copyWith(mark: Presence.absent), // já faltou
        // 4: não fez nada
        5: PlayerStats.empty, // não fez nada
      };
      expect(suggestAbsences([0, 1, 2, 3, 4, 5], stats), [4, 5]);
    });
  });
}
