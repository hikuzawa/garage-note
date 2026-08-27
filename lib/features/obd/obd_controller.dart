import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_ble/universal_ble.dart';

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../services/obd/obd_connection.dart';
import '../../services/obd/obd_protocol.dart';

/// OBD2 接続の状態。
sealed class ObdState {
  const ObdState();
}

/// 未接続。[error] があれば直前の失敗理由。
class ObdDisconnected extends ObdState {
  const ObdDisconnected([this.error]);
  final String? error;
}

/// アダプタを探している。
class ObdScanning extends ObdState {
  const ObdScanning(this.devices);
  final List<BleDevice> devices;
}

/// 接続処理中。
class ObdConnecting extends ObdState {
  const ObdConnecting(this.deviceName);
  final String deviceName;
}

/// 接続済み。
class ObdConnected extends ObdState {
  const ObdConnected({
    required this.deviceName,
    this.values = const {},
    this.isReadingCodes = false,
    this.notice,
  });

  final String deviceName;

  /// 直近に読めた計測値。読めなかった項目は入らない。
  final Map<ObdPid, double> values;

  final bool isReadingCodes;

  /// 「走行距離を記録しました」のような一時的な通知。
  final String? notice;

  ObdConnected copyWith({
    Map<ObdPid, double>? values,
    bool? isReadingCodes,
    String? notice,
    bool clearNotice = false,
  }) => ObdConnected(
    deviceName: deviceName,
    values: values ?? this.values,
    isReadingCodes: isReadingCodes ?? this.isReadingCodes,
    notice: clearNotice ? null : (notice ?? this.notice),
  );
}

/// OBD2 の接続とデータ取得をまとめる。
///
/// **実車が無いと動作を確かめられない**ため、失敗しても画面が固まらないこと
/// （必ず [ObdDisconnected] に戻れること）を優先した作りにしている。
class ObdController extends Notifier<ObdState> {
  ObdConnection? _conn;
  StreamSubscription<List<BleDevice>>? _scanSub;
  Timer? _pollTimer;

  @override
  ObdState build() {
    ref.onDispose(_teardown);
    return const ObdDisconnected();
  }

  void _teardown() {
    _pollTimer?.cancel();
    _scanSub?.cancel();
    _conn?.disconnect();
    _conn = null;
  }

  Future<void> startScan() async {
    if (!await ObdConnection.isBluetoothReady()) {
      state = const ObdDisconnected('Bluetooth をオンにしてください');
      return;
    }

    state = const ObdScanning([]);
    await _scanSub?.cancel();
    _scanSub = ObdConnection.scan().listen(
      (devices) {
        if (state is ObdScanning) state = ObdScanning(devices);
      },
      onError: (Object e) {
        state = ObdDisconnected(e is ObdException ? e.message : '$e');
      },
    );
  }

  Future<void> stopScan() async {
    await _scanSub?.cancel();
    _scanSub = null;
    await ObdConnection.stopScan();
    if (state is ObdScanning) state = const ObdDisconnected();
  }

  Future<void> connect(BleDevice device) async {
    await _scanSub?.cancel();
    _scanSub = null;
    await ObdConnection.stopScan();

    final name = device.name ?? '不明なデバイス';
    state = ObdConnecting(name);

    try {
      final conn = await ObdConnection.connect(device);
      conn.onDisconnected = () {
        _pollTimer?.cancel();
        _conn = null;
        state = const ObdDisconnected('アダプタとの接続が切れました');
      };
      _conn = conn;
      state = ObdConnected(deviceName: name);
      _startPolling();
    } on ObdException catch (e) {
      state = ObdDisconnected(e.message);
    } on Object catch (e) {
      state = ObdDisconnected('接続できませんでした（$e）');
    }
  }

  /// 計器表示のために定期的に読む。
  ///
  /// ELM327 は1本の線で順番に会話するため、**前の読み取りが終わる前に
  /// 次を投げると詰まる**。タイマーで固定間隔にせず、1巡終わってから
  /// 次を始める形にしている。
  void _startPolling() {
    _pollTimer?.cancel();
    scheduleMicrotask(_pollLoop);
  }

