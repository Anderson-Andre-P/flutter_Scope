import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_scope/core/error/app_exception.dart';
import 'package:flutter_scope/core/share/share_plus_service.dart';
import 'package:flutter_scope/core/share/share_service.dart';
import 'package:flutter_test/flutter_test.dart';

const _shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
const _pathChannel = MethodChannel('plugins.flutter.io/path_provider');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late List<MethodCall> calls;
  late Object? Function(MethodCall call) onShare;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('share_test');
    calls = [];
    onShare = (_) => 'success';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_pathChannel, (call) async => temp.path);
    messenger.setMockMethodCallHandler(_shareChannel, (call) async {
      calls.add(call);
      return onShare(call);
    });
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_pathChannel, null);
    messenger.setMockMethodCallHandler(_shareChannel, null);
    temp.deleteSync(recursive: true);
  });

  const service = SharePlusService();

  test('a file is written with its name and handed to the system', () async {
    final outcome = await service.shareFile(
      content: '[{"name":"Nubank"}]',
      fileName: 'flutter-apps.json',
      mimeType: 'application/json',
      subject: 'Flutter apps',
    );

    expect(outcome, ShareOutcome.shared);
    final args = calls.single.arguments as Map<Object?, Object?>;
    final path = (args['paths']! as List<Object?>).single! as String;
    expect(path, endsWith('/flutter-apps.json'));
    expect(File(path).readAsStringSync(), '[{"name":"Nubank"}]');
    expect(args['mimeTypes'], ['application/json']);
    expect(args['subject'], 'Flutter apps');
  });

  test('text is shared as a message, with no file', () async {
    await service.shareText('Nubank - Flutter 3.22.x', subject: 'Flutter apps');

    final args = calls.single.arguments as Map<Object?, Object?>;
    expect(args['text'], 'Nubank - Flutter 3.22.x');
    expect(args.containsKey('paths'), isFalse);
  });

  test('closing the system sheet is reported as dismissed', () async {
    onShare = (_) => '';
    expect(await service.shareText('x'), ShareOutcome.dismissed);
  });

  test('a platform that cannot tell still counts as shared', () async {
    onShare = (_) => null;
    expect(await service.shareText('x'), ShareOutcome.shared);
  });

  test('a platform error becomes an AppException', () async {
    onShare = (_) => throw PlatformException(code: 'boom');
    expect(service.shareText('x'), throwsA(isA<AppException>()));
  });
}
