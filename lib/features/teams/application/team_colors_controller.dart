import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/team_colors.dart';
import '../../draw/domain/draw_models.dart';

/// Cor da camisa de cada time, pela posição do time (docs/PROJETO.md, 3.4).
///
/// Começa na ordem vermelho, amarelo, azul, verde... e continua igual quando
/// o usuário sorteia de novo.
class TeamColorsController extends Notifier<List<TeamColor>> {
  /// Times possíveis: o máximo configurável + o time incompleto.
  static const slots = DrawConfig.maxTeams + 1;

  static List<TeamColor> get defaults => [
    for (var i = 0; i < slots; i++)
      TeamColor.values[i % TeamColor.values.length],
  ];

  @override
  List<TeamColor> build() => defaults;

  TeamColor colorOf(int teamIndex) => state[teamIndex % slots];

  /// Troca a cor de um time. Se outro dos [teamCount] times já usa essa cor,
  /// os dois trocam de cor entre si.
  void setColor(int teamIndex, TeamColor color, {required int teamCount}) {
    if (teamIndex < 0 || teamIndex >= slots) return;
    final colors = [...state];
    final other = colors.sublist(0, teamCount.clamp(0, slots)).indexOf(color);
    if (other >= 0 && other != teamIndex) {
      colors[other] = colors[teamIndex];
    }
    colors[teamIndex] = color;
    state = colors;
  }
}

final teamColorsProvider =
    NotifierProvider<TeamColorsController, List<TeamColor>>(
      TeamColorsController.new,
    );

/// Nome do time pela cor: "Time Amarelo".
String teamName(TeamColor color) => 'Time ${color.label}';
