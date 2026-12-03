import 'package:flutter/material.dart';

import '../../reviews/data/review_demo_store.dart';
import '../widgets/advisor_ui_components.dart';

enum _ReviewFilter { all, withComment, withoutComment }

class AdvisorReviewsScreen extends StatefulWidget {
  const AdvisorReviewsScreen({
    super.key,
    this.advisorName = 'Daniel Espitia',
  });

  final String advisorName;

  @override
  State<AdvisorReviewsScreen> createState() => _AdvisorReviewsScreenState();
}

class _AdvisorReviewsScreenState extends State<AdvisorReviewsScreen> {
  _ReviewFilter _filter = _ReviewFilter.all;
  String _sort = 'Más recientes';

  List<AdvisorReviewEntry> get _reviews =>
      ReviewDemoStore.reviewsFor(widget.advisorName);

  List<AdvisorReviewEntry> get _visibleReviews {
    final reviews = _reviews.where((review) {
      return switch (_filter) {
        _ReviewFilter.all => true,
        _ReviewFilter.withComment => review.comment.trim().isNotEmpty,
        _ReviewFilter.withoutComment => review.comment.trim().isEmpty,
      };
    }).toList();
    reviews.sort((a, b) {
      if (_sort == 'Mejor valoradas') return b.rating.compareTo(a.rating);
      if (_sort == 'Menos recientes') {
        return a.submittedAt.compareTo(b.submittedAt);
      }
      return b.submittedAt.compareTo(a.submittedAt);
    });
    return reviews;
  }

