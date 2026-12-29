import 'dart:convert';

import 'package:drift/drift.dart';

import '../data/database/database.dart';

/// データのエクスポートとインポート。
///
/// 形式は単一の JSON。**論理削除済みの行も含める**
/// （将来クラウド同期を入れたときに、削除が失われないようにするため）。
///
/// 詳細は `docs/03-データモデル.md` §6。
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const formatVersion = 1;
  static const appVersion = '1.2.0';

  Future<String> exportJson() async {
    final tables = <String, List<Map<String, Object?>>>{};

    for (final table in _db.allTables) {
      final rows = await _db.customSelect('SELECT * FROM ${table.actualTableName}').get();
      tables[table.actualTableName] = rows.map((r) => r.data).toList();
    }

    return const JsonEncoder.withIndent('  ').convert({
      'format_version': formatVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'app_version': appVersion,
      'tables': tables,
    });
  }

  Future<ImportResult> importJson(
    String json, {
    required ImportMode mode,
    bool isEn = false,
  }) async {
    final Map<String, Object?> decoded;
    try {
      decoded = jsonDecode(json) as Map<String, Object?>;
    } on Object {
      return ImportResult.failure(
        isEn ? 'Could not read the backup format.' : 'ファイルの形式が読み取れませんでした',
      );
    }

    final version = decoded['format_version'];
    if (version is! int || version > formatVersion) {
      return ImportResult.failure(
        isEn
            ? 'This backup was created with a newer version. Please update the app.'
            : 'このファイルは新しいバージョンで作成されています。アプリを更新してください',
      );
    }

    final tables = decoded['tables'];
    if (tables is! Map) {
      return ImportResult.failure(
        isEn ? 'No data found in backup.' : 'データが含まれていません',
      );
    }

    var imported = 0;

    await _db.transaction(() async {
      if (mode == ImportMode.replace) {
        // 外部キーの順序を気にせず消せるよう、制約を一時的に外す。
        await _db.customStatement('PRAGMA foreign_keys = OFF');
        for (final table in _db.allTables.toList().reversed) {
          await _db.customStatement('DELETE FROM ${table.actualTableName}');
        }
        await _db.customStatement('PRAGMA foreign_keys = ON');
      }

      for (final table in _db.allTables) {
        final rows = tables[table.actualTableName];
        if (rows is! List) continue;

        for (final row in rows) {
          if (row is! Map) continue;
          final data = row.map((k, v) => MapEntry(k as String, v));
          final columns = data.keys.join(', ');
          final placeholders = List.filled(data.length, '?').join(', ');
          final values = data.values.map(Variable.new).toList();

          // 置換モードは全消し後なので衝突しない。
          // マージモードは「同じ id があれば上書き」でよい
          // （更新日時での勝敗判定は同期を入れるときに実装する）。
          await _db.customInsert(
            'INSERT OR REPLACE INTO ${table.actualTableName} '
            '($columns) VALUES ($placeholders)',
            variables: values,
          );
          imported++;
        }
      }
    });

    return ImportResult.success(imported);
  }
}

enum ImportMode {
  /// 既存のデータをすべて消してから取り込む。
  replace,

  /// 同じ id の行は上書きし、それ以外は追加する。
  merge,
}

class ImportResult {
  const ImportResult.success(this.importedRows)
    : isSuccess = true,
      message = null;

  const ImportResult.failure(this.message)
    : isSuccess = false,
      importedRows = 0;

  final bool isSuccess;
  final int importedRows;
  final String? message;
}
