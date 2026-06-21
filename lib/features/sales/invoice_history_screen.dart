import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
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
      title: widget.credit ? 'Credit sales' : 'Invoice history',
      actions: widget.credit
          ? [
              IconButton(
                tooltip: 'New credit sale',
                onPressed: () => context.go('/credit-sales/new'),
                icon: const Icon(Icons.add),
              ),
            ]
          : const [],
      child: Column(
        children: [
          TextField(
            controller: search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Customer name',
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
                  ? const EmptyState('No invoices found')
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final item = items[i];
                        final id = (item['_id'] ?? item['invoiceId'] ?? '')
                            .toString();
                        return Card(
                          child: ExpansionTile(
                            title: Text('Invoice $id'),
                            subtitle: Text(
                              '${item['customerName'] ?? 'Walk-in customer'} • ${item['sellingDate'] ?? ''}',
                            ),
                            trailing: Text(
                              '${item['totalPrice'] ?? item['totalInvoicePrice'] ?? 0}',
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '${extractList(item['items']).length} items',
                                    ),
                                    const Spacer(),
                                    if (!widget.credit)
                                      TextButton.icon(
                                        onPressed: () => _delete(item),
                                        icon: const Icon(Icons.delete_outline),
                                        label: const Text('Delete'),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
      if (mounted) showMessage(context, apiError(e), error: true);
    }
  }
}

final _creditProvider = FutureProvider.family<List<Json>, String>(
  (ref, search) => ref
      .watch(apiServiceProvider)
      .creditSales(search.isEmpty ? null : {'customerName': search}),
);
