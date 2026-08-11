import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../services/backup_service.dart';
import '../shared/widgets.dart';

final backupServiceProvider = Provider(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

/// バックアップと復元。
///
/// v1 はファイル選択ダイアログを使わず、クリップボード経由でやり取りする。
/// プラットフォームごとのファイルアクセス差異を持ち込まずに、
/// 「データを取り出せる／戻せる」を最短で成立させるため。
class DataSettingsScreen extends ConsumerStatefulWidget {
  const DataSettingsScreen({super.key});

  @override
  ConsumerState<DataSettingsScreen> createState() =>
      _DataSettingsScreenState();
}

class _DataSettingsScreenState extends ConsumerState<DataSettingsScreen> {
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final json = await ref.read(backupServiceProvider).exportJson();
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      _snack('バックアップをクリップボードにコピーしました（${_sizeLabel(json.length)}）');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import(ImportMode mode) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty) {
      _snack('クリップボードにデータがありません');
      return;
    }

    if (!mounted) return;
    final confirmed = await confirmDelete(
      context,
      title: mode == ImportMode.replace ? '全データを置き換えますか？' : 'データを取り込みますか？',
      message: mode == ImportMode.replace
          ? '現在のデータはすべて削除され、クリップボードの内容に置き換わります。この操作は取り消せません。'
          : '同じ記録がある場合は、クリップボードの内容で上書きされます。',
    );
    if (!confirmed) return;

    setState(() => _busy = true);
    try {
      final result = await ref
          .read(backupServiceProvider)
          .importJson(text, mode: mode);
      if (!mounted) return;
      _snack(
        result.isSuccess
            ? '${result.importedRows}件を取り込みました。アプリを再起動してください'
            : result.message ?? '取り込みに失敗しました',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  static String _sizeLabel(int chars) =>
      chars < 1024 ? '$chars 文字' : '${(chars / 1024).toStringAsFixed(1)} KB';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('バックアップと復元')),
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
                    'データは端末の中だけに保存されています。'
                    'アプリを削除したり機種変更したりすると失われるため、'
                    '定期的にバックアップを取っておくことをおすすめします。',
                    style: context.texts.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'バックアップ',
          icon: Icons.upload_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '全データを JSON 形式でクリップボードにコピーします。'
                'メモアプリやクラウドストレージに貼り付けて保管してください。',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _busy ? null : _export,
                icon: const Icon(Icons.copy_all),
                label: const Text('クリップボードにコピー'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: '復元',
          icon: Icons.download_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'クリップボードにバックアップの JSON をコピーしてから実行してください。',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _import(ImportMode.merge),
                icon: const Icon(Icons.merge),
                label: const Text('取り込む（既存のデータは残す）'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                onPressed: _busy ? null : () => _import(ImportMode.replace),
                icon: const Icon(Icons.restore_page_outlined),
                label: const Text('置き換える（既存のデータを削除）'),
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
