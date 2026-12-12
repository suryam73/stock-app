import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';

/// Flat shop-floor wash behind every screen.
class CsBackdrop extends StatelessWidget {
  const CsBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: context.cs.bg, child: child);
  }
}

/// A tiny woven-selvedge strip used on hero cards and empty states.
class WovenBand extends StatelessWidget {
  const WovenBand({super.key, this.height = 8});
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _WovenPainter(c.accent, c.primary)),
      ),
    );
  }
}

class _WovenPainter extends CustomPainter {
  _WovenPainter(this.accent, this.ink);
  final Color accent, ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = accent);
    final dark = Paint()
      ..color = ink.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 12) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 5, size.height), dark);
    }
    final light = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1;
    for (double x = 3; x < size.width; x += 12) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), light);
    }
  }

  @override
  bool shouldRepaint(_WovenPainter old) =>
      old.accent != accent || old.ink != ink;
}

/// Large page title with a small eyebrow and optional action.
class CsHeader extends StatelessWidget {
  const CsHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.tail,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.fromLTRB(Gap.page, 22, Gap.page, 0),
  });

  final String title;
  final String? eyebrow;
  final String? tail;
  final String? subtitle;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(
                    eyebrow!.toUpperCase(),
                    style: t.labelSmall?.copyWith(
                      color: c.mute,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text.rich(
                  TextSpan(
                    text: title,
                    children: [
                      if (tail != null)
                        TextSpan(
                          text: ' · $tail',
                          style: TextStyle(color: c.accent, fontSize: 19),
                        ),
                    ],
                  ),
                  style: t.displaySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: t.bodyMedium?.copyWith(color: c.mute),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(width: Gap.m), action!],
        ],
      ),
    );
  }
}

/// White round icon button with a light lift.
class CsRoundButton extends StatelessWidget {
  const CsRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.dark = false,
    this.size = 46,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool dark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: csShadow(c, strength: 0.8),
          ),
          child: Material(
            color: dark ? c.primary : c.card,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Icon(
                icon,
                size: 20,
                color: dark ? c.onPrimary : c.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header for inner screens. Same shape as AppBar so pages can swap freely.
class CsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CsAppBar({super.key, this.title, this.subtitle, this.actions});
  final Widget? title;
  final String? subtitle;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(78);

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final canPop = Navigator.of(context).canPop();
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 12, 12, 6),
          child: Row(
            children: [
              if (canPop) ...[
                CsRoundButton(
                  icon: Icons.arrow_back_rounded,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: Gap.m),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      DefaultTextStyle.merge(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.headlineSmall?.copyWith(
                          fontSize: 21,
                          color: c.ink,
                        ),
                        child: title!,
                      ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelSmall?.copyWith(
                          color: c.mute,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              ...?actions,
            ],
          ),
        ),
      ),
    );
  }
}

class CsCard extends StatelessWidget {
  const CsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.color,
    this.border = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: BorderRadius.circular(Radii.card),
        border: border ? Border.all(color: c.line) : null,
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.card),
        child: content,
      ),
    );
  }
}

/// The one main action on a screen: a tall turmeric bar with plain shoptalk.
/// Big enough to hit while holding cloth in the other hand.
class CsCta extends StatelessWidget {
  const CsCta({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
    this.busy = false,
    this.color,
    this.foreground,
    this.knobColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool busy;
  final Color? color;
  final Color? foreground;
  final Color? knobColor;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final enabled = onPressed != null && !busy;
    final bg = color ?? c.accent;
    final fg = foreground ?? c.onAccent;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.45 : 1,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(Radii.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.card),
            onTap: enabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 34),
                      child: Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleMedium?.copyWith(
                          color: fg,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: busy
                            ? CircularProgressIndicator(strokeWidth: 2.4, color: fg)
                            : Icon(icon, size: 22, color: fg),
                      ),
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

enum TagTone { neutral, green, amber, red, indigo }

class CsTag extends StatelessWidget {
  const CsTag(this.label, {super.key, this.tone = TagTone.neutral});
  final String label;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final (bg, fg) = switch (tone) {
      TagTone.green => (c.greenSoft, c.green),
      TagTone.amber => (c.amberSoft, c.amber),
      TagTone.red => (c.redSoft, c.red),
      TagTone.indigo => (c.primarySoft, c.primary),
      TagTone.neutral => (c.bg, c.mute),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.chip),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class CsSectionHeader extends StatelessWidget {
  const CsSectionHeader(this.title, {super.key, this.trailing, this.onSeeAll});
  final String title;
  final String? trailing;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cs;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.section, bottom: Gap.m),
      child: Row(
        children: [
          Expanded(child: Text(title, style: t.titleMedium)),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(trailing ?? ''),
            )
          else if (trailing != null)
            Text(trailing!, style: t.labelMedium?.copyWith(color: c.mute)),
        ],
      ),
    );
  }
}

