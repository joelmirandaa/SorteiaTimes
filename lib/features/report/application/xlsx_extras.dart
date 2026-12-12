import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// O que acrescentar numa aba depois que o pacote `excel` gerou o arquivo.
class SheetExtras {
  const SheetExtras({
    required this.name,
    required this.columns,
    required this.lastRow,
    required this.headerRow,
  });

  final String name;
  final int columns;

  /// Quantidade de linhas usadas (a última linha, contando de 1).
  final int lastRow;

  /// Linha do cabeçalho das colunas (contando de 1).
  final int headerRow;
}

/// O pacote `excel` não sabe congelar o cabeçalho, ligar o filtro nem
/// colocar imagem. Como o XLSX é um zip de XMLs, esta função abre o arquivo
/// e acrescenta, em cada aba: painel congelado abaixo do cabeçalho, filtro
/// nas colunas e a logo no canto (DESIGN 7.9).
Uint8List addXlsxExtras(
  Uint8List bytes, {
  required List<SheetExtras> sheets,
  Uint8List? logo,
}) {
  final input = ZipDecoder().decodeBytes(bytes);
  final files = <String, List<int>>{
    for (final f in input.files)
      if (f.isFile) f.name: f.content as List<int>,
  };
  String text(String name) => utf8.decode(files[name]!);
  void put(String name, String value) => files[name] = utf8.encode(value);

  var workbook = text('xl/workbook.xml');
  final workbookRels = text('xl/_rels/workbook.xml.rels');
  var types = text('[Content_Types].xml');
  final definedNames = StringBuffer();

  final sheetTags = RegExp(r'<sheet\b[^>]*/>').allMatches(workbook).toList();
  for (var index = 0; index < sheetTags.length; index++) {
    final tag = sheetTags[index].group(0)!;
    final name = _attr(tag, 'name');
    final extras = sheets.where((s) => _xml(s.name) == name).firstOrNull;
    if (extras == null) continue;

    final rid = _attr(tag, 'r:id');
    final rel = RegExp('<Relationship\\b[^>]*Id="$rid"[^>]*/>')
        .firstMatch(workbookRels)!
        .group(0)!;
    final target = _attr(rel, 'Target').replaceFirst(RegExp('^/?xl/'), '');
    final path = 'xl/$target';
    final file = path.split('/').last;
    var xml = text(path);

    final lastCol = _column(extras.columns - 1);
    final top = extras.headerRow + 1;
    final range = 'A${extras.headerRow}:$lastCol${extras.lastRow}';

    // Cabeçalho congelado e sem as linhas de grade.
    final view =
        '<sheetViews><sheetView workbookViewId="0" showGridLines="0"'
        '${index == 0 ? ' tabSelected="1"' : ''}>'
        '<pane ySplit="${extras.headerRow}" topLeftCell="A$top" '
        'activePane="bottomLeft" state="frozen"/>'
        '<selection pane="bottomLeft" activeCell="A$top" sqref="A$top"/>'
        '</sheetView></sheetViews>';
    xml = xml.contains('<sheetViews>')
        ? xml.replaceFirst(RegExp(r'<sheetViews>.*?</sheetViews>'), view)
        : xml.replaceFirst('<sheetFormatPr', '$view<sheetFormatPr');

    // Filtro nas colunas.
    xml = xml.replaceFirst(
      '</sheetData>',
      '</sheetData><autoFilter ref="$range"/>',
    );
    definedNames.write(
      '<definedName name="_xlnm._FilterDatabase" localSheetId="$index" '
      'hidden="1">\'$name\'!\$A\$${extras.headerRow}:'
      '\$$lastCol\$${extras.lastRow}</definedName>',
    );

    // Logo no canto do cabeçalho.
    if (logo != null) {
      final drawing = 'logo_$index.xml';
      put('xl/drawings/$drawing', _drawingXml());
      put('xl/drawings/_rels/$drawing.rels', _relsXml(_imageRel));
      types = types.replaceFirst(
        '</Types>',
        '<Override PartName="/xl/drawings/$drawing" ContentType="'
            'application/vnd.openxmlformats-officedocument.drawing+xml"/>'
            '</Types>',
      );

      final relsPath = 'xl/worksheets/_rels/$file.rels';
      final drawingRel =
          '<Relationship Id="rIdLogo" Type="http://schemas.openxmlformats.org/'
          'officeDocument/2006/relationships/drawing" '
          'Target="../drawings/$drawing"/>';
      put(
        relsPath,
        files.containsKey(relsPath)
            ? text(
                relsPath,
              ).replaceFirst('</Relationships>', '$drawingRel</Relationships>')
            : _relsXml(drawingRel),
      );
      xml = xml.replaceFirst(
        '</worksheet>',
        '<drawing r:id="rIdLogo"/></worksheet>',
      );
    }
    put(path, xml);
  }

  if (definedNames.isNotEmpty) {
    workbook = workbook.contains('<definedNames>')
        ? workbook.replaceFirst(
            '</definedNames>',
            '$definedNames</definedNames>',
          )
        : workbook.replaceFirst(
            '</sheets>',
            '</sheets><definedNames>$definedNames</definedNames>',
          );
    put('xl/workbook.xml', workbook);
  }

  if (logo != null) {
    files['xl/media/logo.png'] = logo;
    if (!types.contains('Extension="png"')) {
      types = types.replaceFirst(
        '<Default ',
        '<Default Extension="png" ContentType="image/png"/><Default ',
      );
    }
  }
  put('[Content_Types].xml', types);

  final output = Archive();
  // O [Content_Types].xml vem primeiro, como o Excel gosta.
  final names = files.keys.toList()
    ..sort((a, b) {
      if (a == '[Content_Types].xml') return -1;
      if (b == '[Content_Types].xml') return 1;
      return 0;
    });
  for (final name in names) {
    final data = files[name]!;
    output.addFile(ArchiveFile(name, data.length, data));
  }
  return Uint8List.fromList(ZipEncoder().encode(output)!);
}

