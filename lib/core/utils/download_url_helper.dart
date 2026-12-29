import 'package:flutter/foundation.dart' show kIsWeb;

/// Passe par `/api/download` sur le site déployé (Vercel) :
/// - Pour `dl.ngenou.top` (Cloudflare R2) : active le basculement automatique vers
///   le miroir GitHub Releases si R2 est temporairement indisponible.
/// - Pour `github.com/Francko0237/Ngenou_Web/releases/download/` (historique dans
///   `/nouveautes`) : résout le `302` côté serveur pour éviter d'ouvrir l'app GitHub.
Uri resolveDownloadUri(String rawUrl) {
  final trimmed = rawUrl.trim();
  final uri = Uri.parse(trimmed);
  final host = uri.host.toLowerCase();
  final isAllowedR2 = uri.scheme == 'https' &&
      host == 'dl.ngenou.top' &&
      (uri.path.startsWith('/android/') ||
          uri.path.startsWith('/windows/') ||
          uri.path.startsWith('/linux/'));
  final isAllowedGitHub = uri.scheme == 'https' &&
      host == 'github.com' &&
      uri.path.startsWith('/Francko0237/Ngenou_Web/releases/download/');

  if (kIsWeb &&
      Uri.base.host.isNotEmpty &&
      Uri.base.host != 'localhost' &&
      Uri.base.host != '127.0.0.1' &&
      (isAllowedR2 || isAllowedGitHub)) {
    return Uri.base.replace(
      path: '/api/download',
      queryParameters: {'url': trimmed},
      fragment: null,
    );
  }
  return uri;
}
