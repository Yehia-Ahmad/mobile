import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/notifications/push_notifications.dart';
import '../../core/state/app_state.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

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
          const _OrderNotificationsButton(),
          PopupMenuButton<String>(
            tooltip: context.l10n.changeLanguage,
            icon: const Icon(Icons.language),
            onSelected: ref.read(appSettingsProvider.notifier).setLanguage,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'en',
                child: Row(
                  children: [
                    if (ref.read(appSettingsProvider).language == 'en')
                      const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    Text(context.l10n.english),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'ar',
                child: Row(
                  children: [
                    if (ref.read(appSettingsProvider).language == 'ar')
                      const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    Text(context.l10n.arabic),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            tooltip: context.l10n.toggleTheme,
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

class _OrderNotificationsButton extends ConsumerWidget {
  const _OrderNotificationsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(orderNotificationsProvider);
    final active = notifications.available && notifications.enabled;
    return IconButton(
      tooltip: !notifications.available
          ? context.l10n.orderNotificationsUnavailable
          : notifications.enabled
          ? context.l10n.disableOrderNotifications
          : context.l10n.enableOrderNotifications,
      onPressed: !notifications.available || notifications.busy
          ? null
          : () => _toggle(context, ref, !notifications.enabled),
      icon: Icon(
        active ? Icons.notifications_active : Icons.notifications_off_outlined,
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool enable) async {
    try {
      await ref.read(orderNotificationsProvider.notifier).setEnabled(enable);
      if (context.mounted) {
        showMessage(
          context,
          enable
              ? context.l10n.orderNotificationsEnabled
              : context.l10n.orderNotificationsDisabled,
        );
      }
    } on OrderNotificationsPermissionDenied {
      if (context.mounted) {
        showMessage(
          context,
          context.l10n.orderNotificationsPermissionDenied,
          error: true,
        );
      }
    } catch (e) {
      if (context.mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation({required this.current});
  final String current;
  @override
  Widget build(BuildContext context) {
    final destinations = <({String label, String path, IconData icon})>[
      (
        label: context.l10n.dashboard,
        path: '/',
        icon: Icons.dashboard_outlined,
      ),
      (label: Localizations.localeOf(context).languageCode == 'ar' ? 'المتجر' : 'Storefront', path: '/storefront', icon: Icons.shopping_bag_outlined),
      (
        label: context.l10n.customers,
        path: '/customers',
        icon: Icons.people_outline,
      ),
      (label: context.l10n.admins, path: '/admins', icon: Icons.admin_panel_settings_outlined),
      (
        label: context.l10n.selling,
        path: '/selling',
        icon: Icons.point_of_sale_outlined,
      ),
      (
        label: context.l10n.creditSales,
        path: '/credit-sales',
        icon: Icons.credit_score_outlined,
      ),
      (
        label: context.l10n.invoices,
        path: '/invoice-history',
        icon: Icons.receipt_long_outlined,
      ),
      (
        label: context.l10n.profitReport,
        path: '/profit-report',
        icon: Icons.bar_chart_outlined,
      ),
      (
        label: context.l10n.ecommerce,
        path: '/ecommerce-settings',
        icon: Icons.storefront_outlined,
      ),
      (
        label: context.l10n.websiteImages,
        path: '/website-images',
        icon: Icons.image_outlined,
      ),
      (
        label: Localizations.localeOf(context).languageCode == 'ar'
            ? 'طلبات الموقع'
            : 'Website orders',
        path: '/website-orders',
        icon: Icons.shopping_bag_outlined,
      ),
      (label: Localizations.localeOf(context).languageCode == 'ar' ? 'المرتجعات' : 'Returns', path: '/returns', icon: Icons.assignment_return_outlined),
    ];
    return ListView(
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
        for (final item in destinations)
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
}