  Future<void> _reportReview(AdvisorReviewEntry review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reportar reseña'),
        content: const Text(
          'La reseña se enviará a revisión. Seguirá visible mientras se evalúa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AdvisorColors.accent,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enviar reporte'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => ReviewDemoStore.report(review.id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reseña reportada para revisión.')),
    );
  }

  Future<void> _chooseSort() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AdvisorColors.canvas,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ordenar reseñas',
                style: TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final option in const [
                'Más recientes',
                'Menos recientes',
                'Mejor valoradas',
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option),
                  trailing: _sort == option
                      ? const Icon(Icons.check_rounded, color: AdvisorColors.accent)
                      : null,
                  onTap: () => Navigator.pop(context, option),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && mounted) setState(() => _sort = selected);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AdvisorColors.canvas,
    body: SafeArea(
      child: Column(
        children: [
          _ReviewsHeader(onBack: () => Navigator.maybePop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              children: [
                _RatingSummaryCard(
                  summary: ReviewDemoStore.summaryFor(widget.advisorName),
                ),
                const SizedBox(height: 17),
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _ReviewFilterChip(
                              label: 'Todas',
                              selected: _filter == _ReviewFilter.all,
                              onTap: () => setState(() => _filter = _ReviewFilter.all),
                            ),
                            const SizedBox(width: 7),
                            _ReviewFilterChip(
                              label: 'Con comentario',
                              selected: _filter == _ReviewFilter.withComment,
                              onTap: () => setState(() => _filter = _ReviewFilter.withComment),
                            ),
                            const SizedBox(width: 7),
                            _ReviewFilterChip(
                              label: 'Sin comentario',
                              selected: _filter == _ReviewFilter.withoutComment,
                              onTap: () => setState(() => _filter = _ReviewFilter.withoutComment),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _chooseSort,
                    icon: const Icon(Icons.swap_vert_rounded, size: 17),
                    label: Text(_sort),
                    style: TextButton.styleFrom(
                      foregroundColor: AdvisorColors.secondary,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                ),
                if (_visibleReviews.isEmpty)
                  const _ReviewsEmptyState()
                else
                  ..._visibleReviews.map(
                    (review) => Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: _ReviewCard(
                        review: review,
                        onReport: () => _reportReview(review),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: AdvisorBottomNavigation(
      currentIndex: 3,
      onTap: (index) {
        switch (index) {
          case 0:
            Navigator.pushReplacementNamed(context, '/advisor/home');
            break;
          case 1:
            Navigator.pushReplacementNamed(context, '/advisor/agenda');
            break;
          case 2:
            Navigator.pushNamed(context, '/advisor/clients');
            break;
          case 3:
            Navigator.pushReplacementNamed(context, '/advisor/account');
            break;
          case 4:
            Navigator.pushNamed(context, '/advisor/chats');
            break;
        }
      },
    ),
  );
}

class _ReviewsHeader extends StatelessWidget {
  const _ReviewsHeader({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: Row(
      children: [
        IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        const Expanded(
          child: Text(
            'Reseñas recibidas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AdvisorColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    ),
  );
}

class _RatingSummaryCard extends StatelessWidget {
  const _RatingSummaryCard({required this.summary});

  final AdvisorReviewSummary summary;

  List<(int, int, double)> get _distribution => [
    for (final rating in [5, 4, 3, 2, 1])
      (
        rating,
        summary.countFor(rating),
        summary.totalReviews == 0
            ? 0.0
            : summary.countFor(rating) / summary.totalReviews,
      ),
  ];

  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 17),
    child: Row(
      children: [
        SizedBox(
          width: 104,
          child: Column(
            children: [
              const Text(
                summary.totalReviews == 0
                    ? '—'
                    : summary.averageRating.toStringAsFixed(1).replaceAll('.', ','),
                style: TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              const SizedBox(height: 5),
              _StarRow(
                rating: summary.averageRating.round().clamp(0, 5).toInt(),
                size: 16,
              ),
              const SizedBox(height: 6),
              Text(
                '${summary.totalReviews} reseñas',
                style: const TextStyle(
                  color: AdvisorColors.secondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(width: 1, height: 116, color: AdvisorColors.border),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            children: _distribution
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 12,
                          child: Text(
                            '${item.$1}',
                            style: const TextStyle(
                              color: AdvisorColors.ink,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.star_rounded, color: AdvisorColors.accent, size: 14),
                        const SizedBox(width: 5),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: item.$3,
                              minHeight: 6,
                              color: AdvisorColors.accent,
                              backgroundColor: AdvisorColors.accentSoft,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 28,
                          child: Text(
                            '${item.$2}',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              color: AdvisorColors.secondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    ),
  );
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating, this.size = 15});
  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(
      5,
      (index) => Icon(
        index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
        color: AdvisorColors.accent,
        size: size,
      ),
    ),
  );
}

class _ReviewFilterChip extends StatelessWidget {
  const _ReviewFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    showCheckmark: false,
    selectedColor: AdvisorColors.accent,
    backgroundColor: Colors.white,
    side: BorderSide(
      color: selected ? AdvisorColors.accent : AdvisorColors.border,
    ),
    labelStyle: TextStyle(
      color: selected ? Colors.white : AdvisorColors.ink,
      fontSize: 11,
      fontWeight: FontWeight.w600,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.onReport});

  final AdvisorReviewEntry review;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(
    padding: const EdgeInsets.fromLTRB(13, 13, 6, 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdvisorAvatar(name: review.clientName, radius: 23),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.clientName,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _reviewDate(review.submittedAt),
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Opciones de reseña',
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              onSelected: (value) {
                if (value == 'report') onReport();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  enabled: !review.reported,
                  value: 'report',
                  child: Text(review.reported ? 'Reporte enviado' : 'Reportar reseña'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 9,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _StarRow(rating: review.rating),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AdvisorColors.successSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, color: AdvisorColors.success, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Sesión verificada',
                    style: TextStyle(
                      color: AdvisorColors.success,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (review.reported)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0D7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'En revisión',
                  style: TextStyle(
                    color: Color(0xFF9B5B12),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          review.comment.trim().isEmpty
              ? 'Sin comentario escrito.'
              : review.comment,
          style: TextStyle(
            color: review.comment.trim().isEmpty
                ? AdvisorColors.secondary
                : AdvisorColors.ink,
            fontSize: 13,
            height: 1.4,
            fontStyle: review.comment.trim().isEmpty
                ? FontStyle.italic
                : FontStyle.normal,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          review.sessionTitle,
          style: const TextStyle(color: AdvisorColors.secondary, fontSize: 10),
        ),
      ],
    ),
  );
}

class _ReviewsEmptyState extends StatelessWidget {
  const _ReviewsEmptyState();

  @override
  Widget build(BuildContext context) => AdvisorSurfaceCard(
    padding: const EdgeInsets.all(22),
    child: const Column(
      children: [
        Icon(Icons.rate_review_outlined, color: AdvisorColors.accent, size: 34),
        SizedBox(height: 9),
        Text(
          'No hay reseñas con este filtro.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AdvisorColors.ink, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 4),
        Text(
          'Las nuevas reseñas de tus clientes aparecerán aquí.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
        ),
      ],
    ),
  );
}

String _reviewDate(DateTime date) {
  const months = [
    '', 'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  return '${date.day} ${months[date.month]} ${date.year}';
}
