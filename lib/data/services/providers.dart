import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../models/models.dart';
import 'api_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final apiServiceProvider = Provider<ApiService>(
  (ref) => ApiService(ref.watch(apiClientProvider)),
);
final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(apiServiceProvider).categories(),
);
final customersProvider = FutureProvider.family<List<Customer>, String>(
  (ref, search) => ref.watch(apiServiceProvider).customers(search: search),
);
final usersProvider = FutureProvider<List<Json>>(
  (ref) => ref.watch(apiServiceProvider).users(),
);
final websiteImagesProvider = FutureProvider<List<WebsiteImageModel>>(
  (ref) => ref.watch(apiServiceProvider).websiteImages(),
);
