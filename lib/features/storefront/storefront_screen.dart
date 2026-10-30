import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/api_client.dart';
import '../../core/state/app_state.dart';
import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class StorefrontScreen extends ConsumerStatefulWidget {
  const StorefrontScreen({this.categoryId, this.productId, this.search, super.key});
  final String? categoryId;
  final String? productId;
  final String? search;
  @override
  ConsumerState<StorefrontScreen> createState() => _StorefrontScreenState();
}

class _StorefrontScreenState extends ConsumerState<StorefrontScreen> {
  final searchController = TextEditingController();
  String? sort;
  Map<String, String> filters = {};
  int page = 1;

  @override
  void initState() {
    super.initState();
    searchController.text = widget.search ?? '';
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(cartProvider);
    final service = ref.read(apiServiceProvider);
    if (widget.productId != null && widget.categoryId != null) {
      return _product(context, service);
    }
    if (widget.categoryId != null) return _category(context, service);
    if (widget.search != null) return _search(context, service);
    return _home(context, service);
  }

  Widget _home(BuildContext context, ApiService service) => AppShell(
    title: _label(context, 'Storefront', 'المتجر'),
    actions: [_cartButton(context)],
    child: FutureBuilder<List<dynamic>>(
      future: Future.wait([service.activeStorefrontCategories(), service.homePageCategories(), service.activeWebsiteImagesWithProducts(), service.storefrontSettings()]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return ErrorState(snapshot.error!, onRetry: () => setState(() {}));
        final activeCategories = snapshot.data![0] as List<Json>;
        final homeCategories = snapshot.data![1] as List<Json>;
        final categories = homeCategories.isEmpty ? activeCategories : homeCategories;
        final images = snapshot.data![2] as List<Json>;
        final settings = snapshot.data![3] as Json;
        return ListView(children: [
          _searchBar(context),
          if (images.isNotEmpty) SizedBox(height: 150, child: PageView.builder(itemCount: images.length, itemBuilder: (_, i) => _imageTarget(context, images[i]))),
          const SizedBox(height: 16),
          Row(children: [Expanded(child: Text(_label(context, 'Categories', 'التصنيفات'), style: Theme.of(context).textTheme.titleLarge)), Text('${settings['currencyCode'] ?? settings['currency'] ?? 'EGP'}')]),
          const SizedBox(height: 10),
          if (categories.isEmpty) EmptyState(_label(context, 'No active categories', 'لا توجد تصنيفات نشطة')) else ...categories.map((raw) {
            final category = _nested(raw, 'category');
            final id = '${category['_id'] ?? category['id'] ?? raw['categoryId'] ?? ''}';
            return Card(child: ListTile(title: Text('${category['name'] ?? raw['categoryName'] ?? ''}'), subtitle: Text(_label(context, 'Browse products', 'تصفح المنتجات')), trailing: const Icon(Icons.chevron_right), onTap: () => context.go('/storefront/category/$id')));
          }),
        ]);
      },
    ),
  );

