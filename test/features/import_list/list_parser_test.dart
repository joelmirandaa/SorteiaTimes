import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/import_list/domain/list_parser.dart';

void main() {
  const parser = ListParser();

  group('ListParser.parse', () {
    test('lê a lista típica do WhatsApp', () {
      const text = '''
⚽ PELADA QUINTA 20H ⚽
1. Joel
2. Felipe
3- Mike
4)
5.
6 - Carlos ✅
''';
      final result = parser.parse(text);

      expect(result.names, ['Joel', 'Felipe', 'Mike', 'Carlos']);
      expect(result.emptySlots, 2);
      expect(result.hasDuplicates, isFalse);
    });

    test('aceita formatos variados de número', () {
      const text =
          '1. Ana\n2- Bia\n3) Caio\n04 Davi\n5 - Edu\n6: Fábio\n7º Gui\n8.Hugo';
      expect(parser.parse(text).names, [
        'Ana',
        'Bia',
        'Caio',
        'Davi',
        'Edu',
        'Fábio',
        'Gui',
        'Hugo',
      ]);
    });

    test('guarda o número original de cada jogador', () {
      final result = parser.parse('1. Joel\n2.\n3. Mike');
      expect(result.players.map((p) => p.number), [1, 3]);
    });

    test('ignora linhas sem número no início', () {
      const text = 'Lista da pelada\nTraga colete\n1. Joel\nConfirmar até 18h';
      expect(parser.parse(text).names, ['Joel']);
    });

    test('ignora título que começa com horário', () {
      expect(parser.parse('20h pelada\n1. Joel').names, ['Joel']);
    });

    test('remove espaços extras', () {
      expect(parser.parse('2.    Felipe    Souza   ').names, ['Felipe Souza']);
    });

    test('remove emojis e marcações do WhatsApp', () {
      const text = '1. *Joel* 🔥\n2. _Mike_ ✔️\n3. Pedro 👍🏽\n4. ~Rafa~';
      expect(parser.parse(text).names, ['Joel', 'Mike', 'Pedro', 'Rafa']);
    });

    test('aceita número em negrito', () {
      expect(parser.parse('*1.* Joel').names, ['Joel']);
    });

    test('vaga só com emoji conta como vazia', () {
      final result = parser.parse('1. ✅\n2. Joel');
      expect(result.names, ['Joel']);
      expect(result.emptySlots, 1);
    });

    test('mantém acentos e nomes compostos', () {
      expect(parser.parse('1. João Pedro\n2. Zé').names, ['João Pedro', 'Zé']);
    });

    test('marca nomes duplicados ignorando maiúsculas e acentos', () {
      final result = parser.parse(
        '1. Joel\n2. Mike\n3. JOEL\n4. Andre\n5. André',
      );
      expect(result.hasDuplicates, isTrue);
      expect(result.players.map((p) => p.isDuplicate), [
        true,
        false,
        true,
        true,
        true,
      ]);
    });

    test('lista vazia ou sem números', () {
      expect(parser.parse('').isEmpty, isTrue);
      expect(parser.parse('oi pessoal\nbora jogar').isEmpty, isTrue);
    });

    test('aceita quebras de linha do Windows', () {
      expect(parser.parse('1. Joel\r\n2. Mike\r\n').names, ['Joel', 'Mike']);
    });
  });

  group('ListParser.cleanName', () {
    test('tira pontuação solta nas pontas', () {
      expect(ListParser.cleanName(' - Joel - '), 'Joel');
    });
  });
}
