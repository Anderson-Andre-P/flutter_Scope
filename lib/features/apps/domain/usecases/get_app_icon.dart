import 'dart:typed_data';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/app_scan_repository.dart';

/// The icon of the app with the given package name; `null` when it has none.
class GetAppIcon implements UseCase<Uint8List?, String> {
  const GetAppIcon(this._repository);

  final AppScanRepository _repository;

  @override
  Future<Result<Uint8List?>> call(String params) async {
    try {
      return Success(await _repository.icon(params));
    } catch (e) {
      return ResultFailure(mapExceptionToFailure(e));
    }
  }
}