  Future<void> _pollLoop() async {
    while (true) {
      final conn = _conn;
      final current = state;
      if (conn == null || current is! ObdConnected) return;

      try {
        final samples = await conn.readAll(ObdPid.liveGauges);
        final next = state;
        if (next is! ObdConnected) return;
        state = next.copyWith(
          values: {for (final s in samples) s.pid: s.value},
        );
      } on Object {
        // 一時的な読み取り失敗で切断まではしない。次の巡回で回復しうる。
      }

      // 詰め込みすぎると応答が遅れるので少し間を空ける。
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
  }

  /// 今の計測値を記録として保存する。
  Future<void> saveSnapshot(String vehicleId) async {
    final current = state;
    if (current is! ObdConnected || current.values.isEmpty) return;

    final now = DateTime.now();
    await ref
        .read(databaseProvider)
        .obdDao
        .insertReadings([
          for (final entry in current.values.entries)
            ObdReadingsCompanion.insert(
              vehicleId: vehicleId,
              recordedAt: now,
              pid: entry.key.pid,
              pidLabel: entry.key.label,
              value: entry.value,
              unit: entry.key.unit,
            ),
        ]);

    state = current.copyWith(notice: '現在の値を記録しました');
  }

  /// 車から総走行距離を読んで、記録に反映する。
  ///
  /// **標準の PID に総走行距離が無い車種が多い**（メーカー独自コマンドが要る）。
  /// 取れなかった場合はその旨を伝えて、手入力に誘導する。
  Future<void> syncOdometer(String vehicleId) async {
    final conn = _conn;
    final current = state;
    if (conn == null || current is! ObdConnected) return;

    final km = await conn.read(ObdPid.odometer);
    if (km == null || km <= 0) {
      state = current.copyWith(
        notice: 'この車では総走行距離を読み取れませんでした。手入力で記録してください。',
      );
      return;
    }

    await ref
        .read(vehicleRepositoryProvider)
        .recordOdometer(vehicleId, km, source: OdometerSource.obd);

    state = current.copyWith(notice: '走行距離 ${km.toStringAsFixed(0)} km を記録しました');
  }

  /// 故障コードを読み取って保存する。
  Future<void> readTroubleCodes(String vehicleId) async {
    final conn = _conn;
    final current = state;
    if (conn == null || current is! ObdConnected) return;

    state = current.copyWith(isReadingCodes: true);
    try {
      final codes = await conn.readTroubleCodes();
      await ref
          .read(databaseProvider)
          .obdDao
          .recordCodes(
            vehicleId,
            [
              for (final code in codes)
                (code: code, description: obdTroubleCodeDescriptions[code]),
            ],
          );

      final next = state;
      if (next is! ObdConnected) return;
      state = next.copyWith(
        isReadingCodes: false,
        notice: codes.isEmpty ? '故障コードはありませんでした' : '${codes.length}件の故障コードを読み取りました',
      );
    } on Object catch (e) {
      final next = state;
      if (next is ObdConnected) {
        state = next.copyWith(isReadingCodes: false, notice: '読み取りに失敗しました（$e）');
      }
    }
  }

  /// 故障コードを消去する。呼ぶ前に UI 側で確認を取ること。
  Future<void> clearTroubleCodes(String vehicleId) async {
    final conn = _conn;
    final current = state;
    if (conn == null || current is! ObdConnected) return;

    try {
      await conn.clearTroubleCodes();
      await ref.read(databaseProvider).obdDao.markAllCleared(vehicleId);
      final next = state;
      if (next is ObdConnected) {
        state = next.copyWith(notice: '故障コードを消去しました');
      }
    } on Object catch (e) {
      final next = state;
      if (next is ObdConnected) {
        state = next.copyWith(notice: '消去に失敗しました（$e）');
      }
    }
  }

  void clearNotice() {
    final current = state;
    if (current is ObdConnected) state = current.copyWith(clearNotice: true);
  }

  Future<void> disconnect() async {
    _pollTimer?.cancel();
    final conn = _conn;
    _conn = null;
    await conn?.disconnect();
    state = const ObdDisconnected();
  }
}

final obdControllerProvider = NotifierProvider<ObdController, ObdState>(
  ObdController.new,
);

/// 保存済みの故障コード（未消去のもの）。
final activeTroubleCodesProvider =
    StreamProvider.family<List<ObdTroubleCode>, String>(
      (ref, vehicleId) =>
          ref.watch(databaseProvider).obdDao.watchActiveCodes(vehicleId),
    );

/// 故障コードの履歴（消去済みも含む）。
final troubleCodeHistoryProvider =
    StreamProvider.family<List<ObdTroubleCode>, String>(
      (ref, vehicleId) =>
          ref.watch(databaseProvider).obdDao.watchAllCodes(vehicleId),
    );
