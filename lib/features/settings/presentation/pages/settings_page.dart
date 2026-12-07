import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/mode/theme_mode_bloc.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/settings_bloc.dart';
import '../../domain/entities/scan_settings.dart';
import '../settings_strings.dart';

/// Settings tab: scanning options and notifications, each a switch that
/// applies at once.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _scanning = [
    (
      SettingKey.includeSystemApps,
      SettingsStrings.includeSystem,
      SettingsStrings.includeSystemHint,
    ),
    (
      SettingKey.detectOtherFrameworks,
      SettingsStrings.detectOthers,
      SettingsStrings.detectOthersHint,
    ),
    (
      SettingKey.scanOnLaunch,
      SettingsStrings.scanOnLaunch,
      SettingsStrings.scanOnLaunchHint,
    ),
  ];

  static const _notifications = [
    (
      SettingKey.notifyNewFlutterApp,
      SettingsStrings.newFlutterApp,
      SettingsStrings.newFlutterAppHint,
    ),
    (
      SettingKey.notifyVersionUpdates,
      SettingsStrings.versionUpdates,
      SettingsStrings.versionUpdatesHint,
    ),
  ];

  /// In this order: follow the device first, then the two fixed looks.
  static const _themeModes = [
    AppSegment(
      value: ThemeMode.system,
      label: SettingsStrings.themeSystem,
      icon: Icons.brightness_auto,
    ),
    AppSegment(
      value: ThemeMode.dark,
      label: SettingsStrings.themeDark,
      icon: Icons.dark_mode,
    ),
    AppSegment(
      value: ThemeMode.light,
      label: SettingsStrings.themeLight,
      icon: Icons.light_mode,
    ),
  ];

  static bool _value(ScanSettings s, SettingKey key) => switch (key) {
    SettingKey.includeSystemApps => s.includeSystemApps,
    SettingKey.detectOtherFrameworks => s.detectOtherFrameworks,
    SettingKey.scanOnLaunch => s.scanOnLaunch,
    SettingKey.notifyNewFlutterApp => s.notifyNewFlutterApp,
    SettingKey.notifyVersionUpdates => s.notifyVersionUpdates,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final settings = context.select<SettingsBloc, ScanSettings>(
      (b) => b.state.settings,
    );
    final themeMode = context.select<ThemeModeBloc, ThemeMode>(
      (b) => b.state.mode,
    );
    return Scaffold(
      appBar: const AppTopBar(title: SettingsStrings.title),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.x2l,
        ),
        children: [
          const SectionOverline(SettingsStrings.scanning),
          SizedBox(height: AppSpacing.sm),
          _Group(rows: _scanning, settings: settings),
          SizedBox(height: AppSpacing.x2l),
          const SectionOverline(SettingsStrings.notifications),
          SizedBox(height: AppSpacing.sm),
          _Group(rows: _notifications, settings: settings),
          SizedBox(height: AppSpacing.x2l),
          const SectionOverline(SettingsStrings.appearance),
          SizedBox(height: AppSpacing.sm),
          AppSegmentedControl<ThemeMode>(
            segments: _themeModes,
            selected: themeMode,
            onChanged: (mode) =>
                context.read<ThemeModeBloc>().add(ThemeModeChanged(mode)),
          ),
          SizedBox(height: AppSpacing.lg),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) => Text(
              SettingsStrings.footer(snapshot.data?.version ?? ''),
              style: AppTypography.caption.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.rows, required this.settings});

  final List<(SettingKey, String, String)> rows;
  final ScanSettings settings;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(height: 1, color: context.colors.border),
          AppListTile(
            title: rows[i].$2,
            subtitle: rows[i].$3,
            onTap: () => context.read<SettingsBloc>().add(
              SettingToggled(
                rows[i].$1,
                !SettingsPage._value(settings, rows[i].$1),
              ),
            ),
            trailing: AppSwitch(
              value: SettingsPage._value(settings, rows[i].$1),
              onChanged: (value) => context.read<SettingsBloc>().add(
                SettingToggled(rows[i].$1, value),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
