<div align="center">

<img src="assets/images/logo_full.png" alt="Ngenou Logo" width="120" />

# Ngenou Web

**Site vitrine multilingue (8 langues), portail de téléchargement direct et console d'administration de Ngenou**

[![Flutter](https://img.shields.io/badge/Flutter%20Web-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Version](https://img.shields.io/badge/App-v2.5.1-brightgreen)](https://www.ngenou.top/nouveautes)
[![Langues](https://img.shields.io/badge/Langues-FR%20%7C%20EN%20%7C%20ES%20%7C%20DE%20%7C%20AR%20%7C%20HI%20%7C%20PT%20%7C%20ZH-F0B93A)](https://www.ngenou.top)
[![Vercel](https://img.shields.io/badge/Vercel-Déployé-000000?logo=vercel)](https://www.ngenou.top)
[![Backend](https://img.shields.io/badge/Supabase%20%2B%20Cloudflare%20R2-actif-3ECF8E)](https://supabase.com)
[![Licence](https://img.shields.io/badge/Licence-Propri%C3%A9taire-red)](#licence)

🌐 **Site officiel** : [www.ngenou.top](https://www.ngenou.top) · 🆕 **Nouveautés** : [www.ngenou.top/nouveautes](https://www.ngenou.top/nouveautes) · 🔒 **Confidentialité** : [www.ngenou.top/confidentialite](https://www.ngenou.top/confidentialite)

</div>

---

## Présentation

Ce dépôt héberge le **site officiel multilingue (8 langues : FR, EN, ES, DE, AR RTL, HI, PT, ZH)** et la **console d'administration sécurisée** de l'écosystème [Ngenou](https://github.com/Francko0237/Ngenou) (application d'étude tout-en-un pour Android, Windows et Linux).

- **Gratuit actuellement** (Ngenou IA Flash illimité + quota quotidien Pro) ; des options premium optionnelles pourront être envisagées ultérieurement en toute transparence.
- **Public & Mineurs** : autonomie dès 13 ans, supervision parentale/enseignante pour le primaire (espace Parent dédié intégré dès la **v2.1.0** avec code élève unique à 10 chiffres).

---

## Routes & Fonctionnalités

| Route | Accès | Description |
|---|---|---|
| `/` | Public | Vitrine multilingue (8 langues), aperçus mobile/desktop, téléchargement direct (Android/Windows/Linux), avis et FAQ (8 questions) |
| `/nouveautes` | Public | Historique **bilingue FR/EN** des versions publiées (avec les mêmes captures d'écran dans les deux langues) |
| `/confidentialite` | Public | Politique de confidentialité & CGU **v2.5.1** (RGPD, Supabase + Cloudflare R2, mineurs, analytics sans cookie) |
| `/api/download` | API | Proxy de téléchargement direct : **Cloudflare R2** (`dl.ngenou.top`) prioritaire avec bascule automatique vers **GitHub Releases** + journalisation des téléchargements |
| `/api/track` | API | Mesure d'audience légère et sans cookie tiers des pages publiques (stockée dans Supabase `site_analytics_events`) |
| `/admin/login` | 🔒 Admin | Connexion sécurisée (Google OAuth / e-mail + anti-bruteforce + contrôle `profiles.role = 'admin'`) |
| `/admin` | 🔒 Admin | Console modernisée : onglets **Versions**, **Avis utilisateurs** (modération) et **Statistiques** (vues, visiteurs uniques, téléchargements par plateforme, graphique 14 jours, pays, appareils, langues, écosystème Supabase) |
| `/admin/releases/new` & `/:id/edit` | 🔒 Admin | Éditeur 2 colonnes avec **traduction IA automatique FR → EN** (Edge Function `translate-release` / DeepSeek), upload de binaires & captures (max 5/feature) et réorganisation par glisser-déposer |

---

## Architecture & Pipeline CI/CD

```text
Ngenou_Web/
├── api/
│   ├── download.js             # Proxy R2 -> failover GitHub Releases + suivi téléchargements
│   └── track.js                # Comptage anonyme sans cookie des pages publiques
├── lib/
│   ├── core/
│   │   ├── localization/       # AppLanguage, AppStrings (FR / EN)
│   │   ├── models/             # AppRelease, ReleaseFeature (bilingue), AppReview
│   │   ├── supabase/           # AuthRepository, ReleaseRepository (avec traduction IA),
│   │   │                       # ReviewRepository, AnalyticsRepository, Providers Riverpod
│   │   ├── theme/              # Palette (#0B1124, #111C38, #3CC8E8, #F0B93A) & polices locales (Fraunces + Manrope)
│   │   └── widgets/            # Navbar, Footer, Mockups, Lightbox, DownloadButton, DownloadToast, PlatformLogo
│   ├── features/
│   │   ├── public/             # home, nouveautes, confidentialite
│   │   └── admin/              # auth, dashboard (+ admin_stats_panel), release_form, widgets/admin_ui_components
│   └── routes/                 # GoRouter avec gardes d'accès admin
├── web/
│   ├── index.html              # SEO JSON-LD (FAQPage), loader centré (100dvh), cache-buster polices, tracker
│   ├── nouveautes.html         # Page statique SEO + loader + cache-buster + tracker
│   ├── confidentialite.html    # Page statique SEO + loader + cache-buster + tracker
│   └── llms.txt                # Résumé structuré pour les moteurs IA
├── .github/workflows/
│   └── deploy-web.yml          # Conversion WebP -> flutter build web -> hash SHA-256 MaterialIcons -> commit build/web
├── vercel.json                 # Routing SPA (/admin, /nouveautes, /confidentialite, /api/*) & en-têtes sécurité/cache
└── build/web/                  # Sortie de production déployée par Vercel
```

### Déploiement automatique
1. Tout push sur `main` modifiant `lib/**`, `web/**`, `assets/**`, `api/**`, `vercel.json` ou `pubspec.*` déclenche **GitHub Actions** ([`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml)).
2. Le workflow convertit les PNG mobiles en WebP, compile `flutter build web --release`, injecte un **hash SHA-256** sur `MaterialIcons-Regular.otf` / `FontManifest.json` (évite tout blocage de cache navigateur), copie `vercel.json` et `api/` dans `build/web/`, puis pousse le build (`[skip ci]`).
3. **Vercel** déploie automatiquement `build/web/` sur `https://www.ngenou.top`.

---

## Développement local

```bash
git clone https://github.com/Francko0237/Ngenou_Web.git
cd Ngenou_Web
flutter pub get

flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://votre-projet.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=votre_cle_publishable
```

> ⚠️ **Sécurité** : ne jamais exposer de clé `service_role` ou `sb_secret_*` côté client. Seule la clé publique (`publishable`/`anon`) est embarquée ; toutes les opérations privilégiées (traduction IA, publication automatisée) passent par des **Edge Functions Supabase** protégées.

---

## Sécurité

- **Politiques RLS strictes** sur toutes les tables (`app_releases`, `release_features`, `app_feedback`, `site_analytics_events`).
- **Console `/admin` protégée** : vérification du rôle `admin` dans `public.profiles`, anti-bruteforce, en-tête `X-Robots-Tag: noindex, nofollow`.
- **En-têtes HTTP renforcés** dans `vercel.json` (`HSTS`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`).
- **Analytics respectueux de la vie privée** : aucun cookie tiers ni traceur publicitaire, pages `/admin*` exclues.

---

## Signalement de bugs & Suggestions

Un bug d'affichage, un lien de téléchargement cassé ou une suggestion d'amélioration pour le site ?

- 🐛 **Ouvrir un ticket GitHub** : [github.com/Francko0237/Ngenou_Web/issues](https://github.com/Francko0237/Ngenou_Web/issues) *(précisez l'URL, le navigateur/appareil et une capture si possible)*
- 📧 **Support & Protection des données** : `support@ngenou.top`

---

## Projets liés

| Projet | Description | Lien |
|---|---|---|
| **Ngenou (App)** | Application mobile & desktop (Android, Windows, Linux) | [github.com/Francko0237/Ngenou](https://github.com/Francko0237/Ngenou) |

---

## Licence

Ce dépôt et le site **Ngenou Web** sont sous **licence propriétaire**.  
**© 2024–2026 Ngenou — Yamga Mokube Franck Daniel. Tous droits réservés.**  
Toute reproduction, redistribution ou utilisation commerciale sans autorisation écrite préalable est interdite.

<div align="center">

**Ngenou** — *Apprends · Progresse · Maîtrise*

</div>
