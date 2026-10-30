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
    final users = ref.watch(adminsProvider);
    return AppShell(title: context.l10n.admins, actions: [IconButton(onPressed: () => _form(context, ref), icon: const Icon(Icons.person_add_alt))], child: users.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorState(e, onRetry: () => ref.invalidate(adminsProvider)),
      data: (items) => items.isEmpty ? EmptyState(context.l10n.noAdminsFound) : ListView.separated(itemCount: items.length, separatorBuilder: (_, _) => const SizedBox(height: 8), itemBuilder: (_, i) {
        final user = items[i];
        return Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: Text(user.username), subtitle: Text('${user.email}\n${user.phone}'), isThreeLine: true, trailing: PopupMenuButton<String>(onSelected: (value) { if (value == 'edit') _form(context, ref, user); if (value == 'delete') _delete(context, ref, user); }, itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text(context.l10n.edit)), PopupMenuItem(value: 'delete', child: Text(context.l10n.delete))])));
      }),
    ));
  }

  static Future<void> _form(BuildContext context, WidgetRef ref, [AdminUser? user]) async {
    final key = GlobalKey<FormState>();
    final username = TextEditingController(text: user?.username);
    final email = TextEditingController(text: user?.email);
    final phone = TextEditingController(text: user?.phone);
    final password = TextEditingController();
    var role = user?.role ?? 'admin';
    final payload = await showDialog<Map<String, dynamic>>(context: context, builder: (context) => StatefulBuilder(builder: (_, update) => AlertDialog(title: Text(user == null ? context.l10n.addAdmin : context.l10n.editAdmin), content: Form(key: key, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextFormField(controller: username, validator: (v) => requiredText(context, v), decoration: InputDecoration(labelText: context.l10n.username)), TextFormField(controller: email, validator: (v) => requiredText(context, v), decoration: InputDecoration(labelText: context.l10n.email)), TextFormField(controller: phone, decoration: InputDecoration(labelText: context.l10n.phone)), if (user == null) TextFormField(controller: password, obscureText: true, validator: (v) => requiredText(context, v), decoration: InputDecoration(labelText: context.l10n.password)), DropdownButtonFormField<String>(initialValue: role, decoration: InputDecoration(labelText: context.l10n.role), items: [('admin', context.l10n.admin), ('customer', context.l10n.user)].map((e) => DropdownMenuItem(value: e.$1, child: Text(e.$2))).toList(), onChanged: (v) => update(() => role = v ?? role))]))), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: () { if (!key.currentState!.validate()) return; Navigator.pop(context, {'username': username.text.trim(), 'email': email.text.trim(), 'phone': phone.text.trim(), if (user == null) 'password': password.text, 'role': role}); }, child: Text(context.l10n.save))])));
    if (payload == null || !context.mounted) return;
    try { if (user == null) { await ref.read(apiServiceProvider).post('auth/signup', payload); } else { await ref.read(apiServiceProvider).patch('users/${user.id}', payload); } ref.invalidate(adminsProvider); } catch (e) { if (context.mounted) showMessage(context, localizedApiError(context, e), error: true); }
  }

  static Future<void> _delete(BuildContext context, WidgetRef ref, AdminUser user) async {
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(context.l10n.delete), content: Text(user.username), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.delete))]));
    if (ok != true || !context.mounted) return;
    try { await ref.read(apiServiceProvider).delete('users/${user.id}'); ref.invalidate(adminsProvider); } catch (e) { if (context.mounted) showMessage(context, localizedApiError(context, e), error: true); }
  }
}
