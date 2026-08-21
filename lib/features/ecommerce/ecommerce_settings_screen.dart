import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config/environment.dart';
import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

final ecommerceCategoriesProvider = FutureProvider<List<Json>>(
  (ref) async => extractList(
    await ref.watch(apiServiceProvider).get('ecommerce-settings/categories'),
    const ['categories', 'data.categories', 'data'],
  ).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
);
final generalSettingsProvider = FutureProvider<Json>(
  (ref) async => extractObject(
    await ref.watch(apiServiceProvider).get('ecommerce-settings/general'),
  ),
);
final shippingSettingsProvider = FutureProvider<Json>(
  (ref) async => extractObject(
    await ref
        .watch(apiServiceProvider)
        .get('ecommerce-settings/shipping/governments'),
  ),
);

String _label(BuildContext context, String ar, String en) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

class EcommerceSettingsScreen extends StatelessWidget {
  const EcommerceSettingsScreen({this.initialTab = 0, super.key});
  final int initialTab;
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 4,
    initialIndex: initialTab,
    child: AppShell(
      title: context.l10n.ecommerceSettings,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: context.l10n.categoriesTab),
              Tab(text: context.l10n.generalTab),
              Tab(text: context.l10n.shippingTab),
              Tab(text: context.l10n.homePageTab),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: TabBarView(
              children: [
                _CategoriesTab(),
                _GeneralTab(),
                _ShippingTab(),
                _HomePageTab(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CategoriesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(ecommerceCategoriesProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorState(
        e,
        onRetry: () => ref.invalidate(ecommerceCategoriesProvider),
      ),
      data: (items) => items.isEmpty
          ? EmptyState(context.l10n.noCategoriesAvailable)
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final raw = items[i];
                final category = raw['category'] is Map
                    ? Map<String, dynamic>.from(raw['category'] as Map)
                    : raw;
                final setting = raw['setting'] is Map
                    ? Map<String, dynamic>.from(raw['setting'] as Map)
                    : raw;
                final id =
                    (category['_id'] ??
                            category['id'] ??
                            raw['categoryId'] ??
                            '')
                        .toString();
                final shown = setting['showOnWebsite'] == true;
                return Card(
                  child: ExpansionTile(
                    title: Text(
                      '${category['name'] ?? setting['categoryName'] ?? ''}',
                    ),
                    subtitle: Text(
                      shown
                          ? context.l10n.visibleOnWebsite
                          : context.l10n.hidden,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            ElevatedButton(
                              onPressed: () =>
                                  _save(context, ref, id, setting, !shown),
                              child: Text(
                                shown
                                    ? context.l10n.hideFromWebsite
                                    : context.l10n.showOnWebsite,
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () => _reset(context, ref, id),
                              child: Text(context.l10n.resetSettings),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    String id,
    Json setting,
    bool shown,
  ) async {
    try {
      await ref.read(apiServiceProvider).put('ecommerce-settings/$id', {
        'showOnWebsite': shown,
        'productIds': extractList(
          setting['selectedProducts'] ?? setting['productIds'],
        ).map((e) => e is Map ? e['_id'] ?? e['id'] : e).toList(),
        'filters': extractList(setting['filters']),
      });
      ref.invalidate(ecommerceCategoriesProvider);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _reset(BuildContext context, WidgetRef ref, String id) async {
    try {
      await ref.read(apiServiceProvider).delete('ecommerce-settings/$id');
      ref.invalidate(ecommerceCategoriesProvider);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}

class _GeneralTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_GeneralTab> createState() => _GeneralTabState();
}

class _GeneralTabState extends ConsumerState<_GeneralTab> {
  final key = GlobalKey<FormState>();
  final logo = TextEditingController();
  final color = TextEditingController();
  final minimum = TextEditingController();
  final currency = TextEditingController();
  final walletPhone = TextEditingController();
  final instapayLink = TextEditingController();
  bool initialized = false;

  @override
  void dispose() {
    logo.dispose();
    color.dispose();
    minimum.dispose();
    currency.dispose();
    walletPhone.dispose();
    instapayLink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(generalSettingsProvider);
    return settings.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          ErrorState(e, onRetry: () => ref.invalidate(generalSettingsProvider)),
      data: (data) {
        if (!initialized) {
          initialized = true;
          logo.text = '${data['mainLogo'] ?? ''}';
          color.text = '${data['mainColor'] ?? '#F4D80A'}';
          minimum.text = '${data['freeShippingMinimumAmount'] ?? 0}';
          currency.text =
              '${data['currencyCode'] ?? data['currency'] ?? 'EGP'}';
          walletPhone.text = '${data['walletPhone'] ?? ''}';
          instapayLink.text = '${data['instapayLink'] ?? ''}';
        }
        return ListView(
          children: [
            SectionCard(
              child: Form(
                key: key,
                child: Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.l10n.mainLogo,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 180,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: logo.text.isEmpty
                          ? const Icon(Icons.image_outlined, size: 56)
                          : _MainLogoPreview(logo.text),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _pickLogo,
                        icon: const Icon(Icons.upload),
                        label: Text(
                          logo.text.isEmpty
                              ? context.l10n.chooseImage
                              : context.l10n.imageSelected,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: color,
                      validator: (v) =>
                          RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(v ?? '')
                          ? null
                          : context.l10n.sixDigitHexColor,
                      decoration: InputDecoration(
                        labelText: context.l10n.mainColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: minimum,
                      validator: (value) => nonNegative(context, value),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.l10n.freeShippingMinimum,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: currency,
                      validator: (v) =>
                          RegExp(r'^[A-Za-z]{3}$').hasMatch(v ?? '')
                          ? null
                          : context.l10n.threeLetterCurrency,
                      maxLength: 3,
                      decoration: InputDecoration(
                        labelText: context.l10n.currency,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: walletPhone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: _label(
                          context,
                          'رقم المحفظة',
                          'Wallet phone',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: instapayLink,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: _label(
                          context,
                          'رابط إنستاباي',
                          'Instapay link',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        child: Text(context.l10n.saveGeneralSettings),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickLogo() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    final extension = image.name.split('.').last.toLowerCase();
    final mimeSubtype = extension == 'jpg' ? 'jpeg' : extension;
    if (!mounted) return;
    setState(() {
      logo.text = 'data:image/$mimeSubtype;base64,${base64Encode(bytes)}';
    });
  }

  Future<void> _save() async {
    if (!key.currentState!.validate()) return;
    try {
      await ref.read(apiServiceProvider).put('ecommerce-settings/general', {
        'mainLogo': logo.text,
        'mainColor': color.text,
        'freeShippingMinimumAmount': num.parse(minimum.text),
        'currencyCode': currency.text.toUpperCase(),
        'walletPhone': walletPhone.text.trim(),
        'instapayLink': instapayLink.text.trim(),
      });
      ref.invalidate(generalSettingsProvider);
      if (mounted) showMessage(context, context.l10n.generalSettingsSaved);
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}

class _MainLogoPreview extends StatelessWidget {
  const _MainLogoPreview(this.source);

  final String source;

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('data:') && source.contains(',')) {
      try {
        final metadata = source.substring(0, source.indexOf(','));
        final bytes = base64Decode(source.split(',').last);
        if (metadata.contains('image/svg+xml')) {
          return SvgPicture.memory(bytes, fit: BoxFit.contain);
        }
        return Image.memory(
          bytes,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image, size: 56),
        );
      } catch (_) {
        return const Icon(Icons.broken_image, size: 56);
      }
    }

    final resolvedSource = source.startsWith('http')
        ? source
        : Uri.parse(Environment.apiBaseUrl).resolve(source).toString();
    if (Uri.tryParse(resolvedSource)?.hasScheme == true) {
      if (Uri.parse(resolvedSource).path.toLowerCase().endsWith('.svg')) {
        return SvgPicture.network(
          resolvedSource,
          fit: BoxFit.contain,
          placeholderBuilder: (_) =>
              const Center(child: CircularProgressIndicator()),
        );
      }
      return Image.network(
        resolvedSource,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image, size: 56),
      );
    }

    return const Icon(Icons.broken_image, size: 56);
  }
}

class _ShippingTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ShippingTab> createState() => _ShippingTabState();
}

class _ShippingTabState extends ConsumerState<_ShippingTab> {
  final rows = <(TextEditingController, TextEditingController)>[];
  bool initialized = false;
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(shippingSettingsProvider);
    return settings.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorState(
        e,
        onRetry: () => ref.invalidate(shippingSettingsProvider),
      ),
      data: (data) {
        if (!initialized) {
          initialized = true;
          for (final raw in extractList(data['governmentFees'])) {
            final m = raw as Map;
            rows.add((
              TextEditingController(text: '${m['government'] ?? ''}'),
              TextEditingController(text: '${m['shippingFees'] ?? 0}'),
            ));
          }
        }
        return ListView(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.governmentShippingFees,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => setState(
                    () => rows.add((
                      TextEditingController(),
                      TextEditingController(text: '0'),
                    )),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.add),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final row in rows)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: row.$1,
                          decoration: InputDecoration(
                            labelText: context.l10n.government,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: row.$2,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: context.l10n.shippingFees,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => rows.remove(row)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _save,
              child: Text(context.l10n.saveShippingFees),
            ),
          ],
        );
      },
    );
  }

  Future<void> _save() async {
    if (rows.any(
      (r) => r.$1.text.trim().isEmpty || (num.tryParse(r.$2.text) ?? -1) < 0,
    )) {
      showMessage(context, context.l10n.completeShippingRows, error: true);
      return;
    }
    try {
      await ref.read(apiServiceProvider).put(
        'ecommerce-settings/shipping/governments',
        {
          'governmentFees': rows
              .map(
                (r) => {
                  'government': r.$1.text.trim(),
                  'shippingFees': num.parse(r.$2.text),
                },
              )
              .toList(),
        },
      );
      ref.invalidate(shippingSettingsProvider);
      if (mounted) showMessage(context, context.l10n.shippingFeesSaved);
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}

class _HomePageTab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_HomePageTab> createState() => _HomePageTabState();
}

class _HomePageTabState extends ConsumerState<_HomePageTab> {
  final selected = <String>{};
  bool loaded = false;
  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    return categories.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          ErrorState(e, onRetry: () => ref.invalidate(categoriesProvider)),
      data: (items) => ListView(
        children: [
          Text(context.l10n.homePageCategoriesHelp),
          const SizedBox(height: 10),
          for (final item in items)
            CheckboxListTile(
              value: selected.contains(item.id),
              title: Text(item.name),
              onChanged: (v) => setState(() {
                if (v == true) {
                  selected.add(item.id);
                } else {
                  selected.remove(item.id);
                }
              }),
            ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref.read(apiServiceProvider).put(
                  'ecommerce-settings/home-page/categories',
                  {'categoryIds': selected.toList()},
                );
                if (context.mounted) {
                  showMessage(context, context.l10n.homePageCategoriesSaved);
                }
              } catch (e) {
                if (context.mounted) {
                  showMessage(
                    context,
                    localizedApiError(context, e),
                    error: true,
                  );
                }
              }
            },
            child: Text(context.l10n.saveHomePageCategories),
          ),
        ],
      ),
    );
  }
}
