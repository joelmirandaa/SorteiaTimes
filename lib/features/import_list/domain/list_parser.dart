/// Lê a lista de jogadores colada do WhatsApp e devolve só os nomes.
///
/// Regras (docs/PROJETO.md, seções 3.1 e 8):
/// - só linhas que começam com número são consideradas;
/// - vagas vazias (número sem nome) são ignoradas;
/// - emojis, marcações do WhatsApp e espaços extras são removidos;
/// - nomes repetidos são marcados para revisão.
library;

/// Um jogador encontrado na lista.
class ParsedPlayer {
  const ParsedPlayer({
    required this.name,
    required this.number,
    this.isDuplicate = false,
    this.isStar = false,
  });

  /// Nome limpo, como deve aparecer no app.
  final String name;

  /// Número que o jogador tinha na lista original.
  final int number;

  /// `true` quando outro jogador da lista tem o mesmo nome.
  final bool isDuplicate;

  /// Craque: no sorteio fica em time diferente dos outros craques.
  final bool isStar;

  ParsedPlayer copyWith({
    String? name,
    int? number,
    bool? isDuplicate,
    bool? isStar,
  }) {
    return ParsedPlayer(
      name: name ?? this.name,
      number: number ?? this.number,
      isDuplicate: isDuplicate ?? this.isDuplicate,
      isStar: isStar ?? this.isStar,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ParsedPlayer &&
      other.name == name &&
      other.number == number &&
      other.isDuplicate == isDuplicate &&
      other.isStar == isStar;

  @override
  int get hashCode => Object.hash(name, number, isDuplicate, isStar);

  @override
  String toString() =>
      'ParsedPlayer($number, $name, dup: $isDuplicate, craque: $isStar)';
}

/// Resultado da leitura da lista.
class ParseResult {
  const ParseResult({required this.players, required this.emptySlots});

  /// Jogadores na ordem da lista.
  final List<ParsedPlayer> players;

  /// Quantidade de vagas numeradas sem nome.
  final int emptySlots;

  List<String> get names => [for (final p in players) p.name];

  bool get hasDuplicates => players.any((p) => p.isDuplicate);

  bool get isEmpty => players.isEmpty;
}

class ListParser {
  const ListParser();

  // Número no início da linha seguido de separador, espaço ou fim da linha.
  // "20h pelada" não casa (letra colada no número), então títulos são ignorados.
  static final RegExp _numberedLine = RegExp(
    r'^\s*[*_~]*\s*(\d{1,3})\s*[*_~]*(?:\s*[.\-–—)\]:ºª°,]+\s*|\s+|$)(.*)$',
  );

  // Emojis, pictogramas, seletores de variação, ZWJ e símbolos de marcação.
  // O analyzer não reconhece \p{...} com unicode: true; coberto por testes.
  static final RegExp _emoji = RegExp(
    // ignore: valid_regexps
    r'[\p{Extended_Pictographic}\p{Emoji_Modifier}\u{FE0E}\u{FE0F}\u{200D}\u{20E3}\u{2713}\u{2714}\u{2715}\u{2716}\u{2717}\u{2718}]',
    unicode: true,
  );

  // Marcações de formatação do WhatsApp: *negrito*, _itálico_, ~riscado~, `mono`.
  static final RegExp _whatsappMarks = RegExp(r'[*_~`]');

  static final RegExp _spaces = RegExp(r'\s+');

  // Pontuação solta no começo ou no fim do nome.
  static final RegExp _edgePunctuation = RegExp(
    r'^[\s.\-–—:,;|/]+|[\s.\-–—:,;|/]+$',
  );

  ParseResult parse(String text) {
    final players = <ParsedPlayer>[];
    var emptySlots = 0;

    for (final line in text.split(RegExp(r'\r?\n'))) {
      final match = _numberedLine.firstMatch(line);
      if (match == null) continue;

      final number = int.parse(match.group(1)!);
      final name = cleanName(match.group(2) ?? '');

      if (name.isEmpty) {
        emptySlots++;
        continue;
      }
      players.add(ParsedPlayer(name: name, number: number));
    }

    return ParseResult(
      players: markDuplicates(players),
      emptySlots: emptySlots,
    );
  }

  /// Remove emojis, marcações e espaços extras de um nome.
  static String cleanName(String raw) {
    return raw
        .replaceAll(_emoji, ' ')
        .replaceAll(_whatsappMarks, ' ')
        .replaceAll(_spaces, ' ')
        .replaceAll(_edgePunctuation, '')
        .trim();
  }

  /// Marca como duplicados os nomes iguais, ignorando maiúsculas e acentos.
  static List<ParsedPlayer> markDuplicates(List<ParsedPlayer> players) {
    final counts = <String, int>{};
    for (final p in players) {
      final key = normalize(p.name);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return [
      for (final p in players)
        p.copyWith(isDuplicate: (counts[normalize(p.name)] ?? 0) > 1),
    ];
  }

  /// Chave de comparação: minúsculas e sem acentos.
  static String normalize(String name) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final lower = name.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString().replaceAll(_spaces, ' ');
  }
}
