/// Currencies supported by BankingLab.
///
/// [decimals] is the number of minor-unit digits:
/// JOD has 3 (1 JOD = 1000 fils), USD has 2 (1 USD = 100 cents).
enum Currency {
  jod('JOD', 3),
  usd('USD', 2);

  const Currency(this.code, this.decimals);

  final String code;
  final int decimals;

  /// How many minor units make one major unit (1000 for JOD, 100 for USD).
  int get minorPerUnit {
    var factor = 1;
    for (var i = 0; i < decimals; i++) {
      factor *= 10;
    }
    return factor;
  }
}
