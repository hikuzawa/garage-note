import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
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
///
/// [isAutomatic] は自動接続かどうか。ユーザーが選んだ場合と違い、
/// 失敗しても操作の邪魔をしないよう静かに戻したいので区別する。
class ObdConnecting extends ObdState {
  const ObdConnecting(this.deviceName, {this.isAutomatic = false});
  final String deviceName;
  final bool isAutomatic;
}

/// 接続済み。
class ObdConnected extends ObdState {
  const ObdConnected({
    required this.deviceName,
    this.values = const {},
    this.supported = const {},
    this.isReadingCodes = false,
    this.isCheckingSupport = false,
    this.loggedCount = 0,
    this.lastLoggedAt,
    this.notice,
  });

  final String deviceName;

  /// 直近に読めた計測値。読めなかった項目は入らない。
  final Map<ObdPid, double> values;

  /// この車が対応している項目。接続直後に車へ問い合わせて埋める。
  /// 空のあいだは判定前（もしくは問い合わせに失敗した）。
  final Set<ObdPid> supported;

  final bool isReadingCodes;
  final bool isCheckingSupport;

  /// この接続中に自動記録した回数。動いていることを示すために出す。
  final int loggedCount;
  final DateTime? lastLoggedAt;

  /// 「走行距離を記録しました」のような一時的な通知。
  final String? notice;

