import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<String> download({required String url, required String fileName}) async {
  final target = url.startsWith('assets/') ? 'assets/$url' : url;
  try {
    final response = await web.window.fetch(target.toJS).toDart;
    if (!response.ok) {
      web.window.open(target, '_blank');
      return 'opened';
    }
    final blob = await response.blob().toDart;
    final objectUrl = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = objectUrl;
    anchor.download = fileName;
    anchor.style.display = 'none';
    web.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(objectUrl);
    return 'downloaded';
  } catch (_) {
    web.window.open(target, '_blank');
    return 'opened';
  }
}
