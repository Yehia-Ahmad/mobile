import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';
import 'category_detail_screen.dart';

class ProductEditScreen extends ConsumerStatefulWidget {
  const ProductEditScreen({required this.id, this.initial, super.key});
  final String id;
  final Product? initial;
  @override
  ConsumerState<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends ConsumerState<ProductEditScreen> {
  Product? product;
  bool loading = true;
  Object? error;
  @override
  void initState() {
    super.initState();
    product = widget.initial;
    if (product == null) {
      _load();
    } else {
      loading = false;
    }
  }

  Future<void> _load() async {
    try {
      final raw = await ref
          .read(apiServiceProvider)
          .get('products/${widget.id}');
      product = Product.fromJson(extractObject(raw));
    } catch (e) {
      error = e;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Edit product',
    child: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? ErrorState(error!, onRetry: _load)
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: SectionCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.inventory_2_outlined, size: 42),
                      title: Text(
                        product!.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      subtitle: Text(
                        'Code ${product!.code} • Stock ${product!.inventoryCount}',
                      ),
                    ),
                    const Divider(),
                    ElevatedButton.icon(
                      onPressed: _edit,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit product'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _sync,
                      icon: const Icon(Icons.sync),
                      label: const Text('Sync purchase price'),
                    ),
                  ],
                ),
              ),
            ),
          ),
  );
  Future<void> _edit() async {
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ProductFormDialog(categoryId: '', product: product),
    );
    if (data == null || !mounted) return;
    data.remove('categoryId');
    try {
      await ref.read(apiServiceProvider).put('products/${widget.id}', data);
      if (!mounted) return;
      showMessage(context, 'Product updated');
      setState(() {
        loading = true;
      });
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, apiError(e), error: true);
    }
  }

  Future<void> _sync() async {
    try {
      await ref
          .read(apiServiceProvider)
          .post(
            'products/${widget.id}/sync-purchase-price',
            <String, dynamic>{},
          );
      if (mounted) showMessage(context, 'Purchase price synchronized');
    } catch (e) {
      if (mounted) showMessage(context, apiError(e), error: true);
    }
  }
}
