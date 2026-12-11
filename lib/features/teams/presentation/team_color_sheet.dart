import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/team_colors.dart';
import '../application/team_colors_controller.dart';

/// Seletor de cor da camisa (docs/DESIGN.md, seção 5: dropdown como grade
/// de bolinhas coloridas em bottom sheet).
///
/// [usedBy] diz qual outro time já usa cada cor; escolher uma delas troca as
/// cores dos dois times.
Future<TeamColor?> showTeamColorSheet(
  BuildContext context, {
  required TeamColor current,
  required Map<TeamColor, String> usedBy,
}) {
  return showModalBottomSheet<TeamColor>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cor do ${teamName(current)}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Se a cor já for de outro time, os dois trocam.',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 16,
              children: [
                for (final color in TeamColor.values)
                  _ColorOption(
                    color: color,
                    selected: color == current,
                    usedBy: color == current ? null : usedBy[color],
                    onTap: () => Navigator.of(context).pop(color),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.color,
    required this.selected,
    required this.usedBy,
    required this.onTap,
  });

  final TeamColor color;
  final bool selected;
  final String? usedBy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: usedBy == null ? color.label : '${color.label}, em uso no $usedBy',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 64,
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.brandGreen : Colors.transparent,
                    width: 3,
                  ),
                ),
                padding: const EdgeInsets.all(3),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color.background,
                    shape: BoxShape.circle,
                    border: color.border == null
                        ? null
                        : Border.all(color: color.border!),
                  ),
                  child: selected
                      ? Icon(Icons.check_rounded, color: color.foreground)
                      : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                color.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                usedBy == null ? ' ' : 'em uso',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
