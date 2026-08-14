import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// 車両の写真を選んで保存する。
///
/// Web には実ファイルシステムが無いので、`Vehicle.photoPath` には
/// 環境によって別の形式の文字列を入れている。
/// - ネイティブ: アプリのドキュメントディレクトリ内のファイルパス
/// - Web: `data:image/jpeg;base64,...` の Data URL（そのまま DB に入る）
///
/// 表示側はどちらの形式かを prefix で判定する。
class VehiclePhotoService {
  const VehiclePhotoService();

  Future<String?> pickAndSave(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();

    if (kIsWeb) {
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    }

    final dir = Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'vehicle_photos'),
    );
    if (!await dir.exists()) await dir.create(recursive: true);

    final file = File(p.join(dir.path, '${_uuid.v4()}.jpg'));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  /// 差し替え・削除で不要になったファイルを消す。Data URL は対象外。
  Future<void> deleteIfLocalFile(String? path) async {
    if (path == null || kIsWeb || path.startsWith('data:')) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
