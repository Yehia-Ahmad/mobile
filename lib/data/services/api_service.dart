import 'package:dio/dio.dart';

import '../../core/config/environment.dart';
import '../../core/network/api_client.dart';
import '../models/models.dart';

class ApiService {
  ApiService(this.client);
  final ApiClient client;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async =>
      (await client.dio.get(path, queryParameters: _clean(query))).data;
  Future<dynamic> post(String path, Object? data) async =>
      (await client.dio.post(path, data: data)).data;
  Future<dynamic> put(String path, Object? data) async =>
      (await client.dio.put(path, data: data)).data;
  Future<dynamic> patch(String path, Object? data) async =>
      (await client.dio.patch(path, data: data)).data;
  Future<void> delete(String path, {Object? data}) async =>
      client.dio.delete(path, data: data);

  Options get _notificationsOptions => Options(
    headers: {'X-Notifications-Key': Environment.notificationsApiKey},
  );
  Future<void> registerNotificationDevice(String token) async =>
      client.dio.post(
        'notifications/devices',
        data: {'token': token, 'platform': 'android'},
        options: _notificationsOptions,
      );
  Future<void> unregisterNotificationDevice(String token) async =>
      client.dio.delete(
        'notifications/devices/${Uri.encodeComponent(token)}',
        options: _notificationsOptions,
      );

  Future<List<Customer>> customers({String? search}) async => extractList(
    await get('customers', query: {'search': search}),
    const ['customers', 'data.customers', 'data'],
  ).map(Customer.fromJson).toList();
  Future<List<AdminUser>> admins() async => extractList(await get('users'), const ['users', 'data.users', 'data']).map(AdminUser.fromJson).toList();
  Future<List<ReturnLog>> returns({String? type, int page = 1, int limit = 10}) async => extractList(await get('returns', query: {'returnType': type, 'page': page, 'limit': limit}), const ['data', 'returns', 'items', 'data.returns']).map(ReturnLog.fromJson).toList();

  Future<Json> storefrontSettings() async => extractObject(await get('ecommerce-settings/storefront'));
  Future<List<Json>> governmentShippingFees() async => extractList(
    await get('ecommerce-settings/shipping/governments'),
    const ['governmentFees', 'shippingFees', 'data.governmentFees', 'data'],
  ).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<List<Json>> activeStorefrontCategories() async => extractList(
    await get('ecommerce-settings/categories/active'),
    const ['categories', 'data.categories', 'data'],
  ).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<List<Json>> homePageCategories() async => extractList(
    await get('ecommerce-settings/home-page/categories'),
    const ['categories', 'data.categories', 'data'],
  ).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<List<Json>> categoryFilters(String categoryId) async => extractList(
    await get('ecommerce-settings/categories/$categoryId/filters'),
    const ['filters', 'specifications', 'data.filters', 'data'],
  ).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<PagedProducts> storefrontProducts({required String categoryId, int page = 1, int limit = 10, String? sort, Map<String, String> filters = const {}}) async {
    final specifications = filters.keys.toList();
    final values = filters.values.toList();
    final response = await get('ecommerce-settings/categories/active/$categoryId/products', query: {
      'page': page, 'limit': limit, 'sort': sort,
      'specification': specifications, 'value': values,
    });
    return _pagedProductsFrom(response, page);
  }
  Future<Product> storefrontProduct({required String categoryId, required String productId}) async => Product.fromJson(extractObject(await get('ecommerce-settings/categories/active/$categoryId/products/$productId')));
  Future<List<Product>> localizedProductSearch(String query, {String language = 'en', int page = 1, int limit = 10}) async => extractList(
    await get('public/$language/products/search', query: {'q': query, 'page': page, 'limit': limit}),
    const ['products', 'data.products', 'data'],
  ).map(Product.fromJson).toList();
  Future<Json> localizedCategoryBySlug(String slug, {String language = 'en'}) async => extractObject(await get('public/$language/categories/${Uri.encodeComponent(slug)}'));
  Future<Json> localizedProductBySlug(String slug, {String language = 'en'}) async => extractObject(await get('public/$language/products/${Uri.encodeComponent(slug)}'));
  Future<Json> resolveCategoryAlias(String slug, {String language = 'en'}) async => extractObject(await get('public/$language/slug-aliases/category/${Uri.encodeComponent(slug)}'));
  Future<Json> resolveProductAlias(String slug, {String language = 'en'}) async => extractObject(await get('public/$language/slug-aliases/product/${Uri.encodeComponent(slug)}'));
  Future<List<Json>> activeWebsiteImagesWithProducts() async => extractList(
    await get('website-images/active-with-products'),
    const ['websiteImages', 'images', 'data.websiteImages', 'data.images', 'data'],
  ).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<Json> checkoutCart(Json payload) async => extractObject(await post('cart/checkout', payload));
  Future<Json> createCategory(Json payload) async => extractObject(await post('categories', payload));
  Future<Json> updateCategory(String id, Json payload) async => extractObject(await put('categories/$id', payload));
  Future<Json> createProduct(Json payload) async => extractObject(await post('products', payload));
  Future<Json> updateProduct(String id, Json payload) async => extractObject(await put('products/$id', payload));
  Future<bool> isSlugAvailable({required String entityType, required String language, required String slug, String? excludeId}) async {
    final response = await get('seo/slug-availability', query: {'entityType': entityType, 'language': language, 'slug': slug, 'excludeId': excludeId});
    final body = extractObject(response);
    return body['available'] != false;
  }
  String publicImageUrl(String type, String id) => '${client.dio.options.baseUrl}public/images/$type/$id';
  Future<List<Category>> categories() async => extractList(
    await get('categories'),
    const ['categories', 'data.categories', 'data'],
  ).map(Category.fromJson).toList();
  Future<List<Product>> products({String? categoryId, String? search}) async =>
      (await pagedProducts(categoryId: categoryId, search: search)).items;
  Future<PagedProducts> pagedProducts({
    String? categoryId,
    String? search,
    int page = 1,
    int limit = 10,
  }) async {
    final response = await get(
      'products',
      query: {
        'categoryId': categoryId,
        'search': search,
        'page': page,
        'limit': limit,
      },
    );
    final items = extractList(response, const [
      'products',
      'data.products',
      'data',
    ]).map(Product.fromJson).toList();
    final pagination = _extractPagination(response);
    return PagedProducts(
      items: items,
      page: _intValue(pagination['page'], page),
      totalPages: _intValue(pagination['totalPages'], page),
      hasNextPage: pagination['hasNextPage'] == true,
    );
  }

