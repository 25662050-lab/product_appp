class Product {
  const Product({
    required this.id,
    required this.title,
    this.price,
    this.description,
    this.category,
    this.image,
    this.ratingRate,
    this.ratingCount,
  });

  final int id;
  final String title;
  final double? price;
  final String? description;
  final String? category;
  final String? image;
  final double? ratingRate;
  final int? ratingCount;

  factory Product.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'];
    final id = idValue is num ? idValue.toInt() : int.tryParse('$idValue');
    final title = json['title'];

    if (id == null || title is! String) {
      throw const FormatException(
        'Thông tin id hoặc title sản phẩm không hợp lệ.',
      );
    }

    return Product(
      id: id,
      title: title,
      price: _optionalDouble(json['price'], 'price'),
      description: _optionalString(json['description'], 'description'),
      category: _optionalString(json['category'], 'category'),
      image: _optionalString(json['image'], 'image'),
      ratingRate: _optionalDouble(json['rating_rate'], 'rating_rate'),
      ratingCount: _optionalInt(json['rating_count'], 'rating_count'),
    );
  }

  static String? _optionalString(Object? value, String field) {
    if (value == null || value is String) return value as String?;
    throw FormatException('Trường $field của sản phẩm không hợp lệ.');
  }

  static double? _optionalDouble(Object? value, String field) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException('Trường $field của sản phẩm không hợp lệ.');
  }

  static int? _optionalInt(Object? value, String field) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException('Trường $field của sản phẩm không hợp lệ.');
  }
}
