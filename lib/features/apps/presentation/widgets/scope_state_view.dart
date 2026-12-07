import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_box.dart';

/// A centred state of the apps screens: a round icon, a title, a sentence
/// and up to two stacked buttons (the second one is the quiet choice).
class ScopeStateView extends StatelessWidget {
  const ScopeStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconBox(icon: icon, size: AppSizes.heroIcon, circle: true),
            SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.title.copyWith(color: c.textPrimary),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(color: c.textMuted),
            ),
            SizedBox(height: AppSpacing.x2l),
            AppButton(label: primaryLabel, onPressed: onPrimary),
            if (secondaryLabel != null) ...[
              SizedBox(height: AppSpacing.sm),
              AppButton(
                label: secondaryLabel!,
                variant: AppButtonVariant.secondary,
                onPressed: onSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
