/// Represents a babysitter profile as stored in Firestore
/// under the `sitters` collection.
class Sitter {
  final String id;
  final String name;
  final double rate; // hourly rate in USD
  final double rating;
  final int reviewCount;
  final String experienceLabel; // e.g. "6 yrs experience"
  final List<String> tags;
  final String languages;
  final String about;
  final String photoUrl;
  final bool cprCertified;
  final bool backgroundChecked;
  final bool availableNow;
  final bool approved; // set by admin — unapproved sitters are hidden from search
  final double distanceMiles; // computed client-side from geo query, not stored

  Sitter({
    required this.id,
    required this.name,
    required this.rate,
    required this.rating,
    required this.reviewCount,
    required this.experienceLabel,
    required this.tags,
    required this.languages,
    required this.about,
    required this.photoUrl,
    required this.cprCertified,
    required this.backgroundChecked,
    required this.availableNow,
    this.approved = false,
    this.distanceMiles = 0,
  });

  factory Sitter.fromMap(String id, Map<String, dynamic> map) {
    return Sitter(
      id: id,
      name: map['name'] ?? '',
      rate: (map['rate'] ?? 0).toDouble(),
      rating: (map['rating'] ?? 0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      experienceLabel: map['experienceLabel'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      languages: map['languages'] ?? '',
      about: map['about'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      cprCertified: map['cprCertified'] ?? false,
      backgroundChecked: map['backgroundChecked'] ?? false,
      availableNow: map['availableNow'] ?? false,
      approved: map['approved'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'rate': rate,
      'rating': rating,
      'reviewCount': reviewCount,
      'experienceLabel': experienceLabel,
      'tags': tags,
      'languages': languages,
      'about': about,
      'photoUrl': photoUrl,
      'cprCertified': cprCertified,
      'backgroundChecked': backgroundChecked,
      'availableNow': availableNow,
      'approved': approved,
    };
  }
}
