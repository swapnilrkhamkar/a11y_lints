/// Failure containment for code that runs inside the Dart Analysis Server.
///
/// The analysis server visits each file once for all the rules of a plugin and
/// stops that visit if any rule throws, which loses every rule's diagnostics
/// for the file. A quick fix that throws makes the server drop all the fixes
/// for the diagnostic. So a bug in one rule or fix must never escape.
///
/// Under `dart test` assertions are enabled, and these helpers rethrow so that
/// bugs fail tests loudly instead of being hidden.
library;

/// Runs [body] and contains any exception it throws.
void guard(void Function() body) {
  try {
    body();
  } on Object catch (error, stackTrace) {
    _rethrowWhenTesting(error, stackTrace);
  }
}

/// Returns the result of [body], or `null` if it throws.
T? guardValue<T extends Object>(T? Function() body) {
  try {
    return body();
  } on Object catch (error, stackTrace) {
    _rethrowWhenTesting(error, stackTrace);
    return null;
  }
}

void _rethrowWhenTesting(Object error, StackTrace stackTrace) {
  if (_assertionsEnabled) {
    Error.throwWithStackTrace(error, stackTrace);
  }
}

/// Whether assertions are enabled, as they are under `dart test` and not in
/// the analysis server.
final bool _assertionsEnabled = () {
  var enabled = false;
  assert(enabled = true);
  return enabled;
}();
