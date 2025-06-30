class NumberNotFoundException implements Exception {
  final dynamic message;

  NumberNotFoundException([this.message]);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}
