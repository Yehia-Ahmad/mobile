import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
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
      title: name ?? context.l10n.categoryProducts,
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
            ? EmptyState(context.l10n.noProductsInCategory)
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
                      context.l10n.productCodeRetail(
                        items[i].code,
                        items[i].retailPrice.toStringAsFixed(2),
                      ),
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
      if (context.mounted) showMessage(context, context.l10n.productCreated);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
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
            children: fields.entries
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
}
