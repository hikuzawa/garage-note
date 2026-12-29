import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_l10n.dart';
import 'theme.dart';

/// Apple HIG 準拠のクリーンな iOS 風5タブボトムバー。
/// Material 3 の楕円ピルインジケーターは使わず、1px 境界線とアイコン／文字色で表現する。
class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final items = [
      _NavItem(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        label: l10n.t('ホーム', 'Home'),
      ),
      _NavItem(
        icon: Icons.local_gas_station_outlined,
        selectedIcon: Icons.local_gas_station_rounded,
        label: l10n.t('給油', 'Fuel'),
      ),
      _NavItem(
        icon: Icons.build_outlined,
        selectedIcon: Icons.build_rounded,
        label: l10n.t('整備', 'Service'),
      ),
      _NavItem(
        icon: Icons.account_balance_wallet_outlined,
        selectedIcon: Icons.account_balance_wallet_rounded,
        label: l10n.t('コスト', 'Costs'),
      ),
      _NavItem(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        label: l10n.t('設定', 'Settings'),
      ),
    ];

    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: s.tabBarBg,
          border: Border(top: BorderSide(color: s.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 58,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _TabButton(
                      item: items[i],
                      selected: shell.currentIndex == i,
                      onTap: () => shell.goBranch(
                        i,
                        // 同じタブを再度タップしたら、そのタブの先頭に戻る。
                        initialLocation: i == shell.currentIndex,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final color = selected ? s.primary : s.textSecondary;

    return InkWell(
      onTap: onTap,
      splashColor: s.primary.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(selected ? item.selectedIcon : item.icon, size: 23, color: color),
          const SizedBox(height: 2),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
