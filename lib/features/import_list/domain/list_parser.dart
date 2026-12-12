/// Lê a lista de jogadores colada do WhatsApp e devolve só os nomes.
///
/// Regras (docs/PROJETO.md, seções 3.1 e 8):
/// - só linhas que começam com número são consideradas;
/// - vagas vazias (número sem nome) são ignoradas;
/// - emojis, marcações do WhatsApp e espaços extras são removidos;
/// - emoji, marcador ou caractere invisível antes do número não atrapalha
///   (`✅12- Joel`, `• 12 Joel`, `1️⃣2️⃣ Joel`);
/// - nome grudado no número também vale (`12Joel`), mas horário não (`20h`);
/// - linha só com nome no meio da lista numerada entra, marcada para
///   conferir (`isUnnumbered`);
/// - lista sem nenhum número: cada linha com cara de nome vira um jogador,
///   também marcada para conferir;
/// - nomes repetidos são marcados para revisão;
/// - lista com mais de um time ("TIME 1", "TIME 2" ou numeração que volta
///   para o 1) guarda o bloco de cada jogador em `group`, usado em
///   "Times prontos".
library;

import 'dart:math';

/// Um jogador encontrado na lista.
class ParsedPlayer {
  const ParsedPlayer({
    required this.name,
    required this.number,
    this.isDuplicate = false,
    this.isStar = false,
    this.isUnnumbered = false,
    this.group = 0,
  });

  /// Nome limpo, como deve aparecer no app.
  final String name;

  /// Número que o jogador tinha na lista original.
  final int number;

  /// `true` quando outro jogador da lista tem o mesmo nome.
  final bool isDuplicate;

  /// Craque: no sorteio fica em time diferente dos outros craques.
  final bool isStar;

  /// Veio de uma linha sem número: vale conferir se é mesmo um jogador.
  final bool isUnnumbered;

  /// Bloco da lista em que o jogador estava (0 = primeiro time).
  final int group;

