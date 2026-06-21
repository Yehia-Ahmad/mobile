import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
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
      title: customer?.name ?? 'Customer details',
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
                    ('Total credit', summary['totalCredit']),
                    ('Paid', summary['paidAmount']),
                    ('Remaining', summary['remainingAmount']),
                    ('Open invoices', summary['openInvoices']),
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
                'Credit history',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              if (history.isEmpty)
                const EmptyState('No credit invoices')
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
      title: Text('Invoice ${invoice['invoiceId'] ?? invoice['_id'] ?? ''}'),
      subtitle: Text(
        '${invoice['sellingDate'] ?? ''} • ${invoice['status'] ?? 'pending'}',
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
                label: const Text('Record payment'),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => _refund(context, ref),
                icon: const Icon(Icons.undo),
                label: const Text('Refund'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Future<void> _payment(BuildContext context, WidgetRef ref) async {
    final amount = TextEditingController();
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record payment'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: amount,
            keyboardType: TextInputType.number,
            validator: positive,
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Save'),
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
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }

  Future<void> _refund(BuildContext context, WidgetRef ref) async {
    final items = extractList(invoice['items']);
    if (items.isEmpty) return;
    try {
      await ref.read(apiServiceProvider).post(
        'credit-sales/${invoice['_id']}/refunds',
        {
          'refundDate': DateTime.now().toIso8601String(),
          'items': items
              .map(
                (e) => {
                  'productId': (e as Map)['productId'],
                  'quantity': e['productQuantity'] ?? e['quantity'] ?? 1,
                },
              )
              .toList(),
        },
      );
      ref.invalidate(customerDetailProvider(customerId));
      if (context.mounted) showMessage(context, 'Refund recorded');
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }
}
