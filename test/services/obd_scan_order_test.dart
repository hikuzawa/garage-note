import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/features/obd/obd_controller.dart';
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

  group('覚えているアダプタの扱い', () {
    // 一度つないだアダプタに iOS が接続したままだと、そのアダプタは
    // 広告を止めるのでスキャンに出てこない。実際にこれで
    // 「接続しているのに見つかりません」になったので、常に選べるようにする。
    test('広告が出ていなくても一覧の先頭に残る', () {
      final known = [_device('saved', 'MY OBD')];
      final found = [_device('other', 'OTHER')];

      final merged = ObdController.mergeKnown(known, found);

      expect(merged.first.deviceId, 'saved');
      expect(merged.map((d) => d.deviceId), ['saved', 'other']);
    });

    test('同じアダプタが広告を出していても二重に並べない', () {
      final known = [_device('saved', 'MY OBD')];
      final found = [_device('saved', 'MY OBD'), _device('other', 'OTHER')];

      final merged = ObdController.mergeKnown(known, found);

      expect(merged.length, 2);
      expect(merged.where((d) => d.deviceId == 'saved').length, 1);
    });

    test('覚えているアダプタが無ければ見つかったものだけ', () {
      final merged = ObdController.mergeKnown(const [], [_device('a', 'A')]);
      expect(merged.map((d) => d.deviceId), ['a']);
    });
  });
}
