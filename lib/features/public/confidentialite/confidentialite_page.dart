import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/site_footer.dart';
import '../../../core/widgets/site_navbar.dart';

/// Page légale : Politique de confidentialité & CGU (/confidentialite)
class ConfidentialitePage extends ConsumerStatefulWidget {
  const ConfidentialitePage({super.key});

  @override
  ConsumerState<ConfidentialitePage> createState() =>
      _ConfidentialitePageState();
}

class _ConfidentialitePageState extends ConsumerState<ConfidentialitePage> {
  final GlobalKey _privacyKey = GlobalKey();
  final GlobalKey _dataKey = GlobalKey();
  final GlobalKey _syncKey = GlobalKey();
  final GlobalKey _deletionKey = GlobalKey();
  final GlobalKey _cguKey = GlobalKey();

  int _activeSectionIndex = 0;

  void _scrollTo(GlobalKey key, int index) {
    setState(() => _activeSectionIndex = index);
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> _openEmail() async {
    final uri = Uri.parse('mailto:ngenou.support@gmail.com');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SiteNavbar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero légal
            Container(
              padding: EdgeInsets.symmetric(
                vertical: isMobile ? 40 : 64,
                horizontal: Responsive.horizontalPadding(context),
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF070E20),
                border: Border(
                  bottom: BorderSide(color: AppColors.cardBorder, width: 1),
                ),
              ),
              child: ResponsiveContainer(
                child: Column(
                  children: [
                    Text(
                      strings.legalPageTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: isMobile ? 30 : 44,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.legalPageSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Contenu principal avec sommaire
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: ResponsiveContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Sommaire latéral collant
                          SizedBox(
                            width: 280,
                            child: _buildSidebar(strings),
                          ),
                          const SizedBox(width: 48),
                          // Articles
                          Expanded(
                            child: _buildArticlesList(strings),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _buildSidebarHorizontal(strings),
                          const SizedBox(height: 36),
                          _buildArticlesList(strings),
                        ],
                      ),
              ),
            ),

            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(AppStrings strings) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.legalSideSummary.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          _TocButton(
            title: strings.isFr
                ? '1. Responsable du traitement'
                : '1. Data Controller',
            isActive: _activeSectionIndex == 0,
            onTap: () => _scrollTo(_privacyKey, 0),
          ),
          _TocButton(
            title: strings.isFr ? '2. Données collectées' : '2. Collected Data',
            isActive: _activeSectionIndex == 1,
            onTap: () => _scrollTo(_dataKey, 1),
          ),
          _TocButton(
            title: strings.isFr
                ? '3. Synchronisation & sécurité'
                : '3. Sync & Security',
            isActive: _activeSectionIndex == 2,
            onTap: () => _scrollTo(_syncKey, 2),
          ),
          _TocButton(
            title: strings.isFr
                ? '4. Suppression du compte'
                : '4. Account Deletion',
            isActive: _activeSectionIndex == 3,
            onTap: () => _scrollTo(_deletionKey, 3),
          ),
          _TocButton(
            title: strings.isFr
                ? '5. Conditions d\'utilisation'
                : '5. Terms of Service',
            isActive: _activeSectionIndex == 4,
            onTap: () => _scrollTo(_cguKey, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarHorizontal(AppStrings strings) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _TocChip(
            title: strings.isFr ? '1. Responsable' : '1. Controller',
            isActive: _activeSectionIndex == 0,
            onTap: () => _scrollTo(_privacyKey, 0),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.isFr ? '2. Données' : '2. Data',
            isActive: _activeSectionIndex == 1,
            onTap: () => _scrollTo(_dataKey, 1),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.isFr ? '3. Sécurité' : '3. Security',
            isActive: _activeSectionIndex == 2,
            onTap: () => _scrollTo(_syncKey, 2),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.isFr ? '4. Suppression' : '4. Deletion',
            isActive: _activeSectionIndex == 3,
            onTap: () => _scrollTo(_deletionKey, 3),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.isFr ? '5. CGU' : '5. Terms',
            isActive: _activeSectionIndex == 4,
            onTap: () => _scrollTo(_cguKey, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildArticlesList(AppStrings strings) {
    final isFr = strings.isFr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Article 1
        _LegalArticle(
          key: _privacyKey,
          icon: Icons.person_outline_rounded,
          accent: AppColors.cyan,
          number: '1',
          title: isFr
              ? 'Éditeur et Responsable du traitement'
              : 'Publisher & Data Controller',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFr
                    ? 'L\'application Ngenou (Android, Windows, Linux) et le site officiel https://www.ngenou.top/ sont développés et édités par Yamga Mokube Franck Daniel, basé en République du Cameroun.'
                    : 'The Ngenou application (Android, Windows, Linux) and the official website https://www.ngenou.top/ are developed and published by Yamga Mokube Franck Daniel, based in the Republic of Cameroon.',
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 12),
              Text(
                isFr
                    ? 'Ngenou est conçu dans le respect des lois applicables en République du Cameroun, des principes du RGPD (UE 2016/679) et des directives de Google Play et du Microsoft Store.'
                    : 'Ngenou complies with applicable laws of the Republic of Cameroon, GDPR principles (EU 2016/679), and Google Play / Microsoft Store guidelines.',
                style: const TextStyle(color: AppColors.textMuted, height: 1.6),
              ),
              const SizedBox(height: 12),
              Wrap(
                children: [
                  Text(
                    isFr
                        ? 'Pour toute question relative à vos données personnelles ou pour exercer vos droits (accès, rectification, portabilité, opposition, suppression), écrivez à : '
                        : 'For any privacy inquiry or to exercise your rights (access, rectification, portability, objection, erasure), email us at: ',
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.6),
                  ),
                  InkWell(
                    onTap: _openEmail,
                    child: const Text(
                      'ngenou.support@gmail.com',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Text('.', style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
        ),

        // Article 2
        _LegalArticle(
          key: _dataKey,
          icon: Icons.storage_rounded,
          accent: AppColors.gold,
          number: '2',
          title: isFr
              ? 'Données collectées, mineurs et mesure d\'audience web'
              : 'Collected Data, Minors & Website Analytics',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFr
                    ? 'Ngenou collecte et traite uniquement les données strictement nécessaires à ses services :'
                    : 'Ngenou collects and processes only the data strictly required for its services:',
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: isFr ? 'Données de compte : ' : 'Account data: ',
                body: isFr
                    ? 'Pseudonyme/nom affiché, adresse e-mail (e-mail ou Google Sign-In) ou identifiant téléphonique interne chiffré, rôle (élève, enseignant), niveau scolaire (primaire, secondaire, supérieur), langue préférée (FR/EN), photo de profil et justificatifs éventuels pour les demandes de statut enseignant.'
                    : 'Display name/username, email address (email or Google Sign-In) or encrypted internal phone identifier, role (student, teacher), education level (primary, secondary, higher ed), preferred language (FR/EN), avatar, and optional teacher verification documents.',
              ),
              _BulletPoint(
                title: isFr ? 'Contenu éducatif : ' : 'Educational content: ',
                body: isFr
                    ? 'Cours, dossiers personnalisés, défis quotidiens, scores, emploi du temps, tâches, projets et programmes algorithmiques.'
                    : 'Courses, custom folders, daily challenges, quiz scores, timetables, tasks, projects, and algorithmic code.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Réseau social, groupes & messagerie : '
                    : 'Social feed, groups & messaging: ',
                body: isFr
                    ? 'Publications publiques, commentaires, réactions, groupes d\'étude, messages privés et de groupe, médias partagés (images compressées, notes vocales, PDF/documents plafonnés à 5 Mo par fichier), ainsi que les signalements et blocages.'
                    : 'Public posts, comments, reactions, study groups, private and group messages, shared media (compressed images, voice notes, PDFs/documents capped at 5 MB per file), plus reports and blocks.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Interactions avec Ngenou IA : '
                    : 'Interactions with Ngenou AI: ',
                body: isFr
                    ? 'Vos questions passent de façon chiffrée (HTTPS/TLS) par notre passerelle serveur sécurisée (Edge Function ia-proxy / DeepSeek), sans envoyer votre nom complet ni votre e-mail. Elles ne sont jamais utilisées pour entraîner des modèles publics et vous pouvez supprimer votre historique à tout moment.'
                    : 'Your prompts travel encrypted (HTTPS/TLS) through our secure server gateway (ia-proxy Edge Function / DeepSeek) without sending your full name or email address. They are never used to train public models and you can delete your history anytime.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Autorisations matérielles : '
                    : 'Device permissions: ',
                body: isFr
                    ? '• Microphone : activé uniquement sur demande pour la dictée vocale (STT) et les messages vocaux.\n• Audio / Haut-parleurs : pour la synthèse vocale (TTS), l\'écoute des vocaux et les alarmes d\'étude.\n• Stockage local : base SQLite et cache hors-ligne des médias consultés.'
                    : '• Microphone: activated solely on request for speech-to-text dictation and voice messages.\n• Audio / Speakers: for text-to-speech playback, voice notes, and study alarms.\n• Local storage: SQLite database and offline cache for viewed media.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Mineurs & Espace Parents : '
                    : 'Minors & Parent Space: ',
                body: isFr
                    ? 'Utilisation autonome dès 13 ans. Les élèves du primaire doivent utiliser Ngenou sous la supervision d\'un parent ou d\'un enseignant. Jusqu\'à la version 2.0.0 incluse, les comptes Parents dédiés ne sont pas encore intégrés ; un espace Parent dédié est prévu dans une prochaine mise à jour.'
                    : 'Independent use is permitted from age 13. Primary school students should use Ngenou under parent or teacher supervision. Up through v2.0.0, dedicated Parent accounts are not yet included; a dedicated Parent Space is planned in an upcoming release.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Mesure d\'audience du site (ngenou.top) : '
                    : 'Website analytics (ngenou.top): ',
                body: isFr
                    ? 'Comptage anonyme et sans cookie tiers des pages publiques consultées et des téléchargements (pays, type d\'appareil, langue, plateforme), sans traceur publicitaire ni revente de données.'
                    : 'Anonymous, cookieless counting of public page views and downloads (country, device type, language, platform), with no ad trackers or data resale.',
              ),
            ],
          ),
        ),

        // Article 3
        _LegalArticle(
          key: _syncKey,
          icon: Icons.cloud_done_outlined,
          accent: AppColors.cyan,
          number: '3',
          title: isFr
              ? 'Architecture Offline-First, hébergement hybride et sécurité'
              : 'Offline-First Architecture, Hybrid Hosting & Security',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFr
                    ? 'Ngenou repose sur une architecture Offline-First avec un stockage cloud hybride sécurisé :'
                    : 'Ngenou relies on an Offline-First architecture with secure hybrid cloud storage:',
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: isFr
                    ? 'Stockage local prioritaire : '
                    : 'Local-first storage: ',
                body: isFr
                    ? 'Vos cours, plannings, tâches et médias en cache sont enregistrés localement sur votre appareil (SQLite) pour rester disponibles hors connexion.'
                    : 'Your courses, timetables, tasks, and cached media are stored locally on your device (SQLite) so they remain accessible offline.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Supabase (comptes, textes & profils) : '
                    : 'Supabase (accounts, texts & profiles): ',
                body: isFr
                    ? 'Héberge les comptes (Auth), la base PostgreSQL protégée par Row Level Security (RLS), les textes, cours, avatars, logos de groupes et justificatifs enseignants, avec chiffrement TLS et isolation stricte par utilisateur.'
                    : 'Hosts authentication, the PostgreSQL database protected by Row Level Security (RLS), texts, courses, avatars, group logos, and teacher verification documents, with TLS encryption and strict per-user isolation.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Cloudflare R2 (médias partagés & téléchargements) : '
                    : 'Cloudflare R2 (shared media & downloads): ',
                body: isFr
                    ? 'Stocke les images de publications, les fichiers des conversations privées et de groupe (vocaux, images optimisées, PDF, max 5 Mo) et les ressources de groupe via notre Worker authentifié (upload.ngenou.top / media.ngenou.top), ainsi que les binaires d\'installation (dl.ngenou.top, avec miroir de secours GitHub Releases).'
                    : 'Stores social post images, private and group chat files (voice notes, optimized images, PDFs up to 5 MB), and group resources via our authenticated Worker (upload.ngenou.top / media.ngenou.top), as well as app installers (dl.ngenou.top, with GitHub Releases failover mirror).',
              ),
            ],
          ),
        ),

        // Article 4
        _LegalArticle(
          key: _deletionKey,
          icon: Icons.delete_outline_rounded,
          accent: AppColors.gold,
          number: '4',
          title: isFr
              ? 'Suppression définitive du compte et droits utilisateurs'
              : 'Permanent Account Deletion & User Rights',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFr
                    ? 'Conformément au RGPD et aux exigences de Google Play et du Microsoft Store :'
                    : 'In accordance with GDPR, Google Play, and Microsoft Store requirements:',
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: isFr
                    ? 'Directement dans l\'application : '
                    : 'Directly in-app: ',
                body: isFr
                    ? 'Ouvrez Paramètres > « Supprimer définitivement mon compte » pour lancer la suppression immédiate et irréversible de vos données locales et cloud.'
                    : 'Open Settings > "Permanently delete my account" to trigger immediate, irreversible deletion of your local and cloud data.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Droits d\'accès, rectification et portabilité : '
                    : 'Access, rectification & portability rights: ',
                body: isFr
                    ? 'Vous pouvez à tout moment demander l\'accès, la correction, l\'export ou l\'effacement de vos données personnelles.'
                    : 'You may at any time request access to, correction, export, or deletion of your personal data.',
              ),
              Wrap(
                children: [
                  Text(
                    isFr
                        ? 'Vous pouvez également formuler toute demande par e-mail à '
                        : 'You can also submit any request by emailing ',
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.6),
                  ),
                  InkWell(
                    onTap: _openEmail,
                    child: const Text(
                      'ngenou.support@gmail.com',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    isFr
                        ? '. Votre demande sera traitée sous 48 heures ouvrées.'
                        : '. Your request will be processed within 48 business hours.',
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.6),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Article 5
        _LegalArticle(
          key: _cguKey,
          icon: Icons.description_outlined,
          accent: AppColors.cyan,
          number: '5',
          title: isFr
              ? 'Conditions Générales d\'Utilisation (CGU)'
              : 'Terms of Service (ToS)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFr
                    ? 'L\'utilisation de l\'application Ngenou (Android, Windows, Linux) ou du site https://www.ngenou.top/ implique l\'acceptation des présentes conditions :'
                    : 'Using the Ngenou application (Android, Windows, Linux) or https://www.ngenou.top/ constitutes acceptance of these terms:',
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: isFr
                    ? 'Modèle économique : '
                    : 'Business model: ',
                body: isFr
                    ? 'Ngenou est actuellement gratuit (cours hors-ligne, réseau d\'entraide, groupes, messagerie, Ngenou IA Flash illimité et quota quotidien Pro). Des fonctionnalités ou formules premium optionnelles pourront être ajoutées ultérieurement en toute transparence, sans frais cachés.'
                    : 'Ngenou is currently free (offline courses, social feed, groups, messaging, unlimited Ngenou AI Flash, and a daily Pro quota). Optional premium features or plans may be introduced later transparently, with no hidden fees.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Service d\'appoint éducatif : '
                    : 'Educational companion service: ',
                body: isFr
                    ? 'Le tuteur IA est une aide pédagogique destinée à faciliter la compréhension. L\'utilisateur est invité à vérifier les résultats auprès de ses manuels officiels et enseignants.'
                    : 'The AI tutor is a learning companion designed to foster understanding. Users are encouraged to cross-check answers with official textbooks and teachers.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Règles communautaires & modération : '
                    : 'Community rules & moderation: ',
                body: isFr
                    ? 'Aucun harcèlement, contenu illicite, haineux ou spam n\'est toléré dans le fil public, les groupes ou la messagerie. Respectez la limite de 5 Mo par fichier. Des outils de signalement et de blocage sont intégrés ; tout abus peut entraîner la suppression du contenu ou la suspension du compte.'
                    : 'No harassment, illegal or hateful content, or spam is allowed in the public feed, groups, or messaging. Respect the 5 MB per-file limit. Reporting and blocking tools are built in; abuse may lead to content removal or account suspension.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Propriété intellectuelle : '
                    : 'Intellectual property: ',
                body: isFr
                    ? 'La marque, le logo, le code et l\'architecture de Ngenou appartiennent exclusivement à Yamga Mokube Franck Daniel (tous droits réservés). Les contenus créés par l\'utilisateur lui appartiennent ; en publiant dans un espace public ou un groupe, il autorise Ngenou à les afficher aux membres concernés.'
                    : 'The Ngenou brand, logo, source code, and architecture belong exclusively to Yamga Mokube Franck Daniel (all rights reserved). User-created content remains yours; by publishing in a public feed or group, you authorize Ngenou to display it to relevant members.',
              ),
              _BulletPoint(
                title: isFr
                    ? 'Loi applicable & juridiction : '
                    : 'Governing law & jurisdiction: ',
                body: isFr
                    ? 'Les présentes CGU sont régies par les lois en vigueur en République du Cameroun, sous réserve des règles internationales impératives de protection des consommateurs et des données personnelles.'
                    : 'These Terms are governed by the laws of the Republic of Cameroon, without prejudice to mandatory international consumer and data-protection rules.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TocButton extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const _TocButton({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.cyan.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: isActive ? AppColors.cyan : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isActive ? AppColors.cyan : AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TocChip extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const _TocChip({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.cyan.withValues(alpha: 0.15)
              : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.cyan : AppColors.cardBorder,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? AppColors.cyan : AppColors.textMuted,
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _LegalArticle extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String number;
  final String title;
  final Widget child;

  const _LegalArticle({
    super.key,
    required this.icon,
    required this.accent,
    required this.number,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  '$number. $title',
                  style: TextStyle(
                    fontFamily: 'Fraunces',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: AppColors.cardBorder),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String title;
  final String body;

  const _BulletPoint({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: AppColors.cyan,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, height: 1.6),
                children: [
                  TextSpan(
                    text: title,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: body,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
