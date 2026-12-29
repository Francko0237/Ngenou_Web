import 'package:flutter/foundation.dart' show kIsWeb;

/// Passe par `/api/download` sur le site déployé (Vercel) pour résoudre le lien
/// GitHub Releases côté serveur et éviter la redirection vers `github.com` / l'app GitHub.
Uri resolveDownloadUri(String rawUrl) {
  final trimmed = rawUrl.trim();
  final uri = Uri.parse(trimmed);
  if (kIsWeb &&
      Uri.base.host.isNotEmpty &&
      Uri.base.host != 'localhost' &&
      Uri.base.host != '127.0.0.1' &&
      uri.scheme == 'https' &&
      uri.host.toLowerCase() == 'github.com' &&
      uri.path.startsWith('/Francko0237/Ngenou_Web/releases/download/')) {
    return Uri.base.replace(
      path: '/api/download',
      queryParameters: {'url': trimmed},
      fragment: null,
    );
  }
  return uri;
}
