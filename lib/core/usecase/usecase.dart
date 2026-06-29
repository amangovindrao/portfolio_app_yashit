import '../result/result.dart';

/// Base contract for every domain use case.
///
/// A use case encapsulates a single business action. Controllers call use
/// cases; they never call repositories directly. This keeps business rules out
/// of the presentation layer.
///
/// * [Output] — the success payload type.
/// * [Params] — the input parameters (use [NoParams] when none are required).
abstract interface class UseCase<Output, Params> {
  Future<Result<Output>> call(Params params);
}

/// Synchronous variant for pure, non-async logic.
abstract interface class SyncUseCase<Output, Params> {
  Result<Output> call(Params params);
}

/// Streaming variant for realtime/observable use cases.
abstract interface class StreamUseCase<Output, Params> {
  Stream<Result<Output>> call(Params params);
}

/// Sentinel for use cases that take no parameters.
class NoParams {
  const NoParams();
}
