import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../domain/player_stats.dart';

/// Cartãozinho colorido (amarelo ou vermelho).
class CardIcon extends StatelessWidget {
  const CardIcon(this.type, {super.key, this.size = 16, this.dimmed = false});

  final CardType type;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final color = type == CardType.yellow
        ? AppColors.cardYellow
        : AppColors.cardRed;
    return Container(
      width: size * 0.72,
      height: size,
      decoration: BoxDecoration(
        color: dimmed ? color.withValues(alpha: 0.3) : color,
        borderRadius: BorderRadius.circular(size / 8),
      ),
    );
  }
}

/// Etiqueta com contorno (PRESENTE, FALTOU, PIX...).
class StatusTag extends StatelessWidget {
  const StatusTag({
    super.key,
    required this.label,
    required this.color,
    this.filled = false,
  });

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color : null,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: filled ? AppColors.textPrimary : color,
        ),
      ),
    );
  }
}

Color paymentColor(Payment payment) => switch (payment) {
  Payment.unpaid => AppColors.danger,
  Payment.pix => AppColors.success,
  Payment.cash => AppColors.info,
};

Color presenceColor(Presence presence) => switch (presence) {
  Presence.unmarked => AppColors.textSecondary,
  Presence.present => AppColors.success,
  Presence.absent => AppColors.danger,
};

/// PIX, DINHEIRO ou NÃO PAGO.
class PaymentTag extends StatelessWidget {
  const PaymentTag(this.payment, {super.key});

  final Payment payment;

  @override
  Widget build(BuildContext context) => StatusTag(
    label: payment.label,
    color: paymentColor(payment),
    filled: payment.isPaid,
  );
}

/// PRESENTE ou FALTOU. Sem marcação não mostra nada.
class PresenceTag extends StatelessWidget {
  const PresenceTag(this.presence, {super.key});

  final Presence presence;

  @override
  Widget build(BuildContext context) {
    if (presence == Presence.unmarked) return const SizedBox.shrink();
    return StatusTag(label: presence.label, color: presenceColor(presence));
  }
}

String goalsLabel(int goals) => goals == 1 ? '1 gol' : '$goals gols';

String cardsLabel(CardType type, int count) {
  final color = type == CardType.yellow ? 'amarelo' : 'vermelho';
  return count == 1 ? '1 cartão $color' : '$count cartões ${color}s';
}
