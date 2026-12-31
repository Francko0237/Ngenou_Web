// Vercel Serverless Function: lightweight first-party page-view tracker for Ngenou Web.
// Stores anonymous events in Supabase `public.site_analytics_events` (RLS INSERT-only for anon).

const SUPABASE_EVENTS_URL =
  'https://qfthojymggrpdxfhhzii.supabase.co/rest/v1/site_analytics_events';
const SUPABASE_PUBLISHABLE_KEY =
  'sb_publishable_eJiqM3WJki2ABQkvqxyq7A_daq6gfsB';

const BOT_UA_RE =
  /bot|crawl|spider|slurp|headless|lighthouse|pingdom|uptime|curl|wget|python-requests/i;

const ALLOWED_PATHS = new Set(['/', '/nouveautes', '/confidentialite']);

function normalizePath(raw) {
  if (typeof raw !== 'string') return null;
  let path = raw.trim().split('?')[0].split('#')[0];
  if (!path) return null;
  if (!path.startsWith('/')) path = '/' + path;
  if (path.length > 1 && path.endsWith('/')) path = path.slice(0, -1);
  if (path.startsWith('/admin')) return null;
  return ALLOWED_PATHS.has(path) ? path : null;
}

function normalizeReferrerHost(raw) {
  if (typeof raw !== 'string' || !raw.trim()) return null;
  try {
    const host = new URL(raw.trim()).hostname.toLowerCase().replace(/^www\./, '');
    if (!host || host === 'ngenou.top' || host.endsWith('.ngenou.top')) {
      return null;
    }
    return host.slice(0, 120);
  } catch (_) {
    return null;
  }
}

function inferDeviceType(rawDevice, userAgent) {
  if (rawDevice === 'mobile' || rawDevice === 'tablet' || rawDevice === 'desktop') {
    return rawDevice;
  }
  const ua = typeof userAgent === 'string' ? userAgent : '';
  if (/ipad|tablet|playbook|silk/i.test(ua)) return 'tablet';
  if (/mobi|android|iphone|ipod/i.test(ua)) return 'mobile';
  return 'desktop';
}

module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }
  if (req.method !== 'POST') {
    res.status(405).json({ error: 'Method not allowed' });
    return;
  }

  const userAgent = String(req.headers?.['user-agent'] || '');
  if (BOT_UA_RE.test(userAgent)) {
    res.writeHead(204);
    res.end();
    return;
  }

  let payload = req.body;
  if (typeof payload === 'string') {
    try {
      payload = JSON.parse(payload);
    } catch (_) {
      payload = {};
    }
  }
  if (!payload || typeof payload !== 'object') {
    payload = {};
  }

  const path = normalizePath(payload.path);
  if (!path) {
    res.writeHead(204);
    res.end();
    return;
  }

  const SUPPORTED_LANGS = new Set(['fr', 'en', 'es', 'de', 'ar', 'hi', 'pt', 'zh']);
  const rawLang = typeof payload.lang === 'string' ? payload.lang.trim().toLowerCase().split(/[-_]/)[0] : '';
  const lang = SUPPORTED_LANGS.has(rawLang) ? rawLang : 'en';
  const deviceType = inferDeviceType(payload.device_type, userAgent);
  const referrerHost = normalizeReferrerHost(payload.referrer || req.headers?.referer);
  const rawCountry = String(req.headers?.['x-vercel-ip-country'] || '').trim().toUpperCase();
  const country = /^[A-Z]{2}$/.test(rawCountry) ? rawCountry : null;
  const rawVid = typeof payload.visitor_id === 'string' ? payload.visitor_id.trim() : '';
  const visitorId = /^[A-Za-z0-9_-]{4,64}$/.test(rawVid) ? rawVid : null;

  try {
    await fetch(SUPABASE_EVENTS_URL, {
      method: 'POST',
      headers: {
        apikey: SUPABASE_PUBLISHABLE_KEY,
        'Content-Type': 'application/json',
        Prefer: 'return=minimal',
      },
      body: JSON.stringify({
        event_type: 'page_view',
        path,
        lang,
        device_type: deviceType,
        country,
        referrer_host: referrerHost,
        visitor_id: visitorId,
      }),
      signal: AbortSignal.timeout(1500),
    });
  } catch (_) {
    // Analytics must never break client requests.
  }

  res.writeHead(204);
  res.end();
};
