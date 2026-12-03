class AdvisorReviewEntry {
  AdvisorReviewEntry({
    required this.id,
    required this.sessionId,
    required this.advisorName,
    required this.advisorProfession,
    required this.clientName,
    required this.clientAvatar,
    required this.sessionTitle,
    required this.submittedAt,
    required this.rating,
    required this.comment,
    this.reported = false,
  });

  final String id;
  final String sessionId;
  final String advisorName;
  final String advisorProfession;
  final String clientName;
  final String clientAvatar;
  final String sessionTitle;
  final DateTime submittedAt;
  final int rating;
  final String comment;
  bool reported;
}

class AdvisorReviewSummary {
  const AdvisorReviewSummary({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingCounts,
  });

  final double averageRating;
  final int totalReviews;
  // Index by star value, with index 0 intentionally unused.
  final List<int> ratingCounts;

  int countFor(int rating) => ratingCounts[rating];
}

class ReviewDemoStore {
  ReviewDemoStore._();

  static const _defaultClientAvatar =
      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100';

  static final List<AdvisorReviewEntry> _reviews = [
    AdvisorReviewEntry(
      id: 'daniel_review_1',
      sessionId: 'daniel_demo_session_1',
      advisorName: 'Daniel Espitia',
      advisorProfession: 'Coaching personal',
      clientName: 'María Ríos',
      clientAvatar: _defaultClientAvatar,
      sessionTitle: 'Coaching personal · Sesión completada',
      submittedAt: DateTime(2026, 11, 20),
      rating: 5,
      comment:
          'Me ayudó a ordenar mis ideas y salir con pasos concretos para avanzar.',
    ),
    AdvisorReviewEntry(
      id: 'daniel_review_2',
      sessionId: 'daniel_demo_session_2',
      advisorName: 'Daniel Espitia',
      advisorProfession: 'Coaching personal',
      clientName: 'Sofía Torres',
      clientAvatar: _defaultClientAvatar,
      sessionTitle: 'Coaching personal · Sesión completada',
      submittedAt: DateTime(2026, 11, 18),
      rating: 4,
      comment: 'La sesión fue clara y práctica. Me llevo buenas herramientas.',
    ),
    AdvisorReviewEntry(
      id: 'daniel_review_3',
      sessionId: 'daniel_demo_session_3',
      advisorName: 'Daniel Espitia',
      advisorProfession: 'Coaching personal',
      clientName: 'Carlos Méndez',
      clientAvatar: _defaultClientAvatar,
      sessionTitle: 'Coaching personal · Sesión completada',
      submittedAt: DateTime(2026, 11, 15),
      rating: 5,
      comment:
          'Aterrizamos la estrategia y ahora tengo claro qué probar primero.',
    ),
    AdvisorReviewEntry(
      id: 'daniel_review_4',
      sessionId: 'daniel_demo_session_4',
      advisorName: 'Daniel Espitia',
      advisorProfession: 'Coaching personal',
      clientName: 'Ana Martínez',
      clientAvatar: _defaultClientAvatar,
      sessionTitle: 'Coaching personal · Sesión completada',
      submittedAt: DateTime(2026, 11, 12),
      rating: 3,
      comment: '',
    ),
  ];

  static final Map<String, double> _ratingSums = {
    'daniel espitia': 114,
    'carla ruiz': 628,
  };
  static final Map<String, List<int>> _ratingCounts = {
    'daniel espitia': [0, 0, 0, 1, 4, 19],
    'carla ruiz': [0, 0, 0, 1, 10, 117],
  };

  static String _key(String advisorName) => advisorName.trim().toLowerCase();

  static List<AdvisorReviewEntry> reviewsFor(String advisorName) {
    final key = _key(advisorName);
    final reviews = _reviews
        .where((review) => _key(review.advisorName) == key)
        .toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return reviews;
  }

  static AdvisorReviewSummary summaryFor(
    String advisorName, {
    double fallbackAverage = 0,
    int fallbackCount = 0,
  }) {
    final key = _key(advisorName);
    if (!_ratingCounts.containsKey(key) && fallbackCount > 0) {
      final counts = List<int>.filled(6, 0);
      final fallbackBucket = fallbackAverage.round().clamp(1, 5).toInt();
      counts[fallbackBucket] = fallbackCount;
      _ratingCounts[key] = counts;
      _ratingSums[key] = fallbackAverage * fallbackCount;
    }
    final counts = List<int>.of(
      _ratingCounts[key] ?? List<int>.filled(6, 0),
    );
    final count = counts.skip(1).fold<int>(0, (sum, value) => sum + value);
    final sum = _ratingSums[key] ?? fallbackAverage * fallbackCount;
    final total = count == 0 ? fallbackCount : count;
    return AdvisorReviewSummary(
      averageRating: total == 0 ? 0 : sum / total,
      totalReviews: total,
      ratingCounts: counts,
    );
  }

  static void save(AdvisorReviewEntry review) {
    final existingIndex = _reviews.indexWhere(
      (item) => item.sessionId == review.sessionId,
    );
    if (existingIndex >= 0) {
      final previous = _reviews[existingIndex];
      _adjustSummary(previous.advisorName, previous.rating, -1);
      review.reported = previous.reported;
      _reviews[existingIndex] = review;
    } else {
      _reviews.add(review);
    }
    _adjustSummary(review.advisorName, review.rating, 1);
  }

  static void report(String reviewId) {
    final index = _reviews.indexWhere((review) => review.id == reviewId);
    if (index >= 0) _reviews[index].reported = true;
  }

  static void _adjustSummary(String advisorName, int rating, int delta) {
    final key = _key(advisorName);
    final counts = _ratingCounts.putIfAbsent(key, () => List<int>.filled(6, 0));
    counts[rating] += delta;
    _ratingSums.update(
      key,
      (sum) => sum + rating * delta,
      ifAbsent: () => (rating * delta).toDouble(),
    );
  }
}
