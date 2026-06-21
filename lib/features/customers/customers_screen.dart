import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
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
      title: 'Customers',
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
              labelText: 'Search by name or phone',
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
                  ? const EmptyState('No customers found')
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
                                const Chip(label: Text('Indebted')),
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'edit') _form(items[i]);
                                  if (v == 'delete') _delete(items[i]);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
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
        title: Text(customer == null ? 'Add customer' : 'Edit customer'),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                validator: requiredText,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phone,
                validator: requiredText,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
            ],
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
      if (mounted) showMessage(context, 'Customer saved');
    } catch (e) {
      if (mounted) showMessage(context, apiError(e), error: true);
    }
  }

  Future<void> _delete(Customer customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete customer?'),
        content: Text(
          'Delete ${customer.name}? Credit invoices can be restored by the API.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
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
      if (mounted) showMessage(context, apiError(e), error: true);
    }
  }
}
