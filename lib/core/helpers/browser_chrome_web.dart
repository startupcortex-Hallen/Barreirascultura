import 'package:web/web.dart' as web;

void apply({required String colorHex, required bool dark}) {
  final doc = web.document;
  final root = doc.documentElement;
  if (root != null) {
    final html = root as web.HTMLElement;
    html.style.backgroundColor = colorHex;
    html.style.setProperty('color-scheme', dark ? 'dark' : 'light');
    html.setAttribute('data-theme', dark ? 'carnaval' : 'classic');
  }
  final body = doc.body;
  if (body != null) {
    body.style.backgroundColor = colorHex;
    body.style.color = dark ? '#FFF8EE' : '#11263D';
  }
  final themeMeta = doc.querySelector('meta[name="theme-color"]');
  themeMeta?.setAttribute('content', colorHex);
  final colorScheme = doc.querySelector('meta[name="color-scheme"]');
  colorScheme?.setAttribute('content', dark ? 'dark' : 'light');
  for (final selector in const ['.safari-tint-top', '.safari-tint-bottom']) {
    final tint = doc.querySelector(selector);
    if (tint != null) {
      (tint as web.HTMLElement).style.backgroundColor = colorHex;
    }
  }
}
