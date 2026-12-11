/// நாம் வேண்டுமென்றே வீசும் (throw) பிழை - screen-ல் SnackBar-ஆகக் காட்ட.
/// Python-ல் `raise ValueError("...")` செய்தது போல.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}
