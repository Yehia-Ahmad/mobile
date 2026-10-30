typedef Json = Map<String, dynamic>;

typedef TranslationPayload = Map<String, String>;

class SeoPayload {
  const SeoPayload({required this.ar, required this.en, this.robotsIndex = true, this.robotsFollow = true, this.includeInSitemap = true, this.sitemapPriority = 0.7, this.sitemapChangeFrequency = 'weekly'});
  final Json ar;
  final Json en;
  final bool robotsIndex;
  final bool robotsFollow;
  final bool includeInSitemap;
  final double sitemapPriority;
  final String sitemapChangeFrequency;
  Json toJson() => {'ar': ar, 'en': en, 'robotsIndex': robotsIndex, 'robotsFollow': robotsFollow, 'includeInSitemap': includeInSitemap, 'sitemapPriority': sitemapPriority, 'sitemapChangeFrequency': sitemapChangeFrequency};
}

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

class AdminUser {
  AdminUser({required this.id, required this.username, required this.email, required this.phone, required this.role});
  final String id;
  final String username;
  final String email;
  final String phone;
  final String role;
  factory AdminUser.fromJson(dynamic raw) {
    final j = Map<String, dynamic>.from(raw as Map);
    return AdminUser(id: (j['_id'] ?? j['id'] ?? '').toString(), username: (j['username'] ?? j['name'] ?? '').toString(), email: (j['email'] ?? '').toString(), phone: (j['phone'] ?? '').toString(), role: (j['role'] ?? 'user').toString());
  }
}

class ReturnLog {
  ReturnLog({required this.id, required this.type, required this.invoiceNumber, required this.customerName, required this.customerPhone, required this.returnDate, required this.amount, required this.itemsCount, this.note = ''});
  final String id;
  final String type;
  final String invoiceNumber;
  final String customerName;
  final String customerPhone;
  final String returnDate;
  final double amount;
  final int itemsCount;
  final String note;
  factory ReturnLog.fromJson(dynamic raw) {
    final j = Map<String, dynamic>.from(raw as Map);
    final items = j['items'];
    return ReturnLog(id: (j['_id'] ?? j['id'] ?? '').toString(), type: (j['returnType'] ?? 'cash').toString(), invoiceNumber: (j['invoiceNumber'] ?? j['invoiceId'] ?? '').toString(), customerName: (j['customerName'] ?? '').toString(), customerPhone: (j['customerPhone'] ?? '').toString(), returnDate: (j['returnDate'] ?? j['createdAt'] ?? '').toString(), amount: num.tryParse('${j['finalReturnedAmount'] ?? j['amount'] ?? 0}')?.toDouble() ?? 0, itemsCount: items is List ? items.length : (j['itemsCount'] as num?)?.toInt() ?? 0, note: (j['note'] ?? '').toString());
  }
}

class Category {
  Category({
    required this.id,
    required this.name,
    this.specifications = const [],
    this.image = '',
    this.slug = '',
  });
  final String id;
  final String name;
  final List<String> specifications;
  final String image;
  final String slug;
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
      image: (j['imageUrl'] ?? j['image'] ?? '').toString(),
      slug: (j['slug'] ?? j['translations']?['en']?['slug'] ?? '').toString(),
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
    this.image = '',
    this.slug = '',
    this.description = '',
    this.specifications = const <Json>[],
  });
  final String id;
  final String name;
  final String code;
  final int inventoryCount;
  final double wholesalePrice;
  final double retailPrice;
  final double purchasePrice;
  final String categoryName;
  final String image;
  final String slug;
  final String description;
  final List<Json> specifications;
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
      image: (j['imageUrl'] ?? j['image'] ?? j['publicImageUrl'] ?? '').toString(),
      slug: (j['slug'] ?? j['translations']?['en']?['slug'] ?? '').toString(),
      description: (j['description'] ?? j['shortDescription'] ?? '').toString(),
      specifications: extractList(j['specifications'])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
    );
  }
}

class CartEntry {
  CartEntry(this.product, {this.quantity = 1});
  final Product product;
  int quantity;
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
