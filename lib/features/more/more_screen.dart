import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';
import '../../data/providers.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(appSettingsProvider);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        CsHeader(title: l.more, subtitle: settings.displayShopName),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 16, Gap.page, 0),
          child: Column(
            children: [
              CsCard(
                onTap: () => context.push('/settings'),
                child: _Tile(
                  icon: Icons.settings_outlined,
                  title: l.settingsTitle,
                  color: c.primary,
                ),
              ),
              CsCard(
                onTap: () => context.push('/reports'),
                child: _Tile(
                  icon: Icons.insights_rounded,
                  title: l.reports,
                  color: c.accent,
                ),
              ),
              CsCard(
                onTap: () => context.push('/customers'),
                child: _Tile(
                  icon: Icons.people_outline_rounded,
                  title: l.customersTitle,
                  color: c.green,
                ),
              ),
              CsCard(
                onTap: () => context.push('/suppliers'),
                child: _Tile(
                  icon: Icons.local_shipping_outlined,
                  title: l.suppliersTitle,
                  color: c.red,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, 18, Gap.page, 0),
          child: Text(
            '${l.languageLabel}: ${settings.isTamil ? l.tamil : l.english}',
            style: t.labelMedium?.copyWith(color: c.mute),
          ),
        ),
        const SizedBox(height: Gap.bottom),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.color});

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 21, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: t.titleSmall)),
        const Icon(Icons.chevron_right_rounded, size: 20),
      ],
    );
  }
}
