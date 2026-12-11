import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Crédito no rodapé da tela inicial (docs/DESIGN.md, seção 15).
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  static const credit = 'Desenvolvido por Joel M. Miranda';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 32,
        child: Center(
          child: Text(
            credit,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
