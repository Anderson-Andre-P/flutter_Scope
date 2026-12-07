import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_progress_bar.dart';
import 'app_tone.dart';

/// Summary card of a list screen: an overline label with a trend icon, a
/// large value, a caption and a progress bar in the [tone] colour.
class AppSummaryTile extends StatelessWidget {
  const AppSummaryTile({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    required this.progress,
    this.icon = Icons.trending_up,
    this.tone = AppTone.primary,
  });

  final String label;
  final String value;
  final String caption;

  /// 0 to 1, how much of the whole the [value] is.
  final double progress;
  final IconData icon;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = c.toneForeground(tone);
    return MergeSemantics(
      child: Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: AppRadius.brMdPlus,
          border: Border.all(color: c.border),
          boxShadow: context.shadows.elev1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  // Shrinks a long label to fit the card instead of cutting it.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      style: AppTypography.overlineRegular.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.xs),
                Icon(icon, size: AppSizes.iconChip, color: color),
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: AppTypography.display.copyWith(color: c.textPrimary),
            ),
            SizedBox(height: AppSpacing.xxs),
            Text(
              caption,
              style: AppTypography.caption.copyWith(color: c.textMuted),
            ),
            SizedBox(height: AppSpacing.sm),
            AppProgressBar(value: progress, color: color),
          ],
        ),
      ),
    );
  }
}
