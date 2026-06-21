import 'package:dio/dio.dart';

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

  Future<List<Customer>> customers({String? search}) async => extractList(
    await get('customers', query: {'search': search}),
    const ['customers', 'data.customers', 'data'],
  ).map(Customer.fromJson).toList();
  Future<List<Category>> categories() async => extractList(
    await get('categories'),
    const ['categories', 'data.categories', 'data'],
  ).map(Category.fromJson).toList();
  Future<List<Product>> products({String? categoryId, String? search}) async =>
      extractList(
        await get(
          'products',
          query: {'categoryId': categoryId, 'search': search},
        ),
        const ['products', 'data.products', 'data'],
      ).map(Product.fromJson).toList();
  Future<List<Product>> searchProducts(String query) async => extractList(
    await get('products/search', query: {'q': query}),
    const ['products', 'data.products', 'data'],
  ).map(Product.fromJson).toList();
  Future<List<Json>> users() async => extractList(await get('users'), const [
    'users',
    'data.users',
    'data',
  ]).map((e) => Map<String, dynamic>.from(e as Map)).toList();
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
}

String apiError(Object error) {
  if (error is DioException && error.error is ApiException) {
    return error.error.toString();
  }
  if (error is DioException) return error.message ?? 'Request failed';
  return error.toString();
}
