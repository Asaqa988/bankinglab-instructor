// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'بانكينغ لاب';

  @override
  String get tagline => 'بنك تدريبي — بيانات محاكاة فقط';

  @override
  String get loginTitle => 'مرحباً بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول إلى حسابك في بانكينغ لاب';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get demoCredentialsHint => 'مستخدم تجريبي: demo / demo123';

  @override
  String get otpTitle => 'تأكيد الهوية';

  @override
  String otpSubtitle(String phone) {
    return 'أدخل الرمز المكوّن من 6 أرقام المرسل إلى $phone';
  }

  @override
  String get otpLabel => 'رمز التحقق';

  @override
  String get otpInvalidLength => 'أدخل الرمز المكوّن من 6 أرقام';

  @override
  String get verifyButton => 'تحقّق';

  @override
  String get backToLogin => 'العودة لتسجيل الدخول';

  @override
  String get otpDemoHint => 'الرمز التجريبي: 123456';

  @override
  String get errorNetwork => 'لا يوجد اتصال. تحقّق من الشبكة وحاول مرة أخرى.';

  @override
  String get errorTimeout => 'انتهت مهلة الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get errorUnauthorized =>
      'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorInvalidCredentials =>
      'اسم المستخدم أو كلمة المرور غير صحيحة.';

  @override
  String get errorInvalidOtp => 'رمز التحقق غير صحيح.';

  @override
  String get errorOtpExpired =>
      'انتهت صلاحية رمز التحقق. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String dashboardGreeting(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get myAccounts => 'حساباتي';

  @override
  String get accountsEmpty => 'لا توجد لديك حسابات حتى الآن.';

  @override
  String get availableBalance => 'الرصيد المتاح';

  @override
  String get ledgerBalance => 'الرصيد الحالي';

  @override
  String get accountTypeCurrent => 'حساب جاري';

  @override
  String get accountTypeSavings => 'حساب توفير';

  @override
  String get transferMoney => 'تحويل الأموال';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get changeLanguage => 'English';

  @override
  String get changeTheme => 'تغيير المظهر';

  @override
  String get transferTitle => 'تحويل الأموال';

  @override
  String get transferTypeOwn => 'بين حساباتي';

  @override
  String get transferTypeCliq => 'كليك';

  @override
  String get fromAccount => 'من حساب';

  @override
  String get toAccount => 'إلى حساب';

  @override
  String get selectAccount => 'اختر حساباً';

  @override
  String get cliqRecipientLabel => 'رقم الهاتف أو الاسم المستعار في كليك';

  @override
  String get cliqRecipientHint => 'مثال: 0791234567 أو AHMAD';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String availableAmount(String amount) {
    return 'المتاح: $amount';
  }

  @override
  String get continueButton => 'متابعة';

  @override
  String get reviewTitle => 'مراجعة التحويل';

  @override
  String get reviewFrom => 'من';

  @override
  String get reviewTo => 'إلى';

  @override
  String get reviewAmount => 'المبلغ';

  @override
  String get reviewType => 'نوع التحويل';

  @override
  String get confirmButton => 'تأكيد التحويل';

  @override
  String get editButton => 'تعديل';

  @override
  String get receiptTitle => 'تم التحويل بنجاح';

  @override
  String get receiptPendingTitle => 'التحويل قيد المعالجة';

  @override
  String get receiptReference => 'الرقم المرجعي';

  @override
  String get receiptDate => 'التاريخ';

  @override
  String get receiptStatus => 'الحالة';

  @override
  String get statusSuccess => 'ناجحة';

  @override
  String get statusPending => 'قيد المعالجة';

  @override
  String get statusFailed => 'فاشلة';

  @override
  String get doneButton => 'تم';

  @override
  String get transferFailedTitle => 'لم يكتمل التحويل';

  @override
  String get failureInvalidAmount => 'أدخل مبلغاً أكبر من صفر.';

  @override
  String get failureDestinationRequired => 'اختر الحساب المحوَّل إليه.';

  @override
  String get failureSameAccount => 'لا يمكن التحويل إلى الحساب نفسه.';

  @override
  String get failureCurrencyMismatch => 'يجب أن يكون الحسابان بالعملة نفسها.';

  @override
  String get failureCliqCurrency => 'تحويلات كليك متاحة بالدينار الأردني فقط.';

  @override
  String get failureInsufficientFunds => 'الرصيد المتاح غير كافٍ.';

  @override
  String get failureDailyLimit => 'يتجاوز هذا التحويل الحد اليومي لكليك.';

  @override
  String get failureInvalidRecipient =>
      'المستفيد غير موجود. تحقّق من رقم الهاتف أو الاسم المستعار.';

  @override
  String get failureAccountNotFound => 'الحساب غير موجود.';

  @override
  String get debugTitle => 'سيناريوهات الاختبار';

  @override
  String get debugReset => 'إعادة تعيين بيانات الاختبار';

  @override
  String get debugResetDone => 'تمت إعادة تعيين بيانات الاختبار';

  @override
  String get scenarioNormal => 'عادي';

  @override
  String get scenarioSlowNetwork => 'شبكة بطيئة';

  @override
  String get scenarioNetworkError => 'خطأ في الشبكة';

  @override
  String get scenarioTimeout => 'انتهاء المهلة';

  @override
  String get scenarioUnauthorized => 'انتهاء الجلسة (401)';

  @override
  String get scenarioEmptyAccounts => 'لا توجد حسابات';

  @override
  String get scenarioPendingTransfers => 'تحويلات كليك معلّقة';

  @override
  String get scenarioExpiredOtp => 'رمز تحقق منتهي';

  @override
  String get openAccount => 'فتح حساب';

  @override
  String get openAccountTitle => 'فتح حساب جديد';

  @override
  String get accountTypeLabel => 'نوع الحساب';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get selectTypeAndCurrency => 'اختر نوع الحساب والعملة.';

  @override
  String get confirmOpenTitle => 'فتح هذا الحساب؟';

  @override
  String confirmOpenMessage(String type, String currency) {
    return 'سيتم فتح $type جديد بعملة $currency برصيد صفر.';
  }

  @override
  String get confirmButtonShort => 'تأكيد';

  @override
  String get cancelButton => 'إلغاء';

  @override
  String get accountOpenedTitle => 'تم فتح الحساب';

  @override
  String get failureNotEligible =>
      'غير مؤهل لفتح حساب جديد. يجب أن يكون لديك حساب برصيد متاح أكبر من صفر.';

  @override
  String get failureDuplicateAccount =>
      'لديك بالفعل حساب من هذا النوع بهذه العملة.';

  @override
  String get history => 'الحركات';

  @override
  String get historyTitle => 'سجل الحركات';

  @override
  String get filterAll => 'الكل';

  @override
  String get historyEmpty => 'لا توجد حركات لعرضها.';

  @override
  String get transactionDetailsTitle => 'تفاصيل الحركة';

  @override
  String get transactionTypeOwn => 'تحويل بين حساباتي';

  @override
  String get transactionTypeCliq => 'تحويل كليك';

  @override
  String get transferUnknownTitle => 'حالة التحويل غير معروفة';

  @override
  String get transferUnknownMessage =>
      'لم نتلقَّ تأكيداً في الوقت المحدد. ربما تم تنفيذ التحويل. تحقّق من الحالة قبل المحاولة مرة أخرى.';

  @override
  String get checkStatusButton => 'التحقق من الحالة';
}
