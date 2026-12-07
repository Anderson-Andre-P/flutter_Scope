import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/scan.dart';
import '../repositories/app_scan_repository.dart';

class RequestPermission implements UseCase<ScanPermission, NoParams> {
  const RequestPermission(this._repository);

  final AppScanRepository _repository;

  @override
  Future<Result<ScanPermission>> call(NoParams params) async {
    try {
      return Success(await _repository.requestPermission());
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
