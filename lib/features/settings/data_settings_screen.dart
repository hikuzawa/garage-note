import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../services/backup_service.dart';
import '../../services/csv_export_service.dart';
import '../shared/widgets.dart';

final backupServiceProvider = Provider(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

final csvExportServiceProvider = Provider(
  (ref) => CsvExportService(ref.watch(databaseProvider)),
);

/// バックアップと復元。
class DataSettingsScreen extends ConsumerStatefulWidget {
  const DataSettingsScreen({super.key});

  @override
  ConsumerState<DataSettingsScreen> createState() => _DataSettingsScreenState();
}

class _DataSettingsScreenState extends ConsumerState<DataSettingsScreen> {
  bool _busy = false;

  final _csvKinds = <CsvExportKind>{
    CsvExportKind.fuel,
    CsvExportKind.maintenance,
    CsvExportKind.expense,
  };

  Future<void> _exportCsv() async {
    final l10n = context.l10n;
    if (_csvKinds.isEmpty) {
      _snack(l10n.t('書き出す記録を選んでください', 'Select at least one record type to export.'));
      return;
    }

    setState(() => _busy = true);
    try {
      final service = ref.read(csvExportServiceProvider);
      final paths = await service.writeFiles(
        _csvKinds.toList(),
        isEn: l10n.isEnglish,
      );
      if (!mounted) return;

      if (paths.isEmpty) {
        _snack(l10n.t('書き出せる記録がまだありません', 'No records available to export yet.'));
        return;
      }

      await SharePlus.instance.share(
        ShareParams(
          files: paths.map(XFile.new).toList(),
          subject: l10n.t('GarageNote の記録', 'GarageNote Records'),
        ),
      );
    } on Object catch (e) {
      if (mounted) {
        _snack(l10n.t('書き出しに失敗しました（$e）', 'Export failed ($e)'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final json = await ref.read(backupServiceProvider).exportJson();
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      _snack(
        l10n.t(
          'バックアップをクリップボードにコピーしました（${_sizeLabel(json.length, l10n.isEnglish)}）',
          'Backup copied to clipboard (${_sizeLabel(json.length, l10n.isEnglish)})',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import(ImportMode mode) async {
    final l10n = context.l10n;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty) {
      _snack(l10n.t('クリップボードにデータがありません', 'Clipboard is empty.'));
      return;
    }

    if (!mounted) return;
    final confirmed = await confirmDelete(
      context,
      title: mode == ImportMode.replace
          ? l10n.t('全データを置き換えますか？', 'Replace all data?')
          : l10n.t('データを取り込みますか？', 'Import backup data?'),
      message: mode == ImportMode.replace
          ? l10n.t(
              '現在のデータはすべて削除され、クリップボードの内容に置き換わります。この操作は取り消せません。',
              'All existing data will be deleted and replaced with the clipboard backup. This cannot be undone.',
            )
          : l10n.t(
              '同じ記録がある場合は、クリップボードの内容で上書きされます。',
              'Matching records will be overwritten with the backup from your clipboard.',
            ),
    );
    if (!confirmed) return;

    setState(() => _busy = true);
    try {
      final result = await ref
          .read(backupServiceProvider)
          .importJson(text, mode: mode, isEn: l10n.isEnglish);
      if (!mounted) return;
      _snack(
        result.isSuccess
            ? l10n.t(
                '${result.importedRows}件を取り込みました。アプリを再起動してください',
                'Imported ${result.importedRows} records. Please restart the app.',
              )
            : result.message ?? l10n.t('取り込みに失敗しました', 'Import failed.'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  static String _sizeLabel(int chars, bool isEn) => chars < 1024
      ? (isEn ? '$chars chars' : '$chars 文字')
      : '${(chars / 1024).toStringAsFixed(1)} KB';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('バックアップと復元', 'Backup & Restore'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Card(
            color: context.colors.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.t(
                        'データは端末の中だけに保存されています。'
                        'アプリを削除したり機種変更したりすると失われるため、'
                        '定期的にバックアップを取っておくことをおすすめします。',
                        'Your data is stored locally on this device only. '
                        'We recommend backing it up regularly before deleting the app or switching devices.',
                      ),
                      style: context.texts.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.t('バックアップ', 'Backup'),
            icon: Icons.upload_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.t(
                    '全データを JSON 形式でクリップボードにコピーします。'
                    'メモアプリやクラウドストレージに貼り付けて保管してください。',
                    'Copies all data as JSON to your clipboard. '
                    'Paste and save it in Notes or your preferred cloud storage.',
                  ),
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: const Icon(Icons.copy_all),
                  label: Text(l10n.t('クリップボードにコピー', 'Copy Backup to Clipboard')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.t('書き出し（CSV）', 'Export CSV'),
            icon: Icons.table_chart_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.t(
                    'ExcelやGoogleスプレッドシートで開ける形式で書き出します。'
                    '集計や確定申告に使えます。',
                    'Export spreadsheet-friendly CSV files for Excel, Numbers, or Google Sheets.',
                  ),
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                for (final kind in CsvExportService.kinds)
                  CheckboxListTile(
                    value: _csvKinds.contains(kind),
                    onChanged: _busy
                        ? null
                        : (checked) => setState(() {
                            if (checked ?? false) {
                              _csvKinds.add(kind);
                            } else {
                              _csvKinds.remove(kind);
                            }
                          }),
                    title: Text(l10n.csvExportKindLabel(kind)),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _busy ? null : _exportCsv,
                  icon: const Icon(Icons.ios_share),
                  label: Text(l10n.t('CSVを書き出す', 'Export CSV')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.t('復元', 'Restore'),
            icon: Icons.download_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.t(
                    'クリップボードにバックアップの JSON をコピーしてから実行してください。',
                    'Copy your JSON backup to the clipboard first, then choose an import mode.',
                  ),
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _import(ImportMode.merge),
                  icon: const Icon(Icons.merge),
                  label: Text(
                    l10n.t('取り込む（既存のデータは残す）', 'Merge (Keep Existing Data)'),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colors.error,
                  ),
                  onPressed: _busy ? null : () => _import(ImportMode.replace),
                  icon: const Icon(Icons.restore_page_outlined),
                  label: Text(
                    l10n.t('置き換える（既存のデータを削除）', 'Replace (Delete Existing Data)'),
                  ),
                ),
              ],
            ),
          ),
          if (_busy) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}
