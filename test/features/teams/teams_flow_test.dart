import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/app/app.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/import_list/application/roster_controller.dart';

import '../../support/finders.dart';
import '../../support/fake_history_repository.dart';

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

  /// Cola 10 jogadores e sorteia 2 times de 5.
  Future<ProviderContainer> openTeams(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: [fakeHistory()], child: const SorteiaTimeApp()),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      [for (var i = 1; i <= 10; i++) '$i. J$i'].join('\n'),
    );
    await tap(tester, find.text('Continuar'));
    await tap(tester, find.text('Configurar sorteio'));
    await tap(tester, find.text('Sortear'));
    return ProviderScope.containerOf(
      tester.element(find.byType(SorteiaTimeApp)),
    );
  }

  /// Marca o craque pelo botão da estrela, rolando até ele.
  Future<void> markStar(WidgetTester tester, String name) async {
    // hitTestable: só para quando a estrela pode ser tocada de verdade
    // (não basta estar montada atrás da barra de baixo).
    final star = find.byTooltip('Marcar $name como craque').hitTestable();
    await tester.scrollUntilVisible(star, 100, scrollable: verticalList);
    await tester.tap(star);
    await tester.pumpAndSettle();
  }

  testWidgets('craques marcados ficam em times diferentes', (tester) async {
    final container = await openTeams(tester);

    expect(find.text('Marque os craques na estrela'), findsOneWidget);

    await markStar(tester, 'J1');
    await markStar(tester, 'J2');
    final roster = container.read(rosterProvider);
    expect(roster.where((p) => p.isStar).map((p) => p.name), ['J1', 'J2']);

    await tester.scrollUntilVisible(
      find.text('2 craques marcados'),
      -200,
      scrollable: verticalList,
    );
    expect(find.text('2 craques marcados'), findsOneWidget);

    for (var i = 0; i < 10; i++) {
      await tap(tester, find.text('Sortear de novo'));
      final teams = container.read(drawResultProvider)!.teams;
      for (final team in teams) {
        expect(team.players.where((p) => p.isStar), hasLength(1));
      }
    }
  });

  testWidgets('troca a cor do time pela faixa', (tester) async {
    await openTeams(tester);

    expect(find.text('TIME VERMELHO'), findsOneWidget);
    expect(find.text('TIME AMARELO'), findsOneWidget);

    // Cor livre.
    await tap(tester, find.text('TIME VERMELHO'));
    expect(find.text('Cor do Time Vermelho'), findsOneWidget);
    await tap(tester, find.text('Verde'));
    expect(find.text('TIME VERDE'), findsOneWidget);
    expect(find.text('TIME VERMELHO'), findsNothing);

    // Cor de outro time: os dois trocam.
    await tap(tester, find.text('TIME VERDE'));
    await tap(tester, find.text('Amarelo'));
    expect(find.text('TIME AMARELO'), findsOneWidget);
    expect(find.text('TIME VERDE'), findsOneWidget);

    // A cor fica depois de sortear de novo.
    await tap(tester, find.text('Sortear de novo'));
    expect(find.text('TIME AMARELO'), findsOneWidget);
  });
}
