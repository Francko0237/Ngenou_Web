import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_language.dart';

class AppStrings {
  final AppLanguage language;
  const AppStrings(this.language);

  bool get isFr => language == AppLanguage.fr;

  String desktopScreenshot(String fileName) =>
      'assets/screenshots/Desktop/${language.code}/$fileName';

  String mobileScreenshot(String fileName) =>
      'assets/screenshots/Mobile/${language.code}/$fileName';

  // ---------------------------------------------------------------------------
  // Global / App
  // ---------------------------------------------------------------------------
  String get appTitle => isFr
      ? 'Ngenou — Cours, entraide étudiante, planning & tuteur IA'
      : 'Ngenou — Courses, Study Community, Planner & AI Tutor';

  // ---------------------------------------------------------------------------
  // Navigation Bar
  // ---------------------------------------------------------------------------
  String get navOverview => isFr ? 'Aperçu' : 'Overview';
  String get navFeatures => isFr ? 'Fonctionnalités' : 'Features';
  String get navWhatsNew => isFr ? 'Nouveautés' : 'What\'s New';
  String get navFaq => 'FAQ';
  String get navPrivacy => isFr ? 'Confidentialité & CGU' : 'Privacy & Terms';
  String get navNavigationTitle => isFr ? 'Navigation' : 'Navigation';
  String get navAppPreview => isFr ? 'Aperçu de l\'application' : 'App Preview';
  String get navWhatsNewUpdates =>
      isFr ? 'Nouveautés & Mises à jour' : 'Updates & What\'s New';

  // ---------------------------------------------------------------------------
  // Download Button & Messages
  // ---------------------------------------------------------------------------
  String get download => isFr ? 'Télécharger' : 'Download';
  String get downloadApk => isFr ? 'Télécharger l\'APK' : 'Download APK';
  String get downloadStartedSuccess =>
      isFr ? 'Téléchargement lancé avec succès !' : 'Download started successfully!';
  String get downloadFailed => isFr
      ? 'Impossible de démarrer le téléchargement.'
      : 'Unable to start download.';
  String get downloadError =>
      isFr ? 'Erreur lors du téléchargement.' : 'Error during download.';
  String get versionLabel => isFr ? 'Version' : 'Version';
  String get directDownload => isFr ? 'Téléchargement direct' : 'Direct Download';

  // ---------------------------------------------------------------------------
  // Hero Section
  // ---------------------------------------------------------------------------
  String get heroBadge => isFr
      ? 'Espace d\'étude tout-en-un · Élèves & Étudiants'
      : 'All-in-one study space · Students & Learners';
  String get heroTitlePart1 =>
      isFr ? 'L\'apprentissage\nintelligent dont ' : 'Smart learning\nwhere ';
  String get heroTitleGradient =>
      isFr ? 'vous êtes le maître.' : 'you are in control.';
  String get heroTitlePart2 => '';
  String get heroDesc => isFr
      ? 'Ngenou rassemble vos cours hors-ligne, votre planning de révision, vos défis quotidiens et un tuteur IA qui vous aide à comprendre par vous-même.'
      : 'Ngenou brings together your offline courses, revision schedule, daily challenges, and an AI tutor that helps you understand on your own.';
  String get heroDescDesktop => isFr
      ? 'Centralisez au même endroit vos cours structurés, vos groupes d\'entraide et discussions d\'étude, votre emploi du temps et Ngenou IA pour progresser sereinement, même hors connexion.'
      : 'Keep your structured courses, study groups and peer discussions, revision schedule, and Ngenou AI in one place — even offline.';
  String get heroExploreButton =>
      isFr ? 'Voir l\'application' : 'Explore the app';
  String get heroSpecOffline =>
      isFr ? 'Cours et planning hors-ligne' : 'Offline courses & schedule';
  String get heroSpecLevels =>
      isFr ? 'Du primaire au supérieur' : 'From primary to higher ed';
  String get heroSpecSecurity =>
      isFr ? 'Données sauvegardées en sécurité' : 'Securely backed up data';
  String get heroSpecBilingual =>
      isFr ? '8 langues (FR, EN, ES, DE, AR, HI, PT, ZH)' : '8 languages (FR, EN, ES, DE, AR, HI, PT, ZH)';

