import 'package:uuid/uuid.dart';

class Supplier {
  final String id;
  final String name;
  final String description;
  final String phone;
  final String email;
  final String address;
  final String mapUrl;
  final String website;
  final String imageUrl;
  final List<String> stoneTypes;
  final double rating;
  final bool isFeatured;

  Supplier({
    String? id,
    required this.name,
    this.description = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.mapUrl = '',
    this.website = '',
    this.imageUrl = '',
    this.stoneTypes = const [],
    this.rating = 0.0,
    this.isFeatured = false,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'phone': phone,
      'email': email,
      'address': address,
      'mapUrl': mapUrl,
      'website': website,
      'imageUrl': imageUrl,
      'stoneTypes': stoneTypes,
      'rating': rating,
      'isFeatured': isFeatured,
    };
  }

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      mapUrl: json['mapUrl'] ?? '',
      website: json['website'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      stoneTypes: List<String>.from(json['stoneTypes'] ?? []),
      rating: (json['rating'] ?? 0.0).toDouble(),
      isFeatured: json['isFeatured'] ?? false,
    );
  }

  Supplier copyWith({
    String? name,
    String? description,
    String? phone,
    String? email,
    String? address,
    String? mapUrl,
    String? website,
    String? imageUrl,
    List<String>? stoneTypes,
    double? rating,
    bool? isFeatured,
  }) {
    return Supplier(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      mapUrl: mapUrl ?? this.mapUrl,
      website: website ?? this.website,
      imageUrl: imageUrl ?? this.imageUrl,
      stoneTypes: stoneTypes ?? this.stoneTypes,
      rating: rating ?? this.rating,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }
}

// Data managed by SuppliersProvider now

