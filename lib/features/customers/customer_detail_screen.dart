import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

final customerDetailProvider = FutureProvider.family<Json, String>(
  (ref, id) async =>
      extractObject(await ref.watch(apiServiceProvider).get('customers/$id')),
);

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({required this.id, this.customer, super.key});
  final String id;
  final Customer? customer;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(customerDetailProvider(id));
    return AppShell(
      title: customer?.name ?? context.l10n.customerDetails,
      child: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(
          e,
          onRetry: () => ref.invalidate(customerDetailProvider(id)),
        ),
        data: (detail) {
          final summary = detail['creditSummary'] is Map
              ? Map<String, dynamic>.from(detail['creditSummary'] as Map)
              : <String, dynamic>{};
          final history = extractList(detail['creditHistory']);
          return ListView(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final item in [
                    (context.l10n.totalCredit, summary['totalCredit']),
                    (context.l10n.paid, summary['paidAmount']),
                    (context.l10n.remaining, summary['remainingAmount']),
                    (context.l10n.openInvoices, summary['openInvoices']),
                  ])
                    SizedBox(
                      width: 190,
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.$1),
                            const SizedBox(height: 8),
                            Text(
                              '${item.$2 ?? 0}',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                context.l10n.creditHistory,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              if (history.isEmpty)
                EmptyState(context.l10n.noCreditInvoices)
              else
                for (final raw in history)
                  _InvoiceCard(
                    invoice: Map<String, dynamic>.from(raw as Map),
                    customerId: id,
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _InvoiceCard extends ConsumerWidget {
  const _InvoiceCard({required this.invoice, required this.customerId});
  final Json invoice;
  final String customerId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: ExpansionTile(
      title: Text(
        context.l10n.invoiceNumber(
          '${invoice['invoiceId'] ?? invoice['_id'] ?? ''}',
        ),
      ),
      subtitle: Text(
        '${invoice['sellingDate'] ?? ''} • ${_statusLabel(context, '${invoice['status'] ?? 'pending'}')}',
      ),
      trailing: Text('${invoice['remainingAmount'] ?? 0}'),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _payment(context, ref),
                icon: const Icon(Icons.payments_outlined),
                label: Text(context.l10n.recordPayment),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => _refund(context, ref),
                icon: const Icon(Icons.undo),
                label: Text(context.l10n.refund),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  String _statusLabel(BuildContext context, String status) => switch (status) {
    'pending' => context.l10n.pending,
    'partially_paid' => context.l10n.partiallyPaid,
    'paid' => context.l10n.paid,
    _ => status,
  };
  Future<void> _payment(BuildContext context, WidgetRef ref) async {
    final amount = TextEditingController();
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.recordPayment),
        content: Form(
          key: key,
          child: TextFormField(
            controller: amount,
            keyboardType: TextInputType.number,
            validator: (value) => positive(context, value),
            decoration: InputDecoration(labelText: context.l10n.amount),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(context, true);
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref
          .read(apiServiceProvider)
          .post('credit-sales/${invoice['_id']}/payments', {
            'amount': num.parse(amount.text),
            'paymentDate': DateTime.now().toIso8601String(),
          });
      ref.invalidate(customerDetailProvider(customerId));
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _refund(BuildContext context, WidgetRef ref) async {
    final items = extractList(invoice['items']);
    if (items.isEmpty) return;
    try {
      await ref.read(apiServiceProvider).post('returns', {
        'returnType': 'credit',
        'invoiceId': invoice['_id'] ?? invoice['invoiceId'],
        'refundDate': DateTime.now().toIso8601String(),
        'items': items
            .map(
              (e) => {
                'productId': (e as Map)['productId'],
                'quantity': e['productQuantity'] ?? e['quantity'] ?? 1,
              },
            )
            .toList(),
      });
      ref.invalidate(customerDetailProvider(customerId));
      if (context.mounted) showMessage(context, context.l10n.refundRecorded);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}
