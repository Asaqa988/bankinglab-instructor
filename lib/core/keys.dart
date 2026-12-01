import 'package:flutter/widgets.dart';

/// Stable widget keys used by widget and integration tests.
///
/// Rule: tests find widgets by key, never by translated text, so the same
/// test works in English and Arabic.
abstract final class AppKeys {
  // Login
  static const loginUsernameField = Key('login.username');
  static const loginPasswordField = Key('login.password');
  static const loginSubmitButton = Key('login.submit');
  static const loginErrorText = Key('login.error');

  // OTP
  static const otpField = Key('otp.code');
  static const otpSubmitButton = Key('otp.submit');
  static const otpBackButton = Key('otp.back');
  static const otpErrorText = Key('otp.error');

  // Dashboard
  static const dashboardLoading = Key('dashboard.loading');
  static const dashboardError = Key('dashboard.error');
  static const dashboardEmpty = Key('dashboard.empty');
  static const dashboardAccountList = Key('dashboard.accounts');
  static const dashboardTransferButton = Key('dashboard.transfer');
  static const retryButton = Key('common.retry');
  static Key accountCard(String accountId) => Key('account.$accountId');
  static Key accountAvailableBalance(String accountId) => Key('account.$accountId.available');

  // App bar actions
  static const languageButton = Key('appbar.language');
  static const themeButton = Key('appbar.theme');
  static const logoutButton = Key('appbar.logout');
  static const debugButton = Key('appbar.debug');

  // Transfer form
  static const transferTypeOwn = Key('transfer.type.own');
  static const transferTypeCliq = Key('transfer.type.cliq');
  static const transferSourceDropdown = Key('transfer.source');
  static const transferDestinationDropdown = Key('transfer.destination');
  static const transferRecipientField = Key('transfer.recipient');
  static const transferAmountField = Key('transfer.amount');
  static const transferContinueButton = Key('transfer.continue');

  // Transfer review / result
  static const transferReview = Key('transfer.review');
  static const transferConfirmButton = Key('transfer.confirm');
  static const transferEditButton = Key('transfer.edit');
  static const transferReceipt = Key('transfer.receipt');
  static const transferReceiptStatus = Key('transfer.receipt.status');
  static const transferDoneButton = Key('transfer.done');
  static const transferFailure = Key('transfer.failure');
  static const transferRetryButton = Key('transfer.retry');

  // Debug scenario sheet
  static Key scenarioTile(String name) => Key('scenario.$name');
  static const resetDataButton = Key('scenario.reset');
}
