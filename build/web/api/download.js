// Vercel Serverless Function:
// 1. For Cloudflare R2 links (`https://dl.ngenou.top/{android,windows,linux}/<file>`):
//    - Fast HEAD check (4s timeout). If R2 is healthy, redirects (302) to R2.
//    - If R2 fails or times out, transparently fails over to the GitHub Releases mirror
//      (resolved to release-assets.githubusercontent.com so Android Chrome does not
//      open the GitHub app).
// 2. For historical GitHub Releases links (`/nouveautes`):
//    - Resolves GitHub's 302 server-side to release-assets.githubusercontent.com so
//      older versions remain directly downloadable without redirecting to github.com.

const ALLOWED_R2_RE =
  /^https:\/\/dl\.ngenou\.top\/(android|windows|linux)\/([A-Za-z0-9._-]+)$/;

const ALLOWED_GITHUB_RE =
  /^https:\/\/github\.com\/Francko0237\/Ngenou_Web\/releases\/download\/[A-Za-z0-9._/-]+$/;

const ALLOWED_CDN_PREFIXES = [
  'https://release-assets.githubusercontent.com/',
  'https://objects.githubusercontent.com/',
];

const GITHUB_BASE =
  'https://github.com/Francko0237/Ngenou_Web/releases/download';

async function resolveGitHubDirectUrl(githubUrl) {
  try {
    let upstream = await fetch(githubUrl, {
      method: 'HEAD',
      redirect: 'manual',
      signal: AbortSignal.timeout(5000),
    });
    let location = upstream.headers.get('location');

    if (!location) {
      upstream = await fetch(githubUrl, {
        method: 'GET',
        headers: { Range: 'bytes=0-0' },
        redirect: 'manual',
        signal: AbortSignal.timeout(5000),
      });
      location = upstream.headers.get('location');
      if (upstream.body && typeof upstream.body.cancel === 'function') {
        await upstream.body.cancel().catch(() => {});
      }
    }

    if (
      location &&
      ALLOWED_CDN_PREFIXES.some((prefix) => location.startsWith(prefix))
    ) {
      return location;
    }
  } catch (_) {
    // Fallback below to the validated GitHub URL.
  }
  return githubUrl;
}

module.exports = async function handler(req, res) {
  const rawUrl = typeof req.query?.url === 'string' ? req.query.url.trim() : '';

  if (!rawUrl || rawUrl.includes('..')) {
    res.status(400).json({ error: 'Invalid or disallowed download URL' });
    return;
  }

  const r2Match = rawUrl.match(ALLOWED_R2_RE);
  if (r2Match) {
    const [, platform, fileName] = r2Match;
    try {
      const check = await fetch(rawUrl, {
        method: 'HEAD',
        redirect: 'manual',
        signal: AbortSignal.timeout(4000),
      });
      if (check.ok) {
        res.setHeader('Cache-Control', 'no-store');
        res.setHeader('X-Download-Source', 'cloudflare-r2');
        res.writeHead(302, { Location: rawUrl });
        res.end();
        return;
      }
    } catch (_) {
      // Failover below to GitHub Releases mirror.
    }

    const githubMirror = `${GITHUB_BASE}/${platform}/${fileName}`;
    const directUrl = await resolveGitHubDirectUrl(githubMirror);
    res.setHeader('Cache-Control', 'no-store');
    res.setHeader('X-Download-Source', 'github-fallback');
    res.writeHead(302, { Location: directUrl });
    res.end();
    return;
  }

  if (ALLOWED_GITHUB_RE.test(rawUrl)) {
    const directUrl = await resolveGitHubDirectUrl(rawUrl);
    res.setHeader('Cache-Control', 'no-store');
    res.setHeader('X-Download-Source', 'github-direct');
    res.writeHead(302, { Location: directUrl });
    res.end();
    return;
  }

  res.status(400).json({ error: 'Invalid or disallowed download URL' });
};
