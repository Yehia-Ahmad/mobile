import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class AdminsScreen extends ConsumerWidget {
  const AdminsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    return AppShell(
      title: context.l10n.admins,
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
            ? EmptyState(context.l10n.noAdminsFound)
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
          title: Text(
            user == null ? context.l10n.addAdmin : context.l10n.editAdmin,
          ),
          content: SizedBox(
            width: 430,
            child: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: username,
                    validator: (value) => requiredText(context, value),
                    decoration: InputDecoration(
                      labelText: context.l10n.username,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: email,
                    validator: (value) => requiredText(context, value),
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: context.l10n.email),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phone,
                    validator: (value) => requiredText(context, value),
                    decoration: InputDecoration(labelText: context.l10n.phone),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: password,
                    obscureText: true,
                    validator: user == null
                        ? (value) => requiredText(context, value)
                        : null,
                    decoration: InputDecoration(
                      labelText: context.l10n.password,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: InputDecoration(labelText: context.l10n.role),
                    items: [
                      DropdownMenuItem(
                        value: 'admin',
                        child: Text(context.l10n.admin),
                      ),
                      DropdownMenuItem(
                        value: 'user',
                        child: Text(context.l10n.user),
                      ),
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
              child: Text(context.l10n.cancel),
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
              child: Text(context.l10n.save),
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
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Json user) async {
    try {
      await ref
          .read(apiServiceProvider)
          .delete('users/${user['_id'] ?? user['id']}');
      ref.invalidate(usersProvider);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}
