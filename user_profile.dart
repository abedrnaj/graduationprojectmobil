class UserProfile {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final DateTime? createdAt;
  final String role; // 'buyer' or 'seller'

  UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    this.photoUrl,
    this.createdAt,
    required this.role,
  });

  UserProfile copyWith({
    String? name,
    String? photoUrl,
    String? role,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'],
      email: json['email'],
      name: json['name'],
      photoUrl: json['photoUrl'],
      role: json['role'] ?? 'buyer',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }
}

