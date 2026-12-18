import 'package:url_launcher/url_launcher.dart';

Future<String> download({required String url, required String fileName}) async {
  if (url.startsWith('assets/')) return 'failed';
  final uri = Uri.tryParse(url);
  if (uri == null) return 'failed';
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    return launched ? 'opened' : 'failed';
  } catch (_) {
    return 'failed';
  }
}
