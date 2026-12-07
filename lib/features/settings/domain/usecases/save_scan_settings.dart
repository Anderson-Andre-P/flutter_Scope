import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/scan_settings.dart';
import '../repositories/settings_repository.dart';

class SaveScanSettings implements UseCase<void, ScanSettings> {
  const SaveScanSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<void>> call(ScanSettings params) async {
    try {
      await _repository.save(params);
      return const Success(null);
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
