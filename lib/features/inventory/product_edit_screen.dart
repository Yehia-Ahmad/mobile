import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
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
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await ref
          .read(apiServiceProvider)
          .get('products/${widget.id}');
      final details = extractObject(raw);
      product = Product.fromJson(details);
      _rawProduct = details;
    } catch (e) {
      error = e;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Json? _rawProduct;

  @override
  Widget build(BuildContext context) => AppShell(
    title: context.l10n.editProduct,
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
                        context.l10n.productCodeStock(
                          product!.code,
                          product!.inventoryCount,
                        ),
                      ),
                    ),
                    const Divider(),
                    ElevatedButton.icon(
                      onPressed: _edit,
                      icon: const Icon(Icons.edit),
                      label: Text(context.l10n.editProduct),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _sync,
                      icon: const Icon(Icons.sync),
                      label: Text(context.l10n.syncPurchasePrice),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(context.l10n.delete),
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
      builder: (_) => ProductFormDialog(categoryId: '', product: product, initialData: _rawProduct),
    );
    if (data == null || !mounted) return;
    data.remove('categoryId');
    final requestedInventory = data['newInventory'] ?? data['inventoryCount'];
    data['inventoryCount'] = product!.inventoryCount;
    data['newInventory'] = requestedInventory;
    try {
      await ref.read(apiServiceProvider).put('products/${widget.id}', data);
      if (!mounted) return;
      showMessage(context, context.l10n.productUpdated);
      setState(() {
        loading = true;
      });
      await _load();
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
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
      if (mounted) showMessage(context, context.l10n.purchasePriceSynchronized);
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(context.l10n.delete), content: Text(product?.name ?? ''), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.delete))]));
    if (ok != true || !mounted) return;
    try { await ref.read(apiServiceProvider).delete('products/${widget.id}'); if (mounted) Navigator.of(context).pop(); } catch (e) { if (mounted) showMessage(context, localizedApiError(context, e), error: true); }
  }
}
