import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_interactive.dart';

/// Single-choice filter chip: the selected one is tinted and carries a
/// check mark, the others are outlined.
class AppCheckChip extends StatelessWidget {
  const AppCheckChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: true,
        child: AppInteractive(
          onTap: onTap,
          borderRadius: AppRadius.brFull,
          surface: (state) => (
            color: selected ? c.primarySubtle : c.card,
            border: selected ? c.primary : c.borderStrong,
            shadows: const <BoxShadow>[],
          ),
          builder: (context, state) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSizes.chip),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      Icon(
                        Icons.check,
                        size: AppSizes.iconChip,
                        color: c.primary,
                      ),
                      SizedBox(width: AppSpacing.xs),
                    ],
                    Text(
                      label,
                      style: AppTypography.labelMedium.copyWith(
                        color: selected ? c.primary : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
