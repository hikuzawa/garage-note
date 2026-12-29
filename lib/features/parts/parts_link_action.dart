import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../data/database/database.dart';
import '../../services/affiliate/amazon_search_link_resolver.dart';
import '../../services/affiliate/parts_link_resolver.dart';

final partsLinkResolverProvider = Provider<PartsLinkResolver>(
  (ref) => const AmazonSearchLinkResolver(),
);

/// 「パーツを探す」ボタン。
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
    final l10n = context.l10n;
    final resolver = ref.watch(partsLinkResolverProvider);

    return OutlinedButton(
      onPressed: () => _open(context, ref, resolver),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            dense
                ? l10n.t('パーツを探す', 'Find Parts')
                : l10n.amazonProviderLabel,
          ),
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
    final l10n = context.l10n;
    final spec = await ref
        .read(vehicleRepositoryProvider)
        .getPartSpec(vehicle.id);
    if (!context.mounted) return;

    final hint = l10n.requiredSpecHint(category);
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
      isEnglish: l10n.isEnglish,
    );
    if (url == null) return;

    await ref
        .read(settingsRepositoryProvider)
        .incrementPartsLinkTap(category);

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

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
    final l10n = context.l10n;
    final result = await showDialog<_SpecPromptAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.t('もっと正確に探せます', 'Get Better Part Matches')),
        content: Text(
          l10n.t(
            'この車の「$hint」を登録しておくと、'
            '合うパーツを絞り込んで探せるようになります。',
            'Adding your vehicle\'s $hint helps narrow down compatible parts.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, _SpecPromptAction.proceed),
            child: Text(l10n.t('このまま探す', 'Search Anyway')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, _SpecPromptAction.register),
            child: Text(l10n.t('登録する', 'Add Spec')),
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
    final l10n = context.l10n;
    var suppress = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.t('Amazonを開きます', 'Open Amazon')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.t(
                  'ブラウザでAmazonの検索結果を開きます。\n'
                  'このリンクからの購入は、アプリの運営費に充てられます。',
                  'This opens Amazon search results in your browser.\n'
                  'Qualifying purchases help support GarageNote.',
                ),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: suppress,
                onChanged: (v) => setState(() => suppress = v ?? false),
                title: Text(l10n.t('次回から表示しない', 'Don\'t show again')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.open),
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
        context.l10n.affiliateDisclosure,
        style: context.texts.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