class CsEmpty extends StatelessWidget {
  const CsEmpty({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return CsCard(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      child: Column(
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: c.accentSoft,
              shape: BoxShape.circle,
              border: Border.all(color: c.accent.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: c.primary, size: 30),
          ),
          const SizedBox(height: 14),
          Text(title, style: t.titleMedium, textAlign: TextAlign.center),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body!,
              style: t.bodyMedium?.copyWith(color: c.mute),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class CsSearchField extends StatelessWidget {
  const CsSearchField({
    super.key,
    required this.hint,
    this.onChanged,
    this.controller,
    this.autofocus = false,
    this.onTap,
  });
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool autofocus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    const none = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(Radii.chip)),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      readOnly: onTap != null,
      onTap: onTap,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 48),
        filled: true,
        fillColor: c.card,
        isDense: true,
        contentPadding: const EdgeInsets.fromLTRB(0, 15, 16, 15),
        border: none,
        enabledBorder: none.copyWith(
          borderSide: BorderSide(color: c.line.withValues(alpha: 0.7)),
        ),
        focusedBorder: none.copyWith(
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
      ),
    );
  }
}

class CsPillChoice extends StatelessWidget {
  const CsPillChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.expand = false,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primary : c.card,
        shape: StadiumBorder(
          side: selected
              ? BorderSide.none
              : BorderSide(color: c.line, width: 1.2),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Center(
                widthFactor: expand ? null : 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelMedium?.copyWith(
                    color: selected ? c.onPrimary : c.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CsAvatar extends StatelessWidget {
  const CsAvatar(this.name, {super.key, this.size = 42, this.customer = true});
  final String name;
  final double size;
  final bool customer;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final bg = customer ? c.primarySoft : c.accentSoft;
    final fg = customer ? c.primary : c.amber;
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final initials = parts.isEmpty
        ? '?'
        : parts.take(2).map((p) => p[0].toUpperCase()).join();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: fg,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Small label/value pair used in three-up summary strips.
class CsStat extends StatelessWidget {
  const CsStat({
    super.key,
    required this.label,
    required this.value,
    this.tone,
    this.align = CrossAxisAlignment.start,
  });
  final String label;
  final String value;
  final Color? tone;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cs;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.labelSmall?.copyWith(color: c.mute, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.titleMedium?.copyWith(color: tone ?? c.ink),
        ),
      ],
    );
  }
}

class CsMoneyRow extends StatelessWidget {
  const CsMoneyRow(
    this.label,
    this.amount, {
    super.key,
    this.strong = false,
    this.tone,
    this.negative = false,
  });
  final String label;
  final String amount;
  final bool strong;
  final Color? tone;
  final bool negative;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cs;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: strong
                  ? t.titleSmall
                  : t.bodyMedium?.copyWith(color: c.mute),
            ),
          ),
          const SizedBox(width: Gap.m),
          Text(
            '${negative ? '− ' : ''}$amount',
            style: (strong ? t.titleMedium : t.bodyLarge)?.copyWith(
              color: tone ?? c.ink,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Large quantity stepper with a text field. Meters step by 0.5; pieces by 1.
class CsQtyStepper extends StatefulWidget {
  const CsQtyStepper({
    super.key,
    required this.valueMilli,
    required this.unit,
    required this.onChanged,
    this.stepMilli,
    this.compact = false,
    this.enabled = true,
  });

  final int valueMilli;
  final String unit;
  final ValueChanged<int> onChanged;
  final int? stepMilli;
  final bool compact;
  final bool enabled;

  @override
  State<CsQtyStepper> createState() => _CsQtyStepperState();
}

class _CsQtyStepperState extends State<CsQtyStepper> {
  late final TextEditingController _controller = TextEditingController(
    text: _text(widget.valueMilli),
  );

  String _text(int milli) {
    final v = milli / 1000;
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    if ((v * 10).roundToDouble() == v * 10) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }

  int get _step => widget.stepMilli ?? (widget.unit == 'm' ? 500 : 1000);

  @override
  void didUpdateWidget(covariant CsQtyStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.valueMilli != widget.valueMilli) {
      _controller.text = _text(widget.valueMilli);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _bump(int delta) {
    final next = (widget.valueMilli + delta).clamp(0, 100000000);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final h = widget.compact ? 38.0 : 44.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          size: h,
          onTap: widget.enabled && widget.valueMilli > 0
              ? () => _bump(-_step)
              : null,
          color: c.bg,
        ),
        Container(
          width: widget.compact ? 62 : 76,
          height: h,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.line),
          ),
          alignment: Alignment.center,
          child: TextFormField(
            controller: _controller,
            enabled: widget.enabled,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            style: t.titleSmall,
            decoration: const InputDecoration(
              filled: false,
              isDense: true,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onFieldSubmitted: (raw) {
              final v = double.tryParse(raw);
              if (v != null && v >= 0) widget.onChanged((v * 1000).round());
            },
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          size: h,
          onTap: widget.enabled ? () => _bump(_step) : null,
          color: c.primary,
          iconColor: c.onPrimary,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.size,
    required this.onTap,
    required this.color,
    this.iconColor,
  });
  final IconData icon;
  final double size;
  final VoidCallback? onTap;
  final Color color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: onTap == null ? c.bg : color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Icon(
            icon,
            size: 18,
            color: onTap == null
                ? c.mute
                : (iconColor ?? c.ink),
          ),
        ),
      ),
    );
  }
}

