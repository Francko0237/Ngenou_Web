import fs from 'node:fs';
import path from 'node:path';

const webDir = 'D:\\Projets\\Flutter\\Ngenou_Web\\web';
const indexHtml = fs.readFileSync(path.join(webDir, 'index.html'), 'utf8');

const routes = [
  {
    fileName: 'nouveautes.html',
    url: 'https://www.ngenou.top/nouveautes',
    title: 'Nouveautés & mises à jour — Ngenou',
    description:
      'Découvrez les dernières versions, nouvelles fonctionnalités et améliorations de l\'application d\'étude Ngenou sur Android et PC.',
    noscript: `  <noscript>
    <main style="font-family:sans-serif;max-width:860px;margin:40px auto;padding:0 20px;color:#101B3A;line-height:1.6;">
      <h1>Nouveautés &amp; mises à jour — Ngenou</h1>
      <p>Consultez l'historique des versions, les nouvelles fonctionnalités et les corrections de l'application d'étude Ngenou sur Android et PC.</p>
      <ul>
        <li>Fil Découvrir et réseau social d'entraide étudiante</li>
        <li>Groupes d'étude, messages vocaux et partage de documents</li>
        <li>Cours structurés hors-ligne, planning de révision et Ngenou IA</li>
      </ul>
      <p><a href="https://www.ngenou.top/">Retour à l'accueil</a> · <a href="https://www.ngenou.top/confidentialite">Confidentialité &amp; CGU</a></p>
    </main>
  </noscript>`,
  },
  {
    fileName: 'confidentialite.html',
    url: 'https://www.ngenou.top/confidentialite',
    title: 'Politique de confidentialité & CGU — Ngenou',
    description:
      'Conditions générales d\'utilisation, politique de confidentialité, sécurité des données et droits des utilisateurs de Ngenou.',
    noscript: `  <noscript>
    <main style="font-family:sans-serif;max-width:860px;margin:40px auto;padding:0 20px;color:#101B3A;line-height:1.6;">
      <h1>Politique de confidentialité &amp; Conditions d'utilisation — Ngenou</h1>
      <p>Ngenou protège vos données personnelles et votre vie privée. Vos cours, notes et données de progression sont chiffrés et rattachés uniquement à votre compte.</p>
      <ul>
        <li>Données collectées strictement nécessaires au fonctionnement de l'application</li>
        <li>Droit d'accès, de modification et de suppression à tout moment</li>
        <li>Aucune revente de données personnelles à des tiers</li>
      </ul>
      <p><a href="https://www.ngenou.top/">Retour à l'accueil</a> · <a href="https://www.ngenou.top/nouveautes">Nouveautés</a></p>
    </main>
  </noscript>`,
  },
];

for (const route of routes) {
  let html = indexHtml;
  html = html.replace('<base href="$FLUTTER_BASE_HREF">', '<base href="/">');
  html = html.replace(
    /<title>[\s\S]*?<\/title>/,
    `<title>${route.title}</title>\n  <link id="canonical-link" rel="canonical" href="${route.url}">`
  );
  html = html.replace(
    /<meta name="description" content="[^"]*">/,
    `<meta name="description" content="${route.description}">`
  );
  html = html.replace(
    /<meta property="og:title" content="[^"]*">/,
    `<meta property="og:title" content="${route.title}">`
  );
  html = html.replace(
    /<meta property="og:description" content="[^"]*">/,
    `<meta property="og:description" content="${route.description}">`
  );
  html = html.replace(
    /<meta id="og-url" property="og:url" content="[^"]*">/,
    `<meta id="og-url" property="og:url" content="${route.url}">`
  );
  html = html.replace(
    /<meta name="twitter:title" content="[^"]*">/,
    `<meta name="twitter:title" content="${route.title}">`
  );
  html = html.replace(
    /<meta name="twitter:description" content="[^"]*">/,
    `<meta name="twitter:description" content="${route.description}">`
  );
  html = html.replace(
    /<noscript>[\s\S]*?<\/noscript>/,
    route.noscript
  );

  fs.writeFileSync(path.join(webDir, route.fileName), html, 'utf8');
  console.log(`Generated web/${route.fileName}`);
}
