import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/date_utils.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/models/kuruma_karte_catalog.dart';
import '../../services/vehicle_icon_service.dart';
import '../shared/widgets.dart';

/// 姉妹Webサービス「クルマ点検カルテ（kuruma-karte.pages.dev）」連携画面。
///
/// 同梱 50 型式データを用いて、マイ実燃費 vs 公式 WLTC・重点点検チェック・
/// 年間モデル試算比較をオフラインで表示し、最新リコール確認や他車種比較のみ
/// 外部ブラウザで開く。
class KurumaKarteScreen extends ConsumerWidget {
  const KurumaKarteScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final vehicleAsync = ref.watch(vehicleProvider(vehicleId));
    final catalogAsync = ref.watch(kurumaKarteCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.t('点検カルテ連携', 'Kuruma Karte')),
        actions: [
          TextButton.icon(
            onPressed: () {
              final vehicle = vehicleAsync.value;
              final catalog = catalogAsync.value;
              final entry = vehicle == null || catalog == null
                  ? null
                  : catalog.matchVehicle(
                      modelCode: vehicle.modelCode,
                      maker: vehicle.maker,
                      model: vehicle.model,
                    );
              final url = entry != null && catalog != null
                  ? catalog.carUrl(entry.slug)
                  : Uri.parse('${KurumaKarteCatalog.defaultSiteOrigin}/');
              launchUrl(url, mode: LaunchMode.externalApplication);
            },
            icon: const Icon(Icons.open_in_new_rounded, size: 15),
            label: const Text('Web'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AsyncBuilder(
        value: vehicleAsync,
        builder: (vehicle) {
          if (vehicle == null) {
            return EmptyState(
              icon: Icons.help_outline,
              title: l10n.t('車両が見つかりませんでした', 'Vehicle not found'),
            );
          }
          return AsyncBuilder(
            value: catalogAsync,
            builder: (catalog) {
              final entry = catalog.matchVehicle(
                modelCode: vehicle.modelCode,
                maker: vehicle.maker,
                model: vehicle.model,
              );
              if (entry == null) {
                return _UnmatchedView(vehicle: vehicle, catalog: catalog);
              }
              return _MatchedBody(
                vehicle: vehicle,
                catalog: catalog,
                entry: entry,
              );
            },
          );
        },
      ),
    );
  }
}

class _UnmatchedView extends StatelessWidget {
  const _UnmatchedView({required this.vehicle, required this.catalog});

