import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/bills/bill_detail_screen.dart';
import '../features/bills/bills_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/more/more_screen.dart';
import '../features/onboarding/language_screen.dart';
import '../features/sell/sell_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/stock/product_form_screen.dart';
import '../features/stock/stock_screen.dart';
import 'settings/app_settings.dart';

GoRouter buildRouter(AppSettings settings) {
  return GoRouter(
    initialLocation: settings.languageChosen ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const LanguageScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/bills', builder: (_, _) => const BillsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/sell', builder: (_, _) => const SellScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/stock', builder: (_, _) => const StockScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/more', builder: (_, _) => const MoreScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/bills/:id',
        builder: (context, state) =>
            BillDetailScreen(billId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/stock/new',
        builder: (_, _) => const ProductFormScreen(),
      ),
      GoRoute(
        path: '/stock/:id',
        builder: (context, state) =>
            ProductFormScreen(productId: state.pathParameters['id']),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wrong_location_outlined, size: 48),
            const SizedBox(height: 12),
            Text('Page not found: ${state.uri}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Go home'),
            ),
          ],
        ),
      ),
    ),
  );
}
