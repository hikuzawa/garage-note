import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/database/database.dart';
import '../parts/parts_link_action.dart';
import '../pro/pro_upgrade_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final resolver = ref.watch(partsLinkResolverProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        children: [
          // Pro購入・広告は Web 未対応（in_app_purchase / google_mobile_ads とも
          // Webプラットフォームを持たない）。
          if (!kIsWeb) ...[
            if (settings.isPro)
              const ListTile(
                leading: Icon(Icons.workspace_premium),
                title: Text('GarageNote Pro'),
                subtitle: Text('ご購入ありがとうございます。広告は表示されません。'),
              )
            else
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Proにアップグレード'),
                subtitle: const Text('広告非表示・車両登録台数の無制限化'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showProUpgradeSheet(context),
              ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('購入を復元'),
              onTap: () =>
                  ref.read(proPurchaseControllerProvider.notifier).restore(),
            ),
          ],

          _header(context, '車両'),
          ListTile(
            leading: const Icon(Icons.garage_outlined),
            title: const Text('車両の管理'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.vehicles),
          ),
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: const Text('期限（車検・保険・税）'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.reminders),
          ),

          _header(context, '通知'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('通知を受け取る'),
            subtitle: Text(
              kIsWeb
                  ? 'ブラウザ版では通知を予約できません。ホーム画面に表示されます'
                  : '期限が近づいたらお知らせします',
            ),
            value: settings.notificationEnabled && !kIsWeb,
            onChanged: kIsWeb
                ? null
                : (v) => controller.setNotificationEnabled(enabled: v),
          ),
          if (!kIsWeb) ...[
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('通知のタイミング'),
              subtitle: Text(
                settings.notificationDaysBefore
                    .map((d) => d == 1 ? '前日' : '$d日前')
                    .join('、'),
              ),
              enabled: settings.notificationEnabled,
              onTap: () => _editDaysBefore(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('通知する時刻'),
              subtitle: Text(
                '${settings.notificationHour.toString().padLeft(2, "0")}:'
                '${settings.notificationMinute.toString().padLeft(2, "0")}',
              ),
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

          _header(context, '表示'),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('テーマ'),
            subtitle: Text(_themeLabel(settings.themeMode)),
            onTap: () => _pick<ThemeMode>(
              context,
              title: 'テーマ',
              current: settings.themeMode,
              options: ThemeMode.values,
              labelOf: _themeLabel,
              onSelected: controller.setThemeMode,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.straighten),
            title: const Text('距離の単位'),
            subtitle: Text(settings.distanceUnit.label),
            onTap: () => _pick<DistanceUnit>(
              context,
              title: '距離の単位',
              current: settings.distanceUnit,
              options: DistanceUnit.values,
              labelOf: (u) => u.label,
              onSelected: controller.setDistanceUnit,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.speed),
            title: const Text('燃費の単位'),
            subtitle: Text(settings.fuelEconomyUnit.label),
            onTap: () => _pick<FuelEconomyUnit>(
              context,
              title: '燃費の単位',
              current: settings.fuelEconomyUnit,
              options: FuelEconomyUnit.values,
              labelOf: (u) => u.label,
              onSelected: controller.setFuelEconomyUnit,
            ),
          ),

          // OBD2 は Bluetooth を使うため Web では動かない。
          if (!kIsWeb) ...[
            _header(context, '車両との接続'),
            ListTile(
              leading: const Icon(Icons.settings_input_component_outlined),
              title: const Text('OBD2アダプタ'),
              subtitle: const Text('走行距離・エンジンの状態・故障コードを読み取る'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.obd),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.bluetooth_audio_outlined),
              title: const Text('自動で接続する'),
              subtitle: Text(
                settings.obdLastDeviceName == null
                    ? '一度つなぐと、次からは車に乗るだけで自動でつながります'
                    : '${settings.obdLastDeviceName} · 車の電源が入ると自動でつながります',
              ),
              value: settings.obdAutoConnect,
              onChanged: (v) => controller.setObdAutoConnect(enabled: v),
            ),
            if (settings.obdLastDeviceId != null)
              ListTile(
                leading: const Icon(Icons.link_off),
                title: const Text('覚えたアダプタを忘れる'),
                subtitle: const Text('別のアダプタに替えたときに使います'),
                onTap: controller.forgetObdDevice,
              ),
            SwitchListTile(
              secondary: const Icon(Icons.save_outlined),
              title: const Text('計測値を自動で記録する'),
              subtitle: const Text('つないでいる間、一定間隔で端末内に保存します'),
              value: settings.obdAutoLog,
              onChanged: (v) => controller.setObdAutoLog(enabled: v),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('記録の間隔'),
              subtitle: Text('${settings.obdLogIntervalSeconds}秒ごと'),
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
            ListTile(
              leading: const Icon(Icons.auto_delete_outlined),
              title: const Text('記録を残す期間'),
              subtitle: Text(
                settings.obdRetentionDays <= 0
                    ? '消さない'
                    : '${settings.obdRetentionDays}日ぶん',
              ),
              onTap: () => _pick<int>(
                context,
                title: '記録を残す期間',
                current: settings.obdRetentionDays,
                options: const [30, 90, 180, 365, 0],
                labelOf: (v) => v <= 0 ? '消さない' : '$v日ぶん',
                onSelected: controller.setObdRetentionDays,
              ),
            ),
          ],

          _header(context, 'データ'),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('バックアップと復元'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.dataSettings),
          ),

          _header(context, 'このアプリについて'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('バージョン'),
            subtitle: const Text('1.1.0'),
          ),
          if (!kIsWeb)
            ListTile(
              leading: const Icon(Icons.star_outline),
              title: const Text('レビューを書く'),
              subtitle: const Text('ストアでの評価は開発の励みになります'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  ref.read(reviewPromptServiceProvider).openStoreListing(),
            ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('ライセンス'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'GarageNote',
              applicationVersion: '1.1.0',
            ),
          ),
          if (resolver.isAffiliate)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'Amazonのアソシエイトとして、GarageNoteは適格販売により収入を得ています。',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(
      text,
      style: context.texts.labelLarge?.copyWith(
        color: context.colors.primary,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  static String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => '端末の設定に従う',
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
                  ? Icon(Icons.check, color: context.colors.primary)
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
