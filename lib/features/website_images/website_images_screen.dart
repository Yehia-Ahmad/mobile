import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class WebsiteImagesScreen extends ConsumerWidget {
  const WebsiteImagesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(websiteImagesProvider);
    return AppShell(
      title: 'Website images',
      actions: [
        IconButton(
          onPressed: () => _form(context, ref),
          icon: const Icon(Icons.add_photo_alternate_outlined),
        ),
      ],
      child: images.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorState(e, onRetry: () => ref.invalidate(websiteImagesProvider)),
        data: (items) => items.isEmpty
            ? const EmptyState('No website images')
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 360,
                  mainAxisExtent: 280,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: _Preview(item.image),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${item.targetType} • ${item.isActive ? 'Active' : 'Inactive'}',
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'edit') _form(context, ref, item);
                                  if (v == 'delete') {
                                    _delete(context, ref, item);
                                  }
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
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _form(
    BuildContext context,
    WidgetRef ref, [
    WebsiteImageModel? item,
  ]) async {
    final title = TextEditingController(text: item?.title);
    final maxPrice = TextEditingController();
    String type = item?.targetType ?? 'category';
    bool active = item?.isActive ?? true;
    String? base64Image;
    final key = GlobalKey<FormState>();
    final payload = await showDialog<Json>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (_, update) => AlertDialog(
          title: Text(
            item == null ? 'Add website image' : 'Edit website image',
          ),
          content: SizedBox(
            width: 480,
            child: Form(
              key: key,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(
                      controller: title,
                      validator: (v) {
                        final required = requiredText(v);
                        if (required != null) return required;
                        return v!.length > 150
                            ? 'Maximum 150 characters'
                            : null;
                      },
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(
                        labelText: 'Target type',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'category',
                          child: Text('Category'),
                        ),
                        DropdownMenuItem(
                          value: 'product',
                          child: Text('Product'),
                        ),
                        DropdownMenuItem(value: 'both', child: Text('Both')),
                        DropdownMenuItem(
                          value: 'price',
                          child: Text('Maximum price'),
                        ),
                      ],
                      onChanged: (v) => update(() => type = v!),
                    ),
                    if (type == 'price') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: maxPrice,
                        validator: nonNegative,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Maximum price',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final file = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                        );
                        if (file != null) {
                          base64Image =
                              'data:image/${file.path.split('.').last};base64,${base64Encode(await File(file.path).readAsBytes())}';
                          update(() {});
                        }
                      },
                      icon: const Icon(Icons.upload),
                      label: Text(
                        base64Image == null ? 'Choose image' : 'Image selected',
                      ),
                    ),
                    SwitchListTile(
                      value: active,
                      onChanged: (v) => update(() => active = v),
                      title: const Text('Active'),
                    ),
                  ],
                ),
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
                if (!key.currentState!.validate() ||
                    (item == null && base64Image == null)) {
                  if (base64Image == null && item == null) {
                    showMessage(context, 'An image is required', error: true);
                  }
                  return;
                }
                Navigator.pop(context, {
                  'title': title.text.trim(),
                  'imageBase64': ?base64Image,
                  'targetType': type,
                  if (type == 'price') 'maxPrice': num.parse(maxPrice.text),
                  'isActive': active,
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (payload == null || !context.mounted) return;
    try {
      if (item == null) {
        await ref.read(apiServiceProvider).post('website-images', payload);
      } else {
        await ref
            .read(apiServiceProvider)
            .put('website-images/${item.id}', payload);
      }
      ref.invalidate(websiteImagesProvider);
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    WebsiteImageModel item,
  ) async {
    try {
      await ref.read(apiServiceProvider).delete('website-images/${item.id}');
      ref.invalidate(websiteImagesProvider);
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.source);
  final String source;
  @override
  Widget build(BuildContext context) {
    try {
      if (source.startsWith('data:')) {
        return Image.memory(
          base64Decode(source.split(',').last),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image, size: 60),
        );
      }
      if (source.startsWith('http')) {
        return Image.network(
          source,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image, size: 60),
        );
      }
    } catch (_) {}
    return const Center(child: Icon(Icons.image_outlined, size: 60));
  }
}
