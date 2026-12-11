import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/match/application/match_alarm.dart';
import 'package:sorteia_time/features/match/application/match_timer_controller.dart';
import 'package:sorteia_time/features/match/domain/match_timer.dart';

import 'fake_match_alarm.dart';

void main() {
  late FakeMatchAlarm alarm;
  late ProviderContainer container;
  MatchTimerController timer() => container.read(matchTimerProvider.notifier);
  MatchTimerState state() => container.read(matchTimerProvider);

  void setUpContainer() {
    alarm = FakeMatchAlarm();
    container = ProviderContainer(
      overrides: [matchAlarmProvider.overrideWithValue(alarm)],
    );
  }

  test('começa com 7 minutos', () {
    setUpContainer();
    expect(state().duration, const Duration(minutes: 7));
    container.dispose();
  });

  test('iniciar agenda o apito e liga a tela', () {
    fakeAsync((async) {
      setUpContainer();
      timer().start();
      expect(state().status, TimerStatus.running);
      expect(alarm.scheduledIn, const Duration(minutes: 7));
      expect(alarm.screenOn, isTrue);
      container.dispose();
    });
  });

  test('pausar cancela o apito; continuar reagenda o que falta', () {
    fakeAsync((async) {
      setUpContainer();
      timer().start();
      async.elapse(const Duration(minutes: 2));
      timer().pause();
      expect(alarm.calls.last, 'cancel');
      expect(alarm.screenOn, isFalse);

      async.elapse(const Duration(minutes: 10));
      timer().start();
      expect(alarm.scheduledIn, const Duration(minutes: 5));
      container.dispose();
    });
  });

  test('quando acaba: para, vibra e desliga a tela', () {
    fakeAsync((async) {
      setUpContainer();
      timer().setDuration(const Duration(minutes: 1));
      timer().start();
      async.elapse(const Duration(seconds: 59));
      expect(state().status, TimerStatus.running);
      async.elapse(const Duration(seconds: 2));
      expect(state().status, TimerStatus.finished);
      expect(alarm.calls, contains('ring'));
      expect(alarm.screenOn, isFalse);
      container.dispose();
    });
  });

  test('reiniciar volta ao tempo cheio e cancela o apito', () {
    fakeAsync((async) {
      setUpContainer();
      timer().start();
      async.elapse(const Duration(minutes: 3));
      timer().reset();
      expect(state().status, TimerStatus.idle);
      expect(state().remaining(DateTime(2030)), const Duration(minutes: 7));
      expect(alarm.calls.last, 'cancel');

      // Depois de reiniciar, não apita mais.
      async.elapse(const Duration(minutes: 10));
      expect(alarm.calls, isNot(contains('ring')));
      container.dispose();
    });
  });

  test('não troca o tempo com o cronômetro rodando', () {
    fakeAsync((async) {
      setUpContainer();
      timer().start();
      timer().setDuration(const Duration(minutes: 10));
      expect(state().duration, const Duration(minutes: 7));
      container.dispose();
    });
  });
}
