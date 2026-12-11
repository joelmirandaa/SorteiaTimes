import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/import_list/application/roster_controller.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    container
        .read(rosterProvider.notifier)
        .loadFromText([for (var i = 1; i <= 10; i++) '$i. J$i'].join('\n'));
  });
  tearDown(() => container.dispose());

  test('marcar craque não apaga o sorteio', () {
    container.read(drawResultProvider.notifier).draw();
    container.read(rosterProvider.notifier).toggleStar(0);
    expect(container.read(drawResultProvider), isNotNull);
  });

  test('editar a lista apaga o sorteio', () {
    container.read(drawResultProvider.notifier).draw();
    container.read(rosterProvider.notifier).rename(0, 'Outro');
    expect(container.read(drawResultProvider), isNull);
  });

  test('sortear de novo separa os craques', () {
    final roster = container.read(rosterProvider.notifier);
    roster.toggleStar(0);
    roster.toggleStar(1);
    for (var i = 0; i < 30; i++) {
      container.read(drawResultProvider.notifier).draw();
      final teams = container.read(drawResultProvider)!.teams;
      for (final team in teams) {
        expect(team.players.where((p) => p.isStar), hasLength(1));
      }
    }
  });
}
