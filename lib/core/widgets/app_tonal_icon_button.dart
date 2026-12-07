import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/theme_context.dart';

/// Round icon button on the tonal primary fill (a top bar action such as
/// rescan or share). [label] is what a screen reader hears and a long press
/// shows. The touch target stays 44px around the 40px circle.
class AppTonalIconButton extends StatelessWidget {
  const AppTonalIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: AppSizes.minTouchTarget / 2,
          child: SizedBox.square(
            dimension: AppSizes.minTouchTarget,
            child: Center(
              child: Container(
                width: AppSizes.iconBox,
                height: AppSizes.iconBox,
                decoration: BoxDecoration(
                  color: c.primarySubtle,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: AppSizes.iconTopBar, color: c.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
