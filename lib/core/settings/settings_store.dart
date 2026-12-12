import 'package:flutter/material.dart';

import '../../data/db/database.dart';
import '../format.dart';
import 'app_settings.dart';

abstract class SettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class NoopSettingsStore implements SettingsStore {
  const NoopSettingsStore();
  @override
  Future<AppSettings> load() async => const AppSettings();
  @override
  Future<void> save(AppSettings settings) async {}
}

class DriftSettingsStore implements SettingsStore {
  DriftSettingsStore(this.db);
  final AppDatabase db;

  static const _locale = 'settings.locale';
  static const _chosen = 'settings.languageChosen';
  static const _theme = 'settings.themeMode';
  static const _shopName = 'shop.name';
  static const _ownerName = 'shop.owner';
  static const _shopPhone = 'shop.phone';
  static const _shopAddress = 'shop.address';
  static const _role = 'shop.role';
  static const _helperBelowCost = 'shop.helperBelowCost';
  static const _helperProfit = 'shop.helperProfit';

  Future<Map<String, String>> _all() async {
    final rows = await db.select(db.appPrefs).get();
    return {for (final r in rows) r.key: r.value};
  }

  @override
  Future<AppSettings> load() async {
    final m = await _all();
    return AppSettings(
      localeCode: m[_locale] == 'ta' ? 'ta' : 'en',
      languageChosen: m[_chosen] == '1',
      themeMode: ThemeMode.values.asNameMap()[m[_theme]] ?? ThemeMode.system,
      shopName: m[_shopName] ?? '',
      ownerName: m[_ownerName] ?? '',
      shopPhone: m[_shopPhone] ?? '',
      shopAddress: m[_shopAddress] ?? '',
      role: m[_role] == 'helper' ? 'helper' : 'owner',
      helperCanSellBelowCost: m[_helperBelowCost] == '1',
      helperCanSeeProfit: m[_helperProfit] == '1',
    );
  }

  @override
  Future<void> save(AppSettings s) async {
    final now = nowMs();
    final values = {
      _locale: s.localeCode,
      _chosen: s.languageChosen ? '1' : '0',
      _theme: s.themeMode.name,
      _shopName: s.shopName,
      _ownerName: s.ownerName,
      _shopPhone: s.shopPhone,
      _shopAddress: s.shopAddress,
      _role: s.role,
      _helperBelowCost: s.helperCanSellBelowCost ? '1' : '0',
      _helperProfit: s.helperCanSeeProfit ? '1' : '0',
    };
    await db.transaction(() async {
      for (final e in values.entries) {
        await db
            .into(db.appPrefs)
            .insertOnConflictUpdate(
              AppPrefsCompanion.insert(
                key: e.key,
                value: e.value,
                updatedAt: now,
              ),
            );
      }
    });
  }
}
