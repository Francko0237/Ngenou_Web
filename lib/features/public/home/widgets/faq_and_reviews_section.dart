import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/models/app_review.dart';
import '../../../../core/supabase/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_layout.dart';

/// Section Avis des apprenants & parents (avec note moyenne et formulaire d'envoi)
class ReviewsSection extends ConsumerStatefulWidget {
  final AppStrings strings;

  const ReviewsSection({
    super.key,
    required this.strings,
  });

  @override
  ConsumerState<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends ConsumerState<ReviewsSection> {
  bool _showAllReviews = false;

  Future<void> _openSubmitReviewDialog() async {
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => _SubmitReviewDialog(isFr: widget.strings.isFr),
    );
    if (submitted == true && mounted) {
      ref.invalidate(publicReviewsProvider);
      ref.invalidate(adminReviewsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.strings.isFr
                ? 'Merci ! Votre avis a bien été publié.'
                : 'Thank you! Your review has been published.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFr = widget.strings.isFr;
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);
    final reviewsAsync = ref.watch(publicReviewsProvider);

    return Container(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 64 : 88),
      decoration: BoxDecoration(
        color: const Color(0xFF070E20),
        border: Border(
          top: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.7)),
        ),
      ),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReviewsHeader(context, isFr, isMobile, reviewsAsync),
            const SizedBox(height: 32),
            reviewsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: CircularProgressIndicator(color: AppColors.cyan),
                ),
              ),
              error: (_, __) => _buildEmptyReviews(isFr),
              data: (reviews) {
                if (reviews.isEmpty) {
                  return _buildEmptyReviews(isFr);
                }
                final displayed =
                    _showAllReviews ? reviews : reviews.take(6).toList();
                return Column(
                  children: [
                    _buildReviewsGrid(displayed, isDesktop, isMobile, isFr),
                    if (reviews.length > 6) ...[
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _showAllReviews = !_showAllReviews),
                        icon: Icon(
                          _showAllReviews
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _showAllReviews
                              ? (isFr ? 'Voir moins d\'avis' : 'Show fewer')
                              : (isFr
                                  ? 'Voir les ${reviews.length} avis'
                                  : 'View all ${reviews.length} reviews'),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.cyan,
                          side: BorderSide(
                            color: AppColors.cyan.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsHeader(
    BuildContext context,
    bool isFr,
    bool isMobile,
    AsyncValue<List<AppReview>> reviewsAsync,
  ) {
    final reviews = reviewsAsync.value ?? [];
    final avg = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    final titleBlock = Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (reviews.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.cyan.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.cyan.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded,
                    color: AppColors.gold, size: 16),
                const SizedBox(width: 6),
                Text(
                  isFr
                      ? '${avg.toStringAsFixed(1)} / 5 · ${reviews.length} avis vérifiés'
                      : '${avg.toStringAsFixed(1)} / 5 · ${reviews.length} reviews',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          isFr
              ? 'Ce que pensent les apprenants'
              : 'What learners say about Ngenou',
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontFamily: 'Fraunces',
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isFr
              ? 'Retours réels envoyés depuis l\'application mobile, PC et notre site.'
              : 'Real feedback submitted from our mobile app, desktop app, and website.',
          textAlign: isMobile ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 15,
          ),
        ),
      ],
    );

    final ctaButton = ElevatedButton.icon(
      onPressed: _openSubmitReviewDialog,
      icon: const Icon(Icons.rate_review_outlined, size: 18),
      label: Text(isFr ? 'Donner mon avis' : 'Leave a review'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.cyan,
        foregroundColor: const Color(0xFF061024),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );

    if (isMobile) {
      return Column(
        children: [
          titleBlock,
          const SizedBox(height: 20),
          ctaButton,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 24),
        ctaButton,
      ],
    );
  }

  Widget _buildEmptyReviews(bool isFr) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.reviews_outlined, color: AppColors.cyan, size: 32),
          const SizedBox(height: 12),
          Text(
            isFr
                ? 'Soyez le premier à partager votre avis sur Ngenou !'
                : 'Be the first to share your experience with Ngenou!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isFr
                ? 'Vos retours aident les nouveaux élèves et parents à découvrir l\'application.'
                : 'Your feedback helps new students and parents discover the app.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsGrid(
    List<AppReview> reviews,
    bool isDesktop,
    bool isMobile,
    bool isFr,
  ) {
    final cols = isDesktop ? 3 : (isMobile ? 1 : 2);
    final rows = <Widget>[];

    for (var i = 0; i < reviews.length; i += cols) {
      final slice = reviews.sublist(i, (i + cols).clamp(0, reviews.length));
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + cols < reviews.length ? 16 : 0),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) const SizedBox(width: 16),
                  Expanded(
                    child: j < slice.length
                        ? _ReviewCard(review: slice[j], isFr: isFr)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Column(children: rows);
  }
}

class _ReviewCard extends StatelessWidget {
  final AppReview review;
  final bool isFr;

  const _ReviewCard({required this.review, required this.isFr});

  String _platformLabel() {
    switch (review.appPlatform) {
      case 'android':
        return 'Android';
      case 'windows':
      case 'linux':
      case 'macos':
        return 'PC';
      case 'web':
        return 'Web';
      default:
        return 'App';
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial = review.displayName.isNotEmpty
        ? review.displayName[0].toUpperCase()
        : 'N';
    final dateStr = DateFormat('dd/MM/yyyy').format(review.createdAt);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < review.rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: i < review.rating
                          ? AppColors.gold
                          : AppColors.textMuted.withValues(alpha: 0.35),
                      size: 17,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _platformLabel(),
                      style: const TextStyle(
                        color: AppColors.cyan,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '« ${review.comment} »',
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 13.8,
                  height: 1.55,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.indigo.withValues(alpha: 0.2),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppColors.indigo,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.displayName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                dateStr,
                style: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.7),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubmitReviewDialog extends ConsumerStatefulWidget {
  final bool isFr;

  const _SubmitReviewDialog({required this.isFr});

  @override
  ConsumerState<_SubmitReviewDialog> createState() =>
      _SubmitReviewDialogState();
}

class _SubmitReviewDialogState extends ConsumerState<_SubmitReviewDialog> {
  final _nameCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  int _rating = 5;
  String _category = 'general';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final comment = _commentCtrl.text.trim();
    if (comment.length < 4) {
      setState(() {
        _error = widget.isFr
            ? 'Veuillez écrire au moins 4 caractères.'
            : 'Please write at least 4 characters.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await ref.read(reviewRepositoryProvider).submitWebReview(
            authorName: _nameCtrl.text,
            rating: _rating,
            category: _category,
            comment: comment,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFr = widget.isFr;
    final categories = [
      ('general', isFr ? 'Général' : 'General'),
      ('ui_ux', isFr ? 'Interface' : 'Design'),
      ('feature', isFr ? 'Fonctionnalités' : 'Features'),
      ('performance', isFr ? 'Rapidité' : 'Performance'),
    ];

    return AlertDialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      title: Row(
        children: [
          const Icon(Icons.rate_review_rounded, color: AppColors.cyan),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isFr ? 'Donner votre avis' : 'Share your feedback',
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(false),
            icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFr ? 'Votre note' : 'Your rating',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (i) {
                  final star = i + 1;
                  final active = star <= _rating;
                  return IconButton(
                    onPressed: () => setState(() => _rating = star),
                    icon: Icon(
                      active ? Icons.star_rounded : Icons.star_border_rounded,
                      color: active ? AppColors.gold : AppColors.textMuted,
                      size: 30,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((c) {
                  final selected = _category == c.$1;
                  return ChoiceChip(
                    label: Text(c.$2),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = c.$1),
                    selectedColor: AppColors.cyan.withValues(alpha: 0.2),
                    backgroundColor: const Color(0xFF0A1226),
                    labelStyle: TextStyle(
                      color: selected ? AppColors.cyan : AppColors.textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.cyan : AppColors.cardBorder,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: AppColors.text, fontSize: 14),
                decoration: InputDecoration(
                  labelText: isFr
                      ? 'Prénom ou pseudo (optionnel)'
                      : 'Name or nickname (optional)',
                  hintText: isFr
                      ? 'Ex : Alex · Sciences / Bac'
                      : 'Ex: Sarah · High school',
                  labelStyle: const TextStyle(color: AppColors.textMuted),
                  hintStyle: TextStyle(
                    color: AppColors.textMuted.withValues(alpha: 0.5),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF070E20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _commentCtrl,
                maxLines: 4,
                maxLength: 500,
                style: const TextStyle(color: AppColors.text, fontSize: 14),
                decoration: InputDecoration(
                  labelText: isFr ? 'Votre avis' : 'Your review',
                  hintText: isFr
                      ? 'Ce que vous appréciez ou ce qui vous aide dans Ngenou...'
                      : 'What you like or what helps you in Ngenou...',
                  labelStyle: const TextStyle(color: AppColors.textMuted),
                  hintStyle: TextStyle(
                    color: AppColors.textMuted.withValues(alpha: 0.5),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF070E20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
          child: Text(
            isFr ? 'Annuler' : 'Cancel',
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.cyan,
            foregroundColor: const Color(0xFF061024),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF061024),
                  ),
                )
              : Text(isFr ? 'Publier' : 'Submit'),
        ),
      ],
    );
  }
}
