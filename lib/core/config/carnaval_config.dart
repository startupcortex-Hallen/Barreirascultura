class CarnavalConfig {
  CarnavalConfig._();

  static const int year = 2027;

  static final DateTime start = DateTime(2027, 2, 5);
  static final DateTime officialEnd = DateTime(2027, 2, 9, 23, 59, 59);
  static final DateTime displayEnd = DateTime(2027, 2, 10, 23, 59, 59);
  static final DateTime homeVisibleFrom = DateTime(2026, 12, 1);
  static final DateTime homeVisibleUntil = DateTime(2027, 2, 11);

  static bool homeVisibleAt(DateTime now) =>
      !now.isBefore(homeVisibleFrom) && now.isBefore(homeVisibleUntil);

  static bool isUpcomingAt(DateTime now) => now.isBefore(start);

  static bool isLiveAt(DateTime now) =>
      !now.isBefore(start) && now.isBefore(displayEnd);

  static bool hasEndedAt(DateTime now) => !now.isBefore(displayEnd);

  static int daysUntil(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return start.difference(today).inDays;
  }

  static String countdownLabel(DateTime now) {
    if (isLiveAt(now)) return 'É agora!';
    if (hasEndedAt(now)) return 'Edição encerrada';
    final days = daysUntil(now);
    if (days <= 0) return 'É hoje!';
    if (days == 1) return 'Falta 1 dia';
    return 'Faltam $days dias';
  }
}
