import 'dart:typed_data';

class AdvisorReview {
  final String clientName;
  final String clientAvatar;
  final double rating;
  final String comment;

  AdvisorReview({
    required this.clientName,
    required this.clientAvatar,
    required this.rating,
    required this.comment,
  });
}

class Advisor {
  final String name;
  final String role;
  final double rating;
  final int reviewCount;
  final String avatarUrl;
  final Uint8List? avatarBytes;
  final String about;
  final List<String> specialities;
  final List<AdvisorReview> reviews;
  final double price;
  final String currency;
  final String? priceDisplay;
  final int durationMinutes;
  final int yearsExperience;
  final List<AdvisorExperience> experience;
  final List<AdvisorCredential> credentials;
  final List<String> languages;

  Advisor({
    required this.name,
    required this.role,
    required this.rating,
    required this.reviewCount,
    required this.avatarUrl,
    this.avatarBytes,
    required this.about,
    required this.specialities,
    required this.reviews,
    required this.price,
    this.currency = 'USD',
    this.priceDisplay,
    required this.durationMinutes,
    this.yearsExperience = 0,
    this.experience = const [],
    this.credentials = const [],
    this.languages = const [],
  });
}

class AdvisorExperience {
  const AdvisorExperience({
    required this.position,
    required this.organization,
    required this.period,
    required this.description,
  });

  final String position;
  final String organization;
  final String period;
  final String description;
}

class AdvisorCredential {
  const AdvisorCredential({
    required this.title,
    required this.issuer,
    required this.year,
    this.fileName,
  });

  final String title;
  final String issuer;
  final String year;
  final String? fileName;
}
