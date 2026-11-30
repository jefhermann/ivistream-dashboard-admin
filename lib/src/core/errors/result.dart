import 'package:fpdart/fpdart.dart';

import 'package:ivistream_dashboard_admin/src/core/errors/failure.dart';

/// Résultat d'un appel de la couche data : `Left(Failure)` ou `Right(T)`.
typedef Result<T> = Either<Failure, T>;

extension ResultX<T> on Result<T> {
  /// Renvoie la valeur ou lève la `Failure` (pour alimenter un `AsyncValue`).
  T getOrThrow() => fold((failure) => throw failure, (value) => value);
}
