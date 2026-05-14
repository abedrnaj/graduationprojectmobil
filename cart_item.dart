import 'package:uuid/uuid.dart';
import 'stone.dart';

class CartItem {
  final String id;
  final String stoneId;
  final Stone stone; // Snapshot at add time
  final int quantity;
  final double priceAtAdd; // Freeze price
  final String notes;

  CartItem({
    String? id,
    required this.stoneId,
    required this.stone,
    this.quantity = 1,
    required this.priceAtAdd,
    this.notes = '',
  }) : id = id ?? const Uuid().v4();

  double get totalCost => priceAtAdd * quantity;

  CartItem copyWith({
    int? quantity,
    String? notes,
  }) {
    return CartItem(
      id: id,
      stoneId: stoneId,
      stone: stone,
      quantity: quantity ?? this.quantity,
      priceAtAdd: priceAtAdd,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stoneId': stoneId,
      'stone': stone.toJson(),
      'quantity': quantity,
      'priceAtAdd': priceAtAdd,
      'notes': notes,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'],
      stoneId: json['stoneId'],
      stone: Stone.fromJson(json['stone']),
      quantity: (json['quantity'] ?? 1).toInt(),
      priceAtAdd: (json['priceAtAdd'] ?? 0.0).toDouble(),
      notes: json['notes'] ?? '',
    );
  }
}

