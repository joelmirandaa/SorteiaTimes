import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/app/app.dart';
import 'package:sorteia_time/features/match/application/match_alarm.dart';
import 'package:sorteia_time/features/match/presentation/timer_ring.dart';

import 'fake_match_alarm.dart';

void main() {
  // Tela de celular: 360 x 800 dp.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
  });
  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Toque sem esperar animações: com o cronômetro rodando, esperar o efeito
  /// do toque terminar adiantaria o relógio.
  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pump();
  }

  /// Cola 10 jogadores, sorteia e abre a aba Jogo.
  Future<FakeMatchAlarm> openTimer(WidgetTester tester) async {
    final alarm = FakeMatchAlarm();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [matchAlarmProvider.overrideWithValue(alarm)],
        child: const SorteiaTimeApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      [for (var i = 1; i <= 10; i++) '$i. J$i'].join('\n'),
    );
    await tap(tester, find.text('Continuar'));
    await tap(tester, find.text('Configurar sorteio'));
    await tap(tester, find.text('Sortear'));
    await tap(tester, find.text('Jogo'));
    return alarm;
  }

  /// Texto dentro do anel do cronômetro (a barra de cima repete o tempo).
  Finder clock(String text) =>
      find.descendant(of: find.byType(TimerRing), matching: find.text(text));

  testWidgets('inicia, pausa, continua e reinicia', (tester) async {
    final alarm = await openTimer(tester);

    expect(clock('07:00'), findsOneWidget);
    expect(find.text('PRONTO PARA COMEÇAR'), findsOneWidget);

    await tap(tester, find.text('Iniciar'));
    expect(alarm.scheduledIn, const Duration(minutes: 7));
    expect(alarm.screenOn, isTrue);

    await tester.pump(const Duration(seconds: 30));
    expect(clock('06:30'), findsOneWidget);
    // O tempo aparece também na barra de cima.
    expect(find.bySemanticsLabel(RegExp('Cronômetro: 06:30')), findsOneWidget);

    await press(tester, 'Pausar');
    expect(find.text('PAUSADO'), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
    expect(clock('06:30'), findsOneWidget);

    await press(tester, 'Continuar');
    await tester.pump(const Duration(seconds: 30));
    expect(clock('06:00'), findsOneWidget);

    await tap(tester, find.text('Reiniciar'));
    expect(clock('07:00'), findsOneWidget);
    expect(alarm.calls.last, 'cancel');
  });

  testWidgets('troca o tempo da partida', (tester) async {
    await openTimer(tester);

    await tap(tester, find.text('10 min'));
    expect(clock('10:00'), findsOneWidget);

    // Espera a rolagem assentar antes de tocar no botão do topo do cartão.
    await tester.ensureVisible(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tap(tester, find.byIcon(Icons.add_rounded));
    expect(clock('11:00'), findsOneWidget);
    expect(find.text('11 min'), findsOneWidget);

    // Rodando, não dá para trocar.
    await tap(tester, find.text('Iniciar'));
    expect(find.text('Pause para trocar o tempo.'), findsOneWidget);
    await tester.tap(find.text('5 min'));
    await tester.pump();
    expect(find.text('11 min'), findsOneWidget);
  });

  testWidgets('no fim do tempo apita e mostra Tempo acabou', (tester) async {
    final alarm = await openTimer(tester);

    await tap(tester, find.text('5 min'));
    await tap(tester, find.text('Iniciar'));
    await tester.pump(const Duration(minutes: 5, seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('TEMPO ACABOU!'), findsOneWidget);
    expect(clock('00:00'), findsOneWidget);
    expect(find.text('FIM'), findsOneWidget);
    expect(alarm.calls, contains('ring'));
    expect(alarm.screenOn, isFalse);

    // O anel pisca; sai do estado de fim ao reiniciar.
    await tester.tap(find.text('Reiniciar'));
    await tester.pumpAndSettle();
    expect(clock('07:00'), findsNothing);
    expect(clock('05:00'), findsOneWidget);
  });
}
