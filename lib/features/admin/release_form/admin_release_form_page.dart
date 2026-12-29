import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/app_release.dart';
import '../../../core/models/release_feature.dart';
import '../../../core/supabase/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/platform_logo.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Formulaire de création / modification d'une version Ngenou
/// Routes : /admin/releases/new et /admin/releases/:id/edit
class AdminReleaseFormPage extends ConsumerStatefulWidget {
  final String? releaseId;

  const AdminReleaseFormPage({super.key, this.releaseId});

  @override
  ConsumerState<AdminReleaseFormPage> createState() =>
      _AdminReleaseFormPageState();
}

class _AdminReleaseFormPageState extends ConsumerState<AdminReleaseFormPage> {
  final _formKey = GlobalKey<FormState>();

  // --- Champs texte ---
  final _versionNameController = TextEditingController();
  final _versionCodeController = TextEditingController();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  // --- URLs par plateforme ---
  final _apkUrlController = TextEditingController();
  final _windowsUrlController = TextEditingController();
  final _linuxUrlController = TextEditingController();

  // --- Tailles par plateforme ---
  final _apkSizeController = TextEditingController();
  final _windowsSizeController = TextEditingController();
  final _linuxSizeController = TextEditingController();

  // --- État ---
  bool _forceUpdate = false;
  bool _isPublished = false;
  bool _isLoading = false;
  bool _isInitialLoading = true;
  bool _isUploadingApk = false;
  bool _isUploadingWindows = false;
  bool _isUploadingLinux = false;
  String _loadingLabel = 'Enregistrement...';

  String? _initialTitleFr;
  String? _initialNotesFr;
  String? _existingTitleEn;
  String? _existingNotesEn;
  DateTime? _initialPublishedAt;

  int _highestExistingVersionCode = 0;
  List<ReleaseFeature> _features = [];

  bool get isEditing =>
      widget.releaseId != null && widget.releaseId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _versionNameController.dispose();
    _versionCodeController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    _apkUrlController.dispose();
    _windowsUrlController.dispose();
    _linuxUrlController.dispose();
    _apkSizeController.dispose();
    _windowsSizeController.dispose();
    _linuxSizeController.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Chargement initial
  // -------------------------------------------------------------------------

