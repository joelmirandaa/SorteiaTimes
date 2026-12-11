import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../application/player_stats_controller.dart';
import '../domain/player_stats.dart';

/// Ações rápidas no jogador, com vibração curta, aviso com Desfazer e a
/// pergunta de presença para quem estava como Faltou (PROJETO 3.6 e 3.9).
class PlayerActions {
  PlayerActions(this.context, this.ref, {required this.id, required this.name});

  final BuildContext context;
  final WidgetRef ref;
  final int id;
  final String name;

  /// Dentro do painel rápido o aviso ficaria escondido atrás dele: lá o
  /// próprio painel mostra a mudança e tem os botões para voltar.
  bool showSnackBar = true;

  PlayerStatsController get _stats => ref.read(playerStatsProvider.notifier);

  Future<void> goal([int delta = 1]) => _activity(
    () => _stats.addGoal(id, delta),
    delta > 0 ? 'Gol do $name!' : 'Gol tirado do $name',
  );

  Future<void> card(CardType type, [int delta = 1]) => _activity(
    () => _stats.addCard(id, type, delta),
    delta > 0 ? '${type.label} para $name' : '${type.label} tirado do $name',
  );

  Future<void> payment(Payment payment) => _activity(
    () => _stats.setPayment(id, payment),
    payment.isPaid ? '$name pagou no ${payment.label}' : '$name: não pago',
  );

  void presence(Presence presence) {
    final before = _stats.of(id);
    _stats.setPresence(id, presence);
    _feedback(before, switch (presence) {
      Presence.absent => '$name faltou',
      Presence.present => '$name está presente',
      Presence.unmarked => '$name sem marcação',
    });
  }

  void toggleAbsent() => presence(
    _stats.of(id).mark == Presence.absent ? Presence.unmarked : Presence.absent,
  );

  Future<void> _activity(VoidCallback change, String message) async {
    final before = _stats.of(id);
    change();
    final after = _stats.of(id);
    _feedback(before, message);
    // Quem estava como Faltou e ganhou gol, cartão ou pagamento: pergunta.
    if (after.mark == Presence.absent && after.hasActivity && after != before) {
      await _askPresent();
    }
  }

  void _feedback(PlayerStats before, String message) {
    HapticFeedback.lightImpact();
    if (!showSnackBar) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Desfazer',
            textColor: AppColors.brandGreen,
            onPressed: () => _stats.restore(id, before),
          ),
        ),
      );
  }

  Future<void> _askPresent() async {
    final present = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('$name estava como Faltou'),
        content: const Text('Marcar como presente?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continua faltou'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Marcar presente'),
          ),
        ],
      ),
    );
    if (present == true) _stats.setPresence(id, Presence.present);
  }
}
