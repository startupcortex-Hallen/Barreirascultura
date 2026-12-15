import 'dart:collection';

/// Rate limiter em memoria com janela deslizante.
///
/// Serve como primeira barreira contra abuso e duplo toque. A protecao
/// definitiva continua no Supabase (RLS, Auth e triggers).
class RateLimiter {
  RateLimiter();

  final Map<String, Queue<DateTime>> _events = {};

  bool tryConsume(
    String key, {
    required int maxAttempts,
    required Duration window,
  }) {
    final now = DateTime.now();
    final events = _events.putIfAbsent(key, () => Queue<DateTime>());
    _prune(events, now, window);
    if (events.length >= maxAttempts) return false;
    events.addLast(now);
    return true;
  }

  Duration retryAfter(String key, {required Duration window}) {
    final events = _events[key];
    if (events == null || events.isEmpty) return Duration.zero;
    final elapsed = DateTime.now().difference(events.first);
    final remaining = window - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void reset(String key) {
    _events.remove(key);
  }

  void _prune(Queue<DateTime> events, DateTime now, Duration window) {
    while (events.isNotEmpty && now.difference(events.first) >= window) {
      events.removeFirst();
    }
  }
}

class RateLimitException implements Exception {
  const RateLimitException(this.message);

  final String message;

  @override
  String toString() => message;
}

final RateLimiter appRateLimiter = RateLimiter();
