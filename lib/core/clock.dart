/// A function that returns "now".
///
/// Injecting a clock instead of calling `DateTime.now()` directly lets tests
/// control time (OTP expiry, session timeout, "today" for daily limits).
typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now();

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
