/// What may be told about an error: its kind and the places in the app's code
/// it went through. Never its wording. A database error, for one, repeats the
/// values it was storing: number plates, notes and amounts.
class CleanError {
  const CleanError(this.kind, this.stack);

  /// [code] is a fixed number the database gives each kind of error.
  factory CleanError.of(
    Object error,
    StackTrace? stack, {
    int? code,
    String? library,
  }) => CleanError(
    [
      '${error.runtimeType}',
      if (code != null) 'code $code',
      if (_libraries.contains(library)) 'in $library',
    ].join(' '),
    _framesOnly(stack),
  );

  final String kind;
  final StackTrace stack;

  /// The names Flutter gives its own parts. Any other name is left out.
  static const _libraries = {
    'animation library',
    'foundation library',
    'gesture',
    'image resource service',
    'rendering library',
    'scheduler library',
    'services library',
    'widgets library',
  };

  /// One step of a stack trace: a function and its line in the code.
  static final _frame = RegExp(
    r'^#\d+\s+[\w.<>$&|:@, ]+(=|==|\[\]|\[\]=)? '
    r'\((package|dart):[\w./\-]+(:\d+){0,2}\)$',
  );

  static StackTrace _framesOnly(StackTrace? stack) => StackTrace.fromString(
    '$stack'.split('\n').where(_frame.hasMatch).join('\n'),
  );

  @override
  String toString() => kind;
}