  ObdConnected copyWith({
    Map<ObdPid, double>? values,
    Set<ObdPid>? supported,
    bool? isReadingCodes,
    bool? isCheckingSupport,
    int? loggedCount,
    DateTime? lastLoggedAt,
    String? notice,
    bool clearNotice = false,
  }) => ObdConnected(
    deviceName: deviceName,
    values: values ?? this.values,
    supported: supported ?? this.supported,
    isReadingCodes: isReadingCodes ?? this.isReadingCodes,
    isCheckingSupport: isCheckingSupport ?? this.isCheckingSupport,
    loggedCount: loggedCount ?? this.loggedCount,
    lastLoggedAt: lastLoggedAt ?? this.lastLoggedAt,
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

  /// 自動記録の宛先。画面から [attachVehicle] で渡される。
  String? _vehicleId;

  DateTime? _lastLogAt;

  /// ユーザーが自分で切ったか。自動再接続がユーザーの意思と戦わないようにする。
  bool _disconnectedByUser = false;

  /// 予期しない切断からの再接続を試みた回数。
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;

  /// 自動接続の予約が成立するのを待つ購読。
  StreamSubscription<bool>? _armedSub;

  @override
  ObdState build() {
    ref.onDispose(_teardown);
    return const ObdDisconnected();
  }

  void _teardown() {
    _reconnectTimer?.cancel();
    _armedSub?.cancel();
    _scanSub?.cancel();
    _conn?.disconnect();
    _conn = null;
  }

  /// どの車の記録として保存するかを教える。画面を開いたときに呼ぶ。
  void attachVehicle(String vehicleId) => _vehicleId = vehicleId;

  bool get _isEn {
    final lang = ref.read(settingsProvider).appLanguage;
    return switch (lang) {
      AppLanguage.ja => false,
      AppLanguage.en => true,
      AppLanguage.system =>
        PlatformDispatcher.instance.locale.languageCode != 'ja',
    };
  }

  String _t(String ja, String en) => _isEn ? en : ja;

  Future<void> startScan() async {
    if (!await ObdConnection.isBluetoothReady()) {
      state = ObdDisconnected(
        _t('Bluetooth をオンにしてください', 'Please turn on Bluetooth'),
      );
      return;
    }

    final settings = ref.read(settingsProvider);
    final knownId = settings.obdLastDeviceId;

    // 覚えているアダプタに既につながっているなら、探す必要はない。
    if (knownId != null && await ObdConnection.isConnected(knownId)) {
      await _establish(
        knownId,
        settings.obdLastDeviceName ?? _t('前回のアダプタ', 'Previous Adapter'),
        isAutomatic: false,
        alreadyConnected: true,
      );
      return;
    }

    await _releaseArm();

    final known = <BleDevice>[
      if (knownId != null)
        BleDevice(
          deviceId: knownId,
          name: settings.obdLastDeviceName ?? _t('前回のアダプタ', 'Previous Adapter'),
        ),
    ];

    state = ObdScanning(known);
    await _scanSub?.cancel();
    _scanSub = ObdConnection.scan().listen(
      (devices) {
        if (state is! ObdScanning) return;
        state = ObdScanning(mergeKnown(known, devices));
      },
      onError: (Object e) {
        state = ObdDisconnected(e is ObdException ? e.message : '$e');
      },
    );
  }

  /// 覚えているアダプタを先頭に、見つかった機器を続ける。
  ///
  /// 同じ機器が広告を出していれば重複するので、ID で取り除く。
  @visibleForTesting
  static List<BleDevice> mergeKnown(
    List<BleDevice> known,
    List<BleDevice> found,
  ) {
    final knownIds = known.map((d) => d.deviceId).toSet();
    return [...known, ...found.where((d) => !knownIds.contains(d.deviceId))];
  }

  /// 自動接続の予約を解除する。
  Future<void> _releaseArm() async {
    await _armedSub?.cancel();
    _armedSub = null;
    final deviceId = ref.read(settingsProvider).obdLastDeviceId;
    if (deviceId != null) await ObdConnection.cancelAutoConnect(deviceId);
  }

  Future<void> stopScan() async {
    await _scanSub?.cancel();
    _scanSub = null;
    await ObdConnection.stopScan();
    if (state is ObdScanning) state = const ObdDisconnected();
  }

  /// 覚えているアダプタへ自動でつなぐ。画面を開いたときに呼ぶ。
  ///
  /// 一度つないだ機器は ID から直接つなげるので、**探し直す必要はない。**
  ///
  /// **失敗しても何も言わない。** 車から離れているときは繋がらないのが普通で、
  /// そのたびにエラーを出すと画面を開くたび邪魔になる。
  Future<void> autoConnect() async {
    if (state is! ObdDisconnected) return;

    final settings = ref.read(settingsProvider);
    final deviceId = settings.obdLastDeviceId;
    if (!settings.obdAutoConnect || deviceId == null) return;
    if (!await ObdConnection.isBluetoothReady()) return;

    // 予約が既に成立していることがある。その場合に接続要求を出し直すと
    // 二重になるので、初期化だけ行う。
    final connected = await ObdConnection.isConnected(deviceId);
    await _establish(
      deviceId,
      settings.obdLastDeviceName ?? _t('前回のアダプタ', 'Previous Adapter'),
      isAutomatic: true,
      alreadyConnected: connected,
    );
  }

  /// 「アダプタの電源が入ったらつなぐ」予約を入れる。アプリ起動時に呼ぶ。
  ///
  /// **これが「車に乗ったら勝手につながる」動作の本体。**
  /// 画面を開いていなくても、アダプタが起動した時点で接続が成立し、
  /// iOS がアプリをバックグラウンドで起こして記録を再開させる。
  Future<void> armAutoConnect() async {
    final settings = ref.read(settingsProvider);
    final deviceId = settings.obdLastDeviceId;
    if (!settings.obdAutoConnect || deviceId == null) return;

    _armedSub?.cancel();
    _armedSub = ObdConnection.connectionEvents(deviceId).listen((connected) {
      // 予約が成立した瞬間。まだ ELM327 の初期化は済んでいない。
      if (!connected || _conn != null) return;
      unawaited(
        _establish(
          deviceId,
          settings.obdLastDeviceName ?? _t('アダプタ', 'Adapter'),
          isAutomatic: true,
          alreadyConnected: true,
        ),
      );
    });

    ObdConnection.armAutoConnect(deviceId);
  }

  Future<void> connect(BleDevice device) async {
    await _scanSub?.cancel();
    _scanSub = null;
    await ObdConnection.stopScan();
    await _establish(
      device.deviceId,
      device.name ?? _t('不明なデバイス', 'Unknown Device'),
      isAutomatic: false,
    );
  }

  Future<void> _establish(
    String deviceId,
    String name, {
    required bool isAutomatic,
    bool alreadyConnected = false,
  }) async {
    _disconnectedByUser = false;
    state = ObdConnecting(name, isAutomatic: isAutomatic);

    try {
      // 予約が成立してつながった場合、接続は iOS が済ませているので
      // 初期化だけ行う。二重に接続要求を出すと弾かれることがある。
      final conn = alreadyConnected
          ? await ObdConnection.attach(deviceId)
          : await ObdConnection.connectById(deviceId);
      conn.onDisconnected = _handleDropped;
      _conn = conn;
      _reconnectAttempts = 0;
      state = ObdConnected(deviceName: name, isCheckingSupport: true);

      // 次からは探さずに繋げるよう覚えておく。
      await ref
          .read(settingsProvider.notifier)
          .rememberObdDevice(id: deviceId, name: name);

      unawaited(_purgeOldReadings());
      await _detectSupported(conn);
      _startPolling();
    } on ObdException catch (e) {
      state = ObdDisconnected(isAutomatic ? null : e.message);
    } on Object catch (e) {
      state = ObdDisconnected(
        isAutomatic ? null : _t('接続できませんでした（$e）', 'Connection failed ($e)'),
      );
    }
  }

  /// この車で取れる項目を調べる。
  ///
  /// 失敗しても致命傷にはしない。判定できなければ全項目を読みにいく
  /// 従来どおりの動作に戻るだけで、値が取れなくなるわけではない。
  Future<void> _detectSupported(ObdConnection conn) async {
    try {
      final supported = await conn.supportedPids();
      final next = state;
      if (next is! ObdConnected) return;
      state = next.copyWith(supported: supported, isCheckingSupport: false);
    } on Object {
      final next = state;
      if (next is ObdConnected) {
        state = next.copyWith(isCheckingSupport: false);
      }
    }
  }

  /// 接続が予期せず切れたとき。
  void _handleDropped() {
    _conn = null;
    if (_disconnectedByUser) {
      state = const ObdDisconnected();
      return;
    }

    final settings = ref.read(settingsProvider);
    final deviceId = settings.obdLastDeviceId;

    // エンジン始動時など、一瞬切れて戻ることがある。数回は黙って粘る。
    if (settings.obdAutoConnect && deviceId != null && _reconnectAttempts < 3) {
      _reconnectAttempts++;
      state = ObdConnecting(
        settings.obdLastDeviceName ?? _t('アダプタ', 'Adapter'),
        isAutomatic: true,
      );
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(seconds: 5), () async {
        await _establish(
          deviceId,
          settings.obdLastDeviceName ?? _t('アダプタ', 'Adapter'),
          isAutomatic: true,
        );
      });
      return;
    }

    state = ObdDisconnected(
      _t('アダプタとの接続が切れました', 'Disconnected from OBD2 adapter'),
    );

    // 粘っても戻らないなら、車を降りたと考えるのが自然。
    // ここで予約を入れ直しておくと、次に乗ったときは自動でつながる。
    if (settings.obdAutoConnect && deviceId != null) {
      unawaited(armAutoConnect());
    }
  }

