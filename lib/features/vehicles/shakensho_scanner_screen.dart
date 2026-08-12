import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../domain/services/shakensho_qr_parser.dart';
import '../shared/widgets.dart';

/// 車検証の二次元コードを読み取る。
///
/// 二次元コードは**分割QR**（コード2は2分割、コード3は3分割）なので、
/// 1枚のシンボルを読んだだけでは完結しない。読み取ったシンボルを
/// ためていき、揃った時点で解釈する。
Future<ShakenshoScanResult?> showShakenshoScanner(BuildContext context) =>
    Navigator.of(context).push<ShakenshoScanResult>(
      MaterialPageRoute(
        builder: (context) => const ShakenshoScannerScreen(),
        fullscreenDialog: true,
      ),
    );

class ShakenshoScannerScreen extends StatefulWidget {
  const ShakenshoScannerScreen({super.key});

  @override
  State<ShakenshoScannerScreen> createState() => _ShakenshoScannerScreenState();
}

class _ShakenshoScannerScreenState extends State<ShakenshoScannerScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
  );

  /// 読み取ったシンボルの生データ。重複は入れない。
  final _fragments = <String>{};

  ShakenshoScanResult _result = const ShakenshoScanResult();

  /// 読み取ったが車検証として解釈できなかったシンボル。
  final _unrecognized = <String>{};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    var changed = false;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null || value.isEmpty) continue;
      if (_fragments.contains(value)) continue;

      if (!ShakenshoQrParser.looksLikeFragment(value)) {
        _unrecognized.add(value);
        continue;
      }

      _fragments.add(value);
      changed = true;
    }

    if (!changed) return;

    // 断片が増えるたびに解釈をやり直す。
    // コード2とコード3が混ざるので、種別ごとに分けて試す。
    final parsed = _interpret();
    setState(() => _result = parsed);

    if (!parsed.isEmpty) unawaited(HapticFeedback.mediumImpact());
  }

  /// ためた断片から、解釈できる組み合わせを探して統合する。
  ///
  /// コード2（2分割）とコード3（3分割）を両方読むと最大5シンボルになる。
  /// どれがどちらの断片かは分からないので、
  /// **部分集合を試して解釈できたものを採用する**。
  ShakenshoScanResult _interpret() {
    final fragments = _fragments.toList();
    var merged = const ShakenshoScanResult();

    // まず全体を1つのコードとして試す（単一QRの軽自動車など）。
    for (final fragment in fragments) {
      final single = ShakenshoQrParser.parseJoined(fragment);
      if (single != null) merged = merged.merge(single);
    }

    // 次に2個・3個の組み合わせを試す。
    for (final size in [2, 3]) {
      for (final subset in _combinations(fragments, size)) {
        final parsed = ShakenshoQrParser.parseFragments(subset);
        if (parsed != null && !parsed.isEmpty) merged = merged.merge(parsed);
      }
    }

    return merged;
  }

  static Iterable<List<String>> _combinations(
    List<String> items,
    int size,
  ) sync* {
    if (size > items.length) return;
    if (size == 0) {
      yield const [];
      return;
    }
    for (var i = 0; i <= items.length - size; i++) {
      for (final tail in _combinations(items.sublist(i + 1), size - 1)) {
        yield [items[i], ...tail];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasResult = !_result.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('車検証を読み取る'),
        actions: [
          IconButton(
            tooltip: 'ライト',
            icon: const Icon(Icons.flashlight_on_outlined),
            onPressed: _controller.toggleTorch,
          ),
          if (_fragments.isNotEmpty)
            IconButton(
              tooltip: '読み取った内容をコピー',
              icon: const Icon(Icons.copy_all),
              onPressed: _copyRaw,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => _CameraError(error: error),
                ),
                // 読み取り枠のガイド。
                Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: hasResult
                            ? context.statusColors.ok
                            : Colors.white70,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: _ResultPanel(
              result: _result,
              fragmentCount: _fragments.length,
              unrecognizedCount: _unrecognized.length,
              onUse: hasResult ? () => Navigator.pop(context, _result) : null,
              onReset: _fragments.isEmpty
                  ? null
                  : () => setState(() {
                      _fragments.clear();
                      _unrecognized.clear();
                      _result = const ShakenshoScanResult();
                    }),
            ),
          ),
        ],
      ),
    );
  }

  /// 生データをクリップボードへ。
  ///
  /// 読み取れなかったときの調査用。実物のデータがないと
  /// パーサを直せないので、ユーザーから送ってもらえるようにしておく。
  Future<void> _copyRaw() async {
    await Clipboard.setData(
      ClipboardData(
        text: [
          '--- 車検証 二次元コード 生データ ---',
          ..._fragments.map((f) => '[読み取り] $f'),
          ..._unrecognized.map((f) => '[対象外] $f'),
        ].join('\n'),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('生データをコピーしました')),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: EmptyState(
      icon: Icons.videocam_off_outlined,
      title: 'カメラを使えませんでした',
      message: kIsWeb
          ? 'ブラウザ版ではカメラの利用が制限されることがあります。\n'
                'アプリ版をお使いください。'
          : 'カメラの許可を確認してください。\n${error.errorCode.name}',
    ),
  );
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.result,
    required this.fragmentCount,
    required this.unrecognizedCount,
    required this.onUse,
    required this.onReset,
  });

  final ShakenshoScanResult result;
  final int fragmentCount;
  final int unrecognizedCount;
  final VoidCallback? onUse;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    if (result.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        children: [
          Text(
            '車検証の二次元コードを枠に入れてください',
            style: context.texts.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '二次元コードは複数に分かれています。'
            '$fragmentCount個 読み取り済み。全部読むまでカメラを向け続けてください。',
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '電子車検証の場合は、券面のコードのほか、'
            '「車検証閲覧アプリ」の画面に表示されるコードも読み取れます。'
            '券面のコードには車検の満了日が入っていないため、'
            '満了日まで取り込みたい場合は閲覧アプリの画面を読み取ってください。',
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (unrecognizedCount > 0) ...[
            const SizedBox(height: 12),
            Text(
              '車検証以外のコードを$unrecognizedCount個 検出しました（無視しています）',
              style: context.texts.bodySmall?.copyWith(
                color: context.statusColors.dueSoon,
              ),
            ),
          ],
          if (onReset != null) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onReset, child: const Text('読み取りをやり直す')),
          ],
        ],
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            children: [
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: context.statusColors.ok,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text('読み取れました', style: context.texts.titleSmall),
                ],
              ),
              const SizedBox(height: 8),
              if (result.plate != null)
                LabeledValue(label: 'ナンバー', value: result.plate!),
              if (result.modelCode != null)
                LabeledValue(label: '型式', value: result.modelCode!),
              if (result.designationNumber != null)
                LabeledValue(
                  label: '型式指定番号',
                  value: result.designationNumber!,
                ),
              if (result.vin != null)
                LabeledValue(label: '車台番号', value: result.vin!),
              if (result.engineModel != null)
                LabeledValue(label: '原動機型式', value: result.engineModel!),
              if (result.firstRegistrationYearMonth != null)
                LabeledValue(
                  label: '初度登録',
                  value: Fmt.yearMonth(result.firstRegistrationYearMonth!),
                ),
              LabeledValue(
                label: '車検満了日',
                value: result.inspectionExpiryDate == null
                    ? '—（券面のコードには入っていません）'
                    : Fmt.date(result.inspectionExpiryDate),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Row(
            children: [
              TextButton(onPressed: onReset, child: const Text('やり直す')),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: onUse,
                  child: const Text('この内容を使う'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
