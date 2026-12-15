import 'package:url_launcher/url_launcher.dart';

/// Centraliza a abertura de links externos com allowlist de esquemas.
///
/// Evita que valores vindos do banco de dados ou de formularios abram
/// esquemas perigosos como `javascript:`, `file:`, `content:` ou `intent:`.
class SafeUrl {
  SafeUrl._();

  static const _allowedSchemes = {'http', 'https', 'mailto', 'tel'};

  static bool isSafe(String? raw) {
    final uri = _parse(raw);
    if (uri == null) return false;
    final scheme = uri.scheme.toLowerCase();
    if (!_allowedSchemes.contains(scheme)) return false;
    if ((scheme == 'http' || scheme == 'https') && uri.host.isEmpty) {
      return false;
    }
    return true;
  }

  static Future<bool> launch(
    String? raw, {
    LaunchMode mode = LaunchMode.externalApplication,
  }) async {
    final uri = _parse(raw);
    if (uri == null || !isSafe(raw)) return false;
    try {
      return await launchUrl(uri, mode: mode);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> launchUri(
    Uri? uri, {
    LaunchMode mode = LaunchMode.externalApplication,
  }) {
    return launch(uri?.toString(), mode: mode);
  }

  static Uri? _parse(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    return Uri.tryParse(text);
  }
}
