import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/app/app.dart';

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

  testWidgets('cola a lista e revisa os nomes', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: [fakeHistory()], child: const SorteiaTimeApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cola a lista da pelada'), findsOneWidget);
    expect(find.text('Desenvolvido por Joel M. Miranda'), findsOneWidget);

    await tester.enterText(
      find.byType(EditableText),
      '1. Joel\n2.\n3. Mike\n4. joel',
    );
    await tester.ensureVisible(find.text('Continuar'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('3 jogadores encontrados'), findsOneWidget);
    expect(find.text('Mike'), findsOneWidget);
    expect(find.text('REPETIDO'), findsNWidgets(2));
  });

  testWidgets('avisa quando não encontra nomes', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: [fakeHistory()], child: const SorteiaTimeApp()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'bora jogar hoje?');
    await tester.ensureVisible(find.text('Continuar'));
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Não achei nomes nessa lista'), findsOneWidget);
  });
}
