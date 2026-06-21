import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

final categoryProductsProvider = FutureProvider.family<List<Product>, String>(
  (ref, id) => ref.watch(apiServiceProvider).products(categoryId: id),
);

class CategoryDetailScreen extends ConsumerWidget {
  const CategoryDetailScreen({required this.id, this.name, super.key});
  final String id;
  final String? name;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(categoryProductsProvider(id));
    return AppShell(
      title: name ?? 'Category products',
      actions: [
        IconButton(
          onPressed: () => _productForm(context, ref),
          icon: const Icon(Icons.add_shopping_cart),
        ),
      ],
      child: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(
          e,
          onRetry: () => ref.invalidate(categoryProductsProvider(id)),
        ),
        data: (items) => items.isEmpty
            ? const EmptyState('No products in this category')
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${items[i].inventoryCount}'),
                    ),
                    title: Text(items[i].name),
                    subtitle: Text(
                      'Code: ${items[i].code} • Retail: ${items[i].retailPrice.toStringAsFixed(2)}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(
                      '/products/edit/${items[i].id}',
                      extra: items[i],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _productForm(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ProductFormDialog(categoryId: id),
    );
    if (result == null || !context.mounted) return;
    try {
      await ref.read(apiServiceProvider).post('products', result);
      ref.invalidate(categoryProductsProvider(id));
      if (context.mounted) showMessage(context, 'Product created');
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }
}

class ProductFormDialog extends StatefulWidget {
  const ProductFormDialog({required this.categoryId, this.product, super.key});
  final String categoryId;
  final Product? product;
  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final key = GlobalKey<FormState>();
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
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.product == null ? 'Add product' : 'Edit product'),
    content: SizedBox(
      width: 560,
      child: Form(
        key: key,
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: fields.entries
                .map(
                  (e) => SizedBox(
                    width: 250,
                    child: TextFormField(
                      controller: e.value,
                      keyboardType: ['name', 'code'].contains(e.key)
                          ? TextInputType.text
                          : TextInputType.number,
                      decoration: InputDecoration(labelText: e.key),
                      validator: ['name', 'code'].contains(e.key)
                          ? requiredText
                          : nonNegative,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      ElevatedButton(
        onPressed: () {
          if (!key.currentState!.validate()) return;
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
          });
        },
        child: const Text('Save'),
      ),
    ],
  );
}
