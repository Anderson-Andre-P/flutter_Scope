import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_details.dart';
import '../repositories/app_scan_repository.dart';

class GetAppDetails implements UseCase<AppDetails, String> {
  const GetAppDetails(this._repository);

  final AppScanRepository _repository;

  @override
  Future<Result<AppDetails>> call(String params) async {
    try {
      return Success(await _repository.details(params));
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