  // ---------------------------------------------------------------------------
  // Showcase Section
  // ---------------------------------------------------------------------------
  String get showcaseTitle => isFr
      ? 'Un seul espace pour apprendre, s\'organiser et s\'entraider.'
      : 'One workspace to learn, organize, and collaborate.';
  String get showcaseSubtitle => isFr
      ? 'Découvrez comment Ngenou regroupe entraide étudiante, cours, organisation quotidienne et tuteur IA sur Android.'
      : 'See how Ngenou unifies peer help, courses, daily planning, and an AI tutor on Android.';
  String get showcaseSubtitleDesktop => isFr
      ? 'Découvrez comment Ngenou regroupe entraide étudiante, cours, organisation quotidienne et tuteur IA sans vous disperser.'
      : 'See how Ngenou unifies peer help, courses, daily planning, and an AI tutor without distraction.';

  // Showcase Tabs — Desktop (PC)
  String get tabDesktopSocialTitle =>
      isFr ? 'Fil Découvrir & Entraide' : 'Discover Feed & Peer Help';
  String get tabDesktopSocialDesc => isFr
      ? 'Un réseau social éducatif pour poser vos questions, partager vos découvertes, réagir aux publications utiles et solliciter Ngenou IA en un clic.'
      : 'An educational social feed to ask questions, share discoveries, upvote helpful posts, and ask Ngenou AI in one click.';
  String get tabDesktopSocialFeat1 => isFr
      ? 'Fils Pour toi, Abonnements, Questions & Entraide et Créations'
      : 'For You, Following, Questions & Help, and Creations feeds';
  String get tabDesktopSocialFeat2 => isFr
      ? 'Bouton IA contextuel, commentaires structurés et Mode Focus'
      : 'Contextual AI button, threaded comments, and Focus Mode';
  String get tabDesktopSocialFeat3 => isFr
      ? 'Préférences du fil et mode économie de données intégrés'
      : 'Built-in feed preferences and data saver mode';
  String get tabDesktopSocialCaption => isFr
      ? 'Fil Découvrir sur PC : publications, questions et panneau latéral rapide'
      : 'Desktop Discover feed: posts, questions, and quick side panel';

  String get tabDesktopCommunityTitle =>
      isFr ? 'Communauté, Groupes & Tchat' : 'Community, Groups & Chat';
  String get tabDesktopCommunityDesc => isFr
      ? 'Échangez avec vos camarades dans des groupes d\'étude ou en messages directs, et organisez vos ressources dans Mon Jardin.'
      : 'Collaborate with peers in study groups or direct chats, and organize your resources in My Garden.';
  String get tabDesktopCommunityFeat1 => isFr
      ? 'Groupes publics ou privés, invitations et gestion de projets'
      : 'Public or private groups, invitations, and project governance';
  String get tabDesktopCommunityFeat2 => isFr
      ? 'Messagerie riche : vocaux avec onde sonore, images, PDF et réactions'
      : 'Rich messaging: voice waveforms, images, PDF viewer, and reactions';
  String get tabDesktopCommunityFeat3 => isFr
      ? 'Amis, profils publics et espace personnel Mon Jardin'
      : 'Friends, public profiles, and personal My Garden space';
  String get tabDesktopCommunityCaption => isFr
      ? 'Espace Communauté sur PC : groupes, discussions et panneau d\'actions'
      : 'Desktop Community space: groups, chats, and action sidebar';

  String get tabDesktopCoursesTitle =>
      isFr ? 'Cours interactifs & Tuteur IA' : 'Interactive Courses & AI Tutor';
  String get tabDesktopCoursesDesc => isFr
      ? 'Suivez vos matières chapitre par chapitre, accédez au catalogue public et interrogez le Tuteur IA directement sur votre leçon.'
      : 'Study your subjects chapter by chapter, browse the public catalog, and ask the AI Tutor directly inside any lesson.';
  String get tabDesktopCoursesFeat1 => isFr
      ? 'Grille de matières claire avec reprise rapide de la dernière leçon'
      : 'Clean subject grid with one-click resume on your latest lesson';
  String get tabDesktopCoursesFeat2 => isFr
      ? 'Tuteur IA global et contextuel qui vous guide sans tricher'
      : 'Global and in-lesson AI Tutor guiding your reasoning';
  String get tabDesktopCoursesFeat3 => isFr
      ? 'Catalogue public, créateur de cours IA et espace Enseignant'
      : 'Public catalog, AI course builder, and Teacher workspace';
  String get tabDesktopCoursesCaption => isFr
      ? 'Tableau des cours et Tuteur IA conversationnel sur Desktop'
      : 'Desktop courses hub and conversational AI Tutor';

