import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/scan.dart';
import '../repositories/app_scan_repository.dart';

class GetPermission implements UseCase<ScanPermission, NoParams> {
  const GetPermission(this._repository);

  final AppScanRepository _repository;

  @override
  Future<Result<ScanPermission>> call(NoParams params) async {
    try {
      return Success(await _repository.permission());
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
