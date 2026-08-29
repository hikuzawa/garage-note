import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:universal_ble/universal_ble.dart';

import 'obd_protocol.dart';

/// ELM327 アダプタとの Bluetooth 接続。
///
/// **実車とアダプタが無いと動作確認できない層**なので、応答の解釈は
/// [ObdResponseParser] に逃がし、ここは「送って、区切りまで読む」だけに絞る。
///
/// BLE の ELM327 は機種ごとにサービス UUID が違う。特定の UUID を
/// 決め打ちにすると動かないアダプタが出るため、**書き込める特性と
/// 通知を出せる特性を実際に探して使う**方式にしている。
///
/// BLE ライブラリに `universal_ble`（BSD 3-Clause）を使っている。
/// より広く使われている `flutter_blue_plus` は v2 から**商用利用に
/// 有料ライセンスが必要**になっており、広告と課金のあるこのアプリでは
/// 条件を満たさないため採用していない。差し替える場合は要注意。
class ObdConnection {
  ObdConnection._(this._deviceId, this._serviceId, this._writeId, this._notifyId);

  final String _deviceId;
  final String _serviceId;
  final String _writeId;
  final String _notifyId;

  final _buffer = StringBuffer();
  Completer<String>? _pending;
  bool _closed = false;

  /// 接続が切れたときに呼ばれる。UI 側で表示を戻すために使う。
  void Function()? onDisconnected;

  /// 周囲の Bluetooth 機器を探す。**電波の強い順**に並べて返す。
  ///
  /// ELM327 は名前に `OBD`／`ELM` を含むことが多いが、含まないものもある。
  /// 名前で絞ると繋がらないアダプタが出るので、**絞らず全部返して
  /// ユーザーに選んでもらう**。代わりに近いものが上に来るようにする。
  ///
  /// 並べ替えには「その時点の電波強度」ではなく**それまでの最大値**を使う。
  /// 電波強度は同じ場所でも常に上下するので、都度並べ替えると
  /// **タップしようとした瞬間に行が入れ替わって誤タップを招く**。
  /// 最大値は下がらないため、順番がすぐ落ち着く。
  static Stream<List<BleDevice>> scan() {
    final found = <String, BleDevice>{};
    final peakRssi = <String, int>{};
    late final StreamController<List<BleDevice>> controller;

    controller = StreamController<List<BleDevice>>(
      onListen: () async {
        UniversalBle.onScanResult = (device) {
          // 名前の無いデバイスは選びようがないので出さない。
          final name = device.name;
          if (name == null || name.trim().isEmpty) return;

          found[device.deviceId] = device;
          final rssi = device.rssi;
          if (rssi != null) {
            final peak = peakRssi[device.deviceId];
            if (peak == null || rssi > peak) peakRssi[device.deviceId] = rssi;
          }

          if (!controller.isClosed) {
            controller.add(sortBySignal(found.values.toList(), peakRssi));
          }
        };
        try {
          await UniversalBle.startScan();
        } on Object catch (e) {
          if (!controller.isClosed) controller.addError(ObdException('検索を開始できませんでした（$e）'));
        }
      },
      onCancel: () async {
        UniversalBle.onScanResult = null;
        await stopScan();
      },
    );
    return controller.stream;
  }

  /// 電波の強い順に並べる。強度が分からないものは末尾。
  ///
  /// 純粋な関数としてテストできるよう、スキャン処理から切り出している。
  static List<BleDevice> sortBySignal(
    List<BleDevice> devices,
    Map<String, int> peakRssi,
  ) {
    final sorted = [...devices];
    sorted.sort((a, b) {
      final ra = peakRssi[a.deviceId];
      final rb = peakRssi[b.deviceId];
      if (ra == null && rb == null) {
        return (a.name ?? '').compareTo(b.name ?? '');
      }
      // 強度不明は一番下。選べないわけではないので消しはしない。
      if (ra == null) return 1;
      if (rb == null) return -1;
      return rb.compareTo(ra);
    });
    return sorted;
  }

  static Future<void> stopScan() async {
    try {
      await UniversalBle.stopScan();
    } on Object {
      // 既に止まっている場合は何もしなくてよい。
    }
  }

