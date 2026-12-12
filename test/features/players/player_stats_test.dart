import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/players/domain/player_stats.dart';

void main() {
  group('PlayerStats', () {
    test('começa presente e sem nada', () {
      expect(PlayerStats.empty.presence, Presence.present);
      expect(PlayerStats.empty.isAbsent, isFalse);
      expect(PlayerStats.empty.hasActivity, isFalse);
      expect(PlayerStats.empty.payment, Payment.unpaid);
    });

    test('faltou marcado na mão vale mesmo com gol', () {
      final stats = PlayerStats.empty
          .copyWith(mark: Presence.absent)
          .addGoals(1);
      expect(stats.presence, Presence.absent);
      expect(stats.isAbsent, isTrue);
    });

    test('tirar a falta volta para presente', () {
      final stats = PlayerStats.empty
          .copyWith(mark: Presence.absent)
          .copyWith(mark: Presence.present);
      expect(stats.presence, Presence.present);
    });

    test('marcação antiga "sem marcação" conta como presente', () {
      final stats = PlayerStats.empty.copyWith(mark: Presence.unmarked);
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
}
