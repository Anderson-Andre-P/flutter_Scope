import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/scan_bloc.dart';
import '../../domain/entities/scanned_app.dart';
import '../apps_strings.dart';
import '../widgets/app_tile.dart';

/// Scanning screen: progress of the scan and the Flutter apps found so far.
/// [onClose] runs when the scan finishes or is stopped.
class ScanPage extends StatelessWidget {
  const ScanPage({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => BlocConsumer<ScanBloc, ScanState>(
    listener: (context, state) {
      if (state.status == ScanStatus.failure) {
        AppSnackbar.error(context, AppsStrings.scanFailed);
      }
      if (state.status != ScanStatus.running) onClose();
    },
    builder: (context, state) {
      final c = context.colors;
      final progress = state.progress;
      return Scaffold(
        appBar: const AppTopBar(title: AppsStrings.scanningTitle),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.x2l,
          ),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          AppsStrings.scanProgress(
                            progress?.scanned ?? 0,
                            progress?.total ?? 0,
                          ),
                          style: AppTypography.title.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${progress?.percent ?? 0}%',
                        style: AppTypography.micro.copyWith(color: c.primary),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  AppProgressBar(value: progress?.fraction ?? 0),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    AppsStrings.checking(progress?.current ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            const SectionOverline(AppsStrings.foundSoFar),
            SizedBox(height: AppSpacing.md),
            for (final app
                in progress?.found.reversed.toList() ??
                    const <ScannedApp>[]) ...[
              AppTile(key: ValueKey(app.id), app: app, onTap: () {}),
              SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: AppButton(
              label: AppsStrings.stopScan,
              variant: AppButtonVariant.secondary,
              onPressed: () =>
                  context.read<ScanBloc>().add(const ScanStopped()),
            ),
          ),
        ),
      );
    },
  );
}
