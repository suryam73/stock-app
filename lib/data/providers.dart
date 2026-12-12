import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings/app_settings.dart';
import '../core/settings/settings_store.dart';
import 'db/database.dart';
import 'models.dart';
import 'repositories/expense_repository.dart';
import 'repositories/inventory_repository.dart';
import 'repositories/parties_repository.dart';
import 'repositories/purchases_repository.dart';
import 'repositories/reports_repository.dart';
import 'repositories/sales_repository.dart';

// ---------------------------------------------------------------- plumbing

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => DriftSettingsStore(ref.watch(databaseProvider)),
);

final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettingsProvider);

  Future<void> _save(AppSettings next) async {
    state = next;
    try {
      await ref.read(settingsStoreProvider).save(next);
    } catch (e) {
      debugPrint('Could not save settings: $e');
    }
  }

  Future<void> chooseLanguage(String code) => _save(
    state.copyWith(localeCode: code, languageChosen: true),
  );

  Future<void> setLocale(String code) =>
      _save(state.copyWith(localeCode: code, languageChosen: true));

  Future<void> setThemeMode(ThemeMode mode) =>
      _save(state.copyWith(themeMode: mode));

  Future<void> saveShop({
    required String shopName,
    required String ownerName,
    required String shopPhone,
    required String shopAddress,
  }) => _save(
    state.copyWith(
      shopName: shopName.trim(),
      ownerName: ownerName.trim(),
      shopPhone: shopPhone.trim(),
      shopAddress: shopAddress.trim(),
    ),
  );

  Future<void> setRole(String role) =>
      _save(state.copyWith(role: role == 'helper' ? 'helper' : 'owner'));

  Future<void> setHelperCanSellBelowCost(bool value) =>
      _save(state.copyWith(helperCanSellBelowCost: value));

  Future<void> setHelperCanSeeProfit(bool value) =>
      _save(state.copyWith(helperCanSeeProfit: value));
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

// ---------------------------------------------------------------- repos

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepository(ref.watch(databaseProvider)),
);
final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SalesRepository(ref.watch(databaseProvider)),
);
final partiesRepositoryProvider = Provider<PartiesRepository>(
  (ref) => PartiesRepository(ref.watch(databaseProvider)),
);
final purchasesRepositoryProvider = Provider<PurchasesRepository>(
  (ref) => PurchasesRepository(ref.watch(databaseProvider)),
);
final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepository(ref.watch(databaseProvider)),
);
final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => ExpenseRepository(ref.watch(databaseProvider)),
);

// ---------------------------------------------------------------- reads

final productsProvider = StreamProvider<List<ProductStock>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchProducts(),
);

final allProductsProvider = StreamProvider<List<ProductStock>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchProducts(
    includeInactive: true,
  ),
);

final lowStockProvider = Provider<List<ProductStock>>((ref) {
  final products = ref.watch(productsProvider).value ?? const <ProductStock>[];
  return [
    for (final p in products)
      if (p.isLow || p.isOut) p,
  ]..sort((a, b) => a.stockMilli.compareTo(b.stockMilli));
});

final productProvider = StreamProvider.family<ProductStock?, String>(
  (ref, id) => ref.watch(inventoryRepositoryProvider).watchProduct(id),
);

final productMovesProvider = StreamProvider.family<List<StockMoveRow>, String>(
  (ref, id) => ref.watch(inventoryRepositoryProvider).watchMoves(id),
);

final categoriesProvider = StreamProvider<List<String>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchCategories(),
);

final billsProvider = StreamProvider<List<BillWithMeta>>(
  (ref) => ref.watch(salesRepositoryProvider).watchBills(),
);

final recentBillsProvider = StreamProvider<List<BillWithMeta>>(
  (ref) => ref.watch(salesRepositoryProvider).watchBills(limit: 5),
);

final billProvider = StreamProvider.family<BillWithMeta?, String>(
  (ref, id) => ref.watch(salesRepositoryProvider).watchBill(id),
);

final billItemsProvider = StreamProvider.family<List<BillItemRow>, String>(
  (ref, id) => ref.watch(salesRepositoryProvider).watchBillItems(id),
);

final billPaymentsProvider = StreamProvider.family<List<PaymentRow>, String>(
  (ref, id) => ref.watch(salesRepositoryProvider).watchBillPayments(id),
);

final returnedQtyProvider = StreamProvider.family<Map<String, int>, String>(
  (ref, billId) => ref.watch(salesRepositoryProvider).watchReturnedQty(billId),
);

final returnedByItemProvider = StreamProvider.family<Map<String, int>, String>(
  (ref, billId) =>
      ref.watch(salesRepositoryProvider).watchReturnedByItem(billId),
);

final partyBillsProvider = StreamProvider.family<List<BillWithMeta>, String>(
  (ref, partyId) => ref.watch(salesRepositoryProvider).watchPartyBills(partyId),
);

final partiesProvider = StreamProvider.family<List<PartyBalance>, String>(
  (ref, kind) => ref.watch(partiesRepositoryProvider).watchParties(kind),
);

final partyProvider = StreamProvider.family<PartyBalance?, String>(
  (ref, id) => ref.watch(partiesRepositoryProvider).watchParty(id),
);

final purchasesProvider = StreamProvider<List<PurchaseWithMeta>>(
  (ref) => ref.watch(purchasesRepositoryProvider).watchPurchases(),
);

final supplierPurchasesProvider =
    StreamProvider.family<List<PurchaseWithMeta>, String>(
      (ref, supplierId) => ref
          .watch(purchasesRepositoryProvider)
          .watchPurchases(supplierId: supplierId),
    );

final purchaseItemsProvider =
    StreamProvider.family<List<PurchaseItemRow>, String>(
      (ref, id) =>
          ref.watch(purchasesRepositoryProvider).watchPurchaseItems(id),
    );

final todayRangeProvider = Provider<({int from, int to})>((ref) {
  final now = DateTime.now();
  return (
    from: DateTime(now.year, now.month, now.day).toUtc().millisecondsSinceEpoch,
    to: DateTime(
      now.year,
      now.month,
      now.day + 1,
    ).toUtc().millisecondsSinceEpoch,
  );
});

final todaySummaryProvider = StreamProvider<SalesSummary>((ref) {
  final r = ref.watch(todayRangeProvider);
  return ref.watch(reportsRepositoryProvider).watchSalesSummary(r.from, r.to);
});

final todayPaymentModesProvider = StreamProvider<Map<String, int>>((ref) {
  final r = ref.watch(todayRangeProvider);
  return ref.watch(reportsRepositoryProvider).watchPaymentModes(r.from, r.to);
});

final salesSummaryProvider =
    StreamProvider.family<SalesSummary, ({int from, int to})>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .watchSalesSummary(range.from, range.to);
    });

final paymentModesProvider =
    StreamProvider.family<Map<String, int>, ({int from, int to})>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .watchPaymentModes(range.from, range.to);
    });

final topProductsProvider =
    StreamProvider.family<List<TopProduct>, ({int from, int to})>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .watchTopProducts(range.from, range.to);
    });

final stockSummaryProvider = StreamProvider<StockSummary>(
  (ref) => ref.watch(reportsRepositoryProvider).watchStockSummary(),
);

final purchaseTotalProvider =
    StreamProvider.family<int, ({int from, int to})>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .watchPurchaseTotal(range.from, range.to);
    });

final expensesProvider = StreamProvider<List<ExpenseRow>>(
  (ref) => ref.watch(expenseRepositoryProvider).watchExpenses(),
);
