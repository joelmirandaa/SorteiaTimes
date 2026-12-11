import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/import_list/application/roster_controller.dart';
import 'package:sorteia_time/features/players/application/player_stats_controller.dart';
import 'package:sorteia_time/features/players/domain/player_stats.dart';

void main() {
  late ProviderContainer container;
  PlayerStatsController stats() => container.read(playerStatsProvider.notifier);
  PlayerStats of(int id) => stats().of(id);

  setUp(() {
    container = ProviderContainer();
    container
        .read(rosterProvider.notifier)
        .loadFromText([for (var i = 1; i <= 10; i++) '$i. J$i'].join('\n'));
  });
  tearDown(() => container.dispose());

  test('soma e tira gols e cartões', () {
    stats().addGoal(0);
    stats().addGoal(0);
    stats().addGoal(0, -1);
    stats().addCard(1, CardType.yellow);
    stats().addCard(1, CardType.red);
    expect(of(0).goals, 1);
    expect(of(1).yellowCards, 1);
    expect(of(1).redCards, 1);
  });

  test('pagamento e presença', () {
    stats().setPayment(2, Payment.pix);
    expect(of(2).payment, Payment.pix);
    expect(of(2).presence, Presence.present);

    stats().toggleAbsent(3);
    expect(of(3).presence, Presence.absent);
    stats().toggleAbsent(3);
    expect(of(3).presence, Presence.unmarked);
  });

  test('desfazer volta como estava', () {
    stats().addGoal(4);
    final before = of(4);
    stats().addGoal(4);
    stats().restore(4, before);
    expect(of(4).goals, 1);
  });

  test('quem faltou sai do sorteio sem mudar a configuração', () {
    final config = container.read(drawConfigProvider.notifier);
    config.setPlayersPerTeam(4);
    stats().toggleAbsent(0);
    stats().toggleAbsent(5);

    final players = container.read(drawPlayersProvider);
    expect(players.length, 8);
    expect(players.map((p) => p.id), isNot(contains(0)));
    expect(players.map((p) => p.id), isNot(contains(5)));
    expect(container.read(drawConfigProvider).playersPerTeam, 4);
    expect(container.read(drawSummaryProvider).totalPlayers, 8);
  });

  test('marcar falta não apaga o sorteio feito', () {
    expect(container.read(drawResultProvider.notifier).draw(), isTrue);
    stats().toggleAbsent(0);
    expect(container.read(drawResultProvider), isNotNull);
  });

  test('lista nova zera tudo', () {
    stats().addGoal(0);
    container.read(rosterProvider.notifier).loadFromText('1. Outro\n2. Mais');
    expect(container.read(playerStatsProvider), isEmpty);
  });

  test('marcar craque não zera nada', () {
    stats().addGoal(0);
    container.read(rosterProvider.notifier).toggleStar(0);
    expect(of(0).goals, 1);
  });
}
