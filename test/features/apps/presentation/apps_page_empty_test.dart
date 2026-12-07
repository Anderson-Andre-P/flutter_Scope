import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_scope/features/apps/application/apps_bloc.dart';
import 'package:flutter_scope/features/apps/domain/entities/app_details.dart';
import 'package:flutter_scope/features/apps/domain/entities/insights.dart';
import 'package:flutter_scope/features/apps/domain/entities/scan.dart';
import 'package:flutter_scope/features/apps/domain/entities/scanned_app.dart';
import 'package:flutter_scope/features/apps/domain/repositories/app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_apps.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_permission.dart';
import 'package:flutter_scope/features/apps/domain/usecases/request_permission.dart';
import 'package:flutter_scope/features/apps/domain/usecases/scan_apps.dart';
import 'package:flutter_scope/features/apps/presentation/apps_strings.dart';
import 'package:flutter_scope/features/apps/presentation/pages/apps_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/phone_screen.dart';
import '../../../helpers/pump_app.dart';

/// A device that was never scanned: access granted, nothing kept.
class _NeverScanned implements AppScanRepository {
  @override
  Future<ScanPermission> permission() async => ScanPermission.granted;

  @override
  Future<ScanPermission> requestPermission() async => ScanPermission.granted;

  @override
  Future<List<ScannedApp>> apps() async => const [];

  @override
  Stream<ScanProgress> scan() => const Stream.empty();

  @override
  Future<AppDetails> details(String id) => throw UnimplementedError();

  @override
  Future<Insights> insights() => throw UnimplementedError();

  @override
  Future<Uint8List?> icon(String id) async => null;
}

void main() {
  testBothThemes('before the first scan the page offers to start one', (
    t,
    dark,
  ) async {
    usePhoneScreen(t);
    final repo = _NeverScanned();
    var scans = 0;
    await pumpApp(
      t,
      BlocProvider(
        create: (_) => AppsBloc(
          GetPermission(repo),
          RequestPermission(repo),
          GetApps(repo),
          ScanApps(repo),
        )..add(const AppsStarted()),
        child: AppsPage(onScan: () => scans++, onOpenApp: (_) {}),
      ),
      dark: dark,
    );
    await t.pumpAndSettle();
    expect(find.text(AppsStrings.noScanTitle), findsOneWidget);
    expect(find.text(AppsStrings.emptyTitle), findsNothing);
    await t.tap(find.text(AppsStrings.startScan));
    expect(scans, 1);
  });
}
