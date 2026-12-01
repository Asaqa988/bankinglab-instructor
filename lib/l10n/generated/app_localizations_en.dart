// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BankingLab';

  @override
  String get tagline => 'Training bank — simulated data only';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to your BankingLab account';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get demoCredentialsHint => 'Demo user: demo / demo123';

  @override
  String get otpTitle => 'Verify it\'s you';

  @override
  String otpSubtitle(String phone) {
    return 'Enter the 6-digit code sent to $phone';
  }

  @override
  String get otpLabel => 'Verification code';

  @override
  String get otpInvalidLength => 'Enter the 6-digit code';

  @override
  String get verifyButton => 'Verify';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get otpDemoHint => 'Demo code: 123456';

  @override
  String get errorNetwork => 'No connection. Check your network and try again.';

  @override
  String get errorTimeout => 'The request timed out. Please try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorInvalidCredentials => 'Incorrect username or password.';

  @override
  String get errorInvalidOtp => 'The verification code is incorrect.';

  @override
  String get errorOtpExpired =>
      'The verification code has expired. Please sign in again.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String dashboardGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get myAccounts => 'My accounts';

  @override
  String get accountsEmpty => 'You don\'t have any accounts yet.';

  @override
  String get availableBalance => 'Available balance';

  @override
  String get ledgerBalance => 'Current balance';

  @override
  String get accountTypeCurrent => 'Current account';

  @override
  String get accountTypeSavings => 'Savings account';

  @override
  String get transferMoney => 'Transfer money';

  @override
  String get logout => 'Sign out';

  @override
  String get changeLanguage => 'العربية';

  @override
  String get changeTheme => 'Change theme';

  @override
  String get transferTitle => 'Transfer money';

  @override
  String get transferTypeOwn => 'My accounts';

  @override
  String get transferTypeCliq => 'CliQ';

  @override
  String get fromAccount => 'From account';

  @override
  String get toAccount => 'To account';

  @override
  String get selectAccount => 'Select an account';

  @override
  String get cliqRecipientLabel => 'Mobile number or CliQ alias';

  @override
  String get cliqRecipientHint => 'e.g. 0791234567 or AHMAD';

  @override
  String get amountLabel => 'Amount';

  @override
  String availableAmount(String amount) {
    return 'Available: $amount';
  }

  @override
  String get continueButton => 'Continue';

  @override
  String get reviewTitle => 'Review transfer';

  @override
  String get reviewFrom => 'From';

  @override
  String get reviewTo => 'To';

  @override
  String get reviewAmount => 'Amount';

  @override
  String get reviewType => 'Transfer type';

  @override
  String get confirmButton => 'Confirm transfer';

  @override
  String get editButton => 'Edit';

  @override
  String get receiptTitle => 'Transfer successful';

  @override
  String get receiptPendingTitle => 'Transfer pending';

  @override
  String get receiptReference => 'Reference';

  @override
  String get receiptDate => 'Date';

  @override
  String get receiptStatus => 'Status';

  @override
  String get statusSuccess => 'Successful';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusFailed => 'Failed';

  @override
  String get doneButton => 'Done';

  @override
  String get transferFailedTitle => 'Transfer not completed';

  @override
  String get failureInvalidAmount => 'Enter an amount greater than zero.';

  @override
  String get failureDestinationRequired => 'Select the account to transfer to.';

  @override
  String get failureSameAccount => 'You can\'t transfer to the same account.';

  @override
  String get failureCurrencyMismatch =>
      'Both accounts must use the same currency.';

  @override
  String get failureCliqCurrency => 'CliQ transfers are available in JOD only.';

  @override
  String get failureInsufficientFunds => 'Insufficient available balance.';

  @override
  String get failureDailyLimit =>
      'This transfer exceeds your daily CliQ limit.';

  @override
  String get failureInvalidRecipient =>
      'Recipient not found. Check the mobile number or alias.';

  @override
  String get failureAccountNotFound => 'Account not found.';

  @override
  String get debugTitle => 'Test scenarios';

  @override
  String get debugReset => 'Reset test data';

  @override
  String get debugResetDone => 'Test data has been reset';

  @override
  String get scenarioNormal => 'Normal';

  @override
  String get scenarioSlowNetwork => 'Slow network';

  @override
  String get scenarioNetworkError => 'Network error';

  @override
  String get scenarioTimeout => 'Timeout';

  @override
  String get scenarioUnauthorized => 'Session expired (401)';

  @override
  String get scenarioEmptyAccounts => 'No accounts';

  @override
  String get scenarioPendingTransfers => 'Pending CliQ transfers';

  @override
  String get scenarioExpiredOtp => 'Expired OTP';

  @override
  String get openAccount => 'Open account';

  @override
  String get openAccountTitle => 'Open a new account';

  @override
  String get accountTypeLabel => 'Account type';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get selectTypeAndCurrency => 'Select an account type and a currency.';

  @override
  String get confirmOpenTitle => 'Open this account?';

  @override
  String confirmOpenMessage(String type, String currency) {
    return 'A new $type in $currency will be opened with a zero balance.';
  }

  @override
  String get confirmButtonShort => 'Confirm';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get accountOpenedTitle => 'Account opened';

  @override
  String get failureNotEligible =>
      'You are not eligible to open a new account. You need an account with a positive available balance.';

  @override
  String get failureDuplicateAccount =>
      'You already have an account of this type in this currency.';

  @override
  String get history => 'History';

  @override
  String get historyTitle => 'Transaction history';

  @override
  String get filterAll => 'All';

  @override
  String get historyEmpty => 'No transactions to show.';

  @override
  String get transactionDetailsTitle => 'Transaction details';

  @override
  String get transactionTypeOwn => 'Transfer between my accounts';

  @override
  String get transactionTypeCliq => 'CliQ transfer';

  @override
  String get transferUnknownTitle => 'Transfer status unknown';

  @override
  String get transferUnknownMessage =>
      'We didn\'t receive a confirmation in time. The transfer may have been completed. Check the status before trying again.';

  @override
  String get checkStatusButton => 'Check status';
}
