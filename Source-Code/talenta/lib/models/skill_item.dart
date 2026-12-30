import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

enum SkillSortOrder {
  newest('Newest'),
  rating('Top Rated'),
  alphabetical('A-Z');

  const SkillSortOrder(this.label);
  final String label;
}

class SkillItem {
  const SkillItem({
    required this.id,
    required this.title,
    required this.mentorName,
    required this.category,
    required this.rating,
    this.ownerId = '',
    this.description = '',
    this.createdAt,
  });

  final String id;
  final String title;
  final String mentorName;
  final String category;
  final double rating;
  final String ownerId;
  final String description;
  final DateTime? createdAt;

  SkillItem copyWith({
    String? id,
    String? title,
    String? mentorName,
    String? category,
    double? rating,
    String? ownerId,
    String? description,
    DateTime? createdAt,
  }) {
    return SkillItem(
      id: id ?? this.id,
      title: title ?? this.title,
      mentorName: mentorName ?? this.mentorName,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      ownerId: ownerId ?? this.ownerId,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'mentorName': mentorName,
      'category': category,
      'rating': rating,
      'ownerId': ownerId,
      'description': description,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  factory SkillItem.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawRating = map['rating'];
    final double parsedRating = rawRating is num ? rawRating.toDouble() : 4.8;
    final dynamic rawCreatedAt = map['createdAt'];
    final DateTime? parsedCreatedAt =
        rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null;

    return SkillItem(
      id: id,
      title: (map['title'] as String?) ?? 'Untitled Skill',
      mentorName: (map['mentorName'] as String?) ??
          (map['mentor'] as String?) ??
          'Talenta Mentor',
      category: (map['category'] as String?) ?? 'Technology',
      rating: parsedRating.clamp(0.0, 5.0),
      ownerId: (map['ownerId'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      createdAt: parsedCreatedAt,
    );
  }

  bool matchesFilter({
    required String query,
    required String selectedCategory,
  }) {
    final bool matchesCategory = selectedCategory == 'All' ||
        category.toLowerCase() == selectedCategory.toLowerCase();
    if (!matchesCategory) return false;

    final String normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return true;

    final List<String> tokens = normalizedQuery
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();

    final String searchable =
        '${title.toLowerCase()} ${category.toLowerCase()} ${mentorName.toLowerCase()}';

    return tokens.every(searchable.contains);
  }

  static List<SkillItem> sortSkills(
    List<SkillItem> skills,
    SkillSortOrder order,
  ) {
    final List<SkillItem> sorted = List<SkillItem>.from(skills);
    switch (order) {
      case SkillSortOrder.newest:
        sorted.sort((a, b) {
          final DateTime aTime =
              a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final DateTime bTime =
              b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final int cmp = bTime.compareTo(aTime);
          return cmp != 0
              ? cmp
              : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
      case SkillSortOrder.rating:
        sorted.sort((a, b) {
          final int cmp = b.rating.compareTo(a.rating);
          return cmp != 0
              ? cmp
              : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
      case SkillSortOrder.alphabetical:
        sorted.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }
    return sorted;
  }

  static IconData iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'technology':
        return Icons.memory_rounded;
      case 'art':
        return Icons.palette_outlined;
      case 'music':
        return Icons.music_note_rounded;
      case 'language':
        return Icons.translate_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      case 'business':
        return Icons.business_center_outlined;
      default:
        return Icons.auto_awesome;
    }
  }
}
