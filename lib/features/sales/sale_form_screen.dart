import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class SaleLine {
  SaleLine(this.product, {required this.price, this.quantity = 1});
  final Product product;
  double price;
  int quantity;
  double get total => price * quantity;
}

class SaleFormScreen extends ConsumerStatefulWidget {
  const SaleFormScreen({this.credit = false, super.key});
  final bool credit;
  @override
  ConsumerState<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends ConsumerState<SaleFormScreen> {
  final key = GlobalKey<FormState>();
  final customerName = TextEditingController();
  final customerPhone = TextEditingController();
  final discount = TextEditingController(text: '0');
  final shipping = TextEditingController(text: '0');
  final downPayment = TextEditingController(text: '0');
  final lines = <SaleLine>[];
  bool saving = false;
  double get subtotal => lines.fold(0, (sum, e) => sum + e.total);
  double get total =>
      subtotal -
      (double.tryParse(discount.text) ?? 0) +
      (double.tryParse(shipping.text) ?? 0);
  @override
  Widget build(BuildContext context) => AppShell(
    title: widget.credit ? context.l10n.creditSale : context.l10n.newSale,
    child: Form(
      key: key,
      child: ListView(
        children: [
          SectionCard(
            child: LayoutBuilder(
              builder: (_, c) {
                final width = c.maxWidth > 650
                    ? (c.maxWidth - 24) / 3
                    : c.maxWidth;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: width,
                      child: TextFormField(
                        controller: customerName,
                        validator: (value) => requiredText(context, value),
                        decoration: InputDecoration(
                          labelText: context.l10n.customerName,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: TextFormField(
                        controller: customerPhone,
                        validator: widget.credit
                            ? (value) => requiredText(context, value)
                            : null,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: context.l10n.customerPhone,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: TextFormField(
                        initialValue: DateFormat(
                          'yyyy-MM-dd',
                        ).format(DateTime.now()),
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: context.l10n.sellingDate,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.invoiceItems,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addProduct,
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addProduct),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (lines.isEmpty)
            SectionCard(child: EmptyState(context.l10n.addAtLeastOneProduct))
          else
            ...lines.asMap().entries.map((entry) {
              final i = entry.key;
              final line = entry.value;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: ListTile(
                          title: Text(line.product.name),
                          subtitle: Text(
                            '${line.product.categoryName} • ${line.product.code}',
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextFormField(
                          initialValue: '${line.price}',
                          keyboardType: TextInputType.number,
                          validator: (value) => positive(context, value),
                          decoration: InputDecoration(
                            labelText: context.l10n.price,
                          ),
                          onChanged: (v) => setState(
                            () => line.price = double.tryParse(v) ?? 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 105,
                        child: TextFormField(
                          initialValue: '${line.quantity}',
                          keyboardType: TextInputType.number,
                          validator: (value) => positive(context, value),
                          decoration: InputDecoration(
                            labelText: context.l10n.quantity,
                          ),
                          onChanged: (v) => setState(
                            () => line.quantity = int.tryParse(v) ?? 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 90,
                        child: Text(line.total.toStringAsFixed(2)),
                      ),
                      IconButton(
                        onPressed: () => setState(() => lines.removeAt(i)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: discount,
                        keyboardType: TextInputType.number,
                        validator: (value) => nonNegative(context, value),
                        decoration: InputDecoration(
                          labelText: context.l10n.discountAmount,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: shipping,
                        keyboardType: TextInputType.number,
                        validator: (value) => nonNegative(context, value),
                        decoration: InputDecoration(
                          labelText: context.l10n.shippingFees,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    if (widget.credit) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: downPayment,
                          keyboardType: TextInputType.number,
                          validator: (value) => nonNegative(context, value),
                          decoration: InputDecoration(
                            labelText: context.l10n.downPayment,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                _amount(context.l10n.subtotal, subtotal),
                _amount(context.l10n.invoiceTotal, total, prominent: true),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saving ? null : _submit,
                    icon: saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      widget.credit
                          ? context.l10n.createCreditSale
                          : context.l10n.completeSale,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  Widget _amount(String label, double value, {bool prominent = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: prominent
                  ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                  : null,
            ),
            Text(
              value.toStringAsFixed(2),
              style: prominent
                  ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)
                  : null,
            ),
          ],
        ),
      );
  Future<void> _addProduct() async {
    final query = TextEditingController();
    List<Product> results = [];
    final chosen = await showDialog<Product>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, update) => AlertDialog(
          title: Text(dialogContext.l10n.searchProduct),
          content: SizedBox(
            width: 560,
            height: 420,
            child: Column(
              children: [
                TextField(
                  controller: query,
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: dialogContext.l10n.productSearchHint,
                  ),
                  onSubmitted: (value) async {
                    try {
                      results = await ref
                          .read(apiServiceProvider)
                          .searchProducts(value);
                      update(() {});
                    } catch (e) {
                      if (dialogContext.mounted) {
                        showMessage(
                          dialogContext,
                          localizedApiError(dialogContext, e),
                          error: true,
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: results.isEmpty
                      ? EmptyState(dialogContext.l10n.enterSearchTerm)
                      : ListView.builder(
                          itemCount: results.length,
                          itemBuilder: (_, i) => ListTile(
                            title: Text(results[i].name),
                            subtitle: Text(
                              dialogContext.l10n.stockRetail(
                                results[i].inventoryCount,
                                '${results[i].retailPrice}',
                              ),
                            ),
                            onTap: () =>
                                Navigator.pop(dialogContext, results[i]),
                          ),
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(dialogContext.l10n.cancel),
            ),
          ],
        ),
      ),
    );
    if (chosen != null) {
      setState(
        () => lines.add(
          SaleLine(
            chosen,
            price: widget.credit ? chosen.retailPrice : chosen.wholesalePrice,
          ),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!key.currentState!.validate() || lines.isEmpty) {
      showMessage(
        context,
        context.l10n.completeRequiredInvoiceFields,
        error: true,
      );
      return;
    }
    setState(() => saving = true);
    final payload = <String, dynamic>{
      'customerName': customerName.text.trim(),
      if (customerPhone.text.trim().isNotEmpty)
        'customerPhone': customerPhone.text.trim(),
      'sellingDate': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      'discountAmount': num.parse(discount.text),
      'shippingFees': num.parse(shipping.text),
      if (widget.credit) 'initialPaidAmount': num.parse(downPayment.text),
      'items': lines
          .map(
            (e) => {
              'productId': e.product.id,
              'quantity': e.quantity,
              'price': e.price,
            },
          )
          .toList(),
    };
    try {
      await _postSale(payload);
      if (mounted) {
        showMessage(
          context,
          widget.credit
              ? context.l10n.creditSaleCreated
              : context.l10n.saleCompleted,
        );
        setState(() {
          lines.clear();
          customerName.clear();
          customerPhone.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        if (_isInsufficientInventory(e)) {
          final confirmed = await _confirmInsufficientInventory(e);
          if (confirmed == true && mounted) {
            try {
              await _postSale({
                ...payload,
                'confirmInsufficientInventory': true,
              });
              if (mounted) {
                showMessage(
                  context,
                  widget.credit
                      ? context.l10n.creditSaleCreated
                      : context.l10n.saleCompleted,
                );
                setState(() {
                  lines.clear();
                  customerName.clear();
                  customerPhone.clear();
                });
              }
            } catch (retryError) {
              if (mounted) {
                showMessage(
                  context,
                  localizedApiError(context, retryError),
                  error: true,
                );
              }
            }
          }
        } else {
          showMessage(context, localizedApiError(context, e), error: true);
        }
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _postSale(Map<String, dynamic> payload) => ref
      .read(apiServiceProvider)
      .post(widget.credit ? 'credit-sales' : 'sellings', payload);

  bool _isInsufficientInventory(Object error) {
    if (error is! DioException) return false;
    final body = error.response?.data;
    if (body is! Map) return error.response?.statusCode == 409;
    return error.response?.statusCode == 409 &&
        (body['requiresConfirmation'] == true ||
            body['code'] == 'INSUFFICIENT_INVENTORY');
  }

  Future<bool?> _confirmInsufficientInventory(Object error) {
    final shortages = error is DioException
        ? extractList(
            error.response?.data is Map
                ? (error.response!.data as Map)['shortages']
                : null,
          )
        : const [];
    final message = shortages.isEmpty
        ? localizedApiError(context, error)
        : shortages
              .map((raw) {
                final item = raw as Map;
                return '${item['productName'] ?? item['productId'] ?? ''}: '
                    '${item['availableQuantity'] ?? 0}/${item['requestedQuantity'] ?? 0}';
              })
              .join('\n');
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.inventoryCount),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
  }
}
