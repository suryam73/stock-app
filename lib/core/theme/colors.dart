import 'package:flutter/material.dart';

/// ClothStock palette.
///
/// This is the palette used by the shop-floor demo: a cool paper background,
/// deep indigo ink, turmeric primary actions and clear green/red money cues.
@immutable
class CsColors extends ThemeExtension<CsColors> {
  const CsColors({
    required this.bg,
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.primarySoft,
    required this.hero,
    required this.onHero,
    required this.green,
    required this.greenSoft,
    required this.red,
    required this.redSoft,
    required this.amber,
    required this.amberSoft,
    required this.bgTop,
    required this.woven,
    required this.shadow,
  });

  final Color bg, card, ink, mute, line;
  final Color primary, onPrimary;
  final Color accent, onAccent, accentSoft;
  final Color primarySoft;
  final Color hero, onHero;
  final Color green, greenSoft, red, redSoft, amber, amberSoft;
  final Color bgTop;
  final Color woven;
  final Color shadow;

  static const light = CsColors(
    bg: Color(0xFFF4F5FA),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF1B1F4B),
    mute: Color(0xFF565E82),
    line: Color(0xFFD8DCEC),
    primary: Color(0xFF1B1F4B),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFF2A900),
    onAccent: Color(0xFF1B1F4B),
    accentSoft: Color(0xFFFFF3D6),
    primarySoft: Color(0xFFE9EBF6),
    hero: Color(0xFF1B1F4B),
    onHero: Color(0xFFFFFFFF),
    green: Color(0xFF0B7A5C),
    greenSoft: Color(0xFFE3F4EE),
    red: Color(0xFFB3261E),
    redSoft: Color(0xFFFDECEB),
    amber: Color(0xFFA15C00),
    amberSoft: Color(0xFFFFF7E0),
    bgTop: Color(0xFFF4F5FA),
    woven: Color(0xFFF2A900),
    shadow: Color(0x1A1B1F4B),
  );

  static const dark = CsColors(
    bg: Color(0xFF10142B),
    card: Color(0xFF1A2042),
    ink: Color(0xFFECEFFA),
    mute: Color(0xFFA9B2D2),
    line: Color(0xFF2B3461),
    primary: Color(0xFFF2A900),
    onPrimary: Color(0xFF1B1F4B),
    accent: Color(0xFFF2A900),
    onAccent: Color(0xFF1B1F4B),
    accentSoft: Color(0xFF3A2F16),
    primarySoft: Color(0xFF262E63),
    hero: Color(0xFF262E63),
    onHero: Color(0xFFECEFFA),
    green: Color(0xFF4ADE80),
    greenSoft: Color(0xFF16352A),
    red: Color(0xFFFB923C),
    redSoft: Color(0xFF3A2418),
    amber: Color(0xFFF2C14E),
    amberSoft: Color(0xFF3A3016),
    bgTop: Color(0xFF10142B),
    woven: Color(0xFFF2A900),
    shadow: Color(0x66000000),
  );

  @override
  CsColors copyWith() => this;

  @override
  CsColors lerp(CsColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return CsColors(
      bg: c(bg, other.bg),
      card: c(card, other.card),
      ink: c(ink, other.ink),
      mute: c(mute, other.mute),
      line: c(line, other.line),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      accentSoft: c(accentSoft, other.accentSoft),
      primarySoft: c(primarySoft, other.primarySoft),
      hero: c(hero, other.hero),
      onHero: c(onHero, other.onHero),
      green: c(green, other.green),
      greenSoft: c(greenSoft, other.greenSoft),
      red: c(red, other.red),
      redSoft: c(redSoft, other.redSoft),
      amber: c(amber, other.amber),
      amberSoft: c(amberSoft, other.amberSoft),
      bgTop: c(bgTop, other.bgTop),
      woven: c(woven, other.woven),
      shadow: c(shadow, other.shadow),
    );
  }
}

extension CsColorsX on BuildContext {
  CsColors get cs => Theme.of(this).extension<CsColors>()!;
}

abstract final class Gap {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const page = 12.0;
  static const section = 20.0;
  static const bottom = 112.0;
}

abstract final class Radii {
  static const chip = 14.0;
  static const input = 12.0;
  static const card = 16.0;
  static const hero = 18.0;
}

List<BoxShadow> csShadow(CsColors c, {double strength = 1}) => [
  BoxShadow(
    color: c.shadow.withValues(alpha: (c.shadow.a * strength).clamp(0, 1)),
    blurRadius: 18,
    offset: const Offset(0, 6),
  ),
];
