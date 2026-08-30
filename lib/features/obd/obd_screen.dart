import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:universal_ble/universal_ble.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/database/database.dart';
import '../../services/obd/obd_protocol.dart';
import '../shared/widgets.dart';
import 'obd_controller.dart';

/// OBD2 アダプタに繋いで、車の状態を読む画面。
class ObdScreen extends ConsumerStatefulWidget {
  const ObdScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  ConsumerState<ObdScreen> createState() => _ObdScreenState();
}

class _ObdScreenState extends ConsumerState<ObdScreen> {
  @override
  void initState() {
    super.initState();
    // 画面を開いた時点で、記録先の車と自動接続を仕込む。
    // build の中でやると再描画のたびに走ってしまう。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = ref.read(obdControllerProvider.notifier);
      controller.attachVehicle(widget.vehicleId);
      controller.autoConnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(obdControllerProvider);

    // 通知はスナックバーで出して状態からは消す。
    // 状態に残したままだと画面を戻ってきたときにまた出てしまう。
    ref.listen(obdControllerProvider, (_, next) {
      if (next is ObdConnected && next.notice != null) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(next.notice!)));
        ref.read(obdControllerProvider.notifier).clearNotice();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('OBD2'),
        actions: [
          if (state is ObdConnected)
            TextButton(
              onPressed: () =>
                  ref.read(obdControllerProvider.notifier).disconnect(),
              child: const Text('切断'),
            ),
        ],
      ),
      body: switch (state) {
        ObdDisconnected(:final error) => _Idle(error: error),
        ObdScanning(:final devices) => _DeviceList(devices: devices),
        ObdConnecting(:final deviceName) => _Connecting(deviceName: deviceName),
        ObdConnected() => _Dashboard(
          state: state,
          vehicleId: widget.vehicleId,
        ),
      },
    );
  }
}

/// 未接続。ここから検索を始める。
class _Idle extends ConsumerWidget {
  const _Idle({this.error});

  final String? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
    children: [
      if (error != null) ...[
        Card(
          color: context.colors.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: context.colors.onErrorContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    error!,
                    style: context.texts.bodyMedium?.copyWith(
                      color: context.colors.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
      SectionCard(
        title: 'OBD2アダプタと接続',
        icon: Icons.bluetooth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '車のOBD2ポートに挿したアダプタ（ELM327）と接続すると、'
              '走行距離やエンジンの状態、故障コードを読み取れます。',
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () =>
                  ref.read(obdControllerProvider.notifier).startScan(),
              icon: const Icon(Icons.search),
              label: const Text('アダプタを探す'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Card(
        color: context.colors.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text('使う前に', style: context.texts.titleSmall),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '・Bluetooth対応のOBD2アダプタが必要です\n'
                '・アダプタを車のOBD2ポートに挿してください\n'
                '・エンジンをかける（またはキーをONにする）と読み取れます\n'
                '・車種によっては読み取れない項目があります',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

/// 見つかったアダプタの一覧。
class _DeviceList extends ConsumerWidget {
  const _DeviceList({required this.devices});

  final List<BleDevice> devices;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      const LinearProgressIndicator(),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '検索中… 電波の強い順に並んでいます',
                style: context.texts.bodyMedium,
              ),
            ),
            TextButton(
              onPressed: () =>
                  ref.read(obdControllerProvider.notifier).stopScan(),
              child: const Text('中止'),
            ),
          ],
        ),
      ),
      Expanded(
        child: devices.isEmpty
            ? const EmptyState(
                icon: Icons.bluetooth_searching,
                title: 'まだ見つかりません',
                message: 'アダプタの電源が入っているか確認してください。'
                    '車のキーをONにすると起動するタイプもあります。'
                    '一度つないだアダプタは、見つからなくても一覧の先頭から選べます。',
              )
            : ListView.separated(
                itemCount: devices.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final device = devices[i];
                  return ListTile(
                    leading: const Icon(Icons.bluetooth),
                    title: Text(device.name ?? '不明なデバイス'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        ref.read(obdControllerProvider.notifier).connect(device),
                  );
                },
              ),
      ),
    ],
  );
}

class _Connecting extends StatelessWidget {
  const _Connecting({required this.deviceName});

  final String deviceName;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text('$deviceName に接続しています…', style: context.texts.bodyLarge),
      ],
    ),
  );
}