  ParsedPlayer copyWith({
    String? name,
    int? number,
    bool? isDuplicate,
    bool? isStar,
    bool? isUnnumbered,
    int? group,
  }) {
    return ParsedPlayer(
      name: name ?? this.name,
      number: number ?? this.number,
      isDuplicate: isDuplicate ?? this.isDuplicate,
      isStar: isStar ?? this.isStar,
      isUnnumbered: isUnnumbered ?? this.isUnnumbered,
      group: group ?? this.group,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ParsedPlayer &&
      other.name == name &&
      other.number == number &&
      other.isDuplicate == isDuplicate &&
      other.isStar == isStar &&
      other.isUnnumbered == isUnnumbered &&
      other.group == group;

  @override
  int get hashCode =>
      Object.hash(name, number, isDuplicate, isStar, isUnnumbered, group);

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

  /// Quantos blocos (times) a lista tinha.
  int get groupCount =>
      players.isEmpty ? 0 : players.map((p) => p.group).reduce(max) + 1;
}

class ListParser {
  const ListParser();

  // Número no início da linha seguido de separador, espaço ou fim da linha.
  // "20h pelada" não casa (letra colada no número), então títulos são ignorados.
  static final RegExp _numberedLine = RegExp(
    r'^\s*[*_~]*\s*(\d{1,3})\s*[*_~]*(?:\s*[.\-–—)\]:ºª°,/=>|]+\s*|\s+|$)(.*)$',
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

  // Caracteres invisíveis que o WhatsApp coloca ao copiar (direção do texto,
  // espaço de largura zero, hífen suave).
  static final RegExp _invisible = RegExp(
    '[\u00AD\u200B-\u200F\u202A-\u202E\u2060-\u2069\uFEFF]',
  );

  // Dígito em emoji: 1️⃣ vira 1.
  static final RegExp _keycap = RegExp('(\\d)\uFE0F?\u20E3');

  // Tudo o que vem antes do número: emojis, marcadores, travessões, "#".
  static final RegExp _leadingJunk = RegExp(
    // ignore: valid_regexps
    r'^[^\p{L}\p{N}*_~]+',
    unicode: true,
  );

  // Horário ou data no começo da linha: "19:30", "20h30", "11/12".
  static final RegExp _timeOrDate = RegExp(
    r'^\d{1,2}\s*(?:[:hH]\s*\d{2}|/\s*\d{1,2})',
  );

  // Nome grudado no número: "12Joel".
  static final RegExp _gluedLine = RegExp(
    // ignore: valid_regexps
    r'^(\d{1,3})(\p{L}+)(.*)$',
    unicode: true,
  );

  // Palavras que, grudadas no número, indicam horário ou placar, não nome.
  static const _notNames = {'h', 'hs', 'hr', 'hrs', 'min', 'mins', 'x'};

  // Linha sem número que pode ser um nome: tem letra, nenhum dígito, não é
  // cabeçalho ("Goleiros:") nem conversa ("bora?", "valeu!") e tem no
  // máximo 5 palavras.
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _letter = RegExp(
    // ignore: valid_regexps
    r'\p{L}',
    unicode: true,
  );

  // Título de time numa linha sem número: "TIME 1", "Time Azul", "Equipe B".
  static final RegExp _teamHeader = RegExp(
    r'(^|[^a-zà-ú])(time|equipe)([^a-zà-ú]|$)',
    caseSensitive: false,
  );

  static bool _isTeamHeader(String raw) =>
      _teamHeader.hasMatch(raw.replaceAll(_invisible, ''));

  static String? _looseName(String raw) {
    final line = raw.replaceAll(_invisible, '').trim();
    if (line.isEmpty ||
        _digit.hasMatch(line) ||
        RegExp(r'[:?!]$').hasMatch(line)) {
      return null;
    }
    final name = cleanName(line);
    if (!_letter.hasMatch(name) || name.split(' ').length > 5) return null;
    return name;
  }

  ParseResult parse(String text) {
    final lines = text.split(RegExp(r'\r?\n'));
    final entries = [for (final line in lines) _readLine(line)];
    final numbered = [
      for (var i = 0; i < entries.length; i++)
        if (entries[i] != null) i,
    ];

    // Nenhuma linha numerada: cada linha com cara de nome vira jogador.
    if (numbered.isEmpty) {
      final players = <ParsedPlayer>[];
      var group = 0;
      var groupHasPlayers = false;
      for (final line in lines) {
        if (_isTeamHeader(line)) {
          if (groupHasPlayers) group++;
          groupHasPlayers = false;
          continue;
        }
        final name = _looseName(line);
        if (name == null) continue;
        players.add(
          ParsedPlayer(
            name: name,
            number: players.length + 1,
            isUnnumbered: true,
            group: group,
          ),
        );
        groupHasPlayers = true;
      }
      // Uma linha solta só é conversa, não lista.
      if (players.length < 2) players.clear();
      return ParseResult(players: markDuplicates(players), emptySlots: 0);
    }

    final players = <ParsedPlayer>[];
    var emptySlots = 0;
    var lastNumber = 0;
    var group = 0;
    var groupHasPlayers = false;
    for (var i = numbered.first; i <= numbered.last; i++) {
      final entry = entries[i];
      if (entry == null) {
        // Título de outro time no meio da lista.
        if (_isTeamHeader(lines[i])) {
          if (groupHasPlayers) group++;
          groupHasPlayers = false;
          continue;
        }
        // Nome sem número no meio da lista (alguém apagou o número).
        final name = _looseName(lines[i]);
        if (name != null) {
          players.add(
            ParsedPlayer(
              name: name,
              number: lastNumber + 1,
              isUnnumbered: true,
              group: group,
            ),
          );
          lastNumber++;
          groupHasPlayers = true;
        }
        continue;
      }
      // Numeração voltou para o 1: começou outro time.
      if (entry.$1 <= 1 && lastNumber > 1 && groupHasPlayers) {
        group++;
        groupHasPlayers = false;
      }
      lastNumber = entry.$1;
      final name = cleanName(entry.$2);
      if (name.isEmpty) {
        emptySlots++;
        continue;
      }
      players.add(ParsedPlayer(name: name, number: entry.$1, group: group));
      groupHasPlayers = true;
    }

    return ParseResult(
      players: markDuplicates(players),
      emptySlots: emptySlots,
    );
  }

  /// Número e texto do nome de uma linha, ou `null` se não for vaga numerada.
  static (int, String)? _readLine(String raw) {
    final line = raw
        .replaceAll(_invisible, '')
        .replaceAll('\u00A0', ' ')
        .replaceAllMapped(_keycap, (m) => m.group(1)!)
        .replaceFirst(_leadingJunk, '');
    if (_timeOrDate.hasMatch(line)) return null;

    final match = _numberedLine.firstMatch(line);
    if (match != null) {
      return (int.parse(match.group(1)!), match.group(2) ?? '');
    }

    final glued = _gluedLine.firstMatch(line);
    if (glued != null && !_notNames.contains(glued.group(2)!.toLowerCase())) {
      return (int.parse(glued.group(1)!), glued.group(2)! + glued.group(3)!);
    }
    return null;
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
