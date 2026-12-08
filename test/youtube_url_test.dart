import 'package:flutter_test/flutter_test.dart';

import 'package:barreiras_cultura/core/helpers/youtube_url.dart';

void main() {
  group('YoutubeUrl', () {
    test('aceita ID puro de 11 caracteres', () {
      expect(YoutubeUrl.extractId('M7lc1UVf-VE'), 'M7lc1UVf-VE');
    });

    test('extrai ID de URLs comuns', () {
      expect(
        YoutubeUrl.extractId('https://www.youtube.com/watch?v=M7lc1UVf-VE'),
        'M7lc1UVf-VE',
      );
      expect(
        YoutubeUrl.extractId('https://youtu.be/M7lc1UVf-VE?t=15'),
        'M7lc1UVf-VE',
      );
      expect(
        YoutubeUrl.extractId('https://www.youtube.com/shorts/M7lc1UVf-VE'),
        'M7lc1UVf-VE',
      );
    });

    test('rejeita links que nao sao de video', () {
      expect(YoutubeUrl.extractId('https://example.com/video'), isNull);
      expect(YoutubeUrl.extractId('abc'), isNull);
      expect(YoutubeUrl.extractId(''), isNull);
    });

    test('gera URL de thumbnail oficial', () {
      expect(
        YoutubeUrl.thumbnailUrl('M7lc1UVf-VE'),
        'https://img.youtube.com/vi/M7lc1UVf-VE/hqdefault.jpg',
      );
    });

    test('le tempo inicial', () {
      expect(YoutubeUrl.extractStartSeconds('https://youtu.be/x?t=66'), 66);
      expect(YoutubeUrl.extractStartSeconds('https://youtu.be/x?t=1m6s'), 66);
    });
  });
}