/// 接続後の本画面。計器・走行距離・故障コード。
class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.state, required this.vehicleId});

  final ObdConnected state;
  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(obdControllerProvider.notifier);
    final codes = ref.watch(activeTroubleCodesProvider(vehicleId));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Row(
          children: [
            Icon(Icons.bluetooth_connected, size: 18, color: context.statusColors.ok),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${state.deviceName} に接続中',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        SectionCard(
          title: 'リアルタイム',
          icon: Icons.speed,
          child: state.values.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'データを読み取っています…\n'
                    '表示されない場合は、エンジンをかけるかキーをONにしてください。',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  children: [
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 2.2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      children: [
                        for (final pid in ObdPid.liveGauges)
                          if (state.values[pid] case final value?)
                            _Gauge(
                              label: pid.label,
                              value: value,
                              unit: pid.unit,
                            ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _AutoLogStatus(state: state),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => controller.saveSnapshot(vehicleId),
                      icon: const Icon(Icons.save_alt),
                      label: const Text('今すぐ記録する'),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),

        _SupportedPids(state: state),
        const SizedBox(height: 16),

        SectionCard(
          title: '走行距離',
          icon: Icons.route,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '車から総走行距離を読み取って記録します。'
                'ただし多くの車は対応していません。'
                '総走行距離は標準の規格にほぼ含まれておらず、'
                'メーカー独自の通信が必要なためです。'
                '取れない場合は手入力してください。',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => controller.syncOdometer(vehicleId),
                icon: const Icon(Icons.sync),
                label: const Text('走行距離を取り込む'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        SectionCard(
          title: '故障コード',
          icon: Icons.warning_amber,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              codes.when(
                data: (list) => list.isEmpty
                    ? Text(
                        '未消去の故障コードはありません。',
                        style: context.texts.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final code in list) _CodeTile(code: code),
                        ],
                      ),
                loading: () => const SizedBox(
                  height: 40,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => const Text('読み込みに失敗しました'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: state.isReadingCodes
                    ? null
                    : () => controller.readTroubleCodes(vehicleId),
                icon: state.isReadingCodes
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: const Text('故障コードを読み取る'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                onPressed: () => _confirmClear(context, controller),
                icon: const Icon(Icons.delete_outline),
                label: const Text('故障コードを消去する'),
              ),
              const SizedBox(height: 8),
              Text(
                '消去すると警告灯は消えますが、不具合そのものは直りません。'
                '原因が残っていれば再び点灯します。',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    ObdController controller,
  ) async {
    final ok = await confirmDelete(
      context,
      title: '故障コードを消去しますか？',
      message: '警告灯は消えますが、不具合の原因は直りません。'
          '整備の前に消すと、原因の特定が難しくなることがあります。',
    );
    if (ok) await controller.clearTroubleCodes(vehicleId);
  }
}

/// 自動記録が動いていることを示す一行。
///
/// 保存は数十秒に1回なので、**何も出さないと「記録されていない」と見える**。
/// 件数と最終時刻を出して、動いているかどうかを判断できるようにする。
class _AutoLogStatus extends ConsumerWidget {
  const _AutoLogStatus({required this.state});

  final ObdConnected state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(settingsProvider.select((s) => s.obdAutoLog));
    final interval = ref.watch(
      settingsProvider.select((s) => s.obdLogIntervalSeconds),
    );

    if (!enabled) {
      return Row(
        children: [
          Icon(
            Icons.pause_circle_outline,
            size: 16,
            color: context.colors.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '自動記録はオフです（設定から変えられます）',
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      );
    }

    final last = state.lastLoggedAt;
    final detail = last == null
        ? '$interval秒ごとに記録します'
        : '${DateFormat('H:mm:ss').format(last)} に記録（この接続で${state.loggedCount}回）';

    return Row(
      children: [
        Icon(
          Icons.fiber_manual_record,
          size: 12,
          color: context.statusColors.ok,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '自動記録中 · $detail',
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// この車で取れる項目の一覧。
///
/// **何が取れるかは車種ごとに違う**ので、車に問い合わせた結果を出す。
/// 一覧を出さないと「取れないのは不具合なのか仕様なのか」が分からない。
class _SupportedPids extends StatelessWidget {
  const _SupportedPids({required this.state});

  final ObdConnected state;

  @override
  Widget build(BuildContext context) {
    if (state.isCheckingSupport) {
      return SectionCard(
        title: 'この車で取れる項目',
        icon: Icons.checklist,
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text('車に問い合わせています…', style: context.texts.bodySmall),
          ],
        ),
      );
    }

    if (state.supported.isEmpty) {
      return SectionCard(
        title: 'この車で取れる項目',
        icon: Icons.checklist,
        child: Text(
          '対応項目を判定できませんでした。'
          'この場合でも値そのものは取得できることがあります。',
          style: context.texts.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );
    }

    final available = ObdPid.values
        .where(state.supported.contains)
        .toList();
    final unavailable = ObdPid.values
        .where((p) => !state.supported.contains(p))
        .toList();

    return SectionCard(
      title: 'この車で取れる項目',
      icon: Icons.checklist,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${available.length}項目に対応しています。'
            '取れる項目は車種ごとに違い、規格にあっても未対応の車があります。',
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final pid in available)
                Chip(
                  label: Text(pid.label, style: context.texts.bodySmall),
                  avatar: Icon(
                    Icons.check,
                    size: 16,
                    color: context.statusColors.ok,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (unavailable.isNotEmpty) ...[
            const SizedBox(height: 12),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: Text(
                '取れない項目（${unavailable.length}）',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    unavailable.map((p) => p.label).join('、'),
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Gauge extends StatelessWidget {
  const _Gauge({required this.label, required this.value, required this.unit});

  final String label;
  final double value;
  final String unit;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: context.texts.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value.toStringAsFixed(value.abs() < 10 ? 1 : 0),
                style: context.texts.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 3),
              Text(unit, style: context.texts.bodySmall),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CodeTile extends StatelessWidget {
  const _CodeTile({required this.code});

  final ObdTroubleCode code;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline, size: 18, color: context.colors.error),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                code.code,
                style: context.texts.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                // 辞書に無いコードは正直に「調べてください」と出す。
                // 適当な推測を書くと整備の判断を誤らせる。
                code.description ?? 'コードの意味は整備工場や検索でご確認ください',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Text(
                '検出: ${DateFormat('yyyy/MM/dd HH:mm').format(code.detectedAt)}',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
