import 'package:uuid/uuid.dart';
import 'stone.dart';

class Project {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;
  final List<ProjectItem> items;

  Project({
    String? id,
    required this.name,
    this.description = '',
    DateTime? createdAt,
    this.items = const [],
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  double get totalCost {
    return items.fold(0, (sum, item) => sum + item.totalCost);
  }

  Project copyWith({
    String? name,
    String? description,
    List<ProjectItem>? items,
  }) {
    return Project(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((i) => i.toJson()).toList(),
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      items: (json['items'] as List?)?.map((i) => ProjectItem.fromJson(i)).toList() ?? [],
    );
  }
}

class ProjectItem {
  final String id;
  final Stone stone;
  final double length;
  final double width;
  final double area;
  final double wastage; // Percentage (e.g., 0.1 for 10%)
  final String notes;

  ProjectItem({
    String? id,
    required this.stone,
    required this.length,
    required this.width,
    this.wastage = 0.1,
    this.notes = '',
  })  : id = id ?? const Uuid().v4(),
        area = length * width;

  double get totalAreaWithWastage {
    return area * (1 + wastage);
  }

  double get totalCost {
    return totalAreaWithWastage * stone.pricePerMeter;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stone': stone.toJson(),
      'length': length,
      'width': width,
      'wastage': wastage,
      'notes': notes,
    };
  }

  factory ProjectItem.fromJson(Map<String, dynamic> json) {
    return ProjectItem(
      id: json['id'],
      stone: Stone.fromJson(json['stone']),
      length: (json['length'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      wastage: (json['wastage'] as num).toDouble(),
      notes: json['notes'] ?? '',
    );
  }
}
