import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/database/database.dart';
import '../../domain/models/maintenance_catalog.dart';
import '../../services/affiliate/affiliate_config.dart';
import '../../services/affiliate/affiliate_link_rewriter.dart';
import '../../services/affiliate/amazon_search_link_resolver.dart';
import '../../services/affiliate/parts_link_resolver.dart';

final partsLinkResolverProvider = Provider<PartsLinkResolver>(
  (ref) => const AmazonSearchLinkResolver(),
);

/// 保存した商品リンクにタグを付ける処理。
///
/// ユーザーが設定で有効にしたときだけ働く。既定は無効。
final affiliateLinkRewriterProvider = Provider<AffiliateLinkRewriter>(
  (ref) => AffiliateLinkRewriter(
    associateTag: amazonAssociateTag,
    enabled: ref.watch(
      settingsProvider.select((s) => s.affiliateRewriteEnabled),
    ),
  ),
);

/// 「パーツを探す」ボタン。
///
/// アプリ外へ出ることを明示（↗）し、アフィリエイトのときは PR バッジを出す。
/// 誤タップで気づかないうちに外部サイトへ飛ばすことがないよう、
/// 初回は確認ダイアログを挟む。
class PartsLinkButton extends ConsumerWidget {
  const PartsLinkButton({
    required this.vehicle,
    required this.category,
    super.key,
    this.customName,
    this.dense = false,
  });

  final Vehicle vehicle;
  final MaintenanceCategory category;
  final String? customName;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolver = ref.watch(partsLinkResolverProvider);

    return OutlinedButton(
      onPressed: () => _open(context, ref, resolver),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(dense ? 'パーツを探す' : resolver.providerLabel),
          const SizedBox(width: 4),
          const Icon(Icons.open_in_new, size: 15),
          if (resolver.isAffiliate) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text('PR', style: context.texts.labelSmall),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    PartsLinkResolver resolver,
  ) async {
    final spec = await ref
        .read(vehicleRepositoryProvider)
        .getPartSpec(vehicle.id);
    if (!context.mounted) return;

    // 精度に効くスペックが未登録なら、先に登録を勧める。ただし強制はしない。
    final hint = MaintenanceCatalog.requiredSpecHint(category);
    if (hint != null && !_hasSpecFor(spec)) {
      final action = await _promptForSpec(context, hint);
      if (action == _SpecPromptAction.cancel) return;
      if (action == _SpecPromptAction.register) {
        if (context.mounted) context.push(Routes.vehiclePartSpec(vehicle.id));
        return;
      }
    }

    if (!context.mounted) return;

    final suppressed = ref.read(
      settingsProvider.select((s) => s.affiliateDialogSuppressed),
    );
    if (resolver.isAffiliate && !suppressed) {
      final proceed = await _confirmExternalLink(context, ref);
      if (!proceed) return;
    }

    final url = resolver.buildSearchUrl(
      vehicle: vehicle,
      spec: spec,
      category: category,
      customName: customName,
    );
    if (url == null) return;

    await ref
        .read(settingsRepositoryProvider)
        .incrementPartsLinkTap(category);

    // アプリ内 WebView ではなく外部ブラウザで開く。
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  /// このカテゴリに必要なスペックが登録されているか。
  bool _hasSpecFor(VehiclePartSpec? spec) {
    if (spec == null) return false;
    return switch (category) {
      MaintenanceCategory.wiperRubber ||
      MaintenanceCategory.wiperBlade => spec.wiperDriverMm != null,
      MaintenanceCategory.battery => spec.batteryModel != null,
      MaintenanceCategory.tire => spec.tireSize != null,
      MaintenanceCategory.engineOil => spec.oilViscosity != null,
      MaintenanceCategory.sparkPlug => spec.sparkPlugModel != null,
      _ => true,
    };
  }

  Future<_SpecPromptAction> _promptForSpec(
    BuildContext context,
    String hint,
  ) async {
    final result = await showDialog<_SpecPromptAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('もっと正確に探せます'),
        content: Text(
          'この車の「$hint」を登録しておくと、'
          '合うパーツを絞り込んで探せるようになります。',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, _SpecPromptAction.proceed),
            child: const Text('このまま探す'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, _SpecPromptAction.register),
            child: const Text('登録する'),
          ),
        ],
      ),
    );
    return result ?? _SpecPromptAction.cancel;
  }

  Future<bool> _confirmExternalLink(
    BuildContext context,
    WidgetRef ref,
  ) async {
    var suppress = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Amazonを開きます'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ブラウザでAmazonの検索結果を開きます。\n'
                'このリンクからの購入は、アプリの運営費に充てられます。',
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: suppress,
                onChanged: (v) => setState(() => suppress = v ?? false),
                title: const Text('次回から表示しない'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('開く'),
            ),
          ],
        ),
      ),
    );

    if (result == true && suppress) {
      await ref.read(settingsProvider.notifier).suppressAffiliateDialog();
    }
    return result ?? false;
  }
}

enum _SpecPromptAction { register, proceed, cancel }

/// アフィリエイト表記。規約上、リンクの近くに掲示する必要がある。
class AffiliateDisclosure extends ConsumerWidget {
  const AffiliateDisclosure({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(partsLinkResolverProvider).isAffiliate) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        'Amazonのアソシエイトとして、GarageNoteは適格販売により収入を得ています。',
        style: context.texts.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
