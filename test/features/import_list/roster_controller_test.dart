import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/import_list/application/roster_controller.dart';

void main() {
  late ProviderContainer container;
  RosterController roster() => container.read(rosterProvider.notifier);
  List<String> names() => [
    for (final p in container.read(rosterProvider)) p.name,
  ];

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('carrega a lista colada', () {
    final result = roster().loadFromText('1. Joel\n2.\n3. Mike');
    expect(result.emptySlots, 1);
    expect(names(), ['Joel', 'Mike']);
  });

  test('edita, remove e adiciona jogadores', () {
    roster().loadFromText('1. Joel\n2. Mike\n3. Felipe');
    roster().rename(1, '  Maicon 🔥 ');
    roster().remove(0);
    roster().add('Carlos');
    expect(names(), ['Maicon', 'Felipe', 'Carlos']);
    expect(container.read(rosterProvider).last.number, 4);
  });

  test('recalcula duplicados depois de editar', () {
    roster().loadFromText('1. Joel\n2. Joel');
    expect(container.read(rosterProvider).every((p) => p.isDuplicate), isTrue);
    roster().rename(1, 'Mike');
    expect(container.read(rosterProvider).any((p) => p.isDuplicate), isFalse);
  });

  test('ignora nome vazio', () {
    roster().loadFromText('1. Joel');
    roster().rename(0, '   ');
    roster().add('✅');
    expect(names(), ['Joel']);
  });

  test('marca e desmarca craque', () {
    roster().loadFromText('1. Joel\n2. Mike');
    roster().toggleStar(1);
    expect(container.read(rosterProvider).map((p) => p.isStar), [false, true]);
    roster().toggleStar(1);
    expect(container.read(rosterProvider).any((p) => p.isStar), isFalse);
  });
}
