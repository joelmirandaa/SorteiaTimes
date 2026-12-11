import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/match_timer.dart';
import 'match_alarm.dart';

/// Cronômetro da partida (docs/PROJETO.md, seção 3.5).
///
/// Continua contando quando o usuário troca de aba. O apito é agendado no
/// sistema ao iniciar, então toca mesmo com a tela bloqueada.
class MatchTimerController extends Notifier<MatchTimerState> {
  static const _tick = Duration(milliseconds: 250);

  /// Se o fim foi percebido com muito atraso (app em segundo plano), a
  /// notificação já apitou: não vibra de novo ao voltar.
  static const _lateTolerance = Duration(seconds: 3);

  Timer? _ticker;

  MatchAlarm get _alarm => ref.read(matchAlarmProvider);

  @override
  MatchTimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const MatchTimerState(duration: MatchTimerState.defaultDuration);
  }

  void setDuration(Duration value) {
    if (state.status == TimerStatus.running) return;
    _stop();
    state = state.withDuration(value);
  }

  void start() {
    if (state.status == TimerStatus.running) return;
    final now = clock.now();
    state = state.start(now);
    _alarm.scheduleEnd(state.remaining(now), matchLength: state.duration);
    _alarm.keepScreenOn(true);
    _ticker?.cancel();
    _ticker = Timer.periodic(_tick, (_) => _check());
  }

  void pause() {
    if (state.status != TimerStatus.running) return;
    state = state.pause(clock.now());
    _stop();
  }

  /// Volta ao tempo cheio. Usado no fim do tempo, depois de um gol, etc.
  void reset() {
    state = state.reset();
    _stop();
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    _alarm.cancelEnd();
    _alarm.keepScreenOn(false);
  }

  void _check() {
    final now = clock.now();
    if (state.status != TimerStatus.running || !state.isOver(now)) return;

    final end = state.startedAt!.add(state.duration - state.elapsedBefore);
    final late = now.difference(end) > _lateTolerance;

    state = state.finish();
    _ticker?.cancel();
    _ticker = null;
    _alarm.keepScreenOn(false);
    if (!late) _alarm.ringNow();
  }
}

final matchTimerProvider =
    NotifierProvider<MatchTimerController, MatchTimerState>(
      MatchTimerController.new,
    );
