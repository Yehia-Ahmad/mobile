import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class WebsiteImagesScreen extends ConsumerWidget {
  const WebsiteImagesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(websiteImagesProvider);
    return AppShell(
      title: context.l10n.websiteImages,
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
            ? EmptyState(context.l10n.noWebsiteImages)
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
                                      '${_targetLabel(context, item.targetType)} • ${item.isActive ? context.l10n.active : context.l10n.inactive}',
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
            item == null
                ? context.l10n.addWebsiteImage
                : context.l10n.editWebsiteImage,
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
                        final required = requiredText(context, v);
                        if (required != null) return required;
                        return v!.length > 150
                            ? context.l10n.maximumCharacters(150)
                            : null;
                      },
                      decoration: InputDecoration(
                        labelText: context.l10n.title,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: InputDecoration(
                        labelText: context.l10n.targetType,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'category',
                          child: Text(context.l10n.category),
                        ),
                        DropdownMenuItem(
                          value: 'product',
                          child: Text(context.l10n.product),
                        ),
                        DropdownMenuItem(
                          value: 'both',
                          child: Text(context.l10n.both),
                        ),
                        DropdownMenuItem(
                          value: 'price',
                          child: Text(context.l10n.maximumPrice),
                        ),
                      ],
                      onChanged: (v) => update(() => type = v!),
                    ),
                    if (type == 'price') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: maxPrice,
                        validator: (value) => nonNegative(context, value),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.l10n.maximumPrice,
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
                        base64Image == null
                            ? context.l10n.chooseImage
                            : context.l10n.imageSelected,
                      ),
                    ),
                    SwitchListTile(
                      value: active,
                      onChanged: (v) => update(() => active = v),
                      title: Text(context.l10n.active),
                    ),
                  ],
                ),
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
                if (!key.currentState!.validate() ||
                    (item == null && base64Image == null)) {
                  if (base64Image == null && item == null) {
                    showMessage(
                      context,
                      context.l10n.imageRequired,
                      error: true,
                    );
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
              child: Text(context.l10n.save),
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
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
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
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  String _targetLabel(BuildContext context, String type) => switch (type) {
    'category' => context.l10n.category,
    'product' => context.l10n.product,
    'both' => context.l10n.both,
    'price' => context.l10n.maximumPrice,
    _ => type,
  };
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
