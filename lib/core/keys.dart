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
  static const dashboardOpenAccountButton = Key('dashboard.openAccount');
  static const dashboardHistoryButton = Key('dashboard.history');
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
  static const transferUnknown = Key('transfer.unknown');
  static const transferCheckStatusButton = Key('transfer.checkStatus');

  // Open sub-account
  static Key openAccountType(String type) => Key('openAccount.type.$type');
  static Key openAccountCurrency(String currency) => Key('openAccount.currency.$currency');
  static const openAccountError = Key('openAccount.error');
  static const openAccountContinueButton = Key('openAccount.continue');
  static const openAccountConfirmDialog = Key('openAccount.dialog');
  static const openAccountConfirmButton = Key('openAccount.confirm');
  static const openAccountCancelButton = Key('openAccount.cancel');
  static const openAccountSuccess = Key('openAccount.success');
  static const openAccountDoneButton = Key('openAccount.done');
  static const openAccountFailure = Key('openAccount.failure');

  // Transaction history
  static Key historyFilter(String name) => Key('history.filter.$name');
  static const historyLoading = Key('history.loading');
  static const historyError = Key('history.error');
  static const historyEmpty = Key('history.empty');
  static const historyList = Key('history.list');
  static Key historyItem(String transactionId) => Key('history.item.$transactionId');
  static Key historyItemStatus(String transactionId) => Key('history.item.$transactionId.status');
  static const transactionDetails = Key('history.details');
  static const transactionDetailsStatus = Key('history.details.status');

  // Debug scenario sheet
  static Key scenarioTile(String name) => Key('scenario.$name');
  static const resetDataButton = Key('scenario.reset');
}
