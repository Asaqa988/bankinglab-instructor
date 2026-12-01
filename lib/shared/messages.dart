import '../core/errors/error_kind.dart';
import '../data/api/scenario_controller.dart';
import '../domain/models/account.dart';
import '../domain/models/bank_transaction.dart';
import '../domain/rules/sub_account_rules.dart';
import '../domain/rules/transfer_rules.dart';
import '../l10n/generated/app_localizations.dart';

/// Maps domain values to translated text.
extension AppMessages on AppLocalizations {
  String errorMessage(ErrorKind kind) => switch (kind) {
        ErrorKind.network => errorNetwork,
        ErrorKind.timeout => errorTimeout,
        ErrorKind.unauthorized => errorUnauthorized,
        ErrorKind.invalidCredentials => errorInvalidCredentials,
        ErrorKind.invalidOtp => errorInvalidOtp,
        ErrorKind.otpExpired => errorOtpExpired,
        ErrorKind.rejected || ErrorKind.unknown => errorUnknown,
      };

  String transferFailureMessage(TransferFailure failure) => switch (failure) {
        TransferFailure.invalidAmount => failureInvalidAmount,
        TransferFailure.destinationRequired => failureDestinationRequired,
        TransferFailure.sameAccount => failureSameAccount,
        TransferFailure.currencyMismatch => failureCurrencyMismatch,
        TransferFailure.cliqCurrencyNotSupported => failureCliqCurrency,
        TransferFailure.insufficientFunds => failureInsufficientFunds,
        TransferFailure.dailyLimitExceeded => failureDailyLimit,
        TransferFailure.invalidRecipient => failureInvalidRecipient,
        TransferFailure.accountNotFound => failureAccountNotFound,
      };

  String openAccountFailureMessage(OpenAccountFailure failure) => switch (failure) {
        OpenAccountFailure.notEligible => failureNotEligible,
        OpenAccountFailure.duplicateAccount => failureDuplicateAccount,
      };

  String transactionTypeName(TransactionType type) => switch (type) {
        TransactionType.ownTransfer => transactionTypeOwn,
        TransactionType.cliq => transactionTypeCliq,
      };

  String accountTypeName(AccountType type) => switch (type) {
        AccountType.current => accountTypeCurrent,
        AccountType.savings => accountTypeSavings,
      };

  String statusName(TransactionStatus status) => switch (status) {
        TransactionStatus.success => statusSuccess,
        TransactionStatus.pending => statusPending,
        TransactionStatus.failed => statusFailed,
      };

  String scenarioName(ApiScenario scenario) => switch (scenario) {
        ApiScenario.normal => scenarioNormal,
        ApiScenario.slowNetwork => scenarioSlowNetwork,
        ApiScenario.networkError => scenarioNetworkError,
        ApiScenario.timeout => scenarioTimeout,
        ApiScenario.unauthorized => scenarioUnauthorized,
        ApiScenario.emptyAccounts => scenarioEmptyAccounts,
        ApiScenario.pendingTransfers => scenarioPendingTransfers,
        ApiScenario.expiredOtp => scenarioExpiredOtp,
      };
}