String _attr(String tag, String name) =>
    RegExp('$name="([^"]*)"').firstMatch(tag)!.group(1)!;

String _xml(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// 0 → A, 8 → I, 26 → AA.
String _column(int index) {
  var n = index + 1;
  final out = StringBuffer();
  while (n > 0) {
    final r = (n - 1) % 26;
    out.write(String.fromCharCode(65 + r));
    n = (n - 1) ~/ 26;
  }
  return out.toString().split('').reversed.join();
}

const _imageRel =
    '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/'
    'officeDocument/2006/relationships/image" Target="../media/logo.png"/>';

String _relsXml(String body) =>
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/'
    'relationships">$body</Relationships>';

/// Logo 64 x 64 px na coluna A, centralizada nas 4 linhas do cabeçalho.
String _drawingXml() {
  const emu = 9525; // 1 px
  const size = 64 * emu;
  return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<xdr:wsDr xmlns:xdr="http://schemas.openxmlformats.org/drawingml/2006/'
      'spreadsheetDrawing" xmlns:a="http://schemas.openxmlformats.org/'
      'drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/'
      'officeDocument/2006/relationships">'
      '<xdr:oneCellAnchor>'
      '<xdr:from><xdr:col>0</xdr:col><xdr:colOff>${12 * emu}</xdr:colOff>'
      '<xdr:row>0</xdr:row><xdr:rowOff>${16 * emu}</xdr:rowOff></xdr:from>'
      '<xdr:ext cx="$size" cy="$size"/>'
      '<xdr:pic><xdr:nvPicPr><xdr:cNvPr id="2" name="Logo SorteiaTime"/>'
      '<xdr:cNvPicPr><a:picLocks noChangeAspect="1"/></xdr:cNvPicPr>'
      '</xdr:nvPicPr><xdr:blipFill><a:blip r:embed="rId1"/>'
      '<a:stretch><a:fillRect/></a:stretch></xdr:blipFill>'
      '<xdr:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$size" cy="$size"/>'
      '</a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></xdr:spPr>'
      '</xdr:pic><xdr:clientData/></xdr:oneCellAnchor></xdr:wsDr>';
}
