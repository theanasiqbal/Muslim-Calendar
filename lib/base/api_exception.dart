class ApiException implements Exception {
  final dynamic message;

  ApiException([this.message]);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}

class AuthException implements Exception {
  final dynamic message;

  AuthException([this.message]);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}

class EmailNotUpdatedException implements Exception {
  final dynamic message;

  EmailNotUpdatedException(this.message);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}

class KycNotDoneException implements Exception {
  final dynamic message;

  KycNotDoneException(this.message);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}

class PasswordChangedOnOtherDeviceException implements Exception {
  final dynamic message;

  PasswordChangedOnOtherDeviceException(this.message);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}

class AccountSuspendedException implements Exception {
  final dynamic message;

  AccountSuspendedException(this.message);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}

class AccountDeletedException implements Exception {
  final dynamic message;

  AccountDeletedException(this.message);

  @override
  String toString() {
    Object? message = this.message;
    if (message == null) return "Exception";
    return "$message";
  }
}
// class SocketException implements Exception {
//   final dynamic message;

//   SocketException(this.message);

//   @override
//   String toString() {
//     Object? message = this.message;
//     if (message == null) return "Exception";
//     return "$message";
//   }
// }
