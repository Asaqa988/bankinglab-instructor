import '../../domain/rules/sub_account_rules.dart';
import '../../domain/rules/transfer_rules.dart';

/// Every error the simulated banking API can throw.
sealed class ApiException implements Exception {
  const ApiException();
}

/// The device could not reach the server.
final class NetworkException extends ApiException {
  const NetworkException();
  @override
  String toString() => 'NetworkException';
}

/// The server did not answer in time. The outcome is UNKNOWN.
final class ApiTimeoutException extends ApiException {
  const ApiTimeoutException();
  @override
  String toString() => 'ApiTimeoutException';
}

/// HTTP 401: missing, invalid or expired session.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
  @override
  String toString() => 'UnauthorizedException';
}

final class InvalidCredentialsException extends ApiException {
  const InvalidCredentialsException();
  @override
  String toString() => 'InvalidCredentialsException';
}

final class InvalidOtpException extends ApiException {
  const InvalidOtpException();
  @override
  String toString() => 'InvalidOtpException';
}

final class OtpExpiredException extends ApiException {
  const OtpExpiredException();
  @override
  String toString() => 'OtpExpiredException';
}

/// A business rule rejected the transfer.
final class TransferRejectedException extends ApiException {
  const TransferRejectedException(this.failure);
  final TransferFailure failure;
  @override
  String toString() => 'TransferRejectedException(${failure.name})';
}

/// A business rule rejected opening a sub-account.
final class AccountRejectedException extends ApiException {
  const AccountRejectedException(this.failure);
  final OpenAccountFailure failure;
  @override
  String toString() => 'AccountRejectedException(${failure.name})';
}
