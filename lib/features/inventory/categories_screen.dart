import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';
import 'seo_fields_form.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    return AppShell(
      title: context.l10n.inventory,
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
            ? EmptyState(context.l10n.noCategoriesFound)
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
                          Row(children: [Expanded(child: Text(items[i].name, style: Theme.of(context).textTheme.titleMedium)), PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') _edit(context, ref, items[i]); if (v == 'delete') _delete(context, ref, items[i]); }, itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text(context.l10n.edit)), PopupMenuItem(value: 'delete', child: Text(context.l10n.delete))])]),
                          Text(
                            context.l10n.specificationCount(
                              items[i].specifications.length,
                            ),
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

  Future<void> _edit(BuildContext context, WidgetRef ref, [Category? category]) async {
    Json? existing;
    if (category != null) {
      try { existing = extractObject(await ref.read(apiServiceProvider).get('categories/${category.id}')); } catch (e) { if (context.mounted) showMessage(context, localizedApiError(context, e), error: true); return; }
    }
    final result = await showDialog<Json>(context: context, builder: (_) => CategoryFormDialog(initial: existing, category: category));
    if (result == null || !context.mounted) return;
    try {
      if (category == null) {
        await ref.read(apiServiceProvider).createCategory(result);
      } else {
        await ref.read(apiServiceProvider).updateCategory(category.id, result);
      }
      ref.invalidate(categoriesProvider);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Category category) async {
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(context.l10n.delete), content: Text(category.name), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.delete))]));
    if (ok != true || !context.mounted) return;
    try { await ref.read(apiServiceProvider).delete('categories/${category.id}'); ref.invalidate(categoriesProvider); } catch (e) { if (context.mounted) showMessage(context, localizedApiError(context, e), error: true); }
  }
}

class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({this.category, this.initial, super.key});
  final Category? category;
  final Json? initial;
  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final seoKey = GlobalKey<SeoFieldsFormState>();
  final name = TextEditingController();
  final specs = <Map<String, TextEditingController>>[];
  String? imageBase64;
  @override
  void initState() {
    super.initState();
    name.text = '${widget.initial?['name'] ?? widget.category?.name ?? ''}';
    final raw = widget.initial?['specifications'];
    if (raw is List) for (final item in raw.whereType<Map>()) specs.add({'name': TextEditingController(text: '${item['name'] ?? item['title'] ?? ''}'), 'value': TextEditingController(text: '${item['value'] ?? ''}')});
  }
  @override
  void dispose() { name.dispose(); for (final row in specs) { for (final c in row.values) c.dispose(); } super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.category == null ? context.l10n.addCategory : context.l10n.edit),
    content: SizedBox(width: 560, child: SingleChildScrollView(child: Column(children: [TextField(controller: name, decoration: InputDecoration(labelText: context.l10n.name)), const SizedBox(height: 10), OutlinedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.upload), label: Text(imageBase64 == null ? context.l10n.chooseImage : context.l10n.imageSelected)), const SizedBox(height: 10), for (final row in specs) Row(children: [Expanded(child: TextField(controller: row['name'], decoration: const InputDecoration(labelText: 'Specification name'))), const SizedBox(width: 8), Expanded(child: TextField(controller: row['value'], decoration: const InputDecoration(labelText: 'Value'))), IconButton(onPressed: () => setState(() { for (final c in row.values) c.dispose(); specs.remove(row); }), icon: const Icon(Icons.remove_circle_outline))]), Align(alignment: AlignmentDirectional.centerStart, child: TextButton.icon(onPressed: () => setState(() => specs.add({'name': TextEditingController(), 'value': TextEditingController()})), icon: const Icon(Icons.add), label: const Text('Add specification'))), SeoFieldsForm(key: seoKey, entityName: 'Category', initial: widget.initial)]))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: _save, child: Text(context.l10n.save))],
  );
  Future<void> _pickImage() async { final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85); if (file == null) return; final encoded = 'data:image/${file.path.split('.').last};base64,${base64Encode(await File(file.path).readAsBytes())}'; if (mounted) setState(() => imageBase64 = encoded); }
  void _save() { if (name.text.trim().isEmpty || !seoKey.currentState!.validate(context)) { showMessage(context, context.l10n.requiredField, error: true); return; } final payload = <String, dynamic>{'name': name.text.trim(), 'specifications': specs.map((row) => {'name': row['name']!.text.trim(), 'value': row['value']!.text.trim()}).where((row) => row['name']!.isNotEmpty).toList(), ...seoKey.currentState!.toPayload()}; if (imageBase64 != null) payload['imageBase64'] = imageBase64; Navigator.pop(context, payload); }
}
