import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_pill_bottom_nav.dart';
import '../home_strings.dart';

/// The three tabs (Apps, Insights, Settings) and the bottom navigation.
class HomeShell extends StatelessWidget {
  const HomeShell({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: child,
    bottomNavigationBar: AppPillBottomNav(
      currentIndex: currentIndex,
      onTap: onTabSelected,
      items: const [
        AppBottomNavItem(
          icon: Icons.format_list_bulleted,
          label: HomeStrings.tabApps,
        ),
        AppBottomNavItem(
          icon: Icons.show_chart,
          label: HomeStrings.tabInsights,
        ),
        AppBottomNavItem(icon: Icons.settings, label: HomeStrings.tabSettings),
      ],
    ),
  );
}
