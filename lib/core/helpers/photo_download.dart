import 'photo_download_stub.dart'
    if (dart.library.js_interop) 'photo_download_web.dart'
    as impl;

/// Baixa a foto (na web gera download real) ou abre a imagem para salvar.
/// Retorna: 'downloaded', 'opened' ou 'failed'.
abstract final class PhotoDownload {
  static Future<String> download({
    required String url,
    required String fileName,
  }) {
    return impl.download(url: url, fileName: fileName);
  }
}