  /// 以前つないだアダプタを黙って探す。見つからなければ null。
  ///
  /// 自動接続のための入口。**iOS では保存した ID から直接つなぐことができない**
  /// （`getSystemDevices` は既に接続中の機器しか返さず、しかもサービス UUID が
  /// 要る）。そのため一度スキャンして同じ ID を見つけ直す必要がある。
  ///
  /// [timeout] を過ぎたら諦める。車から離れているときに延々と探し続けると
  /// 電池を無駄に使うため。
  static Future<BleDevice?> findKnownDevice(
    String deviceId, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (!await isBluetoothReady()) return null;

    final completer = Completer<BleDevice?>();
    UniversalBle.onScanResult = (device) {
      if (device.deviceId == deviceId && !completer.isCompleted) {
        completer.complete(device);
      }
    };

    try {
      await UniversalBle.startScan();
    } on Object {
      UniversalBle.onScanResult = null;
      return null;
    }

    try {
      return await completer.future.timeout(timeout, onTimeout: () => null);
    } finally {
      UniversalBle.onScanResult = null;
      await stopScan();
    }
  }

  /// Bluetooth が使える状態か。オフのまま検索しても何も見つからないため、
  /// 事前に確かめて案内を出す。
  static Future<bool> isBluetoothReady() async {
    try {
      return await UniversalBle.getBluetoothAvailabilityState() ==
          AvailabilityState.poweredOn;
    } on Object {
      return false;
    }
  }

  /// 接続して ELM327 を初期化する。失敗したら [ObdException] を投げる。
  static Future<ObdConnection> connect(BleDevice device) async {
    try {
      await UniversalBle.connect(
        device.deviceId,
        timeout: const Duration(seconds: 15),
      );
    } on Object catch (e) {
      throw ObdException('アダプタに接続できませんでした（$e）');
    }

    List<BleService> services;
    try {
      services = await UniversalBle.discoverServices(device.deviceId);
    } on Object catch (e) {
      await _safeDisconnect(device.deviceId);
      throw ObdException('アダプタの機能を読み取れませんでした（$e）');
    }

    String? serviceId;
    String? writeId;
    String? notifyId;
    for (final service in services) {
      String? w;
      String? n;
      for (final c in service.characteristics) {
        final props = c.properties;
        if (w == null &&
            (props.contains(CharacteristicProperty.write) ||
                props.contains(CharacteristicProperty.writeWithoutResponse))) {
          w = c.uuid;
        }
        if (n == null &&
            (props.contains(CharacteristicProperty.notify) ||
                props.contains(CharacteristicProperty.indicate))) {
          n = c.uuid;
        }
      }
      // 読み書きは同じサービス内で揃っている必要がある。
      if (w != null && n != null) {
        serviceId = service.uuid;
        writeId = w;
        notifyId = n;
        break;
      }
    }

    if (serviceId == null || writeId == null || notifyId == null) {
      await _safeDisconnect(device.deviceId);
      throw const ObdException(
        'このデバイスは OBD2 アダプタとして使えないようです。別の機器を選んでください。',
      );
    }

    final conn = ObdConnection._(device.deviceId, serviceId, writeId, notifyId);
    try {
      await conn._start();
    } on Object {
      await conn.disconnect();
      rethrow;
    }
    return conn;
  }

  Future<void> _start() async {
    UniversalBle.onValueChange = (deviceId, characteristicId, value, _) {
      if (deviceId == _deviceId) _onData(value);
    };
    UniversalBle.onConnectionChange = (deviceId, isConnected, _) {
      if (deviceId == _deviceId && !isConnected && !_closed) {
        _closed = true;
        // 応答待ちのまま切れると永久に待つので、待機を解く。
        _pending?.complete('');
        _pending = null;
        onDisconnected?.call();
      }
    };

    await UniversalBle.subscribeNotifications(_deviceId, _serviceId, _notifyId);

    for (final command in elmInitCommands) {
      // 初期化の応答は内容を問わない。ATZ 直後は不定な文字列が返る。
      await _send(command, timeout: const Duration(seconds: 5));
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
  }

  void _onData(Uint8List data) {
    if (data.isEmpty) return;
    _buffer.write(ascii.decode(data, allowInvalid: true));

    // ELM327 は応答の終わりにプロンプト `>` を返す。
    // これが来るまでは分割された途中のデータなので待つ。
    final text = _buffer.toString();
    if (!text.contains('>')) return;

    _buffer.clear();
    final pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) pending.complete(text);
  }

