import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/database/database.dart';

/// 記録を CSV に書き出す。
///
/// バックアップ（[BackupService] の JSON）とは目的が違う。あちらは
/// 「アプリに戻せること」が目的なので内部 id をそのまま持つが、こちらは
/// **表計算ソフトで人が読むこと** が目的なので、id を並べる代わりに
/// 車両名や区分を日本語のラベルに直して埋める。
///
/// Excel が UTF-8 と判別できるよう、先頭に BOM を付ける。
/// 付けないと日本語が文字化けする（Windows 版 Excel の既定は Shift_JIS）。
class CsvExportService {
  CsvExportService(this._db);

  final AppDatabase _db;

  static const _bom = '﻿';

  /// 日時列を読める文字列に直す SQL 式を組み立てる。
  ///
  /// `customSelect` は生の行を返すため、Drift の型変換が効かず日時が
  /// Unix 秒（`1785547800` のような整数）のまま出てくる。**表計算で開いた
  /// ときに日付として読めなくなる**ので、SQL の側で文字列にしておく。
  ///
  /// Drift は日時を UTC の Unix 秒で保存するので、`localtime` で端末の
  /// タイムゾーンに戻してから整形する。
  static String _date(String column) =>
      "strftime('%Y/%m/%d %H:%M', $column, 'unixepoch', 'localtime')";

  /// 書き出す記録の種類。
  static const kinds = <CsvExportKind>[
    CsvExportKind.fuel,
    CsvExportKind.maintenance,
    CsvExportKind.expense,
    CsvExportKind.odometer,
    CsvExportKind.obd,
  ];

  /// [kind] の内容を CSV 文字列にする。
  ///
  /// [vehicleId] を渡すとその車両だけに絞る。null なら全車両
  /// （行頭に車両名が入るので、表計算側で絞り込める）。
  Future<String> buildCsv(
    CsvExportKind kind, {
    String? vehicleId,
    bool isEn = false,
  }) async {
    final where = vehicleId == null ? '' : 'AND v.id = ?';
    final args = vehicleId == null ? const <Object>[] : <Object>[vehicleId];
    final boolMark = isEn ? 'Yes' : '〇';

    final (header, sql) = switch (kind) {
      CsvExportKind.fuel => (
        isEn
            ? [
                'Vehicle',
                'Date',
                'Odometer (km)',
                'Volume',
                'Unit Price',
                'Total Cost',
                'Full Tank',
                'Missed Previous',
                'Station',
                'Notes',
              ]
            : [
                '車両',
                '給油日',
                '走行距離(km)',
                '給油量',
                '単価(円)',
                '金額(円)',
                '満タン',
                '前回記録漏れ',
                'スタンド',
                'メモ',
              ],
        '''
        SELECT v.name AS vehicle, ${_date('f.filled_at')} AS filled_at,
               f.odometer_km, f.volume, f.unit_price, f.total_cost,
               CASE WHEN f.is_full_tank = 1 THEN '$boolMark' ELSE '' END AS is_full_tank,
               CASE WHEN f.missed_previous = 1 THEN '$boolMark' ELSE '' END AS missed_previous,
               f.station_name, f.note
        FROM fuel_records f
        JOIN vehicles v ON v.id = f.vehicle_id
        WHERE f.deleted_at IS NULL AND v.deleted_at IS NULL $where
        ORDER BY v.name, f.filled_at DESC
        ''',
      ),
      CsvExportKind.maintenance => (
        isEn
            ? [
                'Vehicle',
                'Date',
                'Odometer (km)',
                'Title',
                'Details',
                'Cost',
                'Shop',
                'DIY',
                'Notes',
              ]
            : ['車両', '実施日', '走行距離(km)', '内容', '詳細', '費用(円)', '店舗', 'DIY', 'メモ'],
        '''
        SELECT v.name AS vehicle, ${_date('m.performed_at')} AS performed_at,
               m.odometer_km, m.title, m.detail, m.cost, m.shop_name,
               CASE WHEN m.is_diy = 1 THEN '$boolMark' ELSE '' END AS is_diy,
               m.note
        FROM maintenance_records m
        JOIN vehicles v ON v.id = m.vehicle_id
        WHERE m.deleted_at IS NULL AND v.deleted_at IS NULL $where
        ORDER BY v.name, m.performed_at DESC
        ''',
      ),
      CsvExportKind.expense => (
        isEn
            ? ['Vehicle', 'Date', 'Category', 'Title', 'Amount', 'Notes']
            : ['車両', '支出日', '区分', '項目', '金額(円)', 'メモ'],
        '''
        SELECT v.name AS vehicle, ${_date('e.spent_at')} AS spent_at,
               e.category, e.title, e.amount, e.note
        FROM expenses e
        JOIN vehicles v ON v.id = e.vehicle_id
        WHERE e.deleted_at IS NULL AND v.deleted_at IS NULL $where
        ORDER BY v.name, e.spent_at DESC
        ''',
      ),
      CsvExportKind.odometer => (
        isEn
            ? ['Vehicle', 'Recorded At', 'Odometer (km)', 'Source']
            : ['車両', '記録日時', '走行距離(km)', '出所'],
        '''
        SELECT v.name AS vehicle, ${_date('o.recorded_at')} AS recorded_at,
               o.odometer_km, o.source
        FROM odometer_readings o
        JOIN vehicles v ON v.id = o.vehicle_id
        WHERE o.deleted_at IS NULL AND v.deleted_at IS NULL $where
        ORDER BY v.name, o.recorded_at DESC
        ''',
      ),
      CsvExportKind.obd => (
        isEn
            ? ['Vehicle', 'Recorded At', 'Parameter', 'Value', 'Unit']
            : ['車両', '記録日時', '項目', '値', '単位'],
        '''
        SELECT v.name AS vehicle, ${_date('r.recorded_at')} AS recorded_at,
               r.pid_label, r.value, r.unit
        FROM obd_readings r
        JOIN vehicles v ON v.id = r.vehicle_id
        WHERE r.deleted_at IS NULL AND v.deleted_at IS NULL $where
        ORDER BY v.name, r.recorded_at DESC
        ''',
      ),
    };

    final rows = await _db.customSelect(sql, variables: args.map(_toVar).toList()).get();

    final buffer = StringBuffer()..writeln(_line(header));
    for (final row in rows) {
      buffer.writeln(_line(row.data.values.map((v) => _cell(v, isEn: isEn)).toList()));
    }
    return buffer.toString();
  }

