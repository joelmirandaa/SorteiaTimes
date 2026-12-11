import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/app/theme/team_colors.dart';
import 'package:sorteia_time/features/teams/application/team_colors_controller.dart';

void main() {
  late ProviderContainer container;
  TeamColorsController colors() => container.read(teamColorsProvider.notifier);
  List<TeamColor> state() => container.read(teamColorsProvider);

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('começa com vermelho, amarelo e azul', () {
    expect(state().take(3), [
      TeamColor.vermelho,
      TeamColor.amarelo,
      TeamColor.azul,
    ]);
    expect(state(), hasLength(TeamColorsController.slots));
  });

  test('escolhe uma cor livre', () {
    colors().setColor(0, TeamColor.verde, teamCount: 3);
    expect(state().take(3), [
      TeamColor.verde,
      TeamColor.amarelo,
      TeamColor.azul,
    ]);
  });

  test('cor usada por outro time: os dois trocam', () {
    colors().setColor(0, TeamColor.azul, teamCount: 3);
    expect(state().take(3), [
      TeamColor.azul,
      TeamColor.amarelo,
      TeamColor.vermelho,
    ]);
  });

  test('só troca com times que estão em jogo', () {
    // Time 4 (verde) não está em jogo com 3 times: não troca.
    colors().setColor(0, TeamColor.verde, teamCount: 3);
    expect(state()[3], TeamColor.verde);
  });

  test('nome do time vem da cor', () {
    expect(teamName(TeamColor.amarelo), 'Time Amarelo');
  });
}
