import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'BankingLab'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Training bank — simulated data only'**
  String get tagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your BankingLab account'**
  String get loginSubtitle;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @demoCredentialsHint.
  ///
  /// In en, this message translates to:
  /// **'Demo user: demo / demo123'**
  String get demoCredentialsHint;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify it\'s you'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpLabel;

  /// No description provided for @otpInvalidLength.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get otpInvalidLength;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToLogin;

  /// No description provided for @otpDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo code: 123456'**
  String get otpDemoHint;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect username or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorInvalidOtp.
  ///
  /// In en, this message translates to:
  /// **'The verification code is incorrect.'**
  String get errorInvalidOtp;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'The verification code has expired. Please sign in again.'**
  String get errorOtpExpired;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @myAccounts.
  ///
  /// In en, this message translates to:
  /// **'My accounts'**
  String get myAccounts;

  /// No description provided for @accountsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any accounts yet.'**
  String get accountsEmpty;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get availableBalance;

  /// No description provided for @ledgerBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get ledgerBalance;

  /// No description provided for @accountTypeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current account'**
  String get accountTypeCurrent;

  /// No description provided for @accountTypeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings account'**
  String get accountTypeSavings;

  /// No description provided for @transferMoney.
  ///
  /// In en, this message translates to:
  /// **'Transfer money'**
  String get transferMoney;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get changeLanguage;

  /// No description provided for @changeTheme.
  ///
  /// In en, this message translates to:
  /// **'Change theme'**
  String get changeTheme;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer money'**
  String get transferTitle;

  /// No description provided for @transferTypeOwn.
  ///
  /// In en, this message translates to:
  /// **'My accounts'**
  String get transferTypeOwn;

  /// No description provided for @transferTypeCliq.
  ///
  /// In en, this message translates to:
  /// **'CliQ'**
  String get transferTypeCliq;

  /// No description provided for @fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From account'**
  String get fromAccount;

  /// No description provided for @toAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get toAccount;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select an account'**
  String get selectAccount;

  /// No description provided for @cliqRecipientLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number or CliQ alias'**
  String get cliqRecipientLabel;

  /// No description provided for @cliqRecipientHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0791234567 or AHMAD'**
  String get cliqRecipientHint;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @availableAmount.
  ///
  /// In en, this message translates to:
  /// **'Available: {amount}'**
  String availableAmount(String amount);

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review transfer'**
  String get reviewTitle;

  /// No description provided for @reviewFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get reviewFrom;

  /// No description provided for @reviewTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get reviewTo;

  /// No description provided for @reviewAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get reviewAmount;

  /// No description provided for @reviewType.
  ///
  /// In en, this message translates to:
  /// **'Transfer type'**
  String get reviewType;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm transfer'**
  String get confirmButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer successful'**
  String get receiptTitle;

  /// No description provided for @receiptPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer pending'**
  String get receiptPendingTitle;

  /// No description provided for @receiptReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get receiptReference;

  /// No description provided for @receiptDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get receiptDate;

  /// No description provided for @receiptStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get receiptStatus;

  /// No description provided for @statusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get statusSuccess;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @transferFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer not completed'**
  String get transferFailedTitle;

  /// No description provided for @failureInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get failureInvalidAmount;

  /// No description provided for @failureDestinationRequired.
  ///
  /// In en, this message translates to:
  /// **'Select the account to transfer to.'**
  String get failureDestinationRequired;

  /// No description provided for @failureSameAccount.
  ///
  /// In en, this message translates to:
  /// **'You can\'t transfer to the same account.'**
  String get failureSameAccount;

  /// No description provided for @failureCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Both accounts must use the same currency.'**
  String get failureCurrencyMismatch;

  /// No description provided for @failureCliqCurrency.
  ///
  /// In en, this message translates to:
  /// **'CliQ transfers are available in JOD only.'**
  String get failureCliqCurrency;

  /// No description provided for @failureInsufficientFunds.
  ///
  /// In en, this message translates to:
  /// **'Insufficient available balance.'**
  String get failureInsufficientFunds;

  /// No description provided for @failureDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'This transfer exceeds your daily CliQ limit.'**
  String get failureDailyLimit;

  /// No description provided for @failureInvalidRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient not found. Check the mobile number or alias.'**
  String get failureInvalidRecipient;

  /// No description provided for @failureAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found.'**
  String get failureAccountNotFound;

  /// No description provided for @debugTitle.
  ///
  /// In en, this message translates to:
  /// **'Test scenarios'**
  String get debugTitle;

  /// No description provided for @debugReset.
  ///
  /// In en, this message translates to:
  /// **'Reset test data'**
  String get debugReset;

  /// No description provided for @debugResetDone.
  ///
  /// In en, this message translates to:
  /// **'Test data has been reset'**
  String get debugResetDone;

  /// No description provided for @scenarioNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get scenarioNormal;

  /// No description provided for @scenarioSlowNetwork.
  ///
  /// In en, this message translates to:
  /// **'Slow network'**
  String get scenarioSlowNetwork;

  /// No description provided for @scenarioNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get scenarioNetworkError;

  /// No description provided for @scenarioTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get scenarioTimeout;

  /// No description provided for @scenarioUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session expired (401)'**
  String get scenarioUnauthorized;

  /// No description provided for @scenarioEmptyAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts'**
  String get scenarioEmptyAccounts;

  /// No description provided for @scenarioPendingTransfers.
  ///
  /// In en, this message translates to:
  /// **'Pending CliQ transfers'**
  String get scenarioPendingTransfers;

  /// No description provided for @scenarioExpiredOtp.
  ///
  /// In en, this message translates to:
  /// **'Expired OTP'**
  String get scenarioExpiredOtp;

  /// No description provided for @openAccount.
  ///
  /// In en, this message translates to:
  /// **'Open account'**
  String get openAccount;

  /// No description provided for @openAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Open a new account'**
  String get openAccountTitle;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountTypeLabel;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @selectTypeAndCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select an account type and a currency.'**
  String get selectTypeAndCurrency;

  /// No description provided for @confirmOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this account?'**
  String get confirmOpenTitle;

  /// No description provided for @confirmOpenMessage.
  ///
  /// In en, this message translates to:
  /// **'A new {type} in {currency} will be opened with a zero balance.'**
  String confirmOpenMessage(String type, String currency);

  /// No description provided for @confirmButtonShort.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButtonShort;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @accountOpenedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account opened'**
  String get accountOpenedTitle;

  /// No description provided for @failureNotEligible.
  ///
  /// In en, this message translates to:
  /// **'You are not eligible to open a new account. You need an account with a positive available balance.'**
  String get failureNotEligible;

  /// No description provided for @failureDuplicateAccount.
  ///
  /// In en, this message translates to:
  /// **'You already have an account of this type in this currency.'**
  String get failureDuplicateAccount;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get historyTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions to show.'**
  String get historyEmpty;

  /// No description provided for @transactionDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get transactionDetailsTitle;

  /// No description provided for @transactionTypeOwn.
  ///
  /// In en, this message translates to:
  /// **'Transfer between my accounts'**
  String get transactionTypeOwn;

  /// No description provided for @transactionTypeCliq.
  ///
  /// In en, this message translates to:
  /// **'CliQ transfer'**
  String get transactionTypeCliq;

  /// No description provided for @transferUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer status unknown'**
  String get transferUnknownTitle;

  /// No description provided for @transferUnknownMessage.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t receive a confirmation in time. The transfer may have been completed. Check the status before trying again.'**
  String get transferUnknownMessage;

  /// No description provided for @checkStatusButton.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get checkStatusButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
