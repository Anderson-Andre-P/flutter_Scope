import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_bottom_nav.dart';

/// Bottom bar where only the active tab shows its label: a tonal pill with
/// the icon and the label side by side; the others are the icon alone.
/// Every tab keeps its label for screen readers.
class AppPillBottomNav extends StatelessWidget {
  const AppPillBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inset = MediaQuery.paddingOf(context).bottom;
    final total = max(AppSizes.bottomNav, AppSizes.bottomNavContent + inset);
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.topXl,
        side: BorderSide(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppSizes.barTextScaleMax,
          child: SizedBox(
            height: total - inset,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _tab(c.primary, c.primarySubtle, c.textMuted, i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(Color active, Color activeFill, Color inactive, int i) {
    final selected = i == currentIndex;
    return Semantics(
      selected: selected,
      button: true,
      label: items[i].label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: () => onTap(i),
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: selected ? AppSpacing.md : AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: selected ? activeFill : Colors.transparent,
                borderRadius: AppRadius.brFull,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    items[i].icon,
                    size: AppSizes.icon,
                    color: selected ? active : inactive,
                  ),
                  if (selected) ...[
                    SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        items[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: active,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