  Future<List<Product>> searchProducts(String query) async => extractList(
    await get('products/search', query: {'q': query}),
    const ['products', 'data.products', 'data'],
  ).map(Product.fromJson).toList();
  Future<List<Json>> sellings([Map<String, dynamic>? filters]) async =>
      extractList(await get('sellings', query: filters), const [
        'sellings',
        'data.sellings',
        'data',
      ]).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<List<Json>> creditSales([Map<String, dynamic>? filters]) async =>
      extractList(await get('credit-sales', query: filters), const [
        'creditSales',
        'data.creditSales',
        'data',
      ]).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  Future<PagedJson> websiteOrders({
    String status = 'all',
    int page = 1,
    int limit = 10,
  }) async {
    final path = status == 'all' ? 'website-orders' : 'website-orders/$status';
    final response = await get(path, query: {'page': page, 'limit': limit});
    final items = extractList(response, const [
      'websiteOrders',
      'orders',
      'data.orders',
      'data.websiteOrders',
      'data',
    ]).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final pagination = _extractPagination(response);
    return PagedJson(
      items: items,
      page: _intValue(pagination['page'], page),
      totalPages: _intValue(pagination['totalPages'], page),
      hasNextPage: pagination['hasNextPage'] == true,
    );
  }

  Future<List<WebsiteImageModel>> websiteImages() async =>
      extractList(await get('website-images'), const [
        'websiteImages',
        'data.websiteImages',
        'images',
        'data.images',
        'data',
      ]).map(WebsiteImageModel.fromJson).toList();

  Map<String, dynamic>? _clean(Map<String, dynamic>? values) {
    if (values == null) return null;
    return Map.fromEntries(
      values.entries.where(
        (e) => e.value != null && e.value.toString().isNotEmpty,
      ),
    );
  }

  Json _extractPagination(dynamic response) {
    if (response is! Map) return <String, dynamic>{};
    final direct = response['pagination'];
    if (direct is Map) return Map<String, dynamic>.from(direct);
    final data = response['data'];
    if (data is Map && data['pagination'] is Map) {
      return Map<String, dynamic>.from(data['pagination'] as Map);
    }
    return <String, dynamic>{};
  }

  int _intValue(dynamic value, int fallback) =>
      num.tryParse('$value')?.toInt() ?? fallback;

  PagedProducts _pagedProductsFrom(dynamic response, int fallbackPage) {
    final items = extractList(response, const ['products', 'data.products', 'data']).map(Product.fromJson).toList();
    final pagination = _extractPagination(response);
    return PagedProducts(items: items, page: _intValue(pagination['page'], fallbackPage), totalPages: _intValue(pagination['totalPages'], fallbackPage), hasNextPage: pagination['hasNextPage'] == true || _intValue(pagination['page'], fallbackPage) < _intValue(pagination['totalPages'], fallbackPage));
  }
}

class PagedProducts {
  const PagedProducts({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.hasNextPage,
  });

  final List<Product> items;
  final int page;
  final int totalPages;
  final bool hasNextPage;
}

class PagedJson {
  const PagedJson({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.hasNextPage,
  });

  final List<Json> items;
  final int page;
  final int totalPages;
  final bool hasNextPage;
}

String apiError(Object error) {
  if (error is DioException && error.error is ApiException) {
    return error.error.toString();
  }
  if (error is DioException) return error.message ?? 'Request failed';
  return error.toString();
}
