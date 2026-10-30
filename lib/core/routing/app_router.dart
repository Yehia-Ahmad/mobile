import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../features/customers/customer_detail_screen.dart';
import '../../features/customers/customers_screen.dart';
import '../../features/admin/admins_screen.dart';
import '../../features/ecommerce/ecommerce_settings_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/inventory/categories_screen.dart';
import '../../features/inventory/category_detail_screen.dart';
import '../../features/inventory/product_edit_screen.dart';
import '../../features/sales/invoice_history_screen.dart';
import '../../features/sales/profit_report_screen.dart';
import '../../features/sales/sale_form_screen.dart';
import '../../features/website_images/website_images_screen.dart';
import '../../features/website_orders/website_orders_screen.dart';
import '../../features/returns/returns_screen.dart';
import '../../features/storefront/storefront_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(path: '/home', redirect: (_, _) => '/'),
    GoRoute(path: '/categories', builder: (_, _) => const CategoriesScreen()),
    GoRoute(
      path: '/categories/:id',
      builder: (_, state) => CategoryDetailScreen(
        id: state.pathParameters['id']!,
        name: state.extra as String?,
      ),
    ),
    GoRoute(
      path: '/products/edit/:id',
      builder: (_, state) => ProductEditScreen(
        id: state.pathParameters['id']!,
        initial: state.extra as Product?,
      ),
    ),
    GoRoute(path: '/customers', builder: (_, _) => const CustomersScreen()),
    GoRoute(path: '/admins', builder: (_, _) => const AdminsScreen()),
    GoRoute(
      path: '/customers/:id',
      builder: (_, state) => CustomerDetailScreen(
        id: state.pathParameters['id']!,
        customer: state.extra as Customer?,
      ),
    ),
    GoRoute(path: '/selling', builder: (_, _) => const SaleFormScreen()),
    GoRoute(
      path: '/credit-sales/new',
      builder: (_, _) => const SaleFormScreen(credit: true),
    ),
    GoRoute(
      path: '/credit-sales',
      builder: (_, _) => const InvoiceHistoryScreen(credit: true),
    ),
    GoRoute(
      path: '/invoice-history',
      builder: (_, _) => const InvoiceHistoryScreen(),
    ),
    GoRoute(
      path: '/profit-report',
      builder: (_, _) => const ProfitReportScreen(),
    ),
    GoRoute(
      path: '/products/profit-report',
      redirect: (_, _) => '/profit-report',
    ),
    GoRoute(
      path: '/ecommerce-settings',
      builder: (_, _) => const EcommerceSettingsScreen(),
    ),
    GoRoute(
      path: '/ecommerce-settings/shipping/general',
      builder: (_, _) => const EcommerceSettingsScreen(initialTab: 1),
    ),
    GoRoute(
      path: '/ecommerce-settings/shipping/governments',
      builder: (_, _) => const EcommerceSettingsScreen(initialTab: 2),
    ),
    GoRoute(
      path: '/website-images',
      builder: (_, _) => const WebsiteImagesScreen(),
    ),
    GoRoute(
      path: '/website-orders',
      builder: (_, _) => const WebsiteOrdersScreen(),
    ),
    GoRoute(path: '/returns', builder: (_, _) => const ReturnsScreen()),
    GoRoute(path: '/storefront', builder: (_, _) => const StorefrontScreen()),
    GoRoute(path: '/storefront/search/:query', builder: (_, state) => StorefrontScreen(search: Uri.decodeComponent(state.pathParameters['query']!))),
    GoRoute(path: '/storefront/category/:id', builder: (_, state) => StorefrontScreen(categoryId: state.pathParameters['id']!)),
    GoRoute(path: '/storefront/category/:categoryId/product/:productId', builder: (_, state) => StorefrontScreen(categoryId: state.pathParameters['categoryId']!, productId: state.pathParameters['productId']!)),
  ],
);