  String get tabDesktopDailyTitle =>
      isFr ? 'Quotidien, Défis & Bilan' : 'Daily Hub, Challenges & Progress';
  String get tabDesktopDailyDesc => isFr
      ? 'Restez régulier chaque jour grâce aux défis générés par l\'IA, aux tâches de révision, à l\'emploi du temps et au bilan de maîtrise.'
      : 'Stay consistent every day with AI-generated challenges, revision tasks, study timetables, and mastery analytics.';
  String get tabDesktopDailyFeat1 => isFr
      ? 'Défis quotidiens personnalisés (QCM & Algorithmique)'
      : 'Personalized daily challenges (MCQs & Algorithms)';
  String get tabDesktopDailyFeat2 => isFr
      ? 'Emploi du temps, tâches planifiées et rappels d\'étude'
      : 'Study timetable, scheduled tasks, and reminders';
  String get tabDesktopDailyFeat3 => isFr
      ? 'Bilan complet : taux de maîtrise, scores par matière et badges'
      : 'Full analytics: mastery rate, subject scores, and badges';
  String get tabDesktopDailyCaption => isFr
      ? 'Hub Quotidien et Bilan de progression sur PC'
      : 'Desktop Daily hub and Progress analytics';

  // Captions dédiées à l'aperçu Android / Mobile (alignées avec la v2.0.0)
  String get tabMobileSocialCaption => isFr
      ? 'Fil Découvrir sur Android : publications, questions et paramètres'
      : 'Android Discover feed: posts, questions, and settings';
  String get tabMobileCommunityCaption => isFr
      ? 'Espace Communauté sur Android : groupes, amis et entraide'
      : 'Android Community space: groups, friends, and peer help';
  String get tabMobileCoursesCaption => isFr
      ? 'Mes cours organisés en dossiers et Tuteur IA sur Android'
      : 'Courses organized in folders and AI Tutor on Android';
  String get tabMobileDailyCaption => isFr
      ? 'Hub Quotidien, planning et Bilan de progression sur Android'
      : 'Android Daily hub, planner, and Progress analytics';

  // Showcase Tabs
  String get tabTutorTitle =>
      isFr ? 'Tuteur IA conversationnel' : 'Conversational AI Tutor';
  String get tabTutorDesc => isFr
      ? 'Le tuteur décompose vos exercices de maths, physique et informatique et vous guide pas à pas jusqu\'à comprendre le raisonnement par vous-même.'
      : 'The tutor breaks down your exercises in math, physics, and computer science, guiding you step-by-step until you master the reasoning on your own.';
  String get tabTutorFeat1 => isFr
      ? 'Dictée vocale pour poser vos questions à l\'oral'
      : 'Voice dictation to ask questions aloud';
  String get tabTutorFeat2 => isFr
      ? 'Synthèse vocale pour écouter les explications'
      : 'Text-to-speech to listen to explanations';
  String get tabTutorFeat3 => isFr
      ? 'Quiz rapides et historique des discussions sauvegardé'
      : 'Quick quizzes and saved chat history';
  String get tabTutorFeat4 => isFr
      ? 'Nécessite une connexion Internet'
      : 'Requires an active Internet connection';
  String get tabTutorCaption => isFr
      ? 'Ngenou Assistant en dialogue interactif avec cours structuré'
      : 'Ngenou Assistant in interactive dialogue with structured courses';

