import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../domain/entities/framework.dart';
import '../../domain/entities/scanned_app.dart';
import '../apps_strings.dart';

/// The rounded square with an app's first letter, standing in for its icon.
class AppInitial extends StatelessWidget {
  const AppInitial(this.initial, {super.key, this.size});

  final String initial;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final side = size ?? AppSizes.avatarXl;
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.primarySubtle,
        borderRadius: AppRadius.brMd,
      ),
      child: Text(
        initial,
        style: AppTypography.heading.copyWith(color: c.primary),
      ),
    );
  }
}

/// The framework label of an app: "Flutter 3.22.2", "React Native", "Native".
class FrameworkTag extends StatelessWidget {
  const FrameworkTag(this.app, {super.key});

  final ScannedApp app;

  @override
  Widget build(BuildContext context) => switch (app.framework) {
    Framework.flutter => AppTag(
      label: AppsStrings.badgeFlutter(app.frameworkVersion ?? ''),
      tone: AppTone.primary,
    ),
    Framework.reactNative => const AppTag(
      label: AppsStrings.badgeReactNative,
      tone: AppTone.alert,
    ),
    Framework.native => const AppTag(label: AppsStrings.badgeNative),
  };
}

/// One row of the app list.
class AppTile extends StatelessWidget {
  const AppTile({super.key, required this.app, required this.onTap});

  final ScannedApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          AppInitial(app.initial),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(color: c.textPrimary),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  app.packageName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          FrameworkTag(app),
        ],
      ),
    );
  }
}
