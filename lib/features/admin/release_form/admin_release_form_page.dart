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
import '../widgets/admin_ui_components.dart';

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
        body: AdminAmbientBackdrop(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.cyan),
          ),
        ),
      );
    }

    final isMobile = Responsive.isMobile(context);
    final isWide = MediaQuery.sizeOf(context).width >= 1020;
    final currentVersion = _versionNameController.text.trim();

    final infoSection = _buildCardSection(
      title: 'Informations & Contenu',
      subtitle: 'Textes rédigés en français, traduits automatiquement par l\'IA',
      icon: Icons.edit_note_rounded,
      iconColor: AppColors.cyan,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cyan.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: AppColors.cyan.withValues(alpha: 0.25),
            ),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.language_rounded,
                color: AppColors.cyan,
                size: 19,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Saisissez vos textes en français : l\'IA génère automatiquement la version anglaise (FR → EN) à l\'enregistrement. Les captures d\'écran restent identiques dans les deux langues.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (isMobile) ...[
          _fieldLabel('Nom de version (version_name) *'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _versionNameController,
            decoration: const InputDecoration(hintText: 'Ex: 2.1.0'),
            validator: (val) => (val == null || val.trim().isEmpty)
                ? 'Renseignez un nom de version'
                : null,
          ),
          const SizedBox(height: 18),
          _fieldLabel('Code de build (version_code) *'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _versionCodeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Ex: 5002',
              helperText: 'Dernier existant : $_highestExistingVersionCode',
            ),
            validator: (val) =>
                int.tryParse(val ?? '') == null ? 'Entier requis' : null,
          ),
        ] else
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
                      decoration: const InputDecoration(hintText: 'Ex: 2.1.0'),
                      validator: (val) => (val == null || val.trim().isEmpty)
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
                        hintText: 'Ex: 5002',
                        helperText:
                            'Dernier existant : $_highestExistingVersionCode',
                      ),
                      validator: (val) => int.tryParse(val ?? '') == null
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
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Décrivez les nouveautés clés de cette version...',
          ),
          validator: (val) => (val == null || val.trim().isEmpty)
              ? 'Renseignez les notes de version'
              : null,
        ),
      ],
    );

    final featuresSection = _buildCardSection(
      title: 'Fonctionnalités (${_features.length})',
      subtitle: 'Glissez pour réorganiser l\'ordre d\'affichage sur /nouveautes',
      icon: Icons.auto_awesome_rounded,
      iconColor: AppColors.cyan,
      action: AdminActionButton(
        icon: Icons.add_rounded,
        label: 'Ajouter',
        tooltip: 'Ajouter une fonctionnalité',
        color: AppColors.cyan,
        onPressed: () => _openFeatureEditorDialog(),
      ),
      children: [
        if (_features.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1328),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  color: AppColors.textMuted,
                  size: 36,
                ),
                SizedBox(height: 12),
                Text(
                  'Aucune fonctionnalité ajoutée.\nCliquez sur « Ajouter » pour illustrer cette version.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.textMuted,
                    fontSize: 13,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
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
    );

    final publishSection = _buildCardSection(
      title: 'Publication & Visibilité',
      subtitle: 'Contrôlez la diffusion auprès des utilisateurs',
      icon: Icons.tune_rounded,
      iconColor: AppColors.success,
      children: [
        _buildSwitchTile(
          title: 'Publier immédiatement',
          subtitle:
              'Visible sur ngenou.top/nouveautes et proposé en mise à jour.',
          value: _isPublished,
          onChanged: (val) => setState(() => _isPublished = val),
          activeColor: AppColors.success,
          icon: Icons.public_rounded,
          iconColor: AppColors.success,
        ),
        const SizedBox(height: 12),
        _buildSwitchTile(
          title: 'Mise à jour obligatoire',
          subtitle:
              'Affiche un dialogue bloquant dans l\'application jusqu\'à mise à jour.',
          value: _forceUpdate,
          onChanged: (val) => setState(() => _forceUpdate = val),
          activeColor: AppColors.error,
          icon: Icons.warning_amber_rounded,
          iconColor: AppColors.error,
        ),
      ],
    );

    final filesSection = _buildCardSection(
      title: 'Fichiers par plateforme',
      subtitle: 'Chaque plateforme est indépendante et optionnelle',
      icon: Icons.cloud_upload_outlined,
      iconColor: AppColors.gold,
      children: [
        _buildPlatformUploadRow(
          platform: 'Android',
          brand: PlatformBrand.android,
          accentColor: const Color(0xFF3DDC84),
          extensions: ['apk'],
          urlController: _apkUrlController,
          sizeController: _apkSizeController,
          isUploading: _isUploadingApk,
          sizePlaceholder: 'Ex: 43.7 MB',
          urlPlaceholder: 'https://dl.ngenou.top/android/...',
          onUpload: () => _pickAndUpload(
            platform: 'android',
            extensions: ['apk'],
            urlController: _apkUrlController,
            setUploading: (v) => setState(() => _isUploadingApk = v),
          ),
        ),
        const SizedBox(height: 14),
        _buildPlatformUploadRow(
          platform: 'Windows',
          brand: PlatformBrand.windows,
          accentColor: const Color(0xFF0078D4),
          extensions: ['exe', 'msix', 'msi'],
          urlController: _windowsUrlController,
          sizeController: _windowsSizeController,
          isUploading: _isUploadingWindows,
          sizePlaceholder: 'Ex: 85 MB',
          urlPlaceholder: 'https://dl.ngenou.top/windows/...',
          onUpload: () => _pickAndUpload(
            platform: 'windows',
            extensions: ['exe', 'msix', 'msi'],
            urlController: _windowsUrlController,
            setUploading: (v) => setState(() => _isUploadingWindows = v),
          ),
        ),
        const SizedBox(height: 14),
        _buildPlatformUploadRow(
          platform: 'Linux',
          brand: PlatformBrand.linux,
          accentColor: const Color(0xFFE2E8F0),
          extensions: ['deb', 'AppImage', 'tar', 'gz'],
          urlController: _linuxUrlController,
          sizeController: _linuxSizeController,
          isUploading: _isUploadingLinux,
          sizePlaceholder: 'Ex: 70 MB',
          urlPlaceholder: 'https://dl.ngenou.top/linux/...',
          onUpload: () => _pickAndUpload(
            platform: 'linux',
            extensions: ['deb', 'AppImage', 'tar', 'gz'],
            urlController: _linuxUrlController,
            setUploading: (v) => setState(() => _isUploadingLinux = v),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AdminAmbientBackdrop(
        child: Column(
          children: [
            AdminTopBar(
              title: isEditing ? 'Modifier la version' : 'Nouvelle version',
              subtitle: isEditing && currentVersion.isNotEmpty
                  ? 'Édition de v$currentVersion · Traduction IA automatique'
                  : 'Création d\'une release · Traduction IA automatique',
              onBack: () => context.go('/admin'),
              backTooltip: 'Retour au tableau de bord',
              actions: [
                if (!isMobile) ...[
                  AdminActionButton(
                    icon: Icons.close_rounded,
                    label: 'Annuler',
                    tooltip: 'Annuler et revenir au tableau de bord',
                    color: AppColors.textMuted,
                    onPressed: () => context.go('/admin'),
                  ),
                  const SizedBox(width: 10),
                ],
                AdminGradientButton(
                  label: _isLoading
                      ? _loadingLabel
                      : (isEditing ? 'Mettre à jour' : 'Enregistrer'),
                  icon: Icons.save_rounded,
                  isLoading: _isLoading,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 14 : 18,
                    vertical: 9,
                  ),
                  borderRadius: 11,
                  onPressed: _isLoading ? null : _handleSave,
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  vertical: isMobile ? 22 : 34,
                ),
                child: ResponsiveContainer(
                  maxWidth: 1220,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 32,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 7,
                                child: Column(
                                  children: [
                                    infoSection,
                                    const SizedBox(height: 24),
                                    featuresSection,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  children: [
                                    publishSection,
                                    const SizedBox(height: 24),
                                    filesSection,
                                  ],
                                ),
                              ),
                            ],
                          )
                        else ...[
                          infoSection,
                          const SizedBox(height: 22),
                          publishSection,
                          const SizedBox(height: 22),
                          filesSection,
                          const SizedBox(height: 22),
                          featuresSection,
                        ],
                        const SizedBox(height: 28),

                        // Barre d'actions inférieure
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E1830),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Wrap(
                            spacing: 14,
                            runSpacing: 12,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.language_rounded,
                                    color: AppColors.cyan,
                                    size: 17,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Traduction anglaise vérifiée à la sauvegarde',
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      color: AppColors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 12,
                                runSpacing: 10,
                                children: [
                                  AdminActionButton(
                                    icon: Icons.arrow_back_rounded,
                                    label: 'Annuler',
                                    tooltip: 'Annuler',
                                    color: AppColors.textMuted,
                                    onPressed: () => context.go('/admin'),
                                  ),
                                  AdminGradientButton(
                                    label: _isLoading
                                        ? _loadingLabel
                                        : (isEditing
                                            ? 'Mettre à jour la version'
                                            : 'Enregistrer la version'),
                                    icon: Icons.save_rounded,
                                    isLoading: _isLoading,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 13,
                                    ),
                                    borderRadius: 12,
                                    onPressed: _isLoading ? null : _handleSave,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Widgets utilitaires
  // -------------------------------------------------------------------------

  /// Carte d'upload compacte pour une plateforme (URL + bouton upload + taille)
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1328),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.28),
                  ),
                ),
                child: PlatformLogo(
                  platform: brand,
                  color: accentColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                platform,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Text(
                    extensions.map((e) => '.$e').join(' / '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10,
                      color: accentColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: urlController,
                  style: const TextStyle(color: AppColors.text, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: urlPlaceholder,
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.link_rounded,
                      color: AppColors.textMuted,
                      size: 17,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AdminActionButton(
                icon: isUploading
                    ? Icons.hourglass_top_rounded
                    : Icons.upload_file_rounded,
                label: isUploading ? 'Envoi...' : 'Uploader',
                tooltip: 'Téléverser le fichier $platform',
                color: accentColor,
                onPressed: isUploading ? null : onUpload,
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: sizeController,
            style: const TextStyle(color: AppColors.text, fontSize: 13),
            decoration: InputDecoration(
              hintText: sizePlaceholder,
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12.5,
              ),
              prefixIcon: const Icon(
                Icons.straighten_rounded,
                color: AppColors.textMuted,
                size: 16,
              ),
              prefixText: 'Taille : ',
              prefixStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(ReleaseFeature feat, int index) {
    final hasEn = (feat.titleEn ?? '').trim().isNotEmpty;

    return Container(
      key: ValueKey('feat_${feat.title}_$index'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1328),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.drag_indicator_rounded,
            color: AppColors.textMuted,
            size: 20,
          ),
          const SizedBox(width: 10),
          if (feat.effectiveImageUrls.isNotEmpty) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.network(
                    feat.firstImageUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.image_not_supported_rounded,
                      size: 32,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                if (feat.effectiveImageUrls.length > 1)
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        feat.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    if (hasEn) ...[
                      const SizedBox(width: 8),
                      const AdminStatusPill(
                        label: 'EN',
                        color: AppColors.indigo,
                        icon: Icons.language_rounded,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  feat.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AdminActionButton(
            icon: Icons.edit_outlined,
            tooltip: 'Modifier',
            color: AppColors.cyan,
            onPressed: () => _openFeatureEditorDialog(feat, index),
          ),
          const SizedBox(width: 6),
          AdminActionButton(
            icon: Icons.delete_outline_rounded,
            tooltip: 'Supprimer',
            color: AppColors.error,
            onPressed: () => setState(() => _features.removeAt(index)),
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 170),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: value
            ? activeColor.withValues(alpha: 0.08)
            : const Color(0xFF0A1328),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: value
              ? activeColor.withValues(alpha: 0.38)
              : AppColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: activeColor,
          ),
        ],
      ),
    );
  }

  static Widget _fieldLabel(String text) => Text(
        text,
        style: const TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
          color: AppColors.text,
          fontSize: 13,
        ),
      );

  Widget _buildCardSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    Color iconColor = AppColors.cyan,
    String? subtitle,
    Widget? action,
  }) {
    return AdminSurfaceCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: iconColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (action != null) ...[
                const SizedBox(width: 10),
                action,
              ],
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}
