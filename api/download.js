// Vercel Serverless Function: resolves GitHub Releases 302 server-side
// so Android Chrome downloads straight from release-assets.githubusercontent.com
// instead of opening the GitHub app / redirecting through github.com.

const ALLOWED_SOURCE_RE =
  /^https:\/\/github\.com\/Francko0237\/Ngenou_Web\/releases\/download\/[A-Za-z0-9._\/-]+$/;

const ALLOWED_CDN_PREFIXES = [
  'https://release-assets.githubusercontent.com/',
  'https://objects.githubusercontent.com/',
];

module.exports = async function handler(req, res) {
  const rawUrl = typeof req.query?.url === 'string' ? req.query.url.trim() : '';

  if (!rawUrl || rawUrl.includes('..') || !ALLOWED_SOURCE_RE.test(rawUrl)) {
    res.status(400).json({ error: 'Invalid or disallowed download URL' });
    return;
  }

  let resolvedUrl = null;

  try {
    let upstream = await fetch(rawUrl, {
      method: 'HEAD',
      redirect: 'manual',
    });
    let location = upstream.headers.get('location');

    if (!location) {
      upstream = await fetch(rawUrl, {
        method: 'GET',
        headers: { Range: 'bytes=0-0' },
        redirect: 'manual',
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
      resolvedUrl = location;
    }
  } catch (_) {
    // Fallback below to the validated GitHub URL.
  }

  res.setHeader('Cache-Control', 'no-store');
  res.writeHead(302, { Location: resolvedUrl || rawUrl });
  res.end();
};
