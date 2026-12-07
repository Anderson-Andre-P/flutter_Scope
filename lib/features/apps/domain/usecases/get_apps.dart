import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/scanned_app.dart';
import '../repositories/app_scan_repository.dart';

class GetApps implements UseCase<List<ScannedApp>, NoParams> {
  const GetApps(this._repository);

  final AppScanRepository _repository;

  @override
  Future<Result<List<ScannedApp>>> call(NoParams params) async {
    try {
      return Success(await _repository.apps());
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
