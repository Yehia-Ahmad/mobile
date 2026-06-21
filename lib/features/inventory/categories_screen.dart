import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/services/api_service.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    return AppShell(
      title: 'Inventory',
      actions: [
        IconButton(
          onPressed: () => _edit(context, ref),
          icon: const Icon(Icons.add),
        ),
      ],
      child: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorState(e, onRetry: () => ref.invalidate(categoriesProvider)),
        data: (items) => items.isEmpty
            ? const EmptyState('No categories found')
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 320,
                  mainAxisExtent: 150,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => Card(
                  child: InkWell(
                    onTap: () => context.go(
                      '/categories/${items[i].id}',
                      extra: items[i].name,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.category_outlined, size: 32),
                          const Spacer(),
                          Text(
                            items[i].name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${items[i].specifications.length} specifications',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final key = GlobalKey<FormState>();
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add category'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: requiredText,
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
    if (save != true || !context.mounted) return;
    try {
      await ref.read(apiServiceProvider).post('categories', {
        'name': name.text,
        'specifications': <String>[],
      });
      ref.invalidate(categoriesProvider);
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }
}