  /// 選ばれた種類をファイルに書き出して、そのパスを返す。
  ///
  /// 呼び出し側で `share_plus` に渡して共有する。一時ディレクトリに置くので
  /// OS がいずれ回収する。同名ファイルが残っていても上書きでよい。
  Future<List<String>> writeFiles(
    List<CsvExportKind> selected, {
    String? vehicleId,
    bool isEn = false,
  }) async {
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd').format(DateTime.now());
    final paths = <String>[];

    for (final kind in selected) {
      final csv = await buildCsv(kind, vehicleId: vehicleId, isEn: isEn);
      // ヘッダ行しかない＝記録がないので、空ファイルを共有しても混乱するだけ。
      if ('\n'.allMatches(csv).length <= 1) continue;

      final file = File(p.join(dir.path, 'garagenote_${kind.fileName}_$stamp.csv'));
      await file.writeAsString('$_bom$csv', encoding: utf8);
      paths.add(file.path);
    }
    return paths;
  }

  static Variable _toVar(Object v) => Variable(v);

  static String _line(List<String> cells) => cells.map(_escape).join(',');

  /// RFC 4180 のエスケープ。カンマ・改行・引用符を含むならクォートで囲む。
  static String _escape(String value) {
    if (!value.contains(RegExp('[,"\n\r]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  /// DB の生の値を、表計算で読める文字列に直す。
  ///
  /// bool 列は SQL 側で `CASE WHEN ... THEN '〇'` に変換済みなので、
  /// ここには来ない（0/1 のまま出さないため）。
  static String _cell(Object? value, {bool isEn = false}) => switch (value) {
    null => '',
    DateTime v => DateFormat('yyyy/MM/dd HH:mm').format(v),
    // 整数で表せる距離や金額に不要な小数点以下を付けない。
    double v => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString(),
    String v => _label(v, isEn: isEn),
    _ => value.toString(),
  };

  /// enum 名（`carWash` など）を表示ラベルに直す。
  ///
  /// 該当しない普通の文字列（車両名やメモ）はそのまま返す。
  static String _label(String raw, {bool isEn = false}) =>
      (isEn ? _enumLabelsEn : _enumLabels)[raw] ?? raw;

  static const _enumLabelsEn = <String, String>{
    // OdometerSource
    'manual': 'Manual',
    'fuel': 'Fuel Log',
    'maintenance': 'Maintenance',
    'obd': 'OBD2',
    // ExpenseCategory
    'tax': 'Tax',
    'insurance': 'Insurance',
    'shaken': 'Inspection',
    'parking': 'Parking',
    'toll': 'Tolls',
    'carWash': 'Car Wash',
    'accessory': 'Parts & Accessories',
    'loan': 'Loan',
    'other': 'Other',
  };

  static const _enumLabels = <String, String>{
    // OdometerSource
    'manual': '手入力',
    'fuel': '給油記録',
    'maintenance': '整備記録',
    'obd': 'OBD2',
    // ExpenseCategory
    'tax': '税金',
    'insurance': '保険',
    'shaken': '車検',
    'parking': '駐車場',
    'toll': '高速・有料道路',
    'carWash': '洗車',
    'accessory': '用品・パーツ',
    'loan': 'ローン',
    'other': 'その他',
  };
}

enum CsvExportKind {
  fuel('給油記録', 'fuel'),
  maintenance('整備記録', 'maintenance'),
  expense('その他の費用', 'expense'),
  odometer('走行距離の履歴', 'odometer'),
  obd('OBD2の記録', 'obd');

  const CsvExportKind(this.label, this.fileName);

  final String label;
  final String fileName;
}
