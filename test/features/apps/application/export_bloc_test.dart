import 'package:flutter_scope/core/share/share_service.dart';
import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/apps/application/export_bloc.dart';
import 'package:flutter_scope/features/apps/data/fake_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/entities/export_format.dart';
import 'package:flutter_scope/features/apps/domain/usecases/export_apps.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_apps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Share implements ShareService {
  ShareOutcome outcome = ShareOutcome.shared;
  Object? error;
  final texts = <String>[];
  final files = <({String content, String fileName, String mimeType})>[];

  @override
  Future<ShareOutcome> shareText(String text, {String? subject}) async {
    if (error != null) throw error!;
    texts.add(text);
    return outcome;
  }

  @override
  Future<ShareOutcome> shareFile({
    required String content,
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    if (error != null) throw error!;
    files.add((content: content, fileName: fileName, mimeType: mimeType));
    return outcome;
  }
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

Future<(ExportBloc, _Share)> _bloc() async {
  SharedPreferences.setMockInitialValues({});
  final repo = FakeAppScanRepository(
    SharedPreferencesStorage(await SharedPreferences.getInstance()),
    latency: Duration.zero,
  );
  final share = _Share();
  final bloc = ExportBloc(GetApps(repo), const ExportApps(), share)
    ..add(const ExportStarted());
  await _settle();
  return (bloc, share);
}

void main() {
  test('it starts on CSV with the 12 Flutter apps counted', () async {
    final (bloc, _) = await _bloc();
    expect(bloc.state.format, ExportFormat.csv);
    expect(bloc.state.flutterCount, 12);
    expect(bloc.state.status, ExportStatus.idle);
  });

  test('CSV and JSON are shared as files with their name and type', () async {
    final (bloc, share) = await _bloc();
    bloc.add(const ExportSubmitted());
    await _settle();
    bloc.add(const ExportFormatChanged(ExportFormat.json));
    await _settle();
    bloc.add(const ExportSubmitted());
    await _settle();

    expect(share.files.map((f) => f.fileName), [
      'flutter-apps.csv',
      'flutter-apps.json',
    ]);
    expect(share.files.map((f) => f.mimeType), [
      'text/csv',
      'application/json',
    ]);
    expect(
      share.files.first.content,
      startsWith('name,package,flutter_version'),
    );
    expect(share.files.last.content, startsWith('['));
    expect(share.texts, isEmpty);
    expect(bloc.state.status, ExportStatus.shared);
  });

  test('Text is shared as a message, not a file', () async {
    final (bloc, share) = await _bloc();
    bloc.add(const ExportFormatChanged(ExportFormat.text));
    bloc.add(const ExportSubmitted());
    await _settle();
    expect(share.files, isEmpty);
    expect(share.texts.single, contains('Nubank (com.nu.production)'));
  });

  test('only Flutter apps are shared', () async {
    final (bloc, share) = await _bloc();
    bloc.add(const ExportSubmitted());
    await _settle();
    expect(share.files.single.content, isNot(contains('Chrome')));
    expect(share.files.single.content.split('\n'), hasLength(13));
  });

  test('closing the system sheet leaves the sheet open', () async {
    final (bloc, share) = await _bloc();
    share.outcome = ShareOutcome.dismissed;
    bloc.add(const ExportSubmitted());
    await _settle();
    expect(bloc.state.status, ExportStatus.idle);
  });

  test('a failure is reported and can be retried', () async {
    final (bloc, share) = await _bloc();
    share.error = Exception('no share sheet');
    bloc.add(const ExportSubmitted());
    await _settle();
    expect(bloc.state.status, ExportStatus.failure);

    share.error = null;
    bloc.add(const ExportSubmitted());
    await _settle();
    expect(bloc.state.status, ExportStatus.shared);
  });
}
