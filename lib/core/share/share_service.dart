/// What happened to a share request.
enum ShareOutcome {
  /// The user picked a target, or the platform cannot tell either way.
  shared,

  /// The user closed the system share sheet without picking one.
  dismissed,
}

/// Opens the system share sheet. Implementations throw an `AppException` when
/// the platform cannot share.
abstract interface class ShareService {
  /// Shares [text] as a message.
  Future<ShareOutcome> shareText(String text, {String? subject});

  /// Shares [content] as a file called [fileName] with the given [mimeType].
  Future<ShareOutcome> shareFile({
    required String content,
    required String fileName,
    required String mimeType,
    String? subject,
  });
}
