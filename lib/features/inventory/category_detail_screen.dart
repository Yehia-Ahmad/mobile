import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';
import 'seo_fields_form.dart';

class CategoryDetailScreen extends ConsumerStatefulWidget {
  const CategoryDetailScreen({required this.id, this.name, super.key});
  final String id;
  final String? name;

  @override
  ConsumerState<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  static const _pageLimit = 10;

  final _scrollController = ScrollController();
  final _items = <Product>[];
  var _page = 1;
  var _hasNextPage = false;
  var _isInitialLoading = true;
  var _isLoadingMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreWhenNearBottom);
    _loadFirstPage();
  }

  @override
  void didUpdateWidget(CategoryDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreWhenNearBottom)
      ..dispose();
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _items.clear();
      _page = 1;
      _hasNextPage = false;
      _isInitialLoading = true;
      _isLoadingMore = false;
      _error = null;
    });
    try {
      final page = await ref
          .read(apiServiceProvider)
          .pagedProducts(categoryId: widget.id, page: 1, limit: _pageLimit);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _page = page.page;
        _hasNextPage = page.hasNextPage;
        _isInitialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isInitialLoading || _isLoadingMore || !_hasNextPage) return;
    setState(() {
      _isLoadingMore = true;
      _error = null;
    });
    try {
      final nextPage = _page + 1;
      final page = await ref.read(apiServiceProvider).pagedProducts(
        categoryId: widget.id,
        page: nextPage,
        limit: _pageLimit,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _page = page.page;
        _hasNextPage = page.hasNextPage;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoadingMore = false;
      });
    }
  }

  void _loadMoreWhenNearBottom() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 240) {
      _loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(
    title: widget.name ?? context.l10n.categoryProducts,
    actions: [
      IconButton(
        onPressed: () => _productForm(context),
        icon: const Icon(Icons.add_shopping_cart),
      ),
    ],
    child: _body(context),
  );

  Widget _body(BuildContext context) {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return ErrorState(_error!, onRetry: _loadFirstPage);
    }
    if (_items.isEmpty) {
      return EmptyState(context.l10n.noProductsInCategory);
    }
    final hasFooter =
        _hasNextPage || _isLoadingMore || (_error != null && _items.isNotEmpty);
    return ListView.separated(
      controller: _scrollController,
      itemCount: _items.length + (hasFooter ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        if (i >= _items.length) {
          return _PaginationFooter(error: _error, onRetry: _loadNextPage);
        }
        final product = _items[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${product.inventoryCount}')),
            title: Text(product.name),
            subtitle: Text(
              context.l10n.productCodeRetail(
                product.code,
                product.retailPrice.toStringAsFixed(2),
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(
              '/products/edit/${product.id}',
              extra: product,
            ),
          ),
        );
      },
    );
  }

  Future<void> _productForm(BuildContext context) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ProductFormDialog(categoryId: widget.id),
    );
    if (result == null || !context.mounted) return;
    try {
      await ref.read(apiServiceProvider).createProduct(result);
      await _loadFirstPage();
      if (context.mounted) showMessage(context, context.l10n.productCreated);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (error == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            localizedApiError(context, error!),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class ProductFormDialog extends StatefulWidget {
  const ProductFormDialog({required this.categoryId, this.product, this.initialData, super.key});
  final String categoryId;
  final Product? product;
  final Json? initialData;
  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final key = GlobalKey<FormState>();
  final seoKey = GlobalKey<SeoFieldsFormState>();
  final specs = <Map<String, TextEditingController>>[];
  String? imageBase64;
  late final fields = <String, TextEditingController>{
    'name': TextEditingController(text: widget.product?.name),
    'code': TextEditingController(text: widget.product?.code),
    'inventoryCount': TextEditingController(
      text: '${widget.product?.inventoryCount ?? 0}',
    ),
    'wholesalePrice': TextEditingController(
      text: '${widget.product?.wholesalePrice ?? 0}',
    ),
    'purchasePrice': TextEditingController(
      text: '${widget.product?.purchasePrice ?? 0}',
    ),
    'retailPrice': TextEditingController(
      text: '${widget.product?.retailPrice ?? 0}',
    ),
  };
  @override
  void initState() {
    super.initState();
    final raw = widget.initialData?['specifications'];
    if (raw is List) for (final item in raw.whereType<Map>()) specs.add({'name': TextEditingController(text: '${item['name'] ?? item['title'] ?? ''}'), 'value': TextEditingController(text: '${item['value'] ?? ''}')});
  }
  @override
  void dispose() { for (final row in specs) { for (final controller in row.values) controller.dispose(); } super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.product == null
          ? context.l10n.addProduct
          : context.l10n.editProduct,
    ),
    content: SizedBox(
      width: 560,
      child: Form(
        key: key,
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ...fields.entries
                .map(
                  (e) => SizedBox(
                    width: 250,
                    child: TextFormField(
                      controller: e.value,
                      keyboardType: ['name', 'code'].contains(e.key)
                          ? TextInputType.text
                          : TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _fieldLabel(context, e.key),
                      ),
                      validator: ['name', 'code'].contains(e.key)
                          ? (value) => requiredText(context, value)
                          : (value) => nonNegative(context, value),
                    ),
                  ),
                )
                .toList(),
              OutlinedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.upload), label: Text(imageBase64 == null ? 'Choose image' : 'Image selected')),
              for (final row in specs) Row(children: [Expanded(child: TextField(controller: row['name'], decoration: const InputDecoration(labelText: 'Specification name'))), const SizedBox(width: 8), Expanded(child: TextField(controller: row['value'], decoration: const InputDecoration(labelText: 'Value'))), IconButton(onPressed: () => setState(() { for (final controller in row.values) controller.dispose(); specs.remove(row); }), icon: const Icon(Icons.remove_circle_outline))]),
              TextButton.icon(onPressed: () => setState(() => specs.add({'name': TextEditingController(), 'value': TextEditingController()})), icon: const Icon(Icons.add), label: const Text('Add specification')),
              SeoFieldsForm(key: seoKey, entityName: 'Product', initial: widget.initialData ?? (widget.product == null ? null : {'name': widget.product!.name})),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      ElevatedButton(
        onPressed: () {
          if (!key.currentState!.validate()) return;
          final seo = seoKey.currentState;
          if (seo == null || !seo.validate(context)) return;
          Navigator.pop(context, <String, dynamic>{
            'categoryId': widget.categoryId,
            'name': fields['name']!.text.trim(),
            'code': fields['code']!.text.trim(),
            for (final k in [
              'inventoryCount',
              'wholesalePrice',
              'purchasePrice',
              'retailPrice',
            ])
              k: num.parse(fields[k]!.text),
            ...seo.toPayload(),
            'specifications': specs.map((row) => {'name': row['name']!.text.trim(), 'value': row['value']!.text.trim()}).where((row) => row['name']!.isNotEmpty).toList(),
            if (imageBase64 != null) 'imageBase64': imageBase64,
            'discountPercentage': 0,
            'soldItemCount': 0,
            if (widget.product != null) ...{
              'editProduct': true,
              'newInventory': num.parse(fields['inventoryCount']!.text),
            },
          });
        },
        child: Text(context.l10n.save),
      ),
    ],
  );

  String _fieldLabel(BuildContext context, String key) => switch (key) {
    'name' => context.l10n.name,
    'code' => context.l10n.code,
    'inventoryCount' => context.l10n.inventoryCount,
    'wholesalePrice' => context.l10n.wholesalePrice,
    'purchasePrice' => context.l10n.purchasePrice,
    'retailPrice' => context.l10n.retailPrice,
    _ => key,
  };

  Future<void> _pickImage() async { final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85); if (file == null) return; final encoded = 'data:image/${file.path.split('.').last};base64,${base64Encode(await File(file.path).readAsBytes())}'; if (mounted) setState(() => imageBase64 = encoded); }
}
