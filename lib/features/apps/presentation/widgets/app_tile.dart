import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../application/app_icons_bloc.dart';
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

/// An app's launcher icon, or its first letter while the icon loads and when
/// the app has none. Asks [AppIconsBloc] for the icon when it first shows.
class AppIcon extends StatefulWidget {
  const AppIcon(this.app, {super.key, this.size});

  final ScannedApp app;
  final double? size;

  @override
  State<AppIcon> createState() => _AppIconState();
}

class _AppIconState extends State<AppIcon> {
  @override
  void initState() {
    super.initState();
    _request();
  }

  // A list reuses the widget at a position when the filter or the search
  // changes what is there, so the icon follows the app, not the widget.
  @override
  void didUpdateWidget(AppIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.id != widget.app.id) _request();
  }

  void _request() =>
      context.read<AppIconsBloc>().add(AppIconRequested(widget.app.id));

  @override
  Widget build(BuildContext context) {
    final side = widget.size ?? AppSizes.avatarXl;
    return BlocSelector<AppIconsBloc, AppIconsState, Uint8List?>(
      selector: (state) => state.icons[widget.app.id],
      builder: (context, bytes) => bytes == null
          ? AppInitial(widget.app.initial, size: side)
          : ClipRRect(
              borderRadius: AppRadius.brMd,
              child: Image.memory(
                bytes,
                width: side,
                height: side,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                // The name next to it says which app this is.
                excludeFromSemantics: true,
                gaplessPlayback: true,
              ),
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
      label: AppsStrings.badgeFlutter(app.frameworkVersion),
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
          AppIcon(app),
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