  Future<String> _send(
    String command, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (_closed) throw const ObdException('アダプタとの接続が切れています');
    if (_pending != null) throw const ObdException('前のコマンドの応答を待っています');

    _buffer.clear();
    final completer = Completer<String>();
    _pending = completer;

    try {
      await UniversalBle.write(
        _deviceId,
        _serviceId,
        _writeId,
        Uint8List.fromList(ascii.encode('$command\r')),
      );
    } on Object catch (e) {
      _pending = null;
      throw ObdException('コマンドを送信できませんでした（$e）');
    }

    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      _pending = null;
      // 無応答は「対応していない PID」でも起きるため、致命傷にはしない。
      return '';
    }
  }

  /// 1項目を読む。取れなければ null（対応していない PID も含む）。
  Future<double?> read(ObdPid pid) async {
    final raw = await _send(pid.pid);
    if (raw.isEmpty) return null;
    return ObdResponseParser.parseValue(pid, raw);
  }

  /// 複数項目を順に読む。取れなかった項目は結果に含めない。
  ///
  /// ELM327 は1本のシリアル線の上で会話するため、**並列に投げられない**。
  /// 1項目あたり数十〜100ms かかるので、計器表示では項目を絞る。
  Future<List<ObdSample>> readAll(List<ObdPid> pids) async {
    final samples = <ObdSample>[];
    for (final pid in pids) {
      if (_closed) break;
      final value = await read(pid);
      if (value != null) samples.add((pid: pid, value: value));
    }
    return samples;
  }

  /// この車が対応している項目を調べる。
  ///
  /// **対応 PID は車種ごとに違う**ので、固定の一覧を見せても意味がない。
  /// 車に問い合わせて実際に取れるものだけを返す。
  ///
  /// 未対応の PID を毎回読みに行くと、そのたびに応答待ちで時間を捨てる。
  /// 接続直後に1度だけこれを呼び、以降の巡回を対応項目だけに絞ると
  /// **計器の更新が目に見えて速くなる**。
  Future<Set<ObdPid>> supportedPids() async {
    final numbers = <int>{};
    for (final query in supportedPidQueries) {
      if (_closed) break;
      final raw = await _send(query);
      if (raw.isEmpty) continue;
      final queryPid = int.parse(query.substring(2), radix: 16);
      final found = ObdResponseParser.parseSupportedPids(raw, queryPid: queryPid);
      // 空が返ったら、その先の範囲も持っていないことがほとんど。
      if (found.isEmpty) break;
      numbers.addAll(found);
    }

    return {for (final number in numbers) ?ObdPid.byNumber(number)};
  }

  /// 保存されている故障コードを読む。
  Future<List<String>> readTroubleCodes() async {
    final raw = await _send('03', timeout: const Duration(seconds: 5));
    return ObdResponseParser.parseTroubleCodes(raw);
  }

  /// 故障コードを消去する。
  ///
  /// **警告灯を消すだけで、原因は直らない。** 呼ぶ前に必ずユーザーへ
  /// 確認を取ること（UI 側で確認ダイアログを出している）。
  Future<void> clearTroubleCodes() async {
    await _send('04', timeout: const Duration(seconds: 5));
  }

  Future<void> disconnect() async {
    _closed = true;
    UniversalBle.onValueChange = null;
    UniversalBle.onConnectionChange = null;
    _pending = null;
    await _safeDisconnect(_deviceId);
  }

  static Future<void> _safeDisconnect(String deviceId) async {
    try {
      await UniversalBle.disconnect(deviceId);
    } on Object {
      // 既に切れている場合は何もしなくてよい。
    }
  }
}

class ObdException implements Exception {
  const ObdException(this.message);
  final String message;

  @override
  String toString() => message;
}
