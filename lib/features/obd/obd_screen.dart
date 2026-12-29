import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:universal_ble/universal_ble.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = ref.read(obdControllerProvider.notifier);
      controller.attachVehicle(widget.vehicleId);
      controller.autoConnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(obdControllerProvider);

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
              child: Text(l10n.t('切断', 'Disconnect')),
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

class _Idle extends ConsumerWidget {
  const _Idle({this.error});

  final String? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (error != null) ...[
          Card(
            color: context.colors.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: context.colors.onErrorContainer,
                  ),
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
          title: l10n.t('OBD2アダプタと接続', 'Connect OBD2 Adapter'),
          icon: Icons.bluetooth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.t(
                  '車のOBD2ポートに挿したアダプタ（ELM327）と接続すると、'
                  '走行距離やエンジンの状態、故障コードを読み取れます。',
                  'Connect a Bluetooth ELM327 adapter plugged into your vehicle\'s OBD2 port '
                  'to read live telemetry, odometer, and diagnostic trouble codes.',
                ),
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () =>
                    ref.read(obdControllerProvider.notifier).startScan(),
                icon: const Icon(Icons.search),
                label: Text(l10n.t('アダプタを探す', 'Scan for Adapters')),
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
                    Text(
                      l10n.t('使う前に', 'Before Connecting'),
                      style: context.texts.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.t(
                    '・Bluetooth対応のOBD2アダプタが必要です\n'
                    '・アダプタを車のOBD2ポートに挿してください\n'
                    '・エンジンをかける（またはキーをONにする）と読み取れます\n'
                    '・車種によっては読み取れない項目があります',
                    '• Requires a Bluetooth BLE OBD2 (ELM327) adapter\n'
                    '• Plug the adapter into your vehicle\'s OBD2 port\n'
                    '• Start the engine or turn the ignition ON\n'
                    '• Available parameters vary by vehicle',
                  ),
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
}

class _DeviceList extends ConsumerWidget {
  const _DeviceList({required this.devices});

  final List<BleDevice> devices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      children: [
        const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.t(
                    '検索中… 電波の強い順に並んでいます',
                    'Scanning... sorted by signal strength',
                  ),
                  style: context.texts.bodyMedium,
                ),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(obdControllerProvider.notifier).stopScan(),
                child: Text(l10n.t('中止', 'Stop')),
              ),
            ],
          ),
        ),
        Expanded(
          child: devices.isEmpty
              ? EmptyState(
                  icon: Icons.bluetooth_searching,
                  title: l10n.t('まだ見つかりません', 'No adapters found yet'),
                  message: l10n.t(
                    'アダプタの電源が入っているか確認してください。'
                    '車のキーをONにすると起動するタイプもあります。'
                    '一度つないだアダプタは、見つからなくても一覧の先頭から選べます。',
                    'Make sure the adapter is powered on (some require ignition ON). '
                    'Previously paired adapters appear at the top of the list.',
                  ),
                )
              : ListView.separated(
                  itemCount: devices.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final device = devices[i];
                    return ListTile(
                      leading: const Icon(Icons.bluetooth),
                      title: Text(
                        device.name ?? l10n.t('不明なデバイス', 'Unknown Device'),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => ref
                          .read(obdControllerProvider.notifier)
                          .connect(device),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _Connecting extends StatelessWidget {
  const _Connecting({required this.deviceName});

  final String deviceName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            l10n.t('$deviceName に接続しています…', 'Connecting to $deviceName...'),
            style: context.texts.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.state, required this.vehicleId});

  final ObdConnected state;
  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(obdControllerProvider.notifier);
    final codes = ref.watch(activeTroubleCodesProvider(vehicleId));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Row(
          children: [
            Icon(
              Icons.bluetooth_connected,
              size: 18,
              color: context.statusColors.ok,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.t(
                  '${state.deviceName} に接続中',
                  'Connected to ${state.deviceName}',
                ),
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        SectionCard(
          title: l10n.t('リアルタイム', 'Live Gauges'),
          icon: Icons.speed,
          child: state.values.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    l10n.t(
                      'データを読み取っています…\n'
                      '表示されない場合は、エンジンをかけるかキーをONにしてください。',
                      'Reading telemetry...\n'
                      'If values do not appear, start the engine or turn ignition ON.',
                    ),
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
                              label: l10n.obdPidLabel(pid),
                              value: value,
                              unit: l10n.obdPidUnit(pid),
                            ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _AutoLogStatus(state: state),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => controller.saveSnapshot(vehicleId),
                      icon: const Icon(Icons.save_alt),
                      label: Text(l10n.t('今すぐ記録する', 'Save Snapshot Now')),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),

        _SupportedPids(state: state),
        const SizedBox(height: 16),

        SectionCard(
          title: l10n.t('走行距離', 'Odometer Sync'),
          icon: Icons.route,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.t(
                  '車から総走行距離を読み取って記録します。'
                  'ただし多くの車は対応していません。'
                  '総走行距離は標準の規格にほぼ含まれておらず、'
                  'メーカー独自の通信が必要なためです。'
                  '取れない場合は手入力してください。',
                  'Reads total odometer from your vehicle. '
                  'Many vehicles do not support standard OBD2 odometer PIDs—enter manually if unavailable.',
                ),
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => controller.syncOdometer(vehicleId),
                icon: const Icon(Icons.sync),
                label: Text(l10n.t('走行距離を取り込む', 'Import Odometer')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        SectionCard(
          title: l10n.t('故障コード', 'Diagnostic Trouble Codes'),
          icon: Icons.warning_amber,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              codes.when(
                data: (list) => list.isEmpty
                    ? Text(
                        l10n.t(
                          '未消去の故障コードはありません。',
                          'No active trouble codes.',
                        ),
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
                error: (_, _) =>
                    Text(l10n.t('読み込みに失敗しました', 'Failed to load codes')),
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
                label: Text(l10n.t('故障コードを読み取る', 'Read Trouble Codes')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                onPressed: () => _confirmClear(context, controller),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.t('故障コードを消去する', 'Clear Trouble Codes')),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.t(
                  '消去すると警告灯は消えますが、不具合そのものは直りません。'
                  '原因が残っていれば再び点灯します。',
                  'Clearing resets the warning light but does not fix the underlying issue. '
                  'The light will return if the fault persists.',
                ),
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
    final l10n = context.l10n;
    final ok = await confirmDelete(
      context,
      title: l10n.t('故障コードを消去しますか？', 'Clear trouble codes?'),
      message: l10n.t(
        '警告灯は消えますが、不具合の原因は直りません。'
        '整備の前に消すと、原因の特定が難しくなることがあります。',
        'This turns off the warning light without repairing the fault. '
        'Clearing before a mechanic inspects the vehicle may make diagnosis harder.',
      ),
    );
    if (ok) await controller.clearTroubleCodes(vehicleId);
  }
}

class _AutoLogStatus extends ConsumerWidget {
  const _AutoLogStatus({required this.state});

  final ObdConnected state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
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
              l10n.t(
                '自動記録はオフです（設定から変えられます）',
                'Auto-logging is off (enable in Settings)',
              ),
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
        ? l10n.t('$interval秒ごとに記録します', 'Logging every ${interval}s')
        : l10n.t(
            '${DateFormat('H:mm:ss').format(last)} に記録（この接続で${state.loggedCount}回）',
            'Logged at ${DateFormat('H:mm:ss').format(last)} (${state.loggedCount} saved)',
          );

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
            l10n.t('自動記録中 · $detail', 'Auto-logging · $detail'),
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _SupportedPids extends StatelessWidget {
  const _SupportedPids({required this.state});

  final ObdConnected state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (state.isCheckingSupport) {
      return SectionCard(
        title: l10n.t('この車で取れる項目', 'Supported Parameters'),
        icon: Icons.checklist,
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.t('車に問い合わせています…', 'Querying vehicle...'),
              style: context.texts.bodySmall,
            ),
          ],
        ),
      );
    }

    if (state.supported.isEmpty) {
      return SectionCard(
        title: l10n.t('この車で取れる項目', 'Supported Parameters'),
        icon: Icons.checklist,
        child: Text(
          l10n.t(
            '対応項目を判定できませんでした。'
            'この場合でも値そのものは取得できることがあります。',
            'Could not determine supported PIDs. Values may still be readable.',
          ),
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
      title: l10n.t('この車で取れる項目', 'Supported Parameters'),
      icon: Icons.checklist,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.t(
              '${available.length}項目に対応しています。'
              '取れる項目は車種ごとに違い、規格にあっても未対応の車があります。',
              '${available.length} parameters supported by this vehicle.',
            ),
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
                  label: Text(
                    l10n.obdPidLabel(pid),
                    style: context.texts.bodySmall,
                  ),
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
                l10n.t(
                  '取れない項目（${unavailable.length}）',
                  'Unsupported (${unavailable.length})',
                ),
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    unavailable
                        .map(l10n.obdPidLabel)
                        .join(l10n.isJapanese ? '、' : ', '),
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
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
                  l10n.obdTroubleCodeDescription(code.code, code.description),
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  l10n.t(
                    '検出: ${Fmt.dateTime(code.detectedAt)}',
                    'Detected: ${Fmt.dateTime(code.detectedAt, isEn: true)}',
                  ),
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
}
