import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../theme/app_theme.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    required this.title,
    required this.child,
    this.actions = const [],
    super.key,
  });
  final String title;
  final Widget child;
  final List<Widget> actions;

  static const destinations = <({String label, String path, IconData icon})>[
    (label: 'Dashboard', path: '/', icon: Icons.dashboard_outlined),
    (label: 'Customers', path: '/customers', icon: Icons.people_outline),
    (label: 'Selling', path: '/selling', icon: Icons.point_of_sale_outlined),
    (
      label: 'Credit sales',
      path: '/credit-sales',
      icon: Icons.credit_score_outlined,
    ),
    (
      label: 'Invoices',
      path: '/invoice-history',
      icon: Icons.receipt_long_outlined,
    ),
    (
      label: 'Profit report',
      path: '/profit-report',
      icon: Icons.bar_chart_outlined,
    ),
    (
      label: 'Admins',
      path: '/admins',
      icon: Icons.admin_panel_settings_outlined,
    ),
    (
      label: 'E-commerce',
      path: '/ecommerce-settings',
      icon: Icons.storefront_outlined,
    ),
    (
      label: 'Website images',
      path: '/website-images',
      icon: Icons.image_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final current = GoRouterState.of(context).uri.path;
    final body = SafeArea(
      child: Padding(padding: EdgeInsets.all(wide ? 28 : 16), child: child),
    );
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.inventory_2_outlined, color: AppColors.orange),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontFamily: 'Azonix', fontSize: 17),
              ),
            ),
          ],
        ),
        actions: [
          ...actions,
          IconButton(
            tooltip: 'Change language',
            onPressed: () => ref
                .read(appSettingsProvider.notifier)
                .setLanguage(
                  ref.read(appSettingsProvider).language == 'en' ? 'ar' : 'en',
                ),
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: ref.read(appSettingsProvider.notifier).toggleTheme,
            icon: Icon(
              ref.watch(appSettingsProvider).darkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      drawer: wide
          ? null
          : Drawer(
              child: SafeArea(child: _Navigation(current: current)),
            ),
      body: Row(
        children: [
          if (wide) SizedBox(width: 230, child: _Navigation(current: current)),
          if (wide) const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation({required this.current});
  final String current;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        child: Image.asset(
          'assets/images/kapo.jpeg',
          height: 90,
          fit: BoxFit.contain,
        ),
      ),
      for (final item in AppShell.destinations)
        ListTile(
          selected: item.path == '/'
              ? current == '/'
              : current.startsWith(item.path),
          selectedColor: AppColors.textDark,
          selectedTileColor: AppColors.orange,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          leading: Icon(item.icon),
          title: Text(item.label),
          onTap: () {
            Navigator.maybePop(context);
            context.go(item.path);
          },
        ),
    ],
  );
}
