enum PriceType {
  perMeter,  // بالساعة
  perPiece,  // بالقطعة
}

class Stone {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String origin;
  final String usage;
  final String color;
  final String category;
  final double pricePerMeter;
  final PriceType priceType;
  int viewCount;
  double rating;
  String notes;

  Stone({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.origin,
    required this.usage,
    required this.color,
    required this.category,
    this.pricePerMeter = 0.0,
    this.priceType = PriceType.perMeter,
    this.viewCount = 0,
    this.rating = 0.0,
    this.notes = '',
  });

  Stone copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    String? origin,
    String? usage,
    String? color,
    String? category,
    double? pricePerMeter,
    PriceType? priceType,
    int? viewCount,
    double? rating,
    String? notes,
  }) {
    return Stone(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      origin: origin ?? this.origin,
      usage: usage ?? this.usage,
      color: color ?? this.color,
      category: category ?? this.category,
      pricePerMeter: pricePerMeter ?? this.pricePerMeter,
      priceType: priceType ?? this.priceType,
      viewCount: viewCount ?? this.viewCount,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'origin': origin,
      'usage': usage,
      'color': color,
      'category': category,
      'pricePerMeter': pricePerMeter,
      'priceType': priceType.name,
      'viewCount': viewCount,
      'rating': rating,
      'notes': notes,
    };
  }

  factory Stone.fromJson(Map<String, dynamic> json) {
    return Stone(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      origin: json['origin'],
      usage: json['usage'],
      color: json['color'],
      category: json['category'],
      pricePerMeter: (json['pricePerMeter'] ?? 0.0).toDouble(),
      priceType: json['priceType'] == 'perPiece' ? PriceType.perPiece : PriceType.perMeter,
      viewCount: (json['viewCount'] ?? 0).toInt(),
      rating: (json['rating'] ?? 0.0).toDouble(),
      notes: json['notes'] ?? '',
    );
  }
}
