import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});
  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final search = TextEditingController();
  String query = '';
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(customersProvider(query));
    return AppShell(
      title: context.l10n.customers,
      actions: [
        IconButton(
          onPressed: () => _form(),
          icon: const Icon(Icons.person_add_alt),
        ),
      ],
      child: Column(
        children: [
          TextField(
            controller: search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: context.l10n.searchCustomers,
              suffixIcon: search.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        search.clear();
                        setState(() => query = '');
                      },
                      icon: const Icon(Icons.clear),
                    ),
            ),
            onSubmitted: (v) => setState(() => query = v.trim()),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: data.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorState(
                e,
                onRetry: () => ref.invalidate(customersProvider(query)),
              ),
              data: (items) => items.isEmpty
                  ? EmptyState(context.l10n.noCustomersFound)
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              items[i].name.isEmpty
                                  ? '?'
                                  : items[i].name[0].toUpperCase(),
                            ),
                          ),
                          title: Text(items[i].name),
                          subtitle: Text(items[i].phone),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (items[i].isIndebted)
                                Chip(label: Text(context.l10n.indebted)),
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'edit') _form(items[i]);
                                  if (v == 'delete') _delete(items[i]);
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text(context.l10n.edit),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(context.l10n.delete),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () => context.go(
                            '/customers/${items[i].id}',
                            extra: items[i],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _form([Customer? customer]) async {
    final key = GlobalKey<FormState>();
    final name = TextEditingController(text: customer?.name);
    final phone = TextEditingController(text: customer?.phone);
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          customer == null
              ? context.l10n.addCustomer
              : context.l10n.editCustomer,
        ),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                validator: (value) => requiredText(context, value),
                decoration: InputDecoration(labelText: context.l10n.name),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phone,
                validator: (value) => requiredText(context, value),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: context.l10n.phone),
              ),
            ],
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
    if (save != true || !mounted) return;
    try {
      final payload = {'name': name.text.trim(), 'phone': phone.text.trim()};
      if (customer == null) {
        await ref.read(apiServiceProvider).post('customers', payload);
      } else {
        await ref
            .read(apiServiceProvider)
            .put('customers/${customer.id}', payload);
      }
      ref.invalidate(customersProvider(query));
      if (mounted) showMessage(context, context.l10n.customerSaved);
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _delete(Customer customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteCustomerQuestion),
        content: Text(context.l10n.deleteCustomerMessage(customer.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(apiServiceProvider)
          .delete(
            'customers/${customer.id}',
            data: {'restoreCreditInvoices': true},
          );
      ref.invalidate(customersProvider(query));
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}