/// Padding that keeps sheet content above the keyboard.
EdgeInsets sheetInsets(BuildContext context) => EdgeInsets.fromLTRB(
  20,
  4,
  20,
  20 + MediaQuery.viewInsetsOf(context).bottom,
);

/// Small print for stock lines and helper text.
String pluralItems(int n, String singular, String plural) =>
    '$n ${n == 1 ? singular : plural}';

/// A sturdy number field for rupees/quantities in forms.
class CsNumberField extends StatelessWidget {
  const CsNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.suffix,
    this.allowDecimal = true,
    this.validator,
    this.onChanged,
    this.autofocus = false,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? suffix;
  final bool allowDecimal;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          allowDecimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
        ),
      ],
      textInputAction: textInputAction,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
      ),
    );
  }
}

/// Gentle empty decoration for list headers.
class CsDivider extends StatelessWidget {
  const CsDivider({super.key, this.height = 16});
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: height / 2),
      child: LayoutBuilder(
        builder: (context, con) => Row(
          children: [
            for (double x = 0; x < con.maxWidth; x += 9)
              Container(
                width: 5,
                height: 1,
                margin: const EdgeInsets.only(right: 4),
                color: c.line,
              ),
          ],
        ),
      ),
    );
  }
}

/// A compact product thumbnail drawn in code: a folded cloth swatch with a
/// woven edge. No photos needed, and every product gets a recognisable tile.
class ClothSwatch extends StatelessWidget {
  const ClothSwatch({
    super.key,
    required this.seed,
    this.size = 52,
    this.icon,
  });
  final String seed;
  final double size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final palettes = [
      (c.primarySoft, c.primary),
      (c.accentSoft, c.amber),
      (c.greenSoft, c.green),
      (c.redSoft, c.red),
    ];
    final p = palettes[seed.hashCode.abs() % palettes.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: p.$1,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.$2.withValues(alpha: 0.18)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: Container(
              decoration: BoxDecoration(
                color: p.$2.withValues(alpha: 0.22),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(13),
                ),
              ),
            ),
          ),
          Icon(
            icon ?? Icons.checkroom_rounded,
            size: size * 0.42,
            color: p.$2,
          ),
          Positioned(
            right: 7,
            bottom: 7,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: p.$2.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Repeating tiny weave used inside empty hero areas.
class WeavePattern extends StatelessWidget {
  const WeavePattern({super.key, this.color, this.opacity = 0.12});
  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _WeavePainter(
          (color ?? c.onPrimary).withValues(alpha: opacity),
        ),
      ),
    );
  }
}

class _WeavePainter extends CustomPainter {
  _WeavePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_WeavePainter old) => old.color != color;
}

/// A soft pulsing placeholder for slow streams.
class CsLoading extends StatelessWidget {
  const CsLoading({super.key, this.height = 120});
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: c.line),
      ),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: c.accent,
          ),
        ),
      ),
    );
  }
}

double clampDouble(double v, double lo, double hi) => math.min(math.max(v, lo), hi);
