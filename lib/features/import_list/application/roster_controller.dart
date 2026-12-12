import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/list_parser.dart';

/// Lista de jogadores da pelada atual, antes do sorteio.
class RosterController extends Notifier<List<ParsedPlayer>> {
  static const _parser = ListParser();

  @override
  List<ParsedPlayer> build() => const [];

  /// Lê o texto colado e substitui a lista. Devolve o resultado da leitura.
  ParseResult loadFromText(String text) {
    final result = _parser.parse(text);
    state = result.players;
    return result;
  }

  void rename(int index, String name) {
    final clean = ListParser.cleanName(name);
    if (clean.isEmpty || index < 0 || index >= state.length) return;
    final players = [...state];
    // Editou: o nome está conferido.
    players[index] = players[index].copyWith(name: clean, isUnnumbered: false);
    state = ListParser.markDuplicates(players);
  }

  void remove(int index) {
    if (index < 0 || index >= state.length) return;
    final players = [...state]..removeAt(index);
    state = ListParser.markDuplicates(players);
  }

  /// Adiciona um jogador no fim da lista, com o próximo número.
  void add(String name) {
    final clean = ListParser.cleanName(name);
    if (clean.isEmpty) return;
    final next = state.isEmpty
        ? 1
        : state.map((p) => p.number).reduce((a, b) => a > b ? a : b) + 1;
    state = ListParser.markDuplicates([
      ...state,
      ParsedPlayer(name: clean, number: next),
    ]);
  }

  /// Marca ou desmarca o jogador como craque.
  void toggleStar(int index) {
    if (index < 0 || index >= state.length) return;
    final players = [...state];
    players[index] = players[index].copyWith(isStar: !players[index].isStar);
    state = players;
  }

  void clear() => state = const [];
}

final rosterProvider = NotifierProvider<RosterController, List<ParsedPlayer>>(
  RosterController.new,
);
