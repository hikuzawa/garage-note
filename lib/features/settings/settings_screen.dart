import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/database/database.dart';
import '../../domain/models/kuruma_karte_catalog.dart';
import '../obd/obd_controller.dart';
import '../parts/parts_link_action.dart';
import '../pro/pro_upgrade_sheet.dart';
import '../shared/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final resolver = ref.watch(partsLinkResolverProvider);
    final vehicles = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
    final obdConnected = !kIsWeb && ref.watch(obdControllerProvider) is ObdConnected;

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          if (!kIsWeb) ...[
            if (settings.isPro)
              Card(
                color: s.primarySoft,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(Icons.workspace_premium, color: s.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GarageNote Pro',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: s.textPrimary,
                              ),
                            ),
                            Text(
                              'ご購入ありがとうございます。広告は表示されません。',
                              style: TextStyle(
                                fontSize: 12,
                                color: s.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [s.primary, s.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_outlined,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'GarageNote Pro（買い切り）',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '広告非表示・車両登録が無制限',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => showProUpgradeSheet(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          child: Text(
                            '詳細 ›',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: s.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      ref.read(proPurchaseControllerProvider.notifier).restore(),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                  ),
                  child: Text(
                    '購入を復元する',
                    style: TextStyle(fontSize: 12, color: s.textSecondary),
                  ),
                ),
              ),
            ],
          ],

          _groupHeader(context, '車両・期限'),
          _SettingsGroup(
            children: [
              _SettingsRow(
                leading: VehicleAvatarStack(vehicles: vehicles),
                title: '車両の管理',
                trailingText: '${vehicles.length}台',
                onTap: () => context.push(Routes.vehicles),
              ),
              _SettingsRow(
                icon: Icons.event_note_outlined,
                title: '法定イベント・期限',
                subtitle: '車検・12か月点検・保険・税金',
                onTap: () => context.push(Routes.reminders),
              ),
            ],
          ),

          _groupHeader(context, '通知・リマインド'),
          _SettingsGroup(
            children: [
              _SettingsSwitchRow(
                title: '期限リマインド通知',
                subtitle: kIsWeb
                    ? 'ブラウザ版では通知を予約できません'
                    : null,
                value: settings.notificationEnabled && !kIsWeb,
                onChanged: kIsWeb
                    ? null
                    : (v) => controller.setNotificationEnabled(enabled: v),
              ),
              if (!kIsWeb) ...[
                _SettingsRow(
                  title: '通知のタイミング',
                  trailingText: settings.notificationDaysBefore
                      .map((d) => d == 1 ? '前日' : '$d日前')
                      .join('・'),
                  enabled: settings.notificationEnabled,
                  onTap: () => _editDaysBefore(context, ref),
                ),
                _SettingsRow(
                  title: '通知時刻',
                  trailingText:
                      '${settings.notificationHour.toString().padLeft(2, '0')}:${settings.notificationMinute.toString().padLeft(2, '0')}',
                  tabularTrailing: true,
                  enabled: settings.notificationEnabled,
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: settings.notificationTime,
                    );
                    if (picked != null) {
                      await controller.setNotificationTime(picked);
                    }
                  },
                ),
              ],
            ],
          ),

          _groupHeader(context, '表示・単位'),
          _SettingsGroup(
            children: [
              _SettingsRow(
                title: '外観テーマ',
                trailingText: _themeLabel(settings.themeMode),
                onTap: () => _pick<ThemeMode>(
                  context,
                  title: '外観テーマ',
                  current: settings.themeMode,
                  options: ThemeMode.values,
                  labelOf: _themeLabel,
                  onSelected: controller.setThemeMode,
                ),
              ),
              _SettingsRow(
                title: '距離の単位',
                trailingText: settings.distanceUnit.label,
                tabularTrailing: true,
                onTap: () => _pick<DistanceUnit>(
                  context,
                  title: '距離の単位',
                  current: settings.distanceUnit,
                  options: DistanceUnit.values,
                  labelOf: (u) => u.label,
                  onSelected: controller.setDistanceUnit,
                ),
              ),
              _SettingsRow(
                title: '燃費の単位',
                trailingText: settings.fuelEconomyUnit.label,
                tabularTrailing: true,
                onTap: () => _pick<FuelEconomyUnit>(
                  context,
                  title: '燃費の単位',
                  current: settings.fuelEconomyUnit,
                  options: FuelEconomyUnit.values,
                  labelOf: (u) => u.label,
                  onSelected: controller.setFuelEconomyUnit,
                ),
              ),
            ],
          ),

          if (!kIsWeb) ...[
            _groupHeader(context, '車両との接続（OBD2）'),
            _SettingsGroup(
              children: [
                _SettingsRow(
                  title: 'OBD2アダプタ',
                  subtitle: settings.obdLastDeviceName ?? '未登録',
                  trailingWidget: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: obdConnected
                              ? context.statusColors.ok
                              : context.statusColors.neutral,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        obdConnected ? '接続済み' : '未接続',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: obdConnected
                              ? context.statusColors.ok
                              : s.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => context.push(Routes.obd),
                ),
                _SettingsSwitchRow(
                  title: '自動接続',
                  value: settings.obdAutoConnect,
                  onChanged: (v) => controller.setObdAutoConnect(enabled: v),
                ),
                _SettingsSwitchRow(
                  title: '計測値の自動記録',
                  subtitle:
                      '${settings.obdLogIntervalSeconds}秒ごと · ${settings.obdRetentionDays <= 0 ? '無期限保存' : '${settings.obdRetentionDays}日保存'}',
                  value: settings.obdAutoLog,
                  onChanged: (v) => controller.setObdAutoLog(enabled: v),
                ),
                _SettingsRow(
                  title: '記録の間隔',
                  trailingText: settings.obdLogIntervalSeconds < 60
                      ? '${settings.obdLogIntervalSeconds}秒ごと'
                      : '${settings.obdLogIntervalSeconds ~/ 60}分ごと',
                  enabled: settings.obdAutoLog,
                  onTap: () => _pick<int>(
                    context,
                    title: '記録の間隔',
                    current: settings.obdLogIntervalSeconds,
                    options: const [10, 30, 60, 300],
                    labelOf: (v) => v < 60 ? '$v秒ごと' : '${v ~/ 60}分ごと',
                    onSelected: controller.setObdLogIntervalSeconds,
                  ),
                ),
                _SettingsRow(
                  title: '記録を残す期間',
                  trailingText: settings.obdRetentionDays <= 0
                      ? '消さない'
                      : '${settings.obdRetentionDays}日ぶん',
                  onTap: () => _pick<int>(
                    context,
                    title: '記録を残す期間',
                    current: settings.obdRetentionDays,
                    options: const [30, 90, 180, 365, 0],
                    labelOf: (v) => v <= 0 ? '消さない' : '$v日ぶん',
                    onSelected: controller.setObdRetentionDays,
                  ),
                ),
                if (settings.obdLastDeviceId != null)
                  _SettingsRow(
                    title: '覚えたアダプタを忘れる',
                    subtitle: '別のアダプタに替えたときに使います',
                    onTap: controller.forgetObdDevice,
                  ),
              ],
            ),
          ],

          _groupHeader(context, 'データ管理'),
          _SettingsGroup(
            children: [
              _SettingsRow(
                title: 'バックアップ・復元・CSV書き出し',
                subtitle: '端末内保存',
                onTap: () => context.push(Routes.dataSettings),
              ),
            ],
          ),

          _groupHeader(context, '姉妹Webサービス'),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.shield_outlined,
                title: 'クルマ点検カルテ（Web）',
                subtitle: '中古車リコール・WLTC燃費DB · kuruma-karte.pages.dev',
                onTap: () => launchUrl(
                  Uri.parse('${KurumaKarteCatalog.defaultSiteOrigin}/'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),

          _groupHeader(context, 'このアプリについて'),
          _SettingsGroup(
            children: [
              const _SettingsRow(
                title: 'バージョン',
                trailingText: '1.1.0',
                tabularTrailing: true,
                showChevron: false,
              ),
              if (!kIsWeb)
                _SettingsRow(
                  title: 'レビューを書く',
                  onTap: () =>
                      ref.read(reviewPromptServiceProvider).openStoreListing(),
                ),
              _SettingsRow(
                title: 'ライセンス',
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'GarageNote',
                  applicationVersion: '1.1.0',
                ),
              ),
            ],
          ),

          if (resolver.isAffiliate)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
              child: Text(
                'Amazonのアソシエイトとして、GarageNoteは適格販売により収入を得ています。',
                style: TextStyle(fontSize: 11, color: s.textSecondary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _groupHeader(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.surfaces.textSecondary,
      ),
    ),
  );

  static String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'システム設定',
    ThemeMode.light => 'ライト',
    ThemeMode.dark => 'ダーク',
  };

  Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required T current,
    required List<T> options,
    required String Function(T) labelOf,
    required void Function(T) onSelected,
  }) async {
    final result = await showDialog<T>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          for (final option in options)
            ListTile(
              title: Text(labelOf(option)),
              trailing: option == current
                  ? Icon(Icons.check, color: context.surfaces.primary)
                  : null,
              onTap: () => Navigator.pop(context, option),
            ),
        ],
      ),
    );
    if (result != null) onSelected(result);
  }

  Future<void> _editDaysBefore(BuildContext context, WidgetRef ref) async {
    const choices = [90, 60, 30, 14, 7, 3, 1];
    final selected = ref
        .read(settingsProvider)
        .notificationDaysBefore
        .toSet();

    final result = await showDialog<Set<int>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('通知のタイミング'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final days in choices)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: selected.contains(days),
                  title: Text(days == 1 ? '前日' : '$days日前'),
                  onChanged: (v) => setState(() {
                    if (v ?? false) {
                      selected.add(days);
                    } else {
                      selected.remove(days);
                    }
                  }),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selected),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      await ref
          .read(settingsProvider.notifier)
          .setNotificationDaysBefore(result.toList());
    }
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(indent: 14, endIndent: 14),
          children[i],
        ],
      ],
    ),
  );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailingText,
    this.trailingWidget,
    this.tabularTrailing = false,
    this.showChevron = true,
    this.enabled = true,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final String? trailingText;
  final Widget? trailingWidget;
  final bool tabularTrailing;
  final bool showChevron;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 12),
              ] else if (icon != null) ...[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: s.primarySoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 17, color: s.primary),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: s.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 1.5),
                      Text(
                        subtitle!,
                        style: TextStyle(fontSize: 11, color: s.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingWidget != null) ...[
                const SizedBox(width: 8),
                trailingWidget!,
              ] else if (trailingText != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    trailingText!,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (tabularTrailing
                            ? TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: s.textSecondary,
                              ).tabular
                            : TextStyle(
                                fontSize: 12.5,
                                color: s.textSecondary,
                              )),
                  ),
                ),
              ],
              if (showChevron && onTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: s.textSecondary.withValues(alpha: 0.7),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: s.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1.5),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 11, color: s.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