  String get tabDefisTitle =>
      isFr ? 'Défis quotidiens et quiz' : 'Daily Challenges & Quizzes';
  String get tabDefisDesc => isFr
      ? 'Chaque jour, des QCM ciblés sur vos matières pour entretenir votre série de jours consécutifs et débloquer des trophées.'
      : 'Targeted multiple choice quizzes across your subjects every day to keep your streak going and unlock trophies.';
  String get tabDefisFeat1 => isFr
      ? 'Série de jours pour garder le rythme'
      : 'Daily streaks to maintain consistent momentum';
  String get tabDefisFeat2 => isFr
      ? 'QCM interactifs avec explication immédiate'
      : 'Interactive MCQs with instant answer feedback';
  String get tabDefisFeat3 => isFr
      ? 'Badges et points d\'expérience (XP)'
      : 'Achievement badges and experience points (XP)';
  String get tabDefisCaption => isFr
      ? 'Défi du jour : QCM interactif avec score et correction immédiate'
      : 'Daily challenge: Interactive quiz with score & instant corrections';

  String get tabAssetsTitle =>
      isFr ? 'Extensions Ngenou Assets' : 'Ngenou Assets Extensions';
  String get tabAssetsDesc => isFr
      ? 'Ngenou Assets est le catalogue d\'extensions de l\'application : installez uniquement les outils pédagogiques dont vous avez besoin, et retirez-les quand vous n\'en avez plus l\'usage.'
      : 'Ngenou Assets is the in-app extension store: install only the learning tools you need, and remove them whenever you want.';
  String get tabAssetsFeat1 => isFr
      ? 'Extensions légères, à installer ou désinstaller à la demande'
      : 'Lightweight extensions, install or uninstall on demand';
  String get tabAssetsFeat2 => isFr
      ? 'Des outils pour le primaire, le secondaire et le supérieur'
      : 'Dedicated tools for primary, secondary, and higher ed';
  String get tabAssetsFeat3 => isFr
      ? 'Classées par catégorie : outils de développement, sciences et maths'
      : 'Categorized: Development tools, STEM, sciences & mathematics';
  String get tabAssetsCaption => isFr
      ? 'Catalogue d\'extensions légères installables en un clic'
      : 'Catalog of lightweight modular extensions installable in one click';

  String get tabPlanningTitle =>
      isFr ? 'Emploi du temps, alarmes et tâches' : 'Timetable, Alarms & Tasks';
  String get tabPlanningDesc => isFr
      ? 'Organisez vos révisions semaine par semaine, cochez vos tâches et recevez un rappel au bon moment.'
      : 'Organize your weekly revisions, mark tasks off, and receive study alarms right on schedule.';
  String get tabPlanningFeat1 => isFr
      ? 'Planning en grille de 7 jours, lisible d\'un coup d\'œil'
      : '7-day timetable grid, clear and easy to read at a glance';
  String get tabPlanningFeat2 => isFr
      ? 'Alarmes et notifications d\'étude à l\'heure prévue'
      : 'Study alarms and notifications at the scheduled hour';
  String get tabPlanningFeat3 => isFr
      ? 'Export et impression en PDF en un clic'
      : 'One-click PDF timetable export & printing';
  String get tabPlanningCaption => isFr
      ? 'Emploi du temps hebdomadaire & gestion des alarmes'
      : 'Weekly study timetable & alarm scheduling';

  // ---------------------------------------------------------------------------
  // Bento Features Section
  // ---------------------------------------------------------------------------
  String get bentoHeaderTitle => isFr
      ? 'Pensé pour réviser partout,\nmême quand le réseau lâche.'
      : 'Designed to study anywhere,\neven when connection drops.';
  String get bentoHeaderSubtitle => isFr
      ? 'Vos cours et votre planning vous suivent partout. Le tuteur vous rejoint dès que vous êtes en ligne.'
      : 'Your courses and timetable follow you everywhere. The AI tutor joins in as soon as you are online.';

  String get bento1Title =>
      isFr ? 'Vos cours restent avec vous' : 'Your courses stay with you';
  String get bento1Body => isFr
      ? 'Cours, synthèses, planning et tâches sont enregistrés sur votre téléphone. Révisez dans le bus ou en coupure de réseau : seul le tuteur IA a besoin d\'une connexion.'
      : 'Courses, summaries, timetable, and tasks are saved directly on your phone. Revise on the bus or during power outages: only the AI tutor requires internet.';
  String get bentoSyncPhone => isFr ? 'Téléphone' : 'Phone';
  String get bentoSyncAccount => isFr ? 'Compte sécurisé' : 'Secure Account';
  String get bentoSyncTag => 'sync';

