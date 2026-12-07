import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/insights.dart';
import '../repositories/app_scan_repository.dart';

class GetInsights implements UseCase<Insights, NoParams> {
  const GetInsights(this._repository);

  final AppScanRepository _repository;

  @override
  Future<Result<Insights>> call(NoParams params) async {
    try {
      return Success(await _repository.insights());
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
