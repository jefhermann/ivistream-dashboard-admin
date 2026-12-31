import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/errors/error_handler.dart';
import 'package:ivistream_dashboard_admin/src/core/errors/failure.dart';
import 'package:ivistream_dashboard_admin/src/core/errors/result.dart';
import 'package:ivistream_dashboard_admin/src/core/network/data_response.dart';

/// Exécute un appel API et renvoie un [Result].
///
/// - exception Dio / parsing → `Left(Failure)` via [ErrorHandler]
/// - `DataResponse.hasError == true` → `Left(ServerFailure)`
/// - sinon → `Right(map(response))`
Future<Result<R>> safeApiCall<T, R>(Future<T> Function() call, R Function(T response) map) async {
  try {
    final response = await call();
    if (response is DataResponse && response.hasError) {
      return Left(ServerFailure(response.message, statusCode: response.statusCode));
    }
    return Right(map(response));
  } on Object catch (error, stackTrace) {
    return Left(ErrorHandler.handle(error, stackTrace));
    
  }
}
