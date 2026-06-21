import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/app_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const cards = [
      (
        'Inventory',
        'Browse categories and manage stock.',
        '/categories',
        Icons.inventory_2_outlined,
      ),
      (
        'Products',
        'Sell products and inspect invoice history.',
        '/selling',
        Icons.shopping_cart_outlined,
      ),
      (
        'Customers',
        'Manage customers and their credit history.',
        '/customers',
        Icons.people_outline,
      ),
      (
        'E-commerce settings',
        'Configure storefront, shipping and images.',
        '/ecommerce-settings',
        Icons.storefront_outlined,
      ),
    ];
    return AppShell(
      title: 'KAPOMATIC',
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/images/kapo.jpeg', height: 180),
                    const Text(
                      'KAPOMATIC',
                      style: TextStyle(
                        fontFamily: 'Azonix',
                        fontSize: 28,
                        color: AppColors.darkOrange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Inventory and sales management system'),
                    const SizedBox(height: 28),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth > 760
                            ? (constraints.maxWidth - 48) / 4
                            : constraints.maxWidth > 480
                            ? (constraints.maxWidth - 16) / 2
                            : constraints.maxWidth;
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            for (final item in cards)
                              SizedBox(
                                width: width,
                                child: _HomeCard(
                                  title: item.$1,
                                  description: item.$2,
                                  route: item.$3,
                                  icon: item.$4,
                                ),
                              ),
                          ],
                        );
                      },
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
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.title,
    required this.description,
    required this.route,
    required this.icon,
  });
  final String title;
  final String description;
  final String route;
  final IconData icon;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.go(route),
    borderRadius: BorderRadius.circular(14),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 34, color: AppColors.darkOrange),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(fontFamily: 'Azonix', fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(description, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}
