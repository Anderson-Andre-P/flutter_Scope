import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../error/app_exception.dart';
import 'share_service.dart';

/// [ShareService] over `share_plus`. No type of the package leaves this
/// file; its failures become [AppException]s.
class SharePlusService implements ShareService {
  const SharePlusService([this._sharePlus]);

  /// `null` uses [SharePlus.instance]; tests pass their own.
  final SharePlus? _sharePlus;

  SharePlus get _share => _sharePlus ?? SharePlus.instance;

  @override
  Future<ShareOutcome> shareText(String text, {String? subject}) =>
      _run(ShareParams(text: text, subject: subject));

  @override
  Future<ShareOutcome> shareFile({
    required String content,
    required String fileName,
    required String mimeType,
    String? subject,
  }) => _run(
    ShareParams(
      files: [
        XFile.fromData(
          utf8.encode(content),
          mimeType: mimeType,
          name: fileName,
        ),
      ],
      fileNameOverrides: [fileName],
      subject: subject,
    ),
  );

  Future<ShareOutcome> _run(ShareParams params) async {
    try {
      final result = await _share.share(params);
      return result.status == ShareResultStatus.dismissed
          ? ShareOutcome.dismissed
          : ShareOutcome.shared;
    } on Exception catch (e, s) {
      throw AppException('share failed', cause: e, stackTrace: s);
    }
  }
}
