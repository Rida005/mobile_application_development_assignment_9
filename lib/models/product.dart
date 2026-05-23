/// Product — the core data model for the Product Catalog Manager.
///
/// Responsibilities:
/// - Represent a single product with [id], [name], and [price].
/// - Deserialise from crudcrud JSON via [Product.fromJson].
/// - Serialise to JSON for POST / PUT requests via [toJson].
///
/// Notes:
/// - [id] is nullable because it is assigned by crudcrud on creation.
///   When building a new product to POST, id is null.
/// - [toJson] intentionally omits the id — crudcrud manages _id itself.
///   Including _id in a POST body can cause crudcrud to reject the request.
class Product {
  /// The unique identifier assigned by crudcrud (maps to JSON key "_id").
  final String? id;

  /// The human-readable product name.
  final String name;

  /// The product price in the user's local currency.
  final double price;

  const Product({
    this.id,
    required this.name,
    required this.price,
  });

  // ── Deserialisation ────────────────────────────────────────────────────────

  /// Build a [Product] from the JSON map that crudcrud returns.
  ///
  /// crudcrud wraps its auto-generated id under the key "_id".
  /// The price field may arrive as an [int] or a [double], so we cast
  /// via [num] and call [toDouble()] to normalise it.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] as String?,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  // ── Serialisation ──────────────────────────────────────────────────────────

  /// Convert this product to a JSON map suitable for POST / PUT requests.
  ///
  /// IMPORTANT: Do NOT include the id here. crudcrud assigns "_id"
  /// automatically on POST and rejects requests that supply it.
  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price,
      };

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Creates a copy of this product with optional field overrides.
  /// Useful in the provider when replacing a product in the list.
  Product copyWith({
    String? id,
    String? name,
    double? price,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
    );
  }

  @override
  String toString() => 'Product(id: $id, name: $name, price: $price)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
