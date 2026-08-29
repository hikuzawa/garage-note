import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/services/obd/obd_connection.dart';
import 'package:universal_ble/universal_ble.dart';

BleDevice _device(String id, String name) =>
    BleDevice(deviceId: id, name: name);

void main() {
  group('アダプタ一覧の並び', () {
    test('電波の強いものが上に来る', () {
      final devices = [
        _device('far', 'FAR'),
        _device('near', 'NEAR'),
        _device('mid', 'MID'),
      ];
      // dBm は負の値で、0 に近いほど強い。
      final peak = {'far': -90, 'near': -40, 'mid': -65};

      final sorted = ObdConnection.sortBySignal(devices, peak);

      expect(sorted.map((d) => d.deviceId), ['near', 'mid', 'far']);
    });

    test('強度の分からない機器は末尾に置く', () {
      final devices = [_device('unknown', 'UNKNOWN'), _device('weak', 'WEAK')];
      final sorted = ObdConnection.sortBySignal(devices, {'weak': -95});

      // 強度不明でも選べる必要があるので、消さずに下へ送る。
      expect(sorted.map((d) => d.deviceId), ['weak', 'unknown']);
    });

    test('強度が分からないもの同士は名前順で安定させる', () {
      final devices = [_device('b', 'BBB'), _device('a', 'AAA')];
      final sorted = ObdConnection.sortBySignal(devices, const {});

      // 並びが毎回変わるとタップしづらいので、決まった順にする。
      expect(sorted.map((d) => d.name), ['AAA', 'BBB']);
    });

    test('元のリストを書き換えない', () {
      final devices = [_device('far', 'FAR'), _device('near', 'NEAR')];
      ObdConnection.sortBySignal(devices, {'far': -90, 'near': -40});

      expect(devices.map((d) => d.deviceId), ['far', 'near']);
    });
  });
}