  Future<void> _loadInitialData() async {
    final repo = ref.read(releaseRepositoryProvider);

    try {
      final all = await repo.getAllReleasesAdmin();
      if (all.isNotEmpty) {
        _highestExistingVersionCode =
            all.map((r) => r.versionCode).reduce((a, b) => a > b ? a : b);
      }

      if (isEditing) {
        final release = await repo.getReleaseById(widget.releaseId!);
        if (release != null) {
          _versionNameController.text = release.versionName;
          _versionCodeController.text = release.versionCode.toString();
          _titleController.text = release.title;
          _notesController.text = release.notes;
          _initialTitleFr = release.title.trim();
          _initialNotesFr = release.notes.trim();
          _existingTitleEn = release.titleEn;
          _existingNotesEn = release.notesEn;
          _initialPublishedAt = release.publishedAt;
          _apkUrlController.text = release.apkUrl ?? '';
          _windowsUrlController.text = release.windowsUrl ?? '';
          _linuxUrlController.text = release.linuxUrl ?? '';
          _apkSizeController.text = release.apkSize ?? '';
          _windowsSizeController.text = release.windowsSize ?? '';
          _linuxSizeController.text = release.linuxSize ?? '';
          _forceUpdate = release.forceUpdate;
          _isPublished = release.isPublished;
          _features = List.from(release.features);
        }
      } else {
        final nextCode = _highestExistingVersionCode + 1;
        _versionCodeController.text = nextCode > 1 ? nextCode.toString() : '1';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des données : $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  // -------------------------------------------------------------------------
  // Upload par plateforme
  // -------------------------------------------------------------------------

  Future<void> _pickAndUpload({
    required String platform, // 'android' | 'windows' | 'linux'
    required List<String> extensions,
    required TextEditingController urlController,
    required void Function(bool) setUploading,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;

    setUploading(true);

    try {
      final repo = ref.read(releaseRepositoryProvider);
      final publicUrl = await repo.uploadBinary(
        bytes: file.bytes!,
        fileName: file.name,
        subFolder: platform,
      );
      setState(() => urlController.text = publicUrl);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Fichier $platform téléversé avec succès dans le bucket apks/$platform !'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Échec du téléversement ($platform) : $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setUploading(false);
    }
  }

  // -------------------------------------------------------------------------
  // Éditeur de fonctionnalité
  // -------------------------------------------------------------------------

  Future<void> _openFeatureEditorDialog(
      [ReleaseFeature? existing, int? index]) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    final List<String> imageUrls =
        List<String>.from(existing?.effectiveImageUrls ?? const []);
    bool isUploadingImage = false;
    int uploadingCount = 0;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final remaining = ReleaseFeature.maxImages - imageUrls.length;

          return AlertDialog(
            backgroundColor: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            title: Text(
              existing == null
                  ? 'Ajouter une fonctionnalité'
                  : 'Modifier la fonctionnalité',
              style: const TextStyle(
                  fontFamily: 'Fraunces', fontSize: 20, color: AppColors.text),
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 540,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Titre de la fonctionnalité *'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Ex: Tuteur conversationnel vocal',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel('Description détaillée *'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: bodyCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Expliquez ce qu\'apporte cette nouveauté...',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _fieldLabel(
                            'Images d\'illustration (optionnelles — max 1 Mo / image)'),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.cyan.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${imageUrls.length} / ${ReleaseFeature.maxImages}',
                            style: const TextStyle(
                              color: AppColors.cyan,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (imageUrls.isNotEmpty) ...[
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(imageUrls.length, (i) {
                          final url = imageUrls[i];
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 96,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF070E20),
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppColors.cardBorder),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: Image.network(
                                    url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.broken_image_rounded,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: -6,
                                right: -6,
                                child: InkWell(
                                  onTap: isUploadingImage
                                      ? null
                                      : () => setDialogState(
                                          () => imageUrls.removeAt(i)),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: AppColors.card, width: 1.5),
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                    ],
                    OutlinedButton.icon(
                      onPressed: (isUploadingImage || remaining <= 0)
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final result =
                                  await FilePicker.platform.pickFiles(
                                type: FileType.custom,
                                allowedExtensions: [
                                  'png',
                                  'jpg',
                                  'jpeg',
                                  'webp'
                                ],
                                allowMultiple: true,
                                withData: true,
                              );
                              if (result == null || result.files.isEmpty) {
                                return;
                              }

                              final filesToUpload = result.files
                                  .where((f) => f.bytes != null)
                                  .take(remaining)
                                  .toList();
                              if (filesToUpload.isEmpty) return;

                              if (result.files.length > remaining) {
                                messenger.showSnackBar(SnackBar(
                                  content: Text(
                                      'Maximum ${ReleaseFeature.maxImages} images par fonctionnalité. Seules les $remaining premières seront ajoutées.'),
                                  backgroundColor: AppColors.warning,
                                ));
                              }

                              setDialogState(() {
                                isUploadingImage = true;
                                uploadingCount = filesToUpload.length;
                              });

                              final repo = ref.read(releaseRepositoryProvider);
                              int uploaded = 0;
                              for (final file in filesToUpload) {
                                if (file.bytes!.lengthInBytes > 1024 * 1024) {
                                  messenger.showSnackBar(SnackBar(
                                    content: Text(
                                        '"${file.name}" dépasse 1 Mo et a été ignorée.'),
                                    backgroundColor: AppColors.error,
                                  ));
                                  continue;
                                }
                                try {
                                  final uploadedUrl = await repo.uploadMedia(
                                    bytes: file.bytes!,
                                    fileName: file.name,
                                  );
                                  setDialogState(() {
                                    imageUrls.add(uploadedUrl);
                                    uploaded++;
                                  });
                                } catch (e) {
                                  messenger.showSnackBar(SnackBar(
                                    content: Text(
                                        'Erreur upload (${file.name}) : $e'),
                                    backgroundColor: AppColors.error,
                                  ));
                                }
                              }

                              setDialogState(() {
                                isUploadingImage = false;
                                uploadingCount = 0;
                              });
                              if (uploaded > 0) {
                                messenger.showSnackBar(SnackBar(
                                  content: Text(uploaded == 1
                                      ? 'Image ajoutée avec succès !'
                                      : '$uploaded images ajoutées avec succès !'),
                                  backgroundColor: AppColors.success,
                                ));
                              }
                            },
                      icon: isUploadingImage
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_photo_alternate_outlined,
                              size: 18),
                      label: Text(
                        isUploadingImage
                            ? 'Téléversement ($uploadingCount)...'
                            : remaining <= 0
                                ? 'Limite atteinte (${ReleaseFeature.maxImages} max)'
                                : imageUrls.isEmpty
                                    ? 'Téléverser des images (max 5)'
                                    : 'Ajouter d\'autres images ($remaining restantes)',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('Annuler',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                onPressed: isUploadingImage
                    ? null
                    : () {
                        if (titleCtrl.text.trim().isEmpty ||
                            bodyCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Veuillez renseigner le titre et la description.'),
                              backgroundColor: AppColors.warning,
                            ),
                          );
                          return;
                        }
                        final newTitle = titleCtrl.text.trim();
                        final newBody = bodyCtrl.text.trim();
                        final textChanged = existing == null ||
                            newTitle != existing.title.trim() ||
                            newBody != existing.body.trim();
                        final newFeature = ReleaseFeature(
                          id: existing?.id ?? '',
                          releaseId: widget.releaseId ?? '',
                          title: newTitle,
                          body: newBody,
                          titleEn: textChanged ? null : existing.titleEn,
                          bodyEn: textChanged ? null : existing.bodyEn,
                          imageUrls: List<String>.from(imageUrls),
                          sortOrder: index ?? _features.length,
                        );
                        setState(() {
                          if (index != null) {
                            _features[index] = newFeature;
                          } else {
                            _features.add(newFeature);
                          }
                        });
                        Navigator.pop(dialogCtx);
                      },
                child: const Text('Enregistrer la fonctionnalité'),
              ),
            ],
          );
        },
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Enregistrement
  // -------------------------------------------------------------------------

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final code = int.tryParse(_versionCodeController.text.trim()) ?? 0;

    if (!isEditing && code <= _highestExistingVersionCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Le code de version ($code) doit être strictement supérieur au précédent ($_highestExistingVersionCode).'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingLabel = 'Enregistrement...';
    });

    try {
      final repo = ref.read(releaseRepositoryProvider);
      final titleFr = _titleController.text.trim();
      final notesFr = _notesController.text.trim();

      String? titleEn =
          titleFr == _initialTitleFr ? _existingTitleEn : null;
      String? notesEn =
          notesFr == _initialNotesFr ? _existingNotesEn : null;
      List<ReleaseFeature> featuresToSave = List<ReleaseFeature>.from(_features);

      final needsTranslation = !isEditing ||
          titleFr != _initialTitleFr ||
          notesFr != _initialNotesFr ||
          (_existingTitleEn == null || _existingTitleEn!.trim().isEmpty) ||
          (notesFr.isNotEmpty &&
              (_existingNotesEn == null || _existingNotesEn!.trim().isEmpty)) ||
          featuresToSave.any((f) =>
              (f.titleEn ?? '').trim().isEmpty ||
              (f.body.trim().isNotEmpty && (f.bodyEn ?? '').trim().isEmpty));

      var translationFailed = false;
      if (needsTranslation) {
        if (mounted) {
          setState(() => _loadingLabel = 'Traduction IA (EN)...');
        }
        try {
          final translated = await repo.translateReleaseToEnglish(
            title: titleFr,
            notes: notesFr,
            features: featuresToSave,
          );
          titleEn = translated.titleEn;
          notesEn = translated.notesEn;
          featuresToSave = List.generate(featuresToSave.length, (i) {
            final feat = featuresToSave[i];
            if (i < translated.features.length) {
              final trFeat = translated.features[i];
              return feat.copyWith(
                titleEn: trFeat.titleEn,
                bodyEn: trFeat.bodyEn,
              );
            }
            return feat;
          });
        } catch (e) {
          debugPrint('Traduction IA FR->EN échouée : $e');
          translationFailed = true;
        }
      }

      if (mounted) {
        setState(() => _loadingLabel = 'Enregistrement...');
      }

      final release = AppRelease(
        id: widget.releaseId ?? '',
        versionName: _versionNameController.text.trim(),
        versionCode: code,
        title: titleFr,
        notes: notesFr,
        titleEn: titleEn,
        notesEn: notesEn,
        apkUrl: _apkUrlController.text.trim().isNotEmpty
            ? _apkUrlController.text.trim()
            : null,
        windowsUrl: _windowsUrlController.text.trim().isNotEmpty
            ? _windowsUrlController.text.trim()
            : null,
        linuxUrl: _linuxUrlController.text.trim().isNotEmpty
            ? _linuxUrlController.text.trim()
            : null,
        apkSize: _apkSizeController.text.trim().isNotEmpty
            ? _apkSizeController.text.trim()
            : null,
        windowsSize: _windowsSizeController.text.trim().isNotEmpty
            ? _windowsSizeController.text.trim()
            : null,
        linuxSize: _linuxSizeController.text.trim().isNotEmpty
            ? _linuxSizeController.text.trim()
            : null,
        forceUpdate: _forceUpdate,
        isPublished: _isPublished,
        publishedAt:
            _isPublished ? (_initialPublishedAt ?? DateTime.now()) : null,
      );

      final saved = await repo.saveRelease(release);
      await repo.saveFeatures(saved.id, featuresToSave);

      ref.invalidate(adminReleasesProvider);
      ref.invalidate(publishedReleasesProvider);
      ref.invalidate(latestReleaseProvider);

      if (mounted) {
        final message = translationFailed
            ? 'Version ${saved.versionName} enregistrée, mais la traduction anglaise IA a échoué. Modifiez puis réenregistrez pour réessayer.'
            : needsTranslation
                ? 'Version ${saved.versionName} enregistrée et traduite en anglais automatiquement !'
                : isEditing
                    ? 'Version ${saved.versionName} mise à jour avec succès.'
                    : 'Nouvelle version ${saved.versionName} créée avec succès !';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor:
                translationFailed ? AppColors.warning : AppColors.success,
          ),
        );
        context.go('/admin');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'enregistrement : $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_isInitialLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.cyan),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.cyan.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isEditing
                    ? Icons.edit_note_rounded
                    : Icons.add_circle_outline_rounded,
                color: AppColors.cyan,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              isEditing ? 'Modifier la version' : 'Créer une nouvelle version',
              style: const TextStyle(
                fontFamily: 'Fraunces',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => context.go('/admin'),
          tooltip: 'Retour au tableau de bord',
        ),
        actions: [
          // Bouton Enregistrer dans l'AppBar pour accès rapide
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _handleSave,
              icon: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.background),
                    )
                  : const Icon(Icons.save_rounded, size: 18),
              label: Text(
                _isLoading
                    ? _loadingLabel
                    : (isEditing ? 'Mettre à jour' : 'Enregistrer'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyan,
                foregroundColor: AppColors.background,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.horizontalPadding(context),
          vertical: 36,
        ),
        child: ResponsiveContainer(
          maxWidth: 960,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Section 1 : Informations générales ──────────────────────
                _buildCardSection(
                  title: 'Informations de la version',
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.cyan,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.cyan.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.cyan.withValues(alpha: 0.25)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.language_rounded,
                              color: AppColors.cyan, size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Saisissez vos textes en français : l\'IA génère automatiquement la version anglaise à l\'enregistrement. Les captures d\'écran restent identiques dans les deux langues.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Nom de version (version_name) *'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _versionNameController,
                                decoration: const InputDecoration(
                                    hintText: 'Ex: 1.2.0'),
                                validator: (val) =>
                                    (val == null || val.trim().isEmpty)
                                        ? 'Renseignez un nom de version'
                                        : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Code de build (version_code) *'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _versionCodeController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: 'Ex: 12',
                                  helperText:
                                      'Dernier existant : $_highestExistingVersionCode',
                                ),
                                validator: (val) =>
                                    int.tryParse(val ?? '') == null
                                        ? 'Entier requis'
                                        : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _fieldLabel('Titre de la mise à jour *'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        hintText:
                            'Ex: Mise à jour majeure : Ngenou Assets & Mode Hors-Ligne',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Renseignez un titre pour cette mise à jour'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    _fieldLabel('Notes de version / Changelog global *'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            'Décrivez les nouveautés clés de cette version...',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Renseignez les notes de version'
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Section 2 : Fichiers par plateforme ─────────────────────
                _buildCardSection(
                  title: 'Fichiers de téléchargement par plateforme',
                  icon: Icons.cloud_upload_outlined,
                  iconColor: AppColors.gold,
                  subtitle:
                      'Chaque plateforme est indépendante. Renseignez uniquement celles disponibles.',
                  children: [
                    // Android
                    _buildPlatformUploadRow(
                      platform: 'Android',
                      brand: PlatformBrand.android,
                      accentColor: const Color(0xFF3DDC84),
                      extensions: ['apk'],
                      urlController: _apkUrlController,
                      sizeController: _apkSizeController,
                      isUploading: _isUploadingApk,
                      sizePlaceholder: 'Ex: 52 MB',
                      urlPlaceholder: 'https://example.com/Ngenou.apk',
                      onUpload: () => _pickAndUpload(
                        platform: 'android',
                        extensions: ['apk'],
                        urlController: _apkUrlController,
                        setUploading: (v) =>
                            setState(() => _isUploadingApk = v),
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildDivider(),
                    const SizedBox(height: 20),

                    // Windows
                    _buildPlatformUploadRow(
                      platform: 'Windows',
                      brand: PlatformBrand.windows,
                      accentColor: const Color(0xFF0078D4),
                      extensions: ['exe', 'msix', 'msi'],
                      urlController: _windowsUrlController,
                      sizeController: _windowsSizeController,
                      isUploading: _isUploadingWindows,
                      sizePlaceholder: 'Ex: 85 MB',
                      urlPlaceholder: 'https://example.com/NgenouSetup.exe',
                      onUpload: () => _pickAndUpload(
                        platform: 'windows',
                        extensions: ['exe', 'msix', 'msi'],
                        urlController: _windowsUrlController,
                        setUploading: (v) =>
                            setState(() => _isUploadingWindows = v),
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildDivider(),
                    const SizedBox(height: 20),

                    // Linux
                    _buildPlatformUploadRow(
                      platform: 'Linux',
                      brand: PlatformBrand.linux,
                      accentColor: const Color(0xFFE2E8F0),
                      extensions: ['deb', 'AppImage', 'tar', 'gz'],
                      urlController: _linuxUrlController,
                      sizeController: _linuxSizeController,
                      isUploading: _isUploadingLinux,
                      sizePlaceholder: 'Ex: 70 MB',
                      urlPlaceholder: 'https://example.com/Ngenou.AppImage',
                      onUpload: () => _pickAndUpload(
                        platform: 'linux',
                        extensions: ['deb', 'AppImage', 'tar', 'gz'],
                        urlController: _linuxUrlController,
                        setUploading: (v) =>
                            setState(() => _isUploadingLinux = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Section 3 : Options de publication ──────────────────────
                _buildCardSection(
                  title: 'Options de publication',
                  icon: Icons.tune_rounded,
                  iconColor: AppColors.error,
                  children: [
                    _buildSwitchTile(
                      title: 'Mise à jour obligatoire (force_update)',
                      subtitle:
                          'Si activé, l\'application mobile affichera un dialogue bloquant invitant à mettre à jour.',
                      value: _forceUpdate,
                      onChanged: (val) => setState(() => _forceUpdate = val),
                      activeColor: AppColors.error,
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppColors.error,
                    ),
                    const SizedBox(height: 4),
                    const Divider(color: AppColors.cardBorder, height: 32),
                    _buildSwitchTile(
                      title: 'Publier immédiatement (is_published)',
                      subtitle:
                          'Si désactivé, la version reste en brouillon et est invisible pour le public.',
                      value: _isPublished,
                      onChanged: (val) => setState(() => _isPublished = val),
                      activeColor: AppColors.success,
                      icon: Icons.public_rounded,
                      iconColor: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Section 4 : Fonctionnalités ──────────────────────────────
                _buildCardSection(
                  title:
                      'Fonctionnalités de cette version (${_features.length})',
                  icon: Icons.auto_awesome_rounded,
                  iconColor: AppColors.cyan,
                  action: ElevatedButton.icon(
                    onPressed: () => _openFeatureEditorDialog(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Ajouter'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.cyan.withValues(alpha: 0.15),
                      foregroundColor: AppColors.cyan,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  children: [
                    if (_features.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: const Color(0xFF070E20),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Center(
                          child: Column(
                            children: [
                              Icon(Icons.auto_awesome_outlined,
                                  color: AppColors.textMuted, size: 40),
                              SizedBox(height: 12),
                              Text(
                                'Aucune fonctionnalité ajoutée.\nCliquez sur "Ajouter" pour illustrer cette version.',
                                style: TextStyle(
                                    color: AppColors.textMuted, height: 1.5),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _features.length,
                        onReorderItem: (oldIndex, newIndex) {
                          setState(() {
                            final item = _features.removeAt(oldIndex);
                            _features.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (ctx, index) {
                          final feat = _features[index];
                          return _buildFeatureItem(feat, index);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 40),

                // ── Boutons d'action bas de page ─────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.go('/admin'),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Annuler'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                        side: const BorderSide(color: AppColors.cardBorder),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _handleSave,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.background,
                              ),
                            )
                          : const Icon(Icons.save_rounded, size: 20),
                      label: Text(
                        _isLoading
                            ? _loadingLabel
                            : (isEditing
                                ? 'Mettre à jour la version'
                                : 'Enregistrer la version'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 18),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Widgets utilitaires
  // -------------------------------------------------------------------------

  /// Ligne d'upload pour une plateforme (URL + bouton upload + champ taille)
  Widget _buildPlatformUploadRow({
    required String platform,
    required PlatformBrand brand,
    required Color accentColor,
    required List<String> extensions,
    required TextEditingController urlController,
    required TextEditingController sizeController,
    required bool isUploading,
    required String sizePlaceholder,
    required String urlPlaceholder,
    required VoidCallback onUpload,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête plateforme
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: PlatformLogo(
                platform: brand,
                color: accentColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              platform,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accentColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                extensions.map((e) => '.$e').join(' / '),
                style: TextStyle(
                  fontSize: 10,
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // URL + bouton upload
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: urlController,
                decoration: InputDecoration(
                  hintText: urlPlaceholder,
                  prefixIcon: const Icon(Icons.link_rounded,
                      color: AppColors.textMuted, size: 18),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isUploading ? null : onUpload,
                icon: isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file_rounded, size: 18),
                label: Text(isUploading ? 'Upload...' : 'Uploader'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor.withValues(alpha: 0.15),
                  foregroundColor: accentColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Champ taille
        Row(
          children: [
            const Icon(Icons.straighten_rounded,
                color: AppColors.textMuted, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                width: 200,
                child: TextField(
                  controller: sizeController,
                  decoration: InputDecoration(
                    hintText: sizePlaceholder,
                    hintStyle: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13),
                    prefixText: 'Taille :  ',
                    prefixStyle: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    isDense: true,
                  ),
                  style: const TextStyle(color: AppColors.text, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureItem(ReleaseFeature feat, int index) {
    return Container(
      key: ValueKey('feat_${feat.title}_$index'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF070E20),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.drag_indicator_rounded, color: AppColors.textMuted),
          const SizedBox(width: 10),
          if (feat.effectiveImageUrls.isNotEmpty) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    feat.firstImageUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_not_supported_rounded,
                        size: 32,
                        color: AppColors.textMuted),
                  ),
                ),
                if (feat.effectiveImageUrls.length > 1)
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.cyan,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '+${feat.effectiveImageUrls.length - 1}',
                        style: const TextStyle(
                          color: AppColors.background,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feat.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.text),
                ),
                const SizedBox(height: 4),
                Text(
                  feat.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined,
                color: AppColors.cyan, size: 20),
            onPressed: () => _openFeatureEditorDialog(feat, index),
            tooltip: 'Modifier',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppColors.error, size: 20),
            onPressed: () => setState(() => _features.removeAt(index)),
            tooltip: 'Supprimer',
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color activeColor,
    required IconData icon,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: AppColors.text)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12.5)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: activeColor,
        ),
      ],
    );
  }

  static Widget _fieldLabel(String text) => Text(
        text,
        style: const TextStyle(
            fontWeight: FontWeight.w600, color: AppColors.text, fontSize: 13.5),
      );

  static Widget _buildDivider() =>
      const Divider(color: AppColors.cardBorder, height: 1);

  Widget _buildCardSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    Color iconColor = AppColors.cyan,
    String? subtitle,
    Widget? action,
  }) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              if (action != null) action,
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }
}
