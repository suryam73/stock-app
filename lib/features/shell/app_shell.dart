import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/cs_widgets.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _tabs = <(IconData, IconData)>[
    (Icons.home_outlined, Icons.home_rounded),
    (Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    (Icons.sell_outlined, Icons.sell_rounded),
    (Icons.inventory_2_outlined, Icons.inventory_2_rounded),
    (Icons.grid_view_outlined, Icons.grid_view_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final labels = [l.navHome, l.navBills, l.navSell, l.navStock, l.navMore];
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: CsBackdrop(
        child: SafeArea(bottom: false, child: shell),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: context.cs.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.cs.line.withValues(alpha: 0.8)),
            boxShadow: csShadow(context.cs, strength: 1.15),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _tabs[i].$1,
                    activeIcon: _tabs[i].$2,
                    label: labels[i],
                    selected: shell.currentIndex == i,
                    center: i == 2,
                    onTap: () => shell.goBranch(
                      i,
                      initialLocation: i == shell.currentIndex,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.center,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final bool center;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final t = Theme.of(context).textTheme;
    final fg = selected ? c.onPrimary : (center ? c.primary : c.mute);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 10 : 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: selected ? c.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: center ? 28 : 24,
                    height: center ? 28 : 24,
                    alignment: Alignment.center,
                    decoration: center
                        ? BoxDecoration(
                            color: selected ? c.accent : c.accentSoft,
                            shape: BoxShape.circle,
                          )
                        : null,
                    child: Icon(
                      selected ? activeIcon : icon,
                      size: center ? 17 : 20,
                      color: center && !selected ? c.primary : fg,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelSmall?.copyWith(
                      color: fg,
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
