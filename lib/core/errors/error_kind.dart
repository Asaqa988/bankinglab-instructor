import '../../data/api/api_exceptions.dart';

/// UI-level error categories, mapped from API exceptions.
enum ErrorKind {
  network,
  timeout,
  unauthorized,
  invalidCredentials,
  invalidOtp,
  otpExpired,
  rejected,
  unknown,
}

ErrorKind errorKindOf(Object error) => switch (error) {
      NetworkException() => ErrorKind.network,
      ApiTimeoutException() => ErrorKind.timeout,
      UnauthorizedException() => ErrorKind.unauthorized,
      InvalidCredentialsException() => ErrorKind.invalidCredentials,
      InvalidOtpException() => ErrorKind.invalidOtp,
      OtpExpiredException() => ErrorKind.otpExpired,
      TransferRejectedException() || AccountRejectedException() => ErrorKind.rejected,
      _ => ErrorKind.unknown,
    };
