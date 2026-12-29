import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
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
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final resolver = ref.watch(partsLinkResolverProvider);
    final vehicles = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
    final obdConnected =
        !kIsWeb && ref.watch(obdControllerProvider) is ObdConnected;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('設定', 'Settings'))),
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
                              l10n.t(
                                'ご購入ありがとうございます。広告は表示されません。',
                                'Thank you for upgrading. Ads are disabled.',
                              ),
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
                          Text(
                            l10n.t(
                              'GarageNote Pro（買い切り）',
                              'GarageNote Pro (One-Time)',
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.t(
                              '広告非表示・車両登録が無制限',
                              'No ads · Unlimited vehicles',
                            ),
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
                            l10n.t('詳細 ›', 'Details ›'),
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
                    l10n.t('購入を復元する', 'Restore Purchase'),
                    style: TextStyle(fontSize: 12, color: s.textSecondary),
                  ),
                ),
              ),
            ],
          ],

          _groupHeader(context, l10n.t('車両・期限', 'Vehicles & Deadlines')),
          _SettingsGroup(
            children: [
              _SettingsRow(
                leading: VehicleAvatarStack(vehicles: vehicles),
                title: l10n.t('車両の管理', 'Manage Vehicles'),
                trailingText: l10n.t('${vehicles.length}台', '${vehicles.length}'),
                onTap: () => context.push(Routes.vehicles),
              ),
              _SettingsRow(
                icon: Icons.event_note_outlined,
                title: l10n.t('法定イベント・期限', 'Inspections & Deadlines'),
                subtitle: l10n.t(
                  '車検・12か月点検・保険・税金',
                  'Inspection, insurance, tax & renewals',
                ),
                onTap: () => context.push(Routes.reminders),
              ),
            ],
          ),

          _groupHeader(context, l10n.t('通知・リマインド', 'Notifications & Reminders')),
          _SettingsGroup(
            children: [
              _SettingsSwitchRow(
                title: l10n.t('期限リマインド通知', 'Due Date Reminders'),
                subtitle: kIsWeb
                    ? l10n.t(
                        'ブラウザ版では通知を予約できません',
                        'Notifications are unavailable on the web version',
                      )
                    : null,
                value: settings.notificationEnabled && !kIsWeb,
                onChanged: kIsWeb
                    ? null
                    : (v) => controller.setNotificationEnabled(enabled: v),
              ),
              if (!kIsWeb) ...[
                _SettingsRow(
                  title: l10n.t('通知のタイミング', 'Reminder Timing'),
                  trailingText: settings.notificationDaysBefore
                      .map(l10n.daysBeforeLabel)
                      .join(l10n.isJapanese ? '・' : ', '),
                  enabled: settings.notificationEnabled,
                  onTap: () => _editDaysBefore(context, ref),
                ),
                _SettingsRow(
                  title: l10n.t('通知時刻', 'Reminder Time'),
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

          _groupHeader(context, l10n.t('表示・単位', 'Display & Units')),
          _SettingsGroup(
            children: [
              _SettingsRow(
                title: l10n.t('言語', 'Language'),
                trailingText: l10n.appLanguageLabel(settings.appLanguage),
                onTap: () => _pick<AppLanguage>(
                  context,
                  title: l10n.t('言語', 'Language'),
                  current: settings.appLanguage,
                  options: AppLanguage.values,
                  labelOf: l10n.appLanguageLabel,
                  onSelected: controller.setAppLanguage,
                ),
              ),
              _SettingsRow(
                title: l10n.t('外観テーマ', 'Appearance'),
                trailingText: l10n.themeModeLabel(settings.themeMode),
                onTap: () => _pick<ThemeMode>(
                  context,
                  title: l10n.t('外観テーマ', 'Appearance'),
                  current: settings.themeMode,
                  options: ThemeMode.values,
                  labelOf: l10n.themeModeLabel,
                  onSelected: controller.setThemeMode,
                ),
              ),
              _SettingsRow(
                title: l10n.t('距離の単位', 'Distance Unit'),
                trailingText: l10n.distanceUnitLabel(settings.distanceUnit),
                tabularTrailing: true,
                onTap: () => _pick<DistanceUnit>(
                  context,
                  title: l10n.t('距離の単位', 'Distance Unit'),
                  current: settings.distanceUnit,
                  options: DistanceUnit.values,
                  labelOf: l10n.distanceUnitLabel,
                  onSelected: controller.setDistanceUnit,
                ),
              ),
              _SettingsRow(
                title: l10n.t('燃費の単位', 'Fuel Economy Unit'),
                trailingText: settings.fuelEconomyUnit.label,
                tabularTrailing: true,
                onTap: () => _pick<FuelEconomyUnit>(
                  context,
                  title: l10n.t('燃費の単位', 'Fuel Economy Unit'),
                  current: settings.fuelEconomyUnit,
                  options: FuelEconomyUnit.values,
                  labelOf: (u) => u.label,
                  onSelected: controller.setFuelEconomyUnit,
                ),
              ),
            ],
          ),

          if (!kIsWeb) ...[
            _groupHeader(context, l10n.t('車両との接続（OBD2）', 'Vehicle Connection (OBD2)')),
            _SettingsGroup(
              children: [
                _SettingsRow(
                  title: l10n.t('OBD2アダプタ', 'OBD2 Adapter'),
                  subtitle: settings.obdLastDeviceName ?? l10n.notRegistered,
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
                        obdConnected
                            ? l10n.t('接続済み', 'Connected')
                            : l10n.t('未接続', 'Disconnected'),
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
                  title: l10n.t('自動接続', 'Auto-Connect'),
                  value: settings.obdAutoConnect,
                  onChanged: (v) => controller.setObdAutoConnect(enabled: v),
                ),
                _SettingsSwitchRow(
                  title: l10n.t('計測値の自動記録', 'Auto-Log Telemetry'),
                  subtitle:
                      '${l10n.intervalSecondsLabel(settings.obdLogIntervalSeconds)} · ${l10n.retentionDaysLabel(settings.obdRetentionDays)}',
                  value: settings.obdAutoLog,
                  onChanged: (v) => controller.setObdAutoLog(enabled: v),
                ),
                _SettingsRow(
                  title: l10n.t('記録の間隔', 'Logging Interval'),
                  trailingText: l10n.intervalSecondsLabel(
                    settings.obdLogIntervalSeconds,
                  ),
                  enabled: settings.obdAutoLog,
                  onTap: () => _pick<int>(
                    context,
                    title: l10n.t('記録の間隔', 'Logging Interval'),
                    current: settings.obdLogIntervalSeconds,
                    options: const [10, 30, 60, 300],
                    labelOf: l10n.intervalSecondsLabel,
                    onSelected: controller.setObdLogIntervalSeconds,
                  ),
                ),
                _SettingsRow(
                  title: l10n.t('記録を残す期間', 'Log Retention'),
                  trailingText: l10n.retentionDaysLabel(
                    settings.obdRetentionDays,
                  ),
                  onTap: () => _pick<int>(
                    context,
                    title: l10n.t('記録を残す期間', 'Log Retention'),
                    current: settings.obdRetentionDays,
                    options: const [30, 90, 180, 365, 0],
                    labelOf: l10n.retentionDaysLabel,
                    onSelected: controller.setObdRetentionDays,
                  ),
                ),
                if (settings.obdLastDeviceId != null)
                  _SettingsRow(
                    title: l10n.t('覚えたアダプタを忘れる', 'Forget Paired Adapter'),
                    subtitle: l10n.t(
                      '別のアダプタに替えたときに使います',
                      'Use this when switching to a different adapter',
                    ),
                    onTap: controller.forgetObdDevice,
                  ),
              ],
            ),
          ],

          _groupHeader(context, l10n.t('データ管理', 'Data Management')),
          _SettingsGroup(
            children: [
              _SettingsRow(
                title: l10n.t('バックアップ・復元・CSV書き出し', 'Backup, Restore & CSV Export'),
                subtitle: l10n.t('端末内保存', 'Stored locally on device'),
                onTap: () => context.push(Routes.dataSettings),
              ),
            ],
          ),

          _groupHeader(context, l10n.t('姉妹Webサービス', 'Companion Web Service')),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.shield_outlined,
                title: l10n.t('クルマ点検カルテ（Web）', 'Kuruma Karte (Web)'),
                subtitle: l10n.t(
                  '中古車リコール・WLTC燃費DB · kuruma-karte.pages.dev',
                  'Japan recall & WLTC fuel DB · kuruma-karte.pages.dev',
                ),
                onTap: () => launchUrl(
                  Uri.parse('${KurumaKarteCatalog.defaultSiteOrigin}/'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),

          _groupHeader(context, l10n.t('このアプリについて', 'About')),
          _SettingsGroup(
            children: [
              _SettingsRow(
                title: l10n.t('バージョン', 'Version'),
                trailingText: '1.2.0',
                tabularTrailing: true,
                showChevron: false,
              ),
              if (!kIsWeb)
                _SettingsRow(
                  title: l10n.t('レビューを書く', 'Write a Review'),
                  onTap: () =>
                      ref.read(reviewPromptServiceProvider).openStoreListing(),
                ),
              _SettingsRow(
                title: l10n.t('ライセンス', 'Open-Source Licenses'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'GarageNote',
                  applicationVersion: '1.2.0',
                ),
              ),
            ],
          ),

          if (resolver.isAffiliate)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
              child: Text(
                l10n.affiliateDisclosure,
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
    final l10n = context.l10n;
    const choices = [90, 60, 30, 14, 7, 3, 1];
    final selected = ref
        .read(settingsProvider)
        .notificationDaysBefore
        .toSet();

    final result = await showDialog<Set<int>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.t('通知のタイミング', 'Reminder Timing')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final days in choices)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: selected.contains(days),
                  title: Text(l10n.daysBeforeLabel(days)),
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
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selected),
              child: Text(l10n.save),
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
