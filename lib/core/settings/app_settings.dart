import 'package:flutter/material.dart';

/// Device-local preferences. These are deliberately *not* synced: every
/// phone can use its own language and appearance while the shop data stays
/// shared.
@immutable
class AppSettings {
  const AppSettings({
    this.localeCode = 'en',
    this.languageChosen = false,
    this.themeMode = ThemeMode.system,
    this.shopName = '',
    this.ownerName = '',
    this.shopPhone = '',
    this.shopAddress = '',
    this.role = 'owner',
    this.helperCanSellBelowCost = false,
    this.helperCanSeeProfit = false,
  });

  final String localeCode;
  final bool languageChosen;
  final ThemeMode themeMode;
  final String shopName;
  final String ownerName;
  final String shopPhone;
  final String shopAddress;

  /// owner | helper
  final String role;
  final bool helperCanSellBelowCost;
  final bool helperCanSeeProfit;

  bool get isTamil => localeCode == 'ta';
  bool get isOwner => role == 'owner';
  bool get canSeeProfit => isOwner || helperCanSeeProfit;
  bool get canSellBelowCost => isOwner || helperCanSellBelowCost;
  bool get canCountStock => isOwner;
  Locale get locale => Locale(localeCode);
  String get displayShopName =>
      shopName.trim().isEmpty ? 'ClothStock' : shopName.trim();

  AppSettings copyWith({
    String? localeCode,
    bool? languageChosen,
    ThemeMode? themeMode,
    String? shopName,
    String? ownerName,
    String? shopPhone,
    String? shopAddress,
    String? role,
    bool? helperCanSellBelowCost,
    bool? helperCanSeeProfit,
  }) => AppSettings(
    localeCode: localeCode ?? this.localeCode,
    languageChosen: languageChosen ?? this.languageChosen,
    themeMode: themeMode ?? this.themeMode,
    shopName: shopName ?? this.shopName,
    ownerName: ownerName ?? this.ownerName,
    shopPhone: shopPhone ?? this.shopPhone,
    shopAddress: shopAddress ?? this.shopAddress,
    role: role ?? this.role,
    helperCanSellBelowCost:
        helperCanSellBelowCost ?? this.helperCanSellBelowCost,
    helperCanSeeProfit: helperCanSeeProfit ?? this.helperCanSeeProfit,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.localeCode == localeCode &&
      other.languageChosen == languageChosen &&
      other.themeMode == themeMode &&
      other.shopName == shopName &&
      other.ownerName == ownerName &&
      other.shopPhone == shopPhone &&
      other.shopAddress == shopAddress &&
      other.role == role &&
      other.helperCanSellBelowCost == helperCanSellBelowCost &&
      other.helperCanSeeProfit == helperCanSeeProfit;

  @override
  int get hashCode => Object.hash(
    localeCode,
    languageChosen,
    themeMode,
    shopName,
    ownerName,
    shopPhone,
    shopAddress,
    role,
    helperCanSellBelowCost,
    helperCanSeeProfit,
  );
}
