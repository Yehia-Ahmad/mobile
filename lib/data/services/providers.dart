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
final websiteImagesProvider = FutureProvider<List<WebsiteImageModel>>(
  (ref) => ref.watch(apiServiceProvider).websiteImages(),
);
final adminsProvider = FutureProvider<List<AdminUser>>((ref) => ref.watch(apiServiceProvider).admins());
class CartNotifier extends Notifier<Map<String, CartEntry>> {
  @override
  Map<String, CartEntry> build() => {};

  void add(Product product) {
    final updated = <String, CartEntry>{...state};
    final current = updated[product.id];
    if (current == null) {
      updated[product.id] = CartEntry(product);
    } else {
      current.quantity++;
    }
    state = updated;
  }

  void clearCart() => state = {};
}

final cartProvider = NotifierProvider<CartNotifier, Map<String, CartEntry>>(CartNotifier.new);
