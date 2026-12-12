import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/l10n.dart';
import 'data/providers.dart';
import 'features/bills/bill_detail_screen.dart';
import 'features/bills/bills_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/more/more_screen.dart';
import 'features/onboarding/language_screen.dart';
import 'features/sell/sell_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/stock/product_form_screen.dart';
import 'features/stock/stock_screen.dart';

/// Simple full-screen page for routes that are not built yet. It keeps every
/// link in the app working while later phases replace it.
class _SoonScreen extends StatelessWidget {
  const _SoonScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l.comingSoon,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final chosen = ref.watch(
    appSettingsProvider.select((settings) => settings.languageChosen),
  );

  final router = GoRouter(
    initialLocation: chosen ? '/home' : '/language',
    redirect: (context, state) {
      final atLanguage = state.matchedLocation == '/language';
      if (!chosen && !atLanguage) return '/language';
      if (chosen && atLanguage) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguageScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bills',
                builder: (context, state) => const BillsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => BillDetailScreen(
                      billId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sell',
                builder: (context, state) => const SellScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stock',
                builder: (context, state) => const StockScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const ProductFormScreen(),
                  ),
                  GoRoute(
                    path: 'bulk',
                    builder: (context, state) => const ProductFormScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ProductFormScreen(
                      productId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const _SoonScreen(title: 'Reports'),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const _SoonScreen(title: 'Settings'),
      ),
      GoRoute(
        path: '/returns',
        builder: (context, state) => const _SoonScreen(title: 'Returns'),
      ),
      GoRoute(
        path: '/returns/:id',
        builder: (context, state) => const _SoonScreen(title: 'Returns'),
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) => const _SoonScreen(title: 'Customers'),
      ),
      GoRoute(
        path: '/suppliers',
        builder: (context, state) => const _SoonScreen(title: 'Suppliers'),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
