enum CliqIdentifierType { mobile, alias }

/// Format rules for CliQ recipients (BR-TR-05).
///
/// * Mobile: Jordanian mobile number, `07[7|8|9]xxxxxxx`, also accepted with
///   `+962` or `00962` prefix.
/// * Alias: 3-10 letters/digits, starting with a letter. Case-insensitive.
abstract final class CliqRecipientRules {
  static final RegExp _mobile = RegExp(r'^(?:\+962|00962|0)(7[789]\d{7})$');
  static final RegExp _alias = RegExp(r'^[A-Za-z][A-Za-z0-9]{2,9}$');

  static CliqIdentifierType? classify(String input) {
    final value = input.replaceAll(' ', '');
    if (_mobile.hasMatch(value)) return CliqIdentifierType.mobile;
    if (_alias.hasMatch(value)) return CliqIdentifierType.alias;
    return null;
  }

  /// Canonical form: mobile as `07xxxxxxxx`, alias in upper case.
  /// Returns `null` when the format is invalid.
  static String? normalize(String input) {
    final value = input.replaceAll(' ', '');
    final mobile = _mobile.firstMatch(value);
    if (mobile != null) return '0${mobile.group(1)}';
    if (_alias.hasMatch(value)) return value.toUpperCase();
    return null;
  }
}
