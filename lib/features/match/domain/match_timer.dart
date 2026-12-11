/// Estado do cronômetro da partida (docs/PROJETO.md, seção 3.5).
///
/// O tempo é calculado pelo relógio (hora de início + tempo já corrido), não
/// por contagem de ticks: assim continua certo com a tela bloqueada ou o app
/// em segundo plano.
library;

enum TimerStatus {
  /// Parado no tempo cheio, esperando começar.
  idle,

  /// Contando.
  running,

  /// Pausado no meio.
  paused,

  /// Chegou a zero.
  finished,
}

class MatchTimerState {
  const MatchTimerState({
    required this.duration,
    this.status = TimerStatus.idle,
    this.elapsedBefore = Duration.zero,
    this.startedAt,
  });

  static const defaultDuration = Duration(minutes: 7);
  static const minDuration = Duration(minutes: 1);
  static const maxDuration = Duration(minutes: 90);

  /// Tempo da partida configurado.
  final Duration duration;
  final TimerStatus status;

  /// Tempo corrido antes da última vez que começou a contar.
  final Duration elapsedBefore;

  /// Quando começou a contar pela última vez (só quando [status] é running).
  final DateTime? startedAt;

  Duration elapsed(DateTime now) {
    final running = status == TimerStatus.running && startedAt != null
        ? now.difference(startedAt!)
        : Duration.zero;
    final total = elapsedBefore + running;
    return total > duration ? duration : total;
  }

  Duration remaining(DateTime now) => duration - elapsed(now);

  /// De 0 (começo) a 1 (fim).
  double progress(DateTime now) => duration.inMilliseconds == 0
      ? 1
      : elapsed(now).inMilliseconds / duration.inMilliseconds;

  bool isOver(DateTime now) => remaining(now) <= Duration.zero;

  /// Começa ou continua a contar.
  MatchTimerState start(DateTime now) {
    if (status == TimerStatus.running) return this;
    if (status == TimerStatus.finished) return reset().start(now);
    return MatchTimerState(
      duration: duration,
      status: TimerStatus.running,
      elapsedBefore: elapsedBefore,
      startedAt: now,
    );
  }

  MatchTimerState pause(DateTime now) {
    if (status != TimerStatus.running) return this;
    return MatchTimerState(
      duration: duration,
      status: TimerStatus.paused,
      elapsedBefore: elapsed(now),
    );
  }

  MatchTimerState finish() => MatchTimerState(
    duration: duration,
    status: TimerStatus.finished,
    elapsedBefore: duration,
  );

  /// Volta ao tempo cheio, parado.
  MatchTimerState reset() => MatchTimerState(duration: duration);

  /// Troca o tempo da partida e volta ao começo.
  MatchTimerState withDuration(Duration value) {
    final clamped = value < minDuration
        ? minDuration
        : (value > maxDuration ? maxDuration : value);
    return MatchTimerState(duration: clamped);
  }
}

/// "07:00", "12:05", "1:30:00".
String formatClock(Duration value) {
  final total = value.isNegative ? 0 : (value.inMilliseconds / 1000).ceil();
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
}