  Widget _category(BuildContext context, ApiService service) => AppShell(
    title: _label(context, 'Products', 'المنتجات'),
    actions: [_cartButton(context)],
    child: FutureBuilder<List<dynamic>>(
      future: Future.wait([
        service.categoryFilters(widget.categoryId!),
        service.storefrontProducts(categoryId: widget.categoryId!, page: page, sort: sort, filters: filters),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return ErrorState(snapshot.error!, onRetry: () => setState(() {}));
        final productsPage = snapshot.data![1] as PagedProducts;
        final filterOptions = snapshot.data![0] as List<Json>;
        return Column(children: [
          _searchBar(context),
          DropdownButton<String?>(value: sort, hint: Text(_label(context, 'Sort', 'ترتيب')), items: [DropdownMenuItem(value: null, child: Text(_label(context, 'Default', 'افتراضي'))), const DropdownMenuItem(value: 'price_asc', child: Text('Price ascending')), const DropdownMenuItem(value: 'price_desc', child: Text('Price descending')), const DropdownMenuItem(value: 'rating_desc', child: Text('Rating'))], onChanged: (v) => setState(() { sort = v; page = 1; })),
          if (filterOptions.isNotEmpty) _filters(context, filterOptions),
          Expanded(child: productsPage.items.isEmpty ? EmptyState(_label(context, 'No products found', 'لا توجد منتجات')) : ListView.separated(itemCount: productsPage.items.length, separatorBuilder: (_, _) => const SizedBox(height: 8), itemBuilder: (_, i) => _productTile(context, productsPage.items[i]))),
          _pager(context, productsPage),
        ]);
      },
    ),
  );

  Widget _search(BuildContext context, ApiService service) => AppShell(title: _label(context, 'Search', 'البحث'), actions: [_cartButton(context)], child: FutureBuilder<List<Product>>(future: service.localizedProductSearch(widget.search!, language: _language), builder: (context, snapshot) { if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator()); if (snapshot.hasError) return ErrorState(snapshot.error!, onRetry: () => setState(() {})); final products = snapshot.data!; return Column(children: [_searchBar(context), Expanded(child: products.isEmpty ? EmptyState(_label(context, 'No products found', 'لا توجد منتجات')) : ListView.separated(itemCount: products.length, separatorBuilder: (_, _) => const SizedBox(height: 8), itemBuilder: (_, i) => _productTile(context, products[i]))) ]); }));

