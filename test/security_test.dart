import 'package:flutter_test/flutter_test.dart';

import 'package:barreiras_cultura/core/helpers/safe_url.dart';
import 'package:barreiras_cultura/core/security/rate_limiter.dart';

void main() {
  group('SafeUrl', () {
    test('aceita esquemas permitidos', () {
      expect(SafeUrl.isSafe('https://exemplo.com/pagina'), isTrue);
      expect(SafeUrl.isSafe('http://exemplo.com'), isTrue);
      expect(SafeUrl.isSafe('mailto:contato@exemplo.com'), isTrue);
      expect(SafeUrl.isSafe('tel:+5577999999999'), isTrue);
    });

    test('bloqueia esquemas perigosos e URLs incompletas', () {
      expect(SafeUrl.isSafe('javascript:alert(1)'), isFalse);
      expect(SafeUrl.isSafe('file:///etc/passwd'), isFalse);
      expect(SafeUrl.isSafe('intent://scan/#Intent;scheme=zxing;end'), isFalse);
      expect(SafeUrl.isSafe('content://media/external/images/1'), isFalse);
      expect(SafeUrl.isSafe('https://'), isFalse);
      expect(SafeUrl.isSafe(''), isFalse);
      expect(SafeUrl.isSafe(null), isFalse);
    });
  });

  group('RateLimiter', () {
    test('limita tentativas dentro da janela', () {
      final limiter = RateLimiter();
      const key = 'teste';
      const window = Duration(minutes: 5);
      expect(
        limiter.tryConsume(key, maxAttempts: 2, window: window),
        isTrue,
      );
      expect(
        limiter.tryConsume(key, maxAttempts: 2, window: window),
        isTrue,
      );
      expect(
        limiter.tryConsume(key, maxAttempts: 2, window: window),
        isFalse,
      );
      expect(limiter.retryAfter(key, window: window), greaterThan(Duration.zero));
    });

    test('reset libera a chave', () {
      final limiter = RateLimiter();
      const key = 'teste-reset';
      const window = Duration(minutes: 5);
      expect(
        limiter.tryConsume(key, maxAttempts: 1, window: window),
        isTrue,
      );
      expect(
        limiter.tryConsume(key, maxAttempts: 1, window: window),
        isFalse,
      );
      limiter.reset(key);
      expect(
        limiter.tryConsume(key, maxAttempts: 1, window: window),
        isTrue,
      );
    });
  });
}
