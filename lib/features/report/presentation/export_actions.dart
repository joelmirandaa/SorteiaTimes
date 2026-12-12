import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../application/report_exporter.dart';
import '../domain/pelada_report.dart';

/// Botões "PDF" e "Planilha" (Resumo e histórico).
class ExportButtons extends ConsumerWidget {
  const ExportButtons({super.key, required this.report});

  final PeladaReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () => exportPdf(context, ref, report),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('PDF'),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => exportSpreadsheet(context, ref, [report]),
              icon: const Icon(Icons.table_chart_outlined),
              label: const Text('Planilha'),
            ),
          ),
        ),
      ],
    );
  }
}

/// Pergunta se é para compartilhar ou salvar/imprimir e gera o PDF.
Future<void> exportPdf(
  BuildContext context,
  WidgetRef ref,
  PeladaReport report,
) async {
  final choice = await _choose(context, 'Relatório em PDF', const [
    _Option(
      'share',
      Icons.share_outlined,
      'Compartilhar',
      'WhatsApp, e-mail ou qualquer app',
    ),
    _Option(
      'print',
      Icons.save_alt_outlined,
      'Salvar ou imprimir',
      'Escolha "Salvar como PDF" para guardar no celular',
    ),
  ]);
  if (choice == null || !context.mounted) return;
  final exporter = ref.read(reportExporterProvider);
  await _run(
    context,
    () => choice == 'share'
        ? exporter.sharePdf(report)
        : exporter.printPdf(report),
  );
}

/// Pergunta o formato (XLSX ou CSV) e compartilha a planilha.
Future<void> exportSpreadsheet(
  BuildContext context,
  WidgetRef ref,
  List<PeladaReport> reports,
) async {
  final choice = await _choose(
    context,
    reports.length == 1 ? 'Planilha' : 'Planilha de ${reports.length} peladas',
    const [
      _Option(
        'xlsx',
        Icons.table_chart_outlined,
        'Excel (XLSX)',
        'Com cores, logo e totais por time',
      ),
      _Option(
        'csv',
        Icons.notes_outlined,
        'CSV',
        'Só os dados, para qualquer programa',
      ),
    ],
  );
  if (choice == null || !context.mounted) return;
  final exporter = ref.read(reportExporterProvider);
  await _run(
    context,
    () => choice == 'xlsx'
        ? exporter.shareXlsx(reports)
        : exporter.shareCsv(reports),
  );
}

Future<void> _run(BuildContext context, Future<void> Function() action) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Não deu para gerar o arquivo. Tenta de novo?'),
        ),
      );
  }
}

class _Option {
  const _Option(this.id, this.icon, this.title, this.subtitle);

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
}

Future<String?> _choose(
  BuildContext context,
  String title,
  List<_Option> options,
) => showModalBottomSheet<String>(
  context: context,
  showDragHandle: true,
  builder: (context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        for (final o in options)
          ListTile(
            minTileHeight: 64,
            leading: Icon(o.icon, color: AppColors.brandGreen),
            title: Text(o.title),
            subtitle: Text(o.subtitle),
            onTap: () => Navigator.pop(context, o.id),
          ),
        const SizedBox(height: 12),
      ],
    ),
  ),
);
