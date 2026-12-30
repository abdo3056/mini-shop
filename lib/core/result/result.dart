class Result<T> {
  const Result.success(this.data) : message = null;
  const Result.failure(this.message) : data = null;
  final T? data;
  final String? message;
  bool get isSuccess => message == null;
  bool get isFailure => message != null;
}
