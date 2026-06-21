import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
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
    title: widget.credit ? 'Credit sale' : 'New sale',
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
                        validator: requiredText,
                        decoration: const InputDecoration(
                          labelText: 'Customer name',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: TextFormField(
                        controller: customerPhone,
                        validator: widget.credit ? requiredText : null,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Customer phone',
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
                        decoration: const InputDecoration(
                          labelText: 'Selling date',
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
                  'Invoice items',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addProduct,
                icon: const Icon(Icons.add),
                label: const Text('Add product'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (lines.isEmpty)
            const SectionCard(child: EmptyState('Add at least one product'))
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
                          validator: positive,
                          decoration: const InputDecoration(labelText: 'Price'),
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
                          validator: positive,
                          decoration: const InputDecoration(labelText: 'Qty'),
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
                        validator: nonNegative,
                        decoration: const InputDecoration(
                          labelText: 'Discount amount',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: shipping,
                        keyboardType: TextInputType.number,
                        validator: nonNegative,
                        decoration: const InputDecoration(
                          labelText: 'Shipping fees',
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
                          validator: nonNegative,
                          decoration: const InputDecoration(
                            labelText: 'Down payment',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                _amount('Subtotal', subtotal),
                _amount('Invoice total', total, prominent: true),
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
                      widget.credit ? 'Create credit sale' : 'Complete sale',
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
          title: const Text('Search product'),
          content: SizedBox(
            width: 560,
            height: 420,
            child: Column(
              children: [
                TextField(
                  controller: query,
                  autofocus: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Name, code or QR',
                  ),
                  onSubmitted: (value) async {
                    try {
                      results = await ref
                          .read(apiServiceProvider)
                          .searchProducts(value);
                      update(() {});
                    } catch (e) {
                      if (dialogContext.mounted) {
                        showMessage(dialogContext, apiError(e), error: true);
                      }
                    }
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: results.isEmpty
                      ? const EmptyState('Enter a search term')
                      : ListView.builder(
                          itemCount: results.length,
                          itemBuilder: (_, i) => ListTile(
                            title: Text(results[i].name),
                            subtitle: Text(
                              'Stock ${results[i].inventoryCount} • Retail ${results[i].retailPrice}',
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
              child: const Text('Cancel'),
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
      showMessage(context, 'Complete the required invoice fields', error: true);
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
      await ref
          .read(apiServiceProvider)
          .post(widget.credit ? 'credit-sales' : 'sellings', payload);
      if (mounted) {
        showMessage(
          context,
          widget.credit ? 'Credit sale created' : 'Sale completed',
        );
        setState(() {
          lines.clear();
          customerName.clear();
          customerPhone.clear();
        });
      }
    } catch (e) {
      if (mounted) showMessage(context, apiError(e), error: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
