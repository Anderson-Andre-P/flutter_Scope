import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection_container.dart';
import '../../features/apps/application/app_detail_bloc.dart';
import '../../features/apps/application/apps_bloc.dart';
import '../../features/apps/application/export_bloc.dart';
import '../../features/apps/application/insights_bloc.dart';
import '../../features/apps/application/scan_bloc.dart';
import '../../features/apps/presentation/pages/app_detail_page.dart';
import '../../features/apps/presentation/pages/apps_page.dart';
import '../../features/apps/presentation/pages/insights_page.dart';
import '../../features/apps/presentation/pages/scan_page.dart';
import '../../features/home/presentation/pages/home_shell.dart';
import '../../features/settings/application/settings_bloc.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import 'app_routes.dart';

abstract final class AppRouter {
  static GoRouter create() => GoRouter(
    initialLocation: AppRoutes.apps,
    routes: [
      GoRoute(
        path: AppRoutes.scan,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<ScanBloc>()..add(const ScanStarted()),
          child: ScanPage(onClose: () => context.pop()),
        ),
      ),
      GoRoute(
        path: AppRoutes.appDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BlocProvider(
            create: (_) => sl<AppDetailBloc>()..add(AppDetailRequested(id)),
            child: AppDetailPage(
              shareSheetBuilder: (child) => BlocProvider(
                create: (_) => sl<ExportBloc>()..add(const ExportStarted()),
                child: child,
              ),
            ),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(
          currentIndex: shell.currentIndex,
          onTabSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          child: shell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.apps,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<AppsBloc>()..add(const AppsStarted()),
                  child: Builder(
                    builder: (context) => AppsPage(
                      onScan: () async {
                        final bloc = context.read<AppsBloc>();
                        await context.push<void>(AppRoutes.scan);
                        bloc.add(const AppsRefreshed());
                      },
                      onOpenApp: (id) =>
                          context.push(AppRoutes.appDetailOf(id)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.insights,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      sl<InsightsBloc>()..add(const InsightsStarted()),
                  child: const InsightsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      sl<SettingsBloc>()..add(const SettingsStarted()),
                  child: const SettingsPage(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