  String get bento2Title =>
      isFr ? 'Vos données restent les vôtres' : 'Your data remains yours';
  String get bento2Body => isFr
      ? 'Dès que vous êtes en ligne, vos données sont sauvegardées de façon chiffrée et rattachées à votre seul compte. Vous pouvez les supprimer à tout moment.'
      : 'Whenever you are online, your data is securely encrypted and backed up to your personal account. You can delete it at any time.';
  String get bentoSecurityBadge => isFr
      ? 'Chiffrement & respect strict de vos données'
      : 'End-to-end encryption & strict privacy';

  String get bento3Title =>
      isFr ? 'Il questionne, vous trouvez' : 'It questions, you discover';
  String get bento3Body => isFr
      ? 'Le tuteur ne fait pas vos devoirs : il pose les questions qui font venir le déclic.'
      : 'The tutor doesn\'t do your homework for you: it asks the questions that spark genuine understanding.';
  String get bento3Quote => isFr
      ? '« C\'est en se trompant qu\'on apprend ! »'
      : '“We learn by making mistakes!”';

  String get bento4Title => isFr
      ? 'Une interface claire, des premiers pas guidés'
      : 'A clean interface, guided first steps';
  String get bento4Body => isFr
      ? 'Interface multilingue (8 langues : FR, EN, ES, DE, AR avec RTL, HI, PT, ZH) synchronisée avec votre compte, mode sombre, badges de progression et bulles d\'aide relançables à tout moment.'
      : 'Multilingual interface (8 languages: FR, EN, ES, DE, AR with RTL, HI, PT, ZH) synced to your account, dark mode, progress badges, and guided tips you can replay anytime.';

  // ---------------------------------------------------------------------------
  // Download CTA Section
  // ---------------------------------------------------------------------------
  String get ctaTitle => isFr
      ? 'Gardez vos révisions\ndans votre poche.'
      : 'Keep your study sessions\nin your pocket.';
  String get ctaSubtitle => isFr
      ? 'Créez votre profil, choisissez votre niveau et lancez votre premier quiz en quelques minutes.'
      : 'Create your profile, select your level, and start your first quiz in just minutes.';

  // ---------------------------------------------------------------------------
  // FAQ Section
  // ---------------------------------------------------------------------------
  String get faqTitle =>
      isFr ? 'Questions fréquentes' : 'Frequently Asked Questions';
  String get faqContactPrefix =>
      isFr ? 'Une autre question ? Écrivez-nous à ' : 'Have another question? Email us at ';

  String get faq1Question => isFr
      ? 'Puis-je utiliser Ngenou sans connexion Internet ?'
      : 'Can I use Ngenou without an Internet connection?';
  String get faq1Answer => isFr
      ? 'En grande partie, oui. Vos cours, vos dossiers de révision, vos extensions Ngenou Assets installées, votre planning, vos tâches ainsi que vos groupes et médias déjà en cache restent accessibles hors-ligne. Seul Ngenou IA et la synchronisation en ligne demandent Internet.'
      : 'For the most part, yes. Your courses, folders, installed Ngenou Assets extensions, timetable, tasks, and cached groups/media remain available offline. Only Ngenou AI and online sync require an Internet connection.';

  String get faq2Question => isFr
      ? 'Sur quelles plateformes Ngenou est-il disponible ?'
      : 'Which platforms is Ngenou available on?';
  String get faq2Answer => isFr
      ? 'Ngenou est disponible sur Android (APK universel 32 et 64 bits, ~43,7 Mo), Windows (.exe, et version Microsoft Store en préparation) et Linux (.deb / .AppImage). Tous les téléchargements officiels passent directement par https://www.ngenou.top/.'
      : 'Ngenou is available on Android (universal 32 & 64-bit APK, ~43.7 MB), Windows (.exe, with Microsoft Store packaging in progress), and Linux (.deb / .AppImage). All official downloads are served directly via https://www.ngenou.top/.';

