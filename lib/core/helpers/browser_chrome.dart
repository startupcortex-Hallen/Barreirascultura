import 'browser_chrome_stub.dart'
    if (dart.library.js_interop) 'browser_chrome_web.dart'
    as impl;

/// Atualiza as cores do navegador (barras superior/inferior do Safari no iOS,
/// theme-color do Chrome e fundo da página) para acompanhar o tema ativo.
abstract final class BrowserChrome {
  static void apply({required String colorHex, required bool dark}) {
    impl.apply(colorHex: colorHex, dark: dark);
  }
}
