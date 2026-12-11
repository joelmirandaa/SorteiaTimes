import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Avisos do cronômetro: apito, vibração e tela ligada.
///
/// Fica atrás de uma interface para os testes trocarem por uma versão falsa.
abstract interface class MatchAlarm {
  /// Agenda o apito para daqui a [fromNow]. Toca mesmo com a tela bloqueada.
  Future<void> scheduleEnd(Duration fromNow, {required Duration matchLength});

  /// Cancela o apito agendado (pausa ou reinício).
  Future<void> cancelEnd();

  /// O tempo acabou com o app aberto: vibra (e apita, se a notificação
  /// não puder tocar).
  Future<void> ringNow();

  /// Mantém a tela ligada enquanto o cronômetro roda.
  Future<void> keepScreenOn(bool on);
}

/// Implementação real: notificação agendada com o som do apito.
class DeviceMatchAlarm implements MatchAlarm {
  DeviceMatchAlarm({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _notificationId = 7;
  static const _channelId = 'fim_do_tempo';
  static const _channelName = 'Fim do tempo';

  /// Três sopros, como o apito.
  static final _pattern = Int64List.fromList([0, 450, 150, 450, 150, 1000]);

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _ready;
  bool _notificationsAllowed = false;
  AudioPlayer? _player;

  Future<void> _init() => _ready ??= () async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final allowed =
        await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true) ??
        false;
    _notificationsAllowed = allowed;
  }();

  @override
  Future<void> scheduleEnd(
    Duration fromNow, {
    required Duration matchLength,
  }) async {
    try {
      await _init();
      if (!_notificationsAllowed) return;
      await _plugin.zonedSchedule(
        id: _notificationId,
        scheduledDate: tz.TZDateTime.now(tz.UTC).add(fromNow),
        title: 'Tempo acabou!',
        body: 'Fim da partida de ${_minutes(matchLength)}.',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: 'Apito quando o tempo da partida acaba',
            importance: Importance.max,
            priority: Priority.high,
            category: AndroidNotificationCategory.alarm,
            sound: const RawResourceAndroidNotificationSound('apito'),
            audioAttributesUsage: AudioAttributesUsage.alarm,
            vibrationPattern: _pattern,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBanner: true,
            presentSound: true,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Não foi possível agendar o apito: $error');
    }
  }

  @override
  Future<void> cancelEnd() async {
    try {
      await _init();
      await _plugin.cancel(id: _notificationId);
    } catch (error) {
      debugPrint('Não foi possível cancelar o apito: $error');
    }
  }

  @override
  Future<void> ringNow() async {
    try {
      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(pattern: _pattern);
      }
      // Com a notificação liberada, o som já vem dela; senão, apita aqui.
      if (!_notificationsAllowed) {
        _player ??= AudioPlayer();
        await _player!.play(AssetSource('sounds/apito.wav'));
      }
    } catch (error) {
      debugPrint('Não foi possível apitar: $error');
    }
  }

  @override
  Future<void> keepScreenOn(bool on) async {
    try {
      await (on ? WakelockPlus.enable() : WakelockPlus.disable());
    } catch (error) {
      debugPrint('Não foi possível manter a tela ligada: $error');
    }
  }

  static String _minutes(Duration value) {
    final minutes = value.inMinutes;
    return minutes == 1 ? '1 minuto' : '$minutes minutos';
  }
}

final matchAlarmProvider = Provider<MatchAlarm>((ref) => DeviceMatchAlarm());
