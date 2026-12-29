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

const SUPABASE_EVENTS_URL =
  'https://qfthojymggrpdxfhhzii.supabase.co/rest/v1/site_analytics_events';
const SUPABASE_PUBLISHABLE_KEY =
  'sb_publishable_eJiqM3WJki2ABQkvqxyq7A_daq6gfsB';

function inferPlatformFromPath(urlOrFile) {
  if (/\/android\/|\.apk$/i.test(urlOrFile)) return 'android';
  if (/\/windows\/|\.(exe|msix|msi)$/i.test(urlOrFile)) return 'windows';
  if (/\/linux\/|\.(deb|appimage|tar\.gz|tgz)$/i.test(urlOrFile)) return 'linux';
  return null;
}

function inferVersionFromFile(fileName) {
  const m = String(fileName || '').match(/(\d+\.\d+\.\d+)/);
  return m ? m[1] : null;
}

function inferDeviceType(userAgent) {
  const ua = String(userAgent || '');
  if (/ipad|tablet|playbook|silk/i.test(ua)) return 'tablet';
  if (/mobi|android|iphone|ipod/i.test(ua)) return 'mobile';
  return 'desktop';
}

function extractRefererInfo(referer) {
  if (typeof referer !== 'string' || !referer.trim()) {
    return { path: '/', referrerHost: null };
  }
  try {
    const parsed = new URL(referer.trim());
    const host = parsed.hostname.toLowerCase().replace(/^www\./, '');
    if (host === 'ngenou.top' || host.endsWith('.ngenou.top')) {
      let p = parsed.pathname || '/';
      if (p.length > 1 && p.endsWith('/')) p = p.slice(0, -1);
      if (p.startsWith('/admin')) p = '/';
      return { path: p.slice(0, 120), referrerHost: null };
    }
    return { path: '/', referrerHost: host ? host.slice(0, 120) : null };
  } catch (_) {
    return { path: '/', referrerHost: null };
  }
}

async function logDownloadEvent({ req, platform, fileName, source }) {
  try {
    const rawCountry = String(req.headers?.['x-vercel-ip-country'] || '').trim().toUpperCase();
    const country = /^[A-Z]{2}$/.test(rawCountry) ? rawCountry : null;
    const { path, referrerHost } = extractRefererInfo(req.headers?.referer);
    const resolvedPlatform = platform || inferPlatformFromPath(fileName);
    const versionName = inferVersionFromFile(fileName);
    const deviceType = inferDeviceType(req.headers?.['user-agent']);

    await fetch(SUPABASE_EVENTS_URL, {
      method: 'POST',
      headers: {
        apikey: SUPABASE_PUBLISHABLE_KEY,
        'Content-Type': 'application/json',
        Prefer: 'return=minimal',
      },
      body: JSON.stringify({
        event_type: 'download',
        path,
        platform: resolvedPlatform,
        version_name: versionName,
        download_source: source,
        device_type: deviceType,
        country,
        referrer_host: referrerHost,
      }),
      signal: AbortSignal.timeout(700),
    });
  } catch (_) {
    // Never block or fail a download redirect because of analytics.
  }
}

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
        await logDownloadEvent({
          req,
          platform,
          fileName,
          source: 'cloudflare-r2',
        });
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
    await logDownloadEvent({
      req,
      platform,
      fileName,
      source: 'github-fallback',
    });
    res.setHeader('Cache-Control', 'no-store');
    res.setHeader('X-Download-Source', 'github-fallback');
    res.writeHead(302, { Location: directUrl });
    res.end();
    return;
  }

  if (ALLOWED_GITHUB_RE.test(rawUrl)) {
    const directUrl = await resolveGitHubDirectUrl(rawUrl);
    const fileName = rawUrl.split('/').pop() || '';
    await logDownloadEvent({
      req,
      platform: inferPlatformFromPath(rawUrl),
      fileName,
      source: 'github-direct',
    });
    res.setHeader('Cache-Control', 'no-store');
    res.setHeader('X-Download-Source', 'github-direct');
    res.writeHead(302, { Location: directUrl });
    res.end();
    return;
  }

  res.status(400).json({ error: 'Invalid or disallowed download URL' });
};
