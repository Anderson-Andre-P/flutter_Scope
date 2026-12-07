import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/scan_settings.dart';
import '../repositories/settings_repository.dart';

class GetScanSettings implements UseCase<ScanSettings, NoParams> {
  const GetScanSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<ScanSettings>> call(NoParams params) async {
    try {
      return Success(_repository.load());
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
