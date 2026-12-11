import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/match/domain/match_timer.dart';

void main() {
  final t0 = DateTime(2026, 12, 11, 20);
  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));
  const seven = Duration(minutes: 7);

  group('MatchTimerState', () {
    test('começa parado no tempo cheio', () {
      const timer = MatchTimerState(duration: seven);
      expect(timer.status, TimerStatus.idle);
      expect(timer.remaining(at(100)), seven);
    });

    test('conta pelo relógio', () {
      final timer = const MatchTimerState(duration: seven).start(at(0));
      expect(timer.remaining(at(60)), const Duration(minutes: 6));
      expect(timer.progress(at(210)), closeTo(0.5, 0.0001));
    });

    test('pausa e continua de onde parou', () {
      var timer = const MatchTimerState(duration: seven).start(at(0));
      timer = timer.pause(at(60));
      expect(timer.status, TimerStatus.paused);
      // Pausado não corre.
      expect(timer.remaining(at(500)), const Duration(minutes: 6));
      timer = timer.start(at(500));
      expect(timer.remaining(at(530)), const Duration(minutes: 5, seconds: 30));
    });

    test('acaba quando chega a zero e não fica negativo', () {
      final timer = const MatchTimerState(duration: seven).start(at(0));
      expect(timer.isOver(at(419)), isFalse);
      expect(timer.isOver(at(420)), isTrue);
      expect(timer.remaining(at(999)), Duration.zero);
      expect(timer.finish().status, TimerStatus.finished);
    });

    test('reiniciar volta ao tempo cheio, parado', () {
      final timer = const MatchTimerState(duration: seven).start(at(0)).reset();
      expect(timer.status, TimerStatus.idle);
      expect(timer.remaining(at(100)), seven);
    });

    test('iniciar depois de acabar começa de novo', () {
      final timer = const MatchTimerState(duration: seven)
          .finish()
          .start(at(0));
      expect(timer.status, TimerStatus.running);
      expect(timer.remaining(at(60)), const Duration(minutes: 6));
    });

    test('trocar o tempo respeita os limites e zera', () {
      const timer = MatchTimerState(duration: seven);
      expect(
        timer.withDuration(const Duration(minutes: 10)).duration,
        const Duration(minutes: 10),
      );
      expect(
        timer.withDuration(Duration.zero).duration,
        MatchTimerState.minDuration,
      );
      expect(
        timer.withDuration(const Duration(hours: 5)).duration,
        MatchTimerState.maxDuration,
      );
    });
  });

  group('formatClock', () {
    test('formata minutos e segundos', () {
      expect(formatClock(const Duration(minutes: 7)), '07:00');
      expect(formatClock(const Duration(minutes: 12, seconds: 5)), '12:05');
      expect(formatClock(Duration.zero), '00:00');
      expect(formatClock(const Duration(minutes: 90)), '1:30:00');
    });

    test('arredonda para cima: só mostra 00:00 no fim', () {
      expect(formatClock(const Duration(milliseconds: 300)), '00:01');
      expect(
        formatClock(const Duration(seconds: 59, milliseconds: 1)),
        '01:00',
      );
    });
  });
}
