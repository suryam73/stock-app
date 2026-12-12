import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/providers.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String _selected = 'en';

  @override
  void initState() {
    super.initState();
    _selected = ref.read(appSettingsProvider).localeCode;
  }

  Future<void> _continue() async {
    await ref.read(appSettingsProvider.notifier).chooseLanguage(_selected);
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final ta = _selected == 'ta';
    final l = L(ta);
    return Scaffold(
      body: CsBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 56,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _BrandMark(),
                    const SizedBox(height: 40),
                    Text(l.chooseLanguage, style: t.displaySmall),
                    const SizedBox(height: 8),
                    Text(
                      l.chooseLanguageSub,
                      style: t.bodyLarge?.copyWith(color: c.mute),
                    ),
                    const SizedBox(height: 28),
                    _LanguageCard(
                      title: 'English',
                      subtitle: 'Billing, stock and reports',
                      sample: 'New sale  ·  ₹1,250',
                      selected: !ta,
                      onTap: () => setState(() => _selected = 'en'),
                    ),
                    const SizedBox(height: 12),
                    _LanguageCard(
                      title: 'தமிழ்',
                      subtitle: 'பில், இருப்பு மற்றும் அறிக்கைகள்',
                      sample: 'புதிய விற்பனை  ·  ₹1,250',
                      selected: ta,
                      onTap: () => setState(() => _selected = 'ta'),
                    ),
                    const SizedBox(height: 36),
                    CsCta(
                      label: l.continueLabel,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _continue,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.offline_bolt_rounded, size: 15, color: c.mute),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            ta
                                ? 'இணையம் இல்லாமல் வேலை செய்யும்'
                                : 'Works without internet',
                            style: t.labelSmall?.copyWith(
                              color: c.mute,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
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

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(15),
            boxShadow: csShadow(c, strength: 0.9),
          ),
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                  child: WovenBand(height: 7),
                ),
              ),
              Center(
                child: Icon(Icons.checkroom_rounded, color: c.accent, size: 25),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ClothStock', style: t.titleLarge),
            Text(
              'கடை பில் & இருப்பு',
              style: t.labelSmall?.copyWith(
                color: c.mute,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.title,
    required this.subtitle,
    required this.sample,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String sample;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primary : c.card,
        borderRadius: BorderRadius.circular(Radii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.card),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.card),
              border: Border.all(
                color: selected ? c.primary : c.line,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.12)
                        : c.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    title.startsWith('த') ? 'த' : 'A',
                    style: t.headlineSmall?.copyWith(
                      color: selected ? c.accent : c.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.titleMedium?.copyWith(
                          color: selected ? c.onPrimary : c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: t.bodySmall?.copyWith(
                          color: selected
                              ? c.onPrimary.withValues(alpha: 0.7)
                              : c.mute,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        sample,
                        style: t.labelSmall?.copyWith(
                          color: selected ? c.accent : c.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? c.accent : Colors.transparent,
                    border: Border.all(
                      color: selected ? c.accent : c.line,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? Icon(Icons.check_rounded, size: 16, color: c.onAccent)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