  String get faq3Question => isFr
      ? 'Ngenou est-il gratuit ?'
      : 'Is Ngenou free?';
  String get faq3Answer => isFr
      ? 'Oui, Ngenou est actuellement gratuit : toutes les fonctionnalités d\'étude, le mode Ngenou IA Flash (illimité) et un quota quotidien Ngenou IA Pro sont inclus. Des options ou formules premium optionnelles pourront être proposées plus tard en toute transparence, sans frais cachés.'
      : 'Yes, Ngenou is currently free: all study features, unlimited Ngenou AI Flash mode, and a daily Ngenou AI Pro quota are included. Optional premium features or plans may be introduced later transparently, with no hidden fees.';

  String get faq4Question => isFr
      ? 'Comment fonctionnent le réseau social, les groupes et la messagerie ?'
      : 'How do the social feed, study groups, and messaging work?';
  String get faq4Answer => isFr
      ? 'Le fil Découvrir et les groupes d\'étude permettent d\'échanger entre apprenants et enseignants. La messagerie privée et de groupe prend en charge les réponses en glissant, les réactions, les vocaux, les images compressées et les PDF (5 Mo max par fichier). Des outils de signalement et de blocage protègent la communauté.'
      : 'The Discover feed and study groups let students and teachers collaborate. Private and group messaging supports swipe replies, reactions, voice notes, optimized images, and PDFs (5 MB max per file). Built-in reporting and blocking tools keep the community safe.';

  String get faq5Question => isFr
      ? 'Quels niveaux scolaires sont pris en charge (et quid des parents) ?'
      : 'Which education levels are supported (and what about parents)?';
  String get faq5Answer => isFr
      ? 'Ngenou s\'adapte du primaire à l\'enseignement supérieur (primaire, secondaire, université). L\'utilisation est autonome dès 13 ans et recommandée sous la supervision d\'un parent ou enseignant pour le primaire. Les comptes Parents dédiés ne sont pas encore inclus dans la version 2.0.0, mais un espace Parent est prévu prochainement.'
      : 'Ngenou adapts from primary school through higher education (primary, secondary, university). Use is independent from age 13, and under parent or teacher supervision for primary school. Dedicated Parent accounts are not yet included in v2.0.0, but a Parent Space is planned in an upcoming release.';

  String get faq6Question => isFr
      ? 'Comment sont protégées mes questions posées au tuteur IA ?'
      : 'How are my questions to the AI tutor protected?';
  String get faq6Answer => isFr
      ? 'Vos questions passent par notre passerelle serveur chiffrée (HTTPS/TLS) sans inclure votre nom complet ni votre adresse e-mail. Vos échanges ne sont jamais utilisés pour entraîner des modèles publics et vous pouvez effacer votre historique IA à tout instant.'
      : 'Your questions go through our encrypted server gateway (HTTPS/TLS) without sending your full name or email address. Your conversations are never used to train public models, and you can clear your AI history anytime.';

  String get faq7Question => isFr
      ? 'Dans quelles langues l\'application et le site sont-ils disponibles ?'
      : 'Which languages are the app and website available in?';
  String get faq7Answer => isFr
      ? 'L\'application Ngenou est disponible en 8 langues (français, anglais, espagnol, allemand, arabe avec support RTL, hindi, portugais et chinois simplifié) : interface, génération IA, emplois du temps et défis. Le site officiel est disponible en français et en anglais. La langue est synchronisée avec votre compte et modifiable à tout moment.'
      : 'The Ngenou app is available in 8 languages (French, English, Spanish, German, Arabic with RTL support, Hindi, Portuguese, and Simplified Chinese): interface, AI generation, timetables, and challenges. The official website is available in French and English. Your language stays synced with your account and can be changed anytime.';

  String get faq8Question => isFr
      ? 'Comment supprimer définitivement mon compte et mes données ?'
      : 'How can I permanently delete my account and data?';
  String get faq8Answer => isFr
      ? 'Ouvrez Paramètres > « Supprimer définitivement mon compte » dans l\'application pour effacer immédiatement vos données locales et cloud. Vous pouvez aussi écrire à support@ngenou.top (demande traitée sous 48 h ouvrées).'
      : 'Open Settings > "Permanently delete my account" in the app to immediately erase your local and cloud data. You can also email support@ngenou.top (processed within 48 business hours).';

