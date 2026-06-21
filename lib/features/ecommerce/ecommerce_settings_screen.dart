import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/api_service.dart';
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

class EcommerceSettingsScreen extends StatelessWidget {
  const EcommerceSettingsScreen({this.initialTab = 0, super.key});
  final int initialTab;
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 4,
    initialIndex: initialTab,
    child: AppShell(
      title: 'E-commerce settings',
      child: Column(
        children: [
          const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Categories'),
              Tab(text: 'General'),
              Tab(text: 'Shipping'),
              Tab(text: 'Home page'),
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
          ? const EmptyState('No categories available')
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
                    subtitle: Text(shown ? 'Visible on website' : 'Hidden'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            ElevatedButton(
                              onPressed: () =>
                                  _save(context, ref, id, setting, !shown),
                              child: Text(
                                shown ? 'Hide from website' : 'Show on website',
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () => _reset(context, ref, id),
                              child: const Text('Reset settings'),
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
      if (context.mounted) showMessage(context, apiError(e), error: true);
    }
  }

  Future<void> _reset(BuildContext context, WidgetRef ref, String id) async {
    try {
      await ref.read(apiServiceProvider).delete('ecommerce-settings/$id');
      ref.invalidate(ecommerceCategoriesProvider);
    } catch (e) {
      if (context.mounted) showMessage(context, apiError(e), error: true);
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
  bool initialized = false;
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
          currency.text = '${data['currency'] ?? 'EGP'}';
        }
        return ListView(
          children: [
            SectionCard(
              child: Form(
                key: key,
                child: Column(
                  children: [
                    TextFormField(
                      controller: logo,
                      decoration: const InputDecoration(
                        labelText: 'Main logo (URL or base64)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: color,
                      validator: (v) =>
                          RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(v ?? '')
                          ? null
                          : 'Use a six-digit hex color',
                      decoration: const InputDecoration(
                        labelText: 'Main color',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: minimum,
                      validator: nonNegative,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Free shipping minimum amount',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: currency,
                      validator: (v) =>
                          RegExp(r'^[A-Za-z]{3}$').hasMatch(v ?? '')
                          ? null
                          : 'Use a three-letter currency code',
                      maxLength: 3,
                      decoration: const InputDecoration(labelText: 'Currency'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        child: const Text('Save general settings'),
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

  Future<void> _save() async {
    if (!key.currentState!.validate()) return;
    try {
      await ref.read(apiServiceProvider).put('ecommerce-settings/general', {
        'mainLogo': logo.text,
        'mainColor': color.text,
        'freeShippingMinimumAmount': num.parse(minimum.text),
        'currency': currency.text.toUpperCase(),
      });
      ref.invalidate(generalSettingsProvider);
      if (mounted) showMessage(context, 'General settings saved');
    } catch (e) {
      if (mounted) showMessage(context, apiError(e), error: true);
    }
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
                    'Government shipping fees',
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
                  label: const Text('Add'),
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
                          decoration: const InputDecoration(
                            labelText: 'Government',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: row.$2,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Shipping fees',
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
              child: const Text('Save shipping fees'),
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
      showMessage(context, 'Complete all shipping rows', error: true);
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
      if (mounted) showMessage(context, 'Shipping fees saved');
    } catch (e) {
      if (mounted) showMessage(context, apiError(e), error: true);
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
          const Text(
            'Choose categories displayed on the storefront home page.',
          ),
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
                  showMessage(context, 'Home page categories saved');
                }
              } catch (e) {
                if (context.mounted) {
                  showMessage(context, apiError(e), error: true);
                }
              }
            },
            child: const Text('Save home page categories'),
          ),
        ],
      ),
    );
  }
}
