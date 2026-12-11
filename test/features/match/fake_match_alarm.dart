import 'package:sorteia_time/features/match/application/match_alarm.dart';

/// Alarme falso: só registra o que o cronômetro pediu.
class FakeMatchAlarm implements MatchAlarm {
  final calls = <String>[];
  Duration? scheduledIn;
  bool screenOn = false;

  @override
  Future<void> scheduleEnd(
    Duration fromNow, {
    required Duration matchLength,
  }) async {
    scheduledIn = fromNow;
    calls.add('schedule');
  }

  @override
  Future<void> cancelEnd() async => calls.add('cancel');

  @override
  Future<void> ringNow() async => calls.add('ring');

  @override
  Future<void> keepScreenOn(bool on) async => screenOn = on;
}
