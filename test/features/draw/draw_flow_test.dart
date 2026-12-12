import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/app/app.dart';

import '../../support/finders.dart';
import '../../support/fake_history_repository.dart';

String list(int count) =>
    [for (var i = 1; i <= count; i++) '$i. Jogador $i'].join('\n');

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

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: verticalList,
    );
  }

  Future<void> openSetup(WidgetTester tester, int players) async {
    await tester.pumpWidget(
      ProviderScope(overrides: [fakeHistory()], child: const SorteiaTimeApp()),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), list(players));
    await tapText(tester, 'Continuar');
    await tapText(tester, 'Configurar sorteio');
  }

  testWidgets('17 jogadores, 3 times de 5 em rodízio', (tester) async {
    await openSetup(tester, 17);

    expect(find.text('Bora sortear?'), findsOneWidget);
    expect(find.text('17 jogadores · 3 times de 5'), findsOneWidget);
    expect(find.text('Sobram 2 jogadores'), findsOneWidget);
    expect(find.text('Rodízio'), findsOneWidget);

    await tapText(tester, 'Rodízio');
    await tapText(tester, 'Sortear');

    expect(find.text('Pelada'), findsOneWidget);
    expect(find.text('Times'), findsOneWidget);
    expect(find.text('TIME VERMELHO'), findsOneWidget);
    await scrollTo(tester, 'TIME AZUL');
    expect(find.text('TIME AZUL'), findsOneWidget);
    await scrollTo(tester, 'RODÍZIO · 2');
    expect(find.text('RODÍZIO · 2'), findsOneWidget);
    expect(find.text('TIME VERDE'), findsNothing);
  });

  testWidgets('time incompleto cria um time extra', (tester) async {
    // Time incompleto já vem marcado.
    await openSetup(tester, 17);
    await tapText(tester, 'Sortear');

    await scrollTo(tester, 'TIME VERDE');
    expect(find.text('TIME VERDE'), findsOneWidget);
    expect(find.text('INCOMPLETO'), findsOneWidget);
    expect(find.text('2 JOGADORES'), findsOneWidget);
  });

  testWidgets('falta gente: bloqueia e sugere ajuste', (tester) async {
    await openSetup(tester, 12);

    // Sugestão inicial: 2 times de 5, sobram 2. Aumenta para 3 times.
    await tester.tap(find.byTooltip('Aumentar Quantidade de times'));
    await tester.pumpAndSettle();

    expect(
      find.text('Faltam 3 jogadores para completar os times'),
      findsOneWidget,
    );
    expect(find.text('Sugestão: 2 times de 5'), findsOneWidget);

    await tapText(tester, 'Usar sugestão');
    expect(find.text('12 jogadores · 2 times de 5'), findsOneWidget);
    expect(find.text('Sobram 2 jogadores'), findsOneWidget);
  });

  testWidgets('times prontos: sorteia quem começa em cada time', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(overrides: [fakeHistory()], child: const SorteiaTimeApp()),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      [
        'TIME 1',
        for (var i = 1; i <= 7; i++) '$i. Azul $i',
        'TIME 2',
        for (var i = 1; i <= 5; i++) '$i. Branco $i',
      ].join('\n'),
    );
    await tapText(tester, 'Continuar');
    await tapText(tester, 'Configurar sorteio');

    // O principal continua sendo o sorteio normal.
    expect(find.text('Quantidade de times'), findsOneWidget);
    await tapText(tester, 'Times prontos');
    expect(find.textContaining('A lista veio com 2 times'), findsOneWidget);
    expect(
      find.text('7 jogadores · 5 começam, 2 entram depois'),
      findsOneWidget,
    );
    expect(find.text('5 jogadores · todos começam'), findsOneWidget);

    await tapText(tester, 'Sortear quem começa');
    expect(find.text('Times'), findsOneWidget);
    expect(find.textContaining('Times prontos'), findsOneWidget);
    await scrollTo(tester, 'RODÍZIO · 2');
    expect(find.textContaining('1º no '), findsOneWidget);
    expect(find.textContaining('2º no '), findsOneWidget);
    expect(find.text('Sortear de novo quem começa'), findsOneWidget);
  });
}
