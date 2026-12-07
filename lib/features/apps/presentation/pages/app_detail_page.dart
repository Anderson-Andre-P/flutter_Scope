import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_check_chip.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_summary_tile.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../../../core/widgets/app_tonal_icon_button.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../application/app_detail_bloc.dart';
import '../../application/export_bloc.dart';
import '../../domain/entities/app_details.dart';
import '../../domain/entities/export_format.dart';
import '../apps_strings.dart';
import '../widgets/app_tile.dart';

/// Detail of one app: its header, then Overview / Packages / Evidence.
/// [shareSheetBuilder] wraps the share sheet's content in its bloc.
class AppDetailPage extends StatelessWidget {
  const AppDetailPage({super.key, required this.shareSheetBuilder});

  final Widget Function(Widget child) shareSheetBuilder;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(
      title: AppsStrings.detailTitle,
      showBack: true,
      actions: [
        AppTonalIconButton(
          icon: Icons.ios_share,
          label: AppsStrings.share,
          onPressed: () => AppBottomSheet.show<void>(
            context,
            title: AppsStrings.shareTitle(),
            child: shareSheetBuilder(
              ShareSheetContent(
                onCopied: () =>
                    AppSnackbar.success(context, AppsStrings.copied),
              ),
            ),
          ),
        ),
        SizedBox(width: AppSpacing.lg),
      ],
    ),
    body: BlocBuilder<AppDetailBloc, AppDetailState>(
      builder: (context, state) {
        final details = state.details;
        return switch (state.status) {
          DetailStatus.loading => ListView(
            padding: AppSpacing.screen,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < 4; i++) ...[
                const AppSkeleton.block(height: 72),
                SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
          DetailStatus.failure => AppErrorView(
            title: AppsStrings.detailFailedTitle,
            message: AppsStrings.loadFailedMessage,
            retryLabel: AppsStrings.retry,
            onRetry: () => Navigator.of(context).maybePop(),
          ),
          DetailStatus.ready when details != null => _Content(
            details: details,
            tab: state.tab,
          ),
          DetailStatus.ready => const SizedBox.shrink(),
        };
      },
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({required this.details, required this.tab});

  final AppDetails details;
  final DetailTab tab;

  static const _tabs = [
    (DetailTab.overview, AppsStrings.tabOverview),
    (DetailTab.packages, AppsStrings.tabPackages),
    (DetailTab.evidence, AppsStrings.tabEvidence),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = details.app;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.x2l,
      ),
      children: [
        AppCard(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              AppInitial(app.initial, size: AppSizes.avatarLg),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.name,
                      style: AppTypography.label.copyWith(color: c.textPrimary),
                    ),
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
        ),
        SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (value, label) in _tabs)
              AppCheckChip(
                label: label,
                selected: tab == value,
                onTap: () => context.read<AppDetailBloc>().add(
                  AppDetailTabChanged(value),
                ),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        ...switch (tab) {
          DetailTab.overview => _overview(context),
          DetailTab.packages => _packages(context),
          DetailTab.evidence => _evidence(context),
        },
      ],
    );
  }

  List<Widget> _overview(BuildContext context) {
    final c = context.colors;
    final flutter = details.app.isFlutter;
    final onBanner = flutter ? c.onPrimary : c.textPrimary;
    return [
      Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: flutter ? c.primary : c.card,
          borderRadius: AppRadius.brLg,
          border: flutter ? null : Border.all(color: c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: AppSizes.avatarMd,
                  height: AppSizes.avatarMd,
                  decoration: BoxDecoration(
                    color: flutter
                        ? c.onPrimary.withValues(alpha: .2)
                        : c.sunken,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    flutter ? Icons.check : Icons.close,
                    size: AppSizes.iconChip,
                    color: onBanner,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Text(
                  AppsStrings.detectionResult.toUpperCase(),
                  style: AppTypography.overlineRegular.copyWith(
                    color: flutter
                        ? c.onPrimary.withValues(alpha: .8)
                        : c.textMuted,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              details.headline,
              style: AppTypography.title.copyWith(color: onBanner),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              details.summary,
              style: AppTypography.bodySmall.copyWith(
                color: flutter ? c.onPrimary : c.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final tag in details.tags)
                  flutter ? _BannerTag(tag) : AppTag(label: tag),
              ],
            ),
          ],
        ),
      ),
      SizedBox(height: AppSpacing.md),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < details.rows.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.border),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        details.rows[i].label,
                        style: AppTypography.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Flexible(
                      child: Text(
                        details.rows[i].value,
                        textAlign: TextAlign.end,
                        style: AppTypography.labelMedium.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  // Design reference for the width of the packages bar.
  static const _packagesScale = 80;

  List<Widget> _packages(BuildContext context) {
    final c = context.colors;
    final packages = details.packages;
    if (packages.isEmpty) {
      return [
        const AppEmptyView(
          icon: Icons.inventory_2_outlined,
          title: AppsStrings.noPackages,
          message: AppsStrings.noPackagesMessage,
        ),
      ];
    }
    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AppSummaryTile(
                label: AppsStrings.packages,
                value: '${packages.length}',
                caption: AppsStrings.packagesCaption,
                progress: packages.length / _packagesScale,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppSummaryTile(
                label: AppsStrings.plugins,
                value: '${details.nativePluginCount}',
                caption: AppsStrings.pluginsCaption,
                progress: details.nativePluginCount / packages.length,
                tone: AppTone.success,
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: AppSpacing.md),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < packages.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.border),
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            packages[i].name,
                            style: AppTypography.monoBold.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xxs),
                          Text(
                            packages[i].description,
                            style: AppTypography.caption.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (packages[i].version.isNotEmpty)
                      AppTag(label: packages[i].version, mono: true),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _evidence(BuildContext context) {
    final c = context.colors;
    final evidence = details.evidence;
    final ratio = evidence.isEmpty ? 0 : details.foundSignals / evidence.length;
    return [
      if (details.app.isFlutter) ...[
        _ConfidenceBand(
          title: ratio >= .7
              ? AppsStrings.confidenceHigh
              : ratio >= .4
              ? AppsStrings.confidenceMedium
              : AppsStrings.confidenceLow,
          message: AppsStrings.signals(details.foundSignals, evidence.length),
          tone: ratio >= .7 ? AppTone.success : AppTone.alert,
        ),
        SizedBox(height: AppSpacing.md),
      ],
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < evidence.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.border),
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(
                      evidence[i].found ? Icons.check_circle : Icons.close,
                      size: AppSizes.icon,
                      color: evidence[i].found ? c.success : c.textMuted,
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            evidence[i].path,
                            style: AppTypography.mono.copyWith(
                              color: evidence[i].found
                                  ? c.textPrimary
                                  : c.textMuted,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xxs),
                          Text(
                            evidence[i].description,
                            style: AppTypography.caption.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

/// A tag on the solid primary banner.
class _BannerTag extends StatelessWidget {
  const _BannerTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: c.onPrimary.withValues(alpha: .2),
        borderRadius: AppRadius.brFull,
      ),
      child: Text(
        label,
        style: AppTypography.microBold.copyWith(color: c.onPrimary),
      ),
    );
  }
}

/// Content of the share sheet: the three export formats, Share and Cancel.
/// Needs an [ExportBloc] above it.
class ShareSheetContent extends StatelessWidget {
  const ShareSheetContent({super.key, required this.onCopied});

  /// Runs once the list is on the clipboard and the sheet is closed; it
  /// belongs to the page, whose context outlives the sheet.
  final VoidCallback onCopied;

  static const _formats = [
    (ExportFormat.csv, AppsStrings.formatCsv, AppsStrings.formatCsvHint),
    (ExportFormat.json, AppsStrings.formatJson, AppsStrings.formatJsonHint),
    (ExportFormat.text, AppsStrings.formatText, AppsStrings.formatTextHint),
  ];

  @override
  Widget build(BuildContext context) => BlocConsumer<ExportBloc, ExportState>(
    listenWhen: (previous, current) => current.content != null,
    listener: (context, state) async {
      final navigator = Navigator.of(context);
      await Clipboard.setData(ClipboardData(text: state.content ?? ''));
      navigator.pop();
      onCopied();
    },
    builder: (context, state) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppsStrings.shareMessage(state.flutterCount),
          style: AppTypography.bodySmall.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            for (final (format, label, hint) in _formats) ...[
              Expanded(
                child: _FormatTile(
                  label: label,
                  hint: hint,
                  selected: state.format == format,
                  onTap: () => context.read<ExportBloc>().add(
                    ExportFormatChanged(format),
                  ),
                ),
              ),
              if (format != ExportFormat.text) SizedBox(width: AppSpacing.sm),
            ],
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        AppButton(
          label: AppsStrings.share,
          onPressed: () =>
              context.read<ExportBloc>().add(const ExportSubmitted()),
        ),
        SizedBox(height: AppSpacing.sm),
        AppButton(
          label: AppsStrings.cancel,
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

/// Banner of the Evidence tab: how many Flutter signals the scan found.
class _ConfidenceBand extends StatelessWidget {
  const _ConfidenceBand({
    required this.title,
    required this.message,
    required this.tone,
  });

  final String title;
  final String message;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.toneBackground(tone),
        borderRadius: AppRadius.brMdPlus,
        border: Border.all(color: c.toneForeground(tone).withValues(alpha: .2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            size: AppSizes.icon,
            color: c.toneForeground(tone),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.label.copyWith(
                    color: c.toneForeground(tone),
                  ),
                ),
                Text(
                  message,
                  style: AppTypography.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One export format of the share sheet: a tile with its name and a hint.
class _FormatTile extends StatelessWidget {
  const _FormatTile({
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primarySubtle : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: selected ? c.primary : c.borderStrong),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(
                    color: selected ? c.primary : c.textPrimary,
                  ),
                ),
                Text(
                  hint,
                  style: AppTypography.micro.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
