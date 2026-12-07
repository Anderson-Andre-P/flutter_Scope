import '../entities/scan.dart';
import '../repositories/app_scan_repository.dart';

/// Starts a scan and streams its progress. Errors surface in the stream, for
/// the bloc to turn into a state.
class ScanApps {
  const ScanApps(this._repository);

  final AppScanRepository _repository;

  Stream<ScanProgress> call() => _repository.scan();
}
