/// Product Entity
/// Domain model for product data
library;

class Product {
  final int id;
  final String name;
  final String barcode;
  final int? categoryId;
  final String? categoryName;
  final int stock;
  final double price;
  final String? description;
  final int minStockLevel;
  final bool isLowStock;
  final double stockValue;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.name,
    required this.barcode,
    this.categoryId,
    this.categoryName,
    required this.stock,
    required this.price,
    this.description,
    required this.minStockLevel,
    required this.isLowStock,
    required this.stockValue,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      barcode: json['barcode'] as String,
      categoryId: json['category'] as int?,
      categoryName: json['category_name'] as String?,
      stock: json['stock'] as int? ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      description: json['description'] as String?,
      minStockLevel: json['min_stock_level'] as int? ?? 10,
      isLowStock: json['is_low_stock'] as bool? ?? false,
      stockValue: double.tryParse(json['stock_value']?.toString() ?? '0') ?? 0.0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'barcode': barcode,
      'category': categoryId,
      'stock': stock,
      'price': price.toString(),
      'description': description,
      'min_stock_level': minStockLevel,
    };
  }
}
