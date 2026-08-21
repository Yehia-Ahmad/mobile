import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

final invoiceHistoryProvider = FutureProvider.family<List<Json>, String>(
  (ref, search) => ref
      .watch(apiServiceProvider)
      .sellings(search.isEmpty ? null : {'customerName': search}),
);

class InvoiceHistoryScreen extends ConsumerStatefulWidget {
  const InvoiceHistoryScreen({this.credit = false, super.key});
  final bool credit;
  @override
  ConsumerState<InvoiceHistoryScreen> createState() =>
      _InvoiceHistoryScreenState();
}

class _InvoiceHistoryScreenState extends ConsumerState<InvoiceHistoryScreen> {
  String filter = '';
  final search = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final async = widget.credit
        ? ref.watch(_creditProvider(filter))
        : ref.watch(invoiceHistoryProvider(filter));
    return AppShell(
      title: widget.credit
          ? context.l10n.creditSales
          : context.l10n.invoiceHistory,
      actions: widget.credit
          ? [
              IconButton(
                tooltip: context.l10n.newCreditSale,
                onPressed: () => context.go('/credit-sales/new'),
                icon: const Icon(Icons.add),
              ),
            ]
          : const [],
      child: Column(
        children: [
          TextField(
            controller: search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: context.l10n.customerName,
            ),
            onSubmitted: (v) => setState(() => filter = v.trim()),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorState(
                e,
                onRetry: () {
                  if (widget.credit) {
                    ref.invalidate(_creditProvider(filter));
                  } else {
                    ref.invalidate(invoiceHistoryProvider(filter));
                  }
                },
              ),
              data: (items) => items.isEmpty
                  ? EmptyState(context.l10n.noInvoicesFound)
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final item = items[i];
                        return _InvoiceCard(
                          invoice: item,
                          credit: widget.credit,
                          onDelete: () => _delete(item),
                          onRefund: () => _refund(item),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(Json item) async {
    final id = (item['_id'] ?? '').toString();
    if (id.isEmpty) return;
    try {
      await ref.read(apiServiceProvider).delete('sellings/$id');
      ref.invalidate(invoiceHistoryProvider(filter));
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _refund(Json item) async {
    final id = (item['_id'] ?? item['invoiceId'] ?? '').toString();
    final items = extractList(item['items']);
    if (id.isEmpty || items.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.refund),
        content: Text(context.l10n.invoiceNumber(id)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.refund),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(apiServiceProvider).post('returns', {
        'returnType': 'cash',
        'invoiceId': id,
        'returnDate': DateTime.now().toIso8601String(),
        'note': 'Returned from invoice history',
        'items': items
            .map(
              (e) => {
                'productId': (e as Map)['productId'],
                'quantity': e['productQuantity'] ?? e['quantity'] ?? 1,
                'returnReason': 'Returned from invoice history',
              },
            )
            .toList(),
      });
      ref.invalidate(invoiceHistoryProvider(filter));
      if (mounted) showMessage(context, context.l10n.refundRecorded);
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({
    required this.invoice,
    required this.credit,
    required this.onDelete,
    required this.onRefund,
  });

  final Json invoice;
  final bool credit;
  final VoidCallback onDelete;
  final VoidCallback onRefund;

  @override
  Widget build(BuildContext context) {
    final id = _text(invoice['_id'] ?? invoice['invoiceId']);
    final items = extractList(invoice['items']);
    return Card(
      child: ExpansionTile(
        title: Text(context.l10n.invoiceNumber(id)),
        subtitle: Text(
          '${_text(invoice['customerName'], fallback: context.l10n.walkInCustomer)} • ${_date(invoice['sellingDate'])}',
        ),
        trailing: Text(
          _money(invoice['totalPrice'] ?? invoice['totalInvoicePrice']),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DetailGrid(
                  rows: [
                    (context.l10n.customerName, invoice['customerName']),
                    (context.l10n.customerPhone, invoice['customerPhone']),
                    (context.l10n.sellingDate, _date(invoice['sellingDate'])),
                    ('Invoice ID', invoice['invoiceId'] ?? invoice['_id']),
                    (context.l10n.government, invoice['government']),
                    ('Shipping location', invoice['shippingLocation']),
                    ('Item count', invoice['itemCount']),
                    (context.l10n.quantity, invoice['totalQuantity']),
                    (
                      context.l10n.discountAmount,
                      _money(invoice['discountAmount']),
                    ),
                    (
                      context.l10n.shippingFees,
                      _money(invoice['shippingFees']),
                    ),
                    (context.l10n.invoiceTotal, _money(invoice['totalPrice'])),
                    ('Total profit', _money(invoice['totalProfit'])),
                    ('Refund status', invoice['refundStatus']),
                    ('Refunded quantity', invoice['refundedQuantity']),
                    ('Refunded amount', _money(invoice['refundedAmount'])),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionTitle(
                  icon: Icons.inventory_2_outlined,
                  title: '${context.l10n.invoiceItems} (${items.length})',
                ),
                const SizedBox(height: 8),
                if (items.isEmpty)
                  Text(context.l10n.addAtLeastOneProduct)
                else
                  for (final raw in items)
                    _InvoiceItemCard(
                      item: Map<String, dynamic>.from(raw as Map),
                    ),
                if (!credit) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: onRefund,
                          icon: const Icon(Icons.undo),
                          label: Text(context.l10n.refund),
                        ),
                        TextButton.icon(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline),
                          label: Text(context.l10n.delete),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InvoiceItemCard extends StatelessWidget {
  const _InvoiceItemCard({required this.item});

  final Json item;

  @override
  Widget build(BuildContext context) => _SubCard(
    title: _text(item['productName']),
    subtitle: '${context.l10n.code}: ${_text(item['productCode'])}',
    rows: [
      (context.l10n.category, item['categoryName']),
      (
        context.l10n.quantity,
        item['productQuantity'] ?? item['productQuentity'],
      ),
      (context.l10n.price, _money(item['productPricePerEach'])),
      (context.l10n.purchasePrice, _money(item['purchasePrice'])),
      ('Profit', _money(item['profitAmount'])),
      ('Line total', _money(item['totalPrice'])),
      (context.l10n.sellingDate, _date(item['sellingDate'])),
      ('Product ID', item['productId']),
      ('Item ID', item['_id']),
    ],
  );
}

class _SubCard extends StatelessWidget {
  const _SubCard({required this.title, required this.rows, this.subtitle});

  final String title;
  final String? subtitle;
  final List<(String, dynamic)> rows;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
        ],
        const SizedBox(height: 8),
        _DetailGrid(rows: rows),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18),
      const SizedBox(width: 8),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
    ],
  );
}

class _DetailGrid extends StatelessWidget {
  const _DetailGrid({required this.rows});

  final List<(String, dynamic)> rows;

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows
        .where((row) => _text(row.$2, fallback: '').isNotEmpty)
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 620;
        final itemWidth = wide
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final row in visibleRows)
              SizedBox(
                width: itemWidth,
                child: _DetailTile(label: row.$1, value: _text(row.$2)),
              ),
          ],
        );
      },
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelSmall),
      const SizedBox(height: 2),
      SelectableText(value, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

final _creditProvider = FutureProvider.family<List<Json>, String>(
  (ref, search) => ref
      .watch(apiServiceProvider)
      .creditSales(search.isEmpty ? null : {'customerName': search}),
);

String _text(dynamic value, {String fallback = '-'}) {
  if (value == null) return fallback;
  final text = value.toString();
  return text.isEmpty || text == 'null' ? fallback : text;
}

String _money(dynamic value) {
  final number = num.tryParse('${value ?? ''}');
  if (number == null) return _text(value);
  return number.toStringAsFixed(number.truncateToDouble() == number ? 0 : 2);
}

String _date(dynamic value) {
  final text = _text(value, fallback: '');
  if (text.isEmpty) return '-';
  final date = DateTime.tryParse(text);
  if (date == null) return text;
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
