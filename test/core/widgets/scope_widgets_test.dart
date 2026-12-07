import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_scope/core/theme/app_tokens.dart';
import 'package:flutter_scope/core/widgets/app_bottom_nav.dart';
import 'package:flutter_scope/core/widgets/app_check_chip.dart';
import 'package:flutter_scope/core/widgets/app_pill_bottom_nav.dart';
import 'package:flutter_scope/core/widgets/app_progress_bar.dart';
import 'package:flutter_scope/core/widgets/app_summary_tile.dart';
import 'package:flutter_scope/core/widgets/app_tag.dart';
import 'package:flutter_scope/core/widgets/app_tonal_icon_button.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/phone_screen.dart';

void main() {
  testBothThemes('AppSummaryTile shows the label, value, caption and bar', (
    t,
    dark,
  ) async {
    usePhoneScreen(t);
    await pumpApp(
      t,
      const AppSummaryTile(
        label: 'Flutter apps',
        value: '12',
        caption: 'of 87 scanned',
        progress: .14,
      ),
      dark: dark,
    );
    expect(find.text('FLUTTER APPS'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('of 87 scanned'), findsOneWidget);
    expect(find.byType(AppProgressBar), findsOneWidget);
  });

  testBothThemes('AppTag shows its label', (t, dark) async {
    await pumpApp(
      t,
      const Column(
        children: [
          AppTag(label: 'Flutter 3.22.2', tone: AppTone.primary),
          AppTag(label: '6.1.2', mono: true),
        ],
      ),
      dark: dark,
    );
    expect(find.text('Flutter 3.22.2'), findsOneWidget);
    expect(find.text('6.1.2'), findsOneWidget);
  });

  testBothThemes('AppCheckChip checks only the selected chip', (t, dark) async {
    var taps = 0;
    await pumpApp(
      t,
      Row(
        children: [
          AppCheckChip(label: 'One', selected: true, onTap: () => taps++),
          AppCheckChip(label: 'Two', selected: false, onTap: () => taps += 10),
        ],
      ),
      dark: dark,
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
    await t.tap(find.text('Two'));
    expect(taps, 10);
  });

  testBothThemes('AppPillBottomNav labels only the active tab', (
    t,
    dark,
  ) async {
    usePhoneScreen(t);
    var tapped = -1;
    await pumpApp(
      t,
      AppPillBottomNav(
        currentIndex: 1,
        onTap: (i) => tapped = i,
        items: const [
          AppBottomNavItem(icon: Icons.list, label: 'Apps'),
          AppBottomNavItem(icon: Icons.show_chart, label: 'Insights'),
          AppBottomNavItem(icon: Icons.settings, label: 'Settings'),
        ],
      ),
      dark: dark,
    );
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Apps'), findsNothing);
    expect(find.bySemanticsLabel('Apps'), findsOneWidget);
    await t.tap(find.byIcon(Icons.settings));
    expect(tapped, 2);
  });

  testBothThemes('AppTonalIconButton keeps a 44px touch target', (
    t,
    dark,
  ) async {
    var pressed = false;
    await pumpApp(
      t,
      AppTonalIconButton(
        icon: Icons.sync,
        label: 'Scan again',
        onPressed: () => pressed = true,
      ),
      dark: dark,
    );
    expect(
      t.getSize(find.byType(AppTonalIconButton)),
      const Size.square(AppSizes.minTouchTarget),
    );
    await t.tap(find.byTooltip('Scan again'));
    expect(pressed, isTrue);
  });

  testBothThemes('AppSummaryTile keeps a long label whole in a narrow card', (
    t,
    dark,
  ) async {
    usePhoneScreen(t);
    await pumpApp(
      t,
      const SizedBox(
        width: 150,
        child: AppSummaryTile(
          label: 'Unique packages',
          value: '19',
          caption: 'across 5 apps',
          progress: .4,
        ),
      ),
      dark: dark,
    );
    final label = t.renderObject<RenderParagraph>(find.text('UNIQUE PACKAGES'));
    // Shrunk to fit, not cut with an ellipsis.
    expect(label.didExceedMaxLines, isFalse);
    expect(t.takeException(), isNull);
  });
}
