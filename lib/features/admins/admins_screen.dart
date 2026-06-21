import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class AdminsScreen extends ConsumerWidget {
  const AdminsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    return AppShell(
      title: 'Admins',
      actions: [
        IconButton(
          onPressed: () => _form(context, ref),
          icon: const Icon(Icons.person_add_alt),
        ),
      ],
      child: users.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorState(e, onRetry: () => ref.invalidate(usersProvider)),
        data: (items) => items.isEmpty
            ? const EmptyState('No admins found')
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final user = items[i];
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text('${user['username'] ?? user['name'] ?? ''}'),
                      subtitle: Text(
                        '${user['email'] ?? ''} • ${user['phone'] ?? user['phone_number'] ?? ''}',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') _form(context, ref, user);
                          if (v == 'delete') _delete(context, ref, user);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _form(BuildContext context, WidgetRef ref, [Json? user]) async {
    final key = GlobalKey<FormState>();
    final username = TextEditingController(text: '${user?['username'] ?? ''}');
    final email = TextEditingController(text: '${user?['email'] ?? ''}');
    final phone = TextEditingController(
      text: '${user?['phone'] ?? user?['phone_number'] ?? ''}',
    );
    final password = TextEditingController();
    String role = '${user?['role'] ?? 'admin'}';
    final data = await showDialog<Json>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (_, update) => AlertDialog(
          title: Text(user == null ? 'Add admin' : 'Edit admin'),
          content: SizedBox(
            width: 430,
            child: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: username,
                    validator: requiredText,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: email,
                    validator: requiredText,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phone,
                    validator: requiredText,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: password,
                    obscureText: true,
                    validator: user == null ? requiredText : null,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: const [
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      DropdownMenuItem(value: 'user', child: Text('User')),
                    ],
                    onChanged: (v) => update(() => role = v!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!key.currentState!.validate()) return;
                Navigator.pop(context, {
                  'username': username.text,
                  'email': email.text,
                  'phone': phone.text,
                  if (password.text.isNotEmpty) 'password': password.text,
                  'role': role,
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (data == null || !context.mounted) return;
    try {
      if (user == null) {
        data['phone_number'] = data.remove('phone');
        await ref.read(apiServiceProvider).post('auth/signup', data);
      } else {
        await ref
            .read(apiServiceProvider)
            .patch('users/${user['_id'] ?? user['id']}', data);
      }
      ref.invalidate(usersProvider);
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Json user) async {
    try {
      await ref
          .read(apiServiceProvider)
          .delete('users/${user['_id'] ?? user['id']}');
      ref.invalidate(usersProvider);
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }
}
