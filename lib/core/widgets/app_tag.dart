import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import 'app_tone.dart';

export 'app_tone.dart';

/// Small rounded label with no status dot: a framework, a version, a build
/// mode. [mono] sets it in the code font (versions, identifiers).
class AppTag extends StatelessWidget {
  const AppTag({
    super.key,
    required this.label,
    this.tone = AppTone.neutral,
    this.mono = false,
  });

  final String label;
  final AppTone tone;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = mono ? AppTypography.mono : AppTypography.microBold;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: c.toneBackground(tone),
        borderRadius: AppRadius.brSm,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: base.copyWith(color: c.toneForeground(tone)),
      ),
    );
  }
}
