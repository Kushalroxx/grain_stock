/// A small result type used by the pure domain layer.
sealed class Outcome<T> {
  const Outcome();
}

final class Ok<T> extends Outcome<T> {
  final T value;

  const Ok(this.value);
}

final class Err<T> extends Outcome<T> {
  final String code;
  final String message;

  const Err(this.code, this.message);
}