  Widget _product(BuildContext context, ApiService service) => AppShell(title: _label(context, 'Product details', 'تفاصيل المنتج'), actions: [_cartButton(context)], child: FutureBuilder<Product>(future: service.storefrontProduct(categoryId: widget.categoryId!, productId: widget.productId!), builder: (context, snapshot) { if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator()); if (snapshot.hasError) return ErrorState(snapshot.error!, onRetry: () => setState(() {})); final product = snapshot.data!; return ListView(children: [_productTile(context, product, expanded: true), if (product.description.isNotEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(product.description)), ...product.specifications.map((s) => ListTile(title: Text('${s['name'] ?? ''}'), subtitle: Text('${s['value'] ?? ''}')))]); }));

  Widget _productTile(BuildContext context, Product product, {bool expanded = false}) => Card(child: ListTile(leading: _image(product.image, product.id), title: Text(product.name), subtitle: Text('${product.code} • ${product.retailPrice.toStringAsFixed(2)}'), isThreeLine: expanded, trailing: IconButton(onPressed: () => _addToCart(product), icon: const Icon(Icons.add_shopping_cart)), onTap: () { if (widget.categoryId != null) context.go('/storefront/category/${widget.categoryId}/product/${product.id}'); }));

  void _addToCart(Product product) {
    ref.read(cartProvider.notifier).add(product);
  }

  Widget _searchBar(BuildContext context) => TextField(controller: searchController, textInputAction: TextInputAction.search, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), labelText: _label(context, 'Search products', 'البحث عن المنتجات')), onSubmitted: (value) { if (value.trim().isNotEmpty) context.go('/storefront/search/${Uri.encodeComponent(value.trim())}'); });
  Widget _filters(BuildContext context, List<Json> options) => Wrap(
    spacing: 8,
    children: options.map((option) {
      final name = '${option['specificationName'] ?? option['name'] ?? option['title'] ?? ''}';
      final values = (option['values'] is List ? option['values'] as List : const []).map((v) => v.toString()).toList();
      return DropdownButton<String>(
        hint: Text(name),
        value: filters[name],
        items: values.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() {
          if (v == null) {
            filters.remove(name);
          } else {
            filters[name] = v;
          }
          page = 1;
        }),
      );
    }).toList(),
  );
  Widget _pager(BuildContext context, PagedProducts products) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [IconButton(onPressed: page > 1 ? () => setState(() => page--) : null, icon: const Icon(Icons.chevron_left)), Text('$page'), IconButton(onPressed: products.hasNextPage ? () => setState(() => page++) : null, icon: const Icon(Icons.chevron_right))]);
  Widget _cartButton(BuildContext context) => IconButton(tooltip: _label(context, 'Cart', 'السلة'), onPressed: () => _showCart(context), icon: Badge(label: Text('${ref.read(cartProvider).length}'), child: const Icon(Icons.shopping_cart_outlined)));
  Widget _imageTarget(BuildContext context, Json raw) { final image = '${raw['imageUrl'] ?? raw['image'] ?? ''}'; return ClipRRect(borderRadius: BorderRadius.circular(12), child: _image(image, '${raw['_id'] ?? ''}', fit: BoxFit.cover)); }
  Widget _image(String source, String id, {BoxFit fit = BoxFit.contain}) { final resolved = source.isEmpty && id.isNotEmpty ? ref.read(apiServiceProvider).publicImageUrl('products', id) : source; return resolved.startsWith('http') ? Image.network(resolved, fit: fit, errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined)) : const Icon(Icons.image_outlined, size: 42); }
  Map<String, dynamic> _nested(Json raw, String key) => raw[key] is Map ? Map<String, dynamic>.from(raw[key] as Map) : raw;
  String get _language => ref.read(appSettingsProvider).language;
  String _label(BuildContext context, String en, String ar) => Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

  void _showCart(BuildContext context) => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => _CartSheet(lines: ref.read(cartProvider).values.toList(), onCheckout: () { Navigator.pop(context); _checkout(context); }));
  Future<void> _checkout(BuildContext context) async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final government = TextEditingController();
    final location = TextEditingController();
    final form = GlobalKey<FormState>();
    final payload = await showDialog<Json>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_label(context, 'Checkout', 'إتمام الطلب')),
        content: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final field in [
                  (name, _label(context, 'Name', 'الاسم')),
                  (phone, _label(context, 'Phone', 'الهاتف')),
                  (government, _label(context, 'Government', 'المحافظة')),
                  (location, _label(context, 'Shipping location', 'عنوان الشحن')),
                ])
                  TextFormField(
                    controller: field.$1,
                    validator: (v) => requiredText(context, v),
                    decoration: InputDecoration(labelText: field.$2),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              Navigator.pop(context, {
                'customerName': name.text.trim(),
                'customerPhone': phone.text.trim(),
                'government': government.text.trim(),
                'shippingLocation': location.text.trim(),
                'paymentMethod': 'cash',
                'products': ref.read(cartProvider).values.map((line) => {
                  'productId': line.product.id,
                  'price': line.product.retailPrice,
                  'quantity': line.quantity,
                }).toList(),
              });
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    if (payload == null || !context.mounted) return;
    try {
      await ref.read(apiServiceProvider).checkoutCart(payload);
      ref.read(cartProvider.notifier).clearCart();
      if (context.mounted) showMessage(context, _label(context, 'Order submitted', 'تم إرسال الطلب'));
    } catch (e) {
      if (context.mounted) {
        final message = e is ApiException && e.statusCode == 409
            ? _label(context, 'Some products are no longer available in the requested quantity.', 'بعض المنتجات لم تعد متاحة بالكمية المطلوبة.')
            : localizedApiError(context, e);
        showMessage(context, message, error: true);
      }
    }
  }
}

class _CartSheet extends StatelessWidget { const _CartSheet({required this.lines, required this.onCheckout}); final List<CartEntry> lines; final VoidCallback onCheckout; @override Widget build(BuildContext context) => SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(context.l10n.products, style: Theme.of(context).textTheme.titleLarge), if (lines.isEmpty) Text(context.l10n.addAtLeastOneProduct) else ...lines.map((line) => ListTile(title: Text(line.product.name), subtitle: Text('${line.product.retailPrice} x ${line.quantity}')),), ElevatedButton(onPressed: lines.isEmpty ? null : onCheckout, child: Text(context.l10n.save))]))); }