  final Vehicle vehicle;
  final KurumaKarteCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(Icons.shield_outlined, size: 48, color: s.sisterNavy),
                const SizedBox(height: 12),
                Text(
                  l10n.t('型式データが見つかりませんでした', 'Model code not in offline database'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: s.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.t(
                    '「${vehicle.name}」の型式が「クルマ点検カルテ」の主要50型式に含まれていません。'
                    '車種や型式の検索・最新リコール確認は Web 版からご利用いただけます。',
                    '"${vehicle.name}" is not in the bundled 50 JDM models. '
                    'Visit the web companion for full search and recall lookups.',
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: s.textSecondary,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => launchUrl(
                      catalog.homeUrl,
                      mode: LaunchMode.externalApplication,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: s.sisterNavy,
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: Text(
                      l10n.t('クルマ点検カルテ（Web）を開く', 'Open Kuruma Karte (Web)'),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => launchUrl(
                      catalog.mlitRecallUrl,
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.search_rounded, size: 17),
                    label: Text(
                      l10n.t('国交省リコール検索を開く', 'Open MLIT Recall Search'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MatchedBody extends ConsumerWidget {
  const _MatchedBody({
    required this.vehicle,
    required this.catalog,
    required this.entry,
  });

  final Vehicle vehicle;
  final KurumaKarteCatalog catalog;
  final KurumaKarteEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final isEn = l10n.isEnglish;
    final economy = ref.watch(fuelEconomyProvider(vehicle.id)).value;
    final economyUnit = ref.watch(fuelEconomyUnitProvider);
    final checked =
        ref.watch(kurumaKarteCheckedProvider(vehicle.id)).value ?? const {};
    final shape =
        ref.watch(vehicleIconShapeProvider(vehicle.id)).value ??
        VehicleIconShape.roundedSquare;

    final userKmL = economy?.recentKmPerLiter ?? economy?.lifetimeKmPerLiter;
    final wltcRatio = userKmL != null && entry.wltcKmL > 0
        ? (userKmL / entry.wltcKmL * 100)
        : null;
    final modelAnnualCost = KurumaKarteCatalog.estimateAnnualModelCost(entry);
    final makerRecall = catalog.makerRecallFor(entry.makerSlug);

    final now = DateTime.now();
    ref
      ..watch(fuelRecordsProvider(vehicle.id))
      ..watch(maintenanceRecordsProvider(vehicle.id))
      ..watch(expensesProvider(vehicle.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // 姉妹Web連携ヘッダーカード
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [s.sisterNavy, s.primary],
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.t('クルマ点検カルテ 連携中', 'Kuruma Karte Connected'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'kuruma-karte.pages.dev',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    VehiclePhoto(
                      photoPath: vehicle.photoPath,
                      kind: vehicle.kind,
                      size: 52,
                      shape: shape,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.maker} ${entry.modelName}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: s.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 5),
                          InfoBadge(
                            label: l10n.t(
                              '型式 ${entry.modelCode} データ一致',
                              'Model Code ${entry.modelCode} Matched',
                            ),
                            color: context.statusColors.ok,
                            icon: Icons.check_circle_outline,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 燃費ベンチマーク比較カード
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.t('燃費ベンチマーク比較', 'Fuel Economy Benchmark'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: s.textPrimary,
                        ),
                      ),
                    ),
                    if (wltcRatio != null)
                      InfoBadge(
                        label: l10n.t(
                          'WLTC比 ${wltcRatio.toStringAsFixed(1)}%',
                          'WLTC ${wltcRatio.toStringAsFixed(1)}%',
                        ),
                        color: wltcRatio >= 85
                            ? context.statusColors.ok
                            : s.primary,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                _BenchmarkBar(
                  label: l10n.t(
                    'あなたの直近実燃費（GarageNote）',
                    'Your Recent Economy (GarageNote)',
                  ),
                  valueText: userKmL == null
                      ? l10n.notRecorded
                      : Fmt.fuelEconomy(userKmL, unit: economyUnit),
                  value: userKmL ?? 0,
                  maxValue: _maxBar([userKmL ?? 0, entry.wltcKmL, entry.realKmL]),
                  color: s.primary,
                  emphasize: true,
                ),
                const SizedBox(height: 12),
                _BenchmarkBar(
                  label: l10n.t(
                    'カタログ WLTC 総合（公式基準）',
                    'Official WLTC Combined Rating',
                  ),
                  valueText: '${entry.wltcKmL.toStringAsFixed(1)} km/L',
                  value: entry.wltcKmL,
                  maxValue: _maxBar([userKmL ?? 0, entry.wltcKmL, entry.realKmL]),
                  color: const Color(0xFF64748B),
                  caption: l10n.t(
                    '市街 ${entry.wltcCityKmL.toStringAsFixed(1)} · 郊外 ${entry.wltcSuburbanKmL.toStringAsFixed(1)} · 高速 ${entry.wltcHighwayKmL.toStringAsFixed(1)}',
                    'City ${entry.wltcCityKmL.toStringAsFixed(1)} · Suburban ${entry.wltcSuburbanKmL.toStringAsFixed(1)} · Hwy ${entry.wltcHighwayKmL.toStringAsFixed(1)}',
                  ),
                ),
                const SizedBox(height: 12),
                _BenchmarkBar(
                  label: l10n.t(
                    '同型式の実燃費目安（WLTC×0.8）',
                    'Estimated Real-World (WLTC × 0.8)',
                  ),
                  valueText: '${entry.realKmL.toStringAsFixed(1)} km/L',
                  value: entry.realKmL,
                  maxValue: _maxBar([userKmL ?? 0, entry.wltcKmL, entry.realKmL]),
                  color: const Color(0xFF94A3B8),
                  badgeText: userKmL == null
                      ? null
                      : '${userKmL >= entry.realKmL ? '+' : ''}${(userKmL - entry.realKmL).toStringAsFixed(1)} km/L',
                  badgePositive: userKmL != null && userKmL >= entry.realKmL,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    catalog.compareUrl,
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: Text(
                    l10n.t(
                      '他車種と燃費・維持費を比較する（Web）',
                      'Compare Models on Web',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 型式別リコール・重点確認ポイント
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t(
                              '${entry.modelCode} の重点確認ポイント',
                              'Key Check Points for ${entry.modelCode}',
                            ),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: s.textPrimary,
                            ),
                          ),
                          Text(
                            l10n.t('（国交省DB参照）', '(MLIT Recall DB reference)'),
                            style: TextStyle(
                              fontSize: 11,
                              color: s.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InfoBadge(
                      label: l10n.kurumaKartePriorityLabel(entry.checkPriority),
                      color: switch (entry.checkPriority) {
                        'high' => context.statusColors.overdue,
                        'medium' => context.statusColors.dueSoon,
                        _ => context.statusColors.ok,
                      },
                      icon: switch (entry.checkPriority) {
                        'high' => Icons.warning_amber_rounded,
                        'medium' => Icons.info_outline,
                        _ => Icons.check_circle_outline,
                      },
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < entry.combinedCheckItems.length; i++) ...[
                  if (i > 0) const Divider(),
                  _CheckRow(
                    label: entry.combinedCheckItems[i],
                    checked: checked.contains(entry.combinedCheckItems[i]),
                    onTap: () => ref
                        .read(settingsRepositoryProvider)
                        .toggleKurumaKarteCheck(
                          vehicle.id,
                          entry.combinedCheckItems[i],
                        ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => launchUrl(
                          catalog.carUrl(entry.slug),
                          mode: LaunchMode.externalApplication,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: s.sisterNavy,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 15),
                        label: Text(
                          l10n.t('型式カルテを見る', 'Model Sheet'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => launchUrl(
                          makerRecall == null
                              ? catalog.mlitRecallUrl
                              : Uri.parse(makerRecall.url),
                          mode: LaunchMode.externalApplication,
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: s.primary),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 15),
                        label: Text(
                          l10n.t('公式リコール確認', 'Official Recalls'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 年間維持費・相場比較カード
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FutureBuilder(
                  future: ref
                      .read(costRepositoryProvider)
                      .summarize(
                        vehicleId: vehicle.id,
                        from: addMonths(dateOnly(now), -12),
                        to: now,
                      ),
                  builder: (context, snapshot) {
                    final summary = snapshot.data;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.t('あなたの年間実績', 'Your Annual Spend'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: s.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                summary == null
                                    ? '—'
                                    : Fmt.yen(summary.total, isEn: isEn),
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                  color: s.textPrimary,
                                ).tabular,
                              ),
                              Text(
                                l10n.t('直近12ヶ月', 'Last 12 months'),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: s.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 54, color: s.border),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.t(
                                  '${entry.modelCode} 年間モデル試算',
                                  '${entry.modelCode} Model Estimate',
                                ),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: s.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                Fmt.yen(modelAnnualCost),
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                  color: s.primary,
                                ).tabular,
                              ),
                              Text(
                                l10n.t(
                                  '内・自動車税 ${Fmt.yen(entry.annualTaxJpy)}',
                                  'Incl. JP tax ${Fmt.yen(entry.annualTaxJpy)}',
                                ),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: s.textSecondary,
                                ).tabular,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => launchUrl(
                    catalog.compareUrl,
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.t(
                              '買い替え・車種比較シミュレーターを開く',
                              'Open Model Comparison Simulator',
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: s.primary,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: s.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static double _maxBar(List<double> values) {
    final max = values.fold(0.0, (a, b) => a > b ? a : b);
    return max <= 0 ? 1 : max * 1.08;
  }
}

class _BenchmarkBar extends StatelessWidget {
  const _BenchmarkBar({
    required this.label,
    required this.valueText,
    required this.value,
    required this.maxValue,
    required this.color,
    this.caption,
    this.badgeText,
    this.badgePositive = true,
    this.emphasize = false,
  });

  final String label;
  final String valueText;
  final double value;
  final double maxValue;
  final Color color;
  final String? caption;
  final String? badgeText;
  final bool badgePositive;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
                  color: emphasize ? s.textPrimary : s.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueText,
              style: TextStyle(
                fontSize: emphasize ? 14 : 13,
                fontWeight: FontWeight.w700,
                color: emphasize ? s.primary : s.textPrimary,
              ).tabular,
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (value / maxValue).clamp(0.0, 1.0),
            minHeight: emphasize ? 8 : 6,
            backgroundColor: s.cardMuted,
            color: color,
          ),
        ),
        if (caption != null || badgeText != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              if (caption != null)
                Expanded(
                  child: Text(
                    caption!,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: s.textSecondary,
                    ).tabular,
                  ),
                )
              else
                const Spacer(),
              if (badgeText != null)
                Text(
                  badgeText!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgePositive
                        ? context.statusColors.ok
                        : context.statusColors.overdue,
                  ).tabular,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              checked
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 20,
              color: checked ? s.primary : s.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: checked ? s.textSecondary : s.textPrimary,
                  decoration: checked ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
