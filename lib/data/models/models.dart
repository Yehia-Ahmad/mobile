typedef Json = Map<String, dynamic>;

List<dynamic> extractList(dynamic value, [List<String> keys = const []]) {
  if (value is List) return value;
  if (value is! Map) return const [];
  for (final key in keys) {
    dynamic current = value;
    for (final part in key.split('.')) {
      current = current is Map ? current[part] : null;
    }
    if (current is List) return current;
  }
  for (final key in const [
    'data',
    'items',
    'products',
    'customers',
    'categories',
    'users',
    'sellings',
    'creditSales',
  ]) {
    final item = value[key];
    if (item is List) return item;
    if (item is Map) {
      final nested = extractList(item);
      if (nested.isNotEmpty) return nested;
    }
  }
  return const [];
}

Json extractObject(dynamic value) {
  if (value is! Map) return <String, dynamic>{};
  final map = Map<String, dynamic>.from(value);
  final data = map['data'];
  if (data is Map) return Map<String, dynamic>.from(data);
  return map;
}

class Customer {
  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.isIndebted = false,
  });
  final String id;
  final String name;
  final String phone;
  final bool isIndebted;
  factory Customer.fromJson(dynamic raw) {
    final j = Map<String, dynamic>.from(raw as Map);
    return Customer(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      phone: (j['phone'] ?? '').toString(),
      isIndebted: j['isIndebted'] == true,
    );
  }
}

class Category {
  Category({
    required this.id,
    required this.name,
    this.specifications = const [],
  });
  final String id;
  final String name;
  final List<String> specifications;
  factory Category.fromJson(dynamic raw) {
    final j = Map<String, dynamic>.from(raw as Map);
    return Category(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      specifications: extractList(j['specifications'])
          .map(
            (e) =>
                e is Map ? (e['name'] ?? e['title']).toString() : e.toString(),
          )
          .toList(),
    );
  }
}

class Product {
  Product({
    required this.id,
    required this.name,
    required this.code,
    required this.inventoryCount,
    required this.wholesalePrice,
    required this.retailPrice,
    required this.purchasePrice,
    this.categoryName = '',
  });
  final String id;
  final String name;
  final String code;
  final int inventoryCount;
  final double wholesalePrice;
  final double retailPrice;
  final double purchasePrice;
  final String categoryName;
  factory Product.fromJson(dynamic raw) {
    final j = Map<String, dynamic>.from(raw as Map);
    final category = j['category'] ?? j['categoryId'];
    return Product(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      name: (j['name'] ?? j['productName'] ?? '').toString(),
      code: (j['code'] ?? '').toString(),
      inventoryCount:
          num.tryParse(
            '${j['inventoryCount'] ?? j['quantity'] ?? 0}',
          )?.toInt() ??
          0,
      wholesalePrice:
          num.tryParse('${j['wholesalePrice'] ?? 0}')?.toDouble() ?? 0,
      retailPrice:
          num.tryParse('${j['retailPrice'] ?? j['price'] ?? 0}')?.toDouble() ??
          0,
      purchasePrice:
          num.tryParse('${j['purchasePrice'] ?? 0}')?.toDouble() ?? 0,
      categoryName: category is Map
          ? (category['name'] ?? '').toString()
          : (j['categoryName'] ?? '').toString(),
    );
  }
}

class WebsiteImageModel {
  WebsiteImageModel({
    required this.id,
    required this.title,
    required this.image,
    required this.targetType,
    required this.isActive,
  });
  final String id;
  final String title;
  final String image;
  final String targetType;
  final bool isActive;
  factory WebsiteImageModel.fromJson(dynamic raw) {
    final j = Map<String, dynamic>.from(raw as Map);
    return WebsiteImageModel(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      image: (j['imageBase64'] ?? j['image'] ?? j['imageUrl'] ?? '').toString(),
      targetType: (j['targetType'] ?? 'category').toString(),
      isActive: j['isActive'] != false,
    );
  }
}
