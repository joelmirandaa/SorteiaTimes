import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../application/match_timer_controller.dart';
import '../domain/match_timer.dart';
import 'scoreboard_card.dart';
import 'timer_ring.dart';

/// Aba Jogo: cronômetro da partida (docs/DESIGN.md, seção 7; PROJETO 3.5).
class MatchTimerTab extends ConsumerStatefulWidget {
  const MatchTimerTab({super.key});

  static const presets = [5, 7, 10, 12, 15];

  @override
  ConsumerState<MatchTimerTab> createState() => _MatchTimerTabState();
}

class _MatchTimerTabState extends ConsumerState<MatchTimerTab>
    with SingleTickerProviderStateMixin {
  Timer? _refresh;
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void initState() {
    super.initState();
    // Redesenha o tempo enquanto conta.
    _refresh = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (ref.read(matchTimerProvider).status == TimerStatus.running) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _blink.dispose();
    super.dispose();
  }

  void _syncBlink(TimerStatus status) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (status == TimerStatus.finished && !reduceMotion) {
      if (!_blink.isAnimating) _blink.repeat(reverse: true);
    } else if (_blink.isAnimating || _blink.value != 0) {
      _blink
        ..stop()
        ..value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(matchTimerProvider);
    final controller = ref.read(matchTimerProvider.notifier);
    final now = clock.now();
    final remaining = timer.remaining(now);
    final status = timer.status;
    final running = status == TimerStatus.running;
    final lastMinute = remaining <= const Duration(minutes: 1);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncBlink(status);
    });

    final Color ringColor = switch (status) {
      TimerStatus.finished => AppColors.danger,
      _ when lastMinute && status != TimerStatus.idle => AppColors.brandOrange,
      _ => AppColors.brandGreen,
    };
    final Color timeColor = switch (status) {
      TimerStatus.running => AppColors.brandLime,
      TimerStatus.finished => AppColors.danger,
      _ => AppColors.textPrimary,
    };
    final label = switch (status) {
      TimerStatus.idle => 'Pronto para começar',
      TimerStatus.running => 'Rodando',
      TimerStatus.paused => 'Pausado',
      TimerStatus.finished => 'Tempo acabou!',
    };
    final mainAction = switch (status) {
      TimerStatus.idle => ('Iniciar', Icons.play_arrow_rounded),
      TimerStatus.running => ('Pausar', Icons.pause_rounded),
      TimerStatus.paused => ('Continuar', Icons.play_arrow_rounded),
      TimerStatus.finished => ('Iniciar de novo', Icons.replay_rounded),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        const ScoreboardCard(),
        const SizedBox(height: 20),
        Center(
          child: AnimatedBuilder(
            animation: _blink,
            builder: (context, child) =>
                Opacity(opacity: 1 - _blink.value * 0.7, child: child),
            child: TimerRing(
              // No fim, o anel fica cheio em vermelho (e pisca).
              progress: status == TimerStatus.finished
                  ? 0
                  : timer.progress(now),
              color: ringColor,
              trackColor: AppColors.surfaceRaised,
              size: 256,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: FittedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatClock(remaining),
                        semanticsLabel: 'Faltam ${formatClock(remaining)}',
                        style: AppTypography.timer.copyWith(color: timeColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: status == TimerStatus.finished
                              ? AppColors.danger
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 64,
          child: FilledButton.icon(
            onPressed: running ? controller.pause : controller.start,
            icon: Icon(mainAction.$2, size: 28),
            label: Text(mainAction.$1, style: const TextStyle(fontSize: 18)),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: status == TimerStatus.idle ? null : controller.reset,
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('Reiniciar'),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.notifications_active_outlined,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'O apito toca mesmo com a tela bloqueada.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _DurationPicker(
          minutes: timer.duration.inMinutes,
          enabled: !running,
          onChanged: (m) => controller.setDuration(Duration(minutes: m)),
        ),
      ],
    );
  }
}

/// Tempo da partida: atalhos e ajuste fino de minuto em minuto.
class _DurationPicker extends StatelessWidget {
  const _DurationPicker({
    required this.minutes,
    required this.enabled,
    required this.onChanged,
  });

  final int minutes;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final min = MatchTimerState.minDuration.inMinutes;
    final max = MatchTimerState.maxDuration.inMinutes;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tempo da partida',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton.filled(
                  tooltip: 'Menos 1 minuto',
                  onPressed: enabled && minutes > min
                      ? () => onChanged(minutes - 1)
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                  style: _roundStyle,
                ),
                SizedBox(
                  width: 64,
                  child: Text(
                    '$minutes min',
                    textAlign: TextAlign.center,
                    style: AppTypography.number.copyWith(
                      color: enabled
                          ? AppColors.brandLime
                          : AppColors.textDisabled,
                    ),
                  ),
                ),
                IconButton.filled(
                  tooltip: 'Mais 1 minuto',
                  onPressed: enabled && minutes < max
                      ? () => onChanged(minutes + 1)
                      : null,
                  icon: const Icon(Icons.add_rounded),
                  style: _roundStyle,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in MatchTimerTab.presets)
                  ChoiceChip(
                    label: Text('$preset min'),
                    selected: preset == minutes,
                    onSelected: enabled ? (_) => onChanged(preset) : null,
                    showCheckmark: false,
                    selectedColor: AppColors.brandGreen,
                    backgroundColor: AppColors.surfaceRaised,
                    disabledColor: AppColors.surfaceRaised,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: preset == minutes
                          ? AppColors.onBrandGreen
                          : (enabled
                                ? AppColors.textPrimary
                                : AppColors.textDisabled),
                    ),
                    shape: const StadiumBorder(),
                    side: BorderSide.none,
                  ),
              ],
            ),
            if (!enabled) ...[
              const SizedBox(height: 8),
              Text(
                'Pause para trocar o tempo.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static final _roundStyle = IconButton.styleFrom(
    minimumSize: const Size(48, 48),
    backgroundColor: AppColors.surfaceRaised,
    foregroundColor: AppColors.brandGreen,
    disabledBackgroundColor: AppColors.surfaceRaised,
    disabledForegroundColor: AppColors.textDisabled,
  );
}
