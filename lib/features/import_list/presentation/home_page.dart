import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_footer.dart';
import '../application/roster_controller.dart';

/// Tela inicial: colar a lista do WhatsApp (docs/DESIGN.md, seção 7).
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (text.trim().isEmpty) {
      setState(() => _error = 'A área de transferência está vazia');
      return;
    }
    _controller.text = text;
    _continue();
  }

  void _continue() {
    final result = ref
        .read(rosterProvider.notifier)
        .loadFromText(_controller.text);
    if (result.isEmpty) {
      setState(() => _error = 'Não achei nomes numerados nessa lista');
      return;
    }
    setState(() => _error = null);
    context.push(AppRoutes.review);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          children: [
            Center(
              child: Semantics(
                label: 'SorteiaTime',
                image: true,
                child: Image.asset(
                  'assets/branding/logo.png',
                  height: 140,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Cola a lista da pelada', style: text.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Copia a lista do grupo do WhatsApp e cola aqui. '
              'O app pega só os nomes numerados.',
              style: text.labelMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              minLines: 8,
              maxLines: 14,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: '1. Joel\n2. Felipe\n3. Mike\n4.\n5.',
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste_rounded),
              label: const Text('Colar lista'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _continue,
              child: const Text('Continuar'),
            ),
            const SizedBox(height: 32),
            Text('Peladas anteriores', style: text.titleMedium),
            const SizedBox(height: 12),
            const _EmptyHistory(),
          ],
        ),
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
              Icons.history_rounded,
              color: AppColors.textDisabled,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Nenhuma pelada ainda',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