  // ---------------------------------------------------------------------------
  // Footer
  // ---------------------------------------------------------------------------
  String get footerBrandDesc => isFr
      ? 'L\'espace d\'étude tout-en-un pour élèves et étudiants : cours hors-ligne, groupes d\'entraide, planning de révision et tuteur IA.'
      : 'The all-in-one study space for students: offline courses, study groups, revision planning, and AI tutor.';
  String get footerColLegal =>
      isFr ? 'Légal & Conformité' : 'Legal & Compliance';
  String get footerColDev =>
      isFr ? 'Développeur & Support' : 'Developer & Support';
  String get footerPrivacy =>
      isFr ? 'Politique de Confidentialité' : 'Privacy Policy';
  String get footerTerms =>
      isFr ? 'Conditions d\'Utilisation (CGU)' : 'Terms of Service (ToS)';
  String get footerAccountDeletion =>
      isFr ? 'Suppression de compte' : 'Account Deletion';
  String get footerCopyright =>
      isFr ? '© 2026 Ngenou. Tous droits réservés.' : '© 2026 Ngenou. All rights reserved.';
  String get footerTagline =>
      isFr ? 'Conçu pour l\'excellence académique.' : 'Engineered for academic excellence.';
  String get footerAuthor =>
      isFr ? 'Par Yamga Mokube Franck Daniel' : 'By Yamga Mokube Franck Daniel';

  // ---------------------------------------------------------------------------
  // Nouveautes Page (/nouveautes)
  // ---------------------------------------------------------------------------
  String get changelogBadge =>
      isFr ? 'Changelog & Historique' : 'Changelog & Releases';
  String get changelogTitle =>
      isFr ? 'Toutes les nouveautés de Ngenou' : 'All Ngenou Releases & Updates';
  String get changelogSubtitle => isFr
      ? 'Découvrez au fil des mises à jour les nouvelles fonctionnalités pédagogiques et améliorations apportées à l\'application.'
      : 'Discover the latest educational features and system improvements introduced with each update.';
  String get filterAll => isFr ? 'Toutes' : 'All';
  String get filterStable => isFr ? 'Stables' : 'Stable';
  String get filterBeta => isFr ? 'Bêtas' : 'Betas';
  String get latestBadge => isFr ? 'Dernière version' : 'Latest Release';
  String get emptyReleasesTitle =>
      isFr ? 'Aucune version publiée' : 'No releases published yet';
  String get emptyReleasesDesc => isFr
      ? 'Revenez bientôt pour découvrir les prochaines mises à jour.'
      : 'Check back soon to discover upcoming updates.';
  String get releaseNotes => isFr ? 'Notes de version :' : 'Release notes:';
  String get releaseMinAndroid =>
      isFr ? 'Android 5.0 minimum (API 21)' : 'Android 5.0 minimum (API 21)';
  String get releaseApkSize => isFr ? 'Taille APK' : 'APK Size';

  // ---------------------------------------------------------------------------
  // Confidentialite Page (/confidentialite)
  // ---------------------------------------------------------------------------
  String get legalPageTitle => isFr
      ? 'Politique de confidentialité et CGU'
      : 'Privacy Policy & Terms of Service';
  String get legalPageSubtitle => isFr
      ? 'Dernière mise à jour : 29 décembre 2026 · Ngenou v2.0.0 (Android, Windows, Linux & Web).'
      : 'Last updated: December 29, 2026 · Ngenou v2.0.0 (Android, Windows, Linux & Web).';
  String get legalSideSummary => isFr ? 'Sommaire' : 'Summary';
  String get legalSection1Nav =>
      isFr ? '1. Politique de confidentialité' : '1. Privacy Policy';
  String get legalSection2Nav =>
      isFr ? '2. Collecte & Usage des données' : '2. Data Collection & Usage';
  String get legalSection3Nav =>
      isFr ? '3. Stockage local & Sécurité' : '3. Local Storage & Security';
  String get legalSection4Nav =>
      isFr ? '4. Suppression & Droits utilisateur' : '4. Deletion & User Rights';
  String get legalSection5Nav =>
      isFr ? '5. Conditions d\'utilisation' : '5. Terms of Service';

  String get legalContactUs =>
      isFr ? 'Une question sur vos données ?' : 'A question about your data?';
  String get legalWriteToSupport =>
      isFr ? 'Écrire au délégué à la protection des données :' : 'Contact data protection support:';
}

final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(appLanguageProvider);
  return AppStrings(lang);
});