  /// 計器表示のために定期的に読む。
  ///
  /// ELM327 は1本の線で順番に会話するため、**前の読み取りが終わる前に
  /// 次を投げると詰まる**。タイマーで固定間隔にせず、1巡終わってから
  /// 次を始める形にしている。
  void _startPolling() => scheduleMicrotask(_pollLoop);

  Future<void> _pollLoop() async {
    while (true) {
      final conn = _conn;
      final current = state;
      if (conn == null || current is! ObdConnected) return;

      try {
        // 対応が分かっているなら未対応の項目は読みに行かない。
        // 未対応の PID は応答待ちで時間を捨てるだけなので、1巡が速くなる。
        final gauges = current.supported.isEmpty
            ? ObdPid.liveGauges
            : ObdPid.liveGauges.where(current.supported.contains).toList();

        final samples = await conn.readAll(gauges);
        final next = state;
        if (next is! ObdConnected) return;
        state = next.copyWith(
          values: {for (final s in samples) s.pid: s.value},
        );

        await _maybeLog(conn);
      } on Object {
        // 一時的な読み取り失敗で切断まではしない。次の巡回で回復しうる。
      }

      // 詰め込みすぎると応答が遅れるので少し間を空ける。
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
  }

  /// 設定した間隔で計測値を自動保存する。
  ///
  /// **計器の更新ごとに書かない。** 数百ms ごとに保存するとDBが一気に太り、
  /// 後から見返すときも細かすぎて役に立たない。
  Future<void> _maybeLog(ObdConnection conn) async {
    // 背後で起こされたときは画面が開いていないので、選択中の車に記録する。
    // ここを画面任せにすると、自動接続で得たデータが行き場を失う。
    final vehicleId = _vehicleId ?? ref.read(settingsProvider).selectedVehicleId;
    if (vehicleId == null) return;

    final settings = ref.read(settingsProvider);
    if (!settings.obdAutoLog) return;

    final interval = Duration(seconds: settings.obdLogIntervalSeconds);
    final last = _lastLogAt;
    if (last != null && DateTime.now().difference(last) < interval) return;

    final current = state;
    if (current is! ObdConnected || current.values.isEmpty) return;

    // 計器に出していない項目（燃料残量・油温・電圧）は変化が遅いので、
    // 毎巡ではなく保存のタイミングでだけ読む。
    final slowPids = ObdPid.logged
        .where((p) => !ObdPid.liveGauges.contains(p))
        .where((p) => current.supported.isEmpty || current.supported.contains(p))
        .toList();

    final slow = <ObdPid, double>{};
    for (final sample in await conn.readAll(slowPids)) {
      slow[sample.pid] = sample.value;
    }

    final now = DateTime.now();
    final all = {...current.values, ...slow};
    await ref.read(databaseProvider).obdDao.insertReadings([
      for (final entry in all.entries)
        ObdReadingsCompanion.insert(
          vehicleId: vehicleId,
          recordedAt: now,
          pid: entry.key.pid,
          pidLabel: entry.key.label,
          value: entry.value,
          unit: entry.key.unit,
        ),
    ]);

    _lastLogAt = now;
    final next = state;
    if (next is ObdConnected) {
      state = next.copyWith(
        loggedCount: next.loggedCount + 1,
        lastLoggedAt: now,
      );
    }
  }

  /// 保存期間を過ぎた計測値を片付ける。接続のたびに1度だけ。
  Future<void> _purgeOldReadings() async {
    try {
      final days = ref.read(settingsProvider).obdRetentionDays;
      if (days <= 0) return;
      await ref
          .read(databaseProvider)
          .obdDao
          .purgeReadingsOlderThan(Duration(days: days));
    } on Object {
      // 片付けに失敗しても本来の動作には影響しない。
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

    state = current.copyWith(
      notice: _t('現在の値を記録しました', 'Snapshot saved'),
    );
  }

  /// 車から総走行距離を読んで、記録に反映する。
  Future<void> syncOdometer(String vehicleId) async {
    final conn = _conn;
    final current = state;
    if (conn == null || current is! ObdConnected) return;

    final km = await conn.read(ObdPid.odometer);
    if (km == null || km <= 0) {
      state = current.copyWith(
        notice: _t(
          'この車では総走行距離を読み取れませんでした。手入力で記録してください。',
          'Could not read odometer from this vehicle. Please enter it manually.',
        ),
      );
      return;
    }

    await ref
        .read(vehicleRepositoryProvider)
        .recordOdometer(vehicleId, km, source: OdometerSource.obd);

    state = current.copyWith(
      notice: _t(
        '走行距離 ${km.toStringAsFixed(0)} km を記録しました',
        'Recorded odometer: ${km.toStringAsFixed(0)} km',
      ),
    );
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
        notice: codes.isEmpty
            ? _t('故障コードはありませんでした', 'No trouble codes found')
            : _t(
                '${codes.length}件の故障コードを読み取りました',
                'Read ${codes.length} trouble code(s)',
              ),
      );
    } on Object catch (e) {
      final next = state;
      if (next is ObdConnected) {
        state = next.copyWith(
          isReadingCodes: false,
          notice: _t('読み取りに失敗しました（$e）', 'Failed to read codes ($e)'),
        );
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
        state = next.copyWith(
          notice: _t('故障コードを消去しました', 'Trouble codes cleared'),
        );
      }
    } on Object catch (e) {
      final next = state;
      if (next is ObdConnected) {
        state = next.copyWith(
          notice: _t('消去に失敗しました（$e）', 'Failed to clear codes ($e)'),
        );
      }
    }
  }

  void clearNotice() {
    final current = state;
    if (current is ObdConnected) state = current.copyWith(clearNotice: true);
  }

  /// ユーザーが自分で切る。**予約も解除する。**
  ///
  /// 切ったつもりなのに数秒後に勝手に繋がると、操作を無視されたと感じる。
  Future<void> disconnect() async {
    _disconnectedByUser = true;
    _reconnectTimer?.cancel();
    _reconnectAttempts = 0;
    await _releaseArm();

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

/// 自動記録された計測値。多いので新しいものから一定件数だけ。
final obdReadingsProvider = StreamProvider.family<List<ObdReading>, String>(
  (ref, vehicleId) => ref.watch(databaseProvider).obdDao.watchReadings(vehicleId),
);
