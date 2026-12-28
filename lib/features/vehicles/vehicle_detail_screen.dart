import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../services/obd/obd_protocol.dart';
import '../../services/vehicle_icon_service.dart';
import '../../services/vehicle_photo_service.dart';
import '../obd/obd_controller.dart';
import '../parts/parts_link_action.dart';
import '../pro/pro_upgrade_sheet.dart';
import '../shared/widgets.dart';

class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicleAsync = ref.watch(vehicleProvider(vehicleId));

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('車両詳細'),
        actions: [
          TextButton(
            onPressed: () => context.push(Routes.vehicleEdit(vehicleId)),
            child: const Text('編集'),
          ),
          _menu(context, ref),
        ],
      ),
      body: AsyncBuilder(
        value: vehicleAsync,
        builder: (vehicle) {
          if (vehicle == null) {
            return const EmptyState(
              icon: Icons.help_outline,
              title: 'この車両は見つかりませんでした',
            );
          }
          return _Body(vehicle: vehicle);
        },
      ),
    );
  }

  Widget _menu(BuildContext context, WidgetRef ref) => Consumer(
    builder: (context, ref, _) {
      final vehicle = ref.watch(vehicleProvider(vehicleId)).value;
      if (vehicle == null) return const SizedBox.shrink();

      return PopupMenuButton<String>(
        onSelected: (value) async {
          final repo = ref.read(vehicleRepositoryProvider);
          switch (value) {
            case 'icon':
              if (context.mounted) {
                context.push(Routes.vehicleIconStudio(vehicleId));
              }
            case 'parts':
              if (context.mounted) {
                context.push(Routes.vehiclePartSpec(vehicleId));
              }
            case 'archive':
              await repo.archive(vehicleId, archived: !vehicle.isArchived);
            case 'delete':
              final ok = await confirmDelete(
                context,
                title: '「${vehicle.name}」を削除しますか？',
                message: '給油記録・整備記録・期限もすべて削除されます。この操作は取り消せません。',
              );
              if (!ok) return;
              await repo.deletePermanently(vehicleId);
              unawaited(
                const VehiclePhotoService().deleteIfLocalFile(
                  vehicle.photoPath,
                ),
              );
              if (context.mounted) context.pop();
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'icon',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.auto_awesome_outlined),
              title: Text('愛車アイコンを作成'),
            ),
          ),
          const PopupMenuItem(
            value: 'parts',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.settings_suggest_outlined),
              title: Text('パーツ適合情報'),
            ),
          ),
          PopupMenuItem(
            value: 'archive',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.archive_outlined),
              title: Text(vehicle.isArchived ? 'アーカイブを解除' : 'アーカイブする'),
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.delete_outline),
              title: Text('削除する'),
            ),
          ),
        ],
      );
    },
  );
}

class _Body extends ConsumerWidget {
  const _Body({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final unit = ref.watch(distanceUnitProvider);
    final spec = ref.watch(vehiclePartSpecProvider(vehicle.id)).value;
    final isPro = ref.watch(settingsProvider.select((st) => st.isPro));
    final shape =
        ref.watch(vehicleIconShapeProvider(vehicle.id)).value ??
        VehicleIconShape.roundedSquare;

    final plate = [
      vehicle.plateRegion,
      vehicle.plateClass,
      vehicle.plateKana,
      vehicle.plateNumber,
    ].whereType<String>().where((v) => v.isNotEmpty).join(' ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // 車両スペックヘッダーカード
        Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () =>
                          context.push(Routes.vehicleIconStudio(vehicle.id)),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          VehiclePhoto(
                            photoPath: vehicle.photoPath,
                            kind: vehicle.kind,
                            size: 62,
                            shape: shape,
                          ),
                          Positioned(
                            right: -3,
                            bottom: -3,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: s.card,
                                shape: BoxShape.circle,
                                border: Border.all(color: s.border),
                              ),
                              child: Icon(
                                Icons.photo_camera_outlined,
                                size: 12,
                                color: s.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (vehicle.modelCode != null &&
                                  vehicle.modelCode!.isNotEmpty)
                                _MiniTag(text: vehicle.modelCode!),
                              if (plate.isNotEmpty) _MiniTag(text: plate),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            vehicle.name,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: s.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Text(
                                '現在走行距離 ',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: s.textSecondary,
                                ),
                              ),
                              Text(
                                Fmt.distance(
                                  vehicle.currentOdometerKm,
                                  unit: unit,
                                ),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: s.primary,
                                ).tabular,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _HeaderSpec(
                        label: '初度登録',
                        value: vehicle.firstRegistrationDate == null
                            ? '—'
                            : '${vehicle.firstRegistrationDate!.year}/${vehicle.firstRegistrationDate!.month.toString().padLeft(2, '0')}',
                      ),
                    ),
                    _vDivider(context),
                    Expanded(
                      child: _HeaderSpec(
                        label: '排気量',
                        value: vehicle.displacementCc == null
                            ? '—'
                            : '${Fmt.distanceValue(vehicle.displacementCc!.toDouble())}cc',
                      ),
                    ),
                    _vDivider(context),
                    Expanded(
                      child: _HeaderSpec(
                        label: '燃料',
                        value: vehicle.fuelType.label,
                      ),
                    ),
                    _vDivider(context),
                    Expanded(
                      child: _HeaderSpec(
                        label: 'タンク',
                        value: vehicle.tankCapacityL == null
                            ? '—'
                            : '${vehicle.tankCapacityL!.toStringAsFixed(0)}${vehicle.fuelType.unit}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // よく使うパーツ型番カード
        _PartSpecsCard(vehicle: vehicle, spec: spec),
        const SizedBox(height: 14),

        // クルマ点検カルテ連携カード
        _KurumaKarteEntryCard(vehicle: vehicle),
        const SizedBox(height: 14),

        // OBD2 連携ステータスカード
        if (!kIsWeb) ...[
          _ObdStatusCard(vehicleId: vehicle.id),
          const SizedBox(height: 14),
        ],

        // Pro アップグレード案内カード（未購入のみ・誠実な文言）
        if (!isPro && !kIsWeb) ...[
          _ProPromoCard(onTap: () => showProUpgradeSheet(context)),
          const SizedBox(height: 14),
        ],

        // 詳細情報
        SectionCard(
          title: '車両情報',
          icon: Icons.badge_outlined,
          child: Column(
            children: [
              LabeledValue(label: '種別', value: vehicle.kind.label),
              LabeledValue(label: 'メーカー', value: vehicle.maker ?? '—'),
              LabeledValue(label: '車種', value: vehicle.model ?? '—'),
              LabeledValue(label: 'グレード', value: vehicle.grade ?? '—'),
              LabeledValue(label: '型式', value: vehicle.modelCode ?? '—'),
              LabeledValue(
                label: '初度登録',
                value: Fmt.date(vehicle.firstRegistrationDate),
              ),
              LabeledValue(label: '色', value: vehicle.color ?? '—'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: '購入時の情報',
          icon: Icons.receipt_long_outlined,
          child: Column(
            children: [
              LabeledValue(
                label: '購入日',
                value: Fmt.date(vehicle.purchaseDate),
              ),
              LabeledValue(
                label: '購入時の距離',
                value: Fmt.distance(vehicle.purchaseOdometerKm, unit: unit),
              ),
              LabeledValue(
                label: '購入価格',
                value: Fmt.yen(vehicle.purchasePrice),
              ),
              if (vehicle.purchaseDate != null)
                LabeledValue(
                  label: '所有期間',
                  value: Fmt.duration(vehicle.purchaseDate!, DateTime.now()),
                ),
            ],
          ),
        ),
        if (vehicle.note != null && vehicle.note!.isNotEmpty) ...[
          const SizedBox(height: 14),
          SectionCard(
            title: 'メモ',
            icon: Icons.notes,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(vehicle.note!),
            ),
          ),
        ],
      ],
    );
  }

  Widget _vDivider(BuildContext context) =>
      Container(width: 1, height: 28, color: context.surfaces.border);
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
      decoration: BoxDecoration(
        color: s.canvas,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: s.border),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: s.textSecondary,
        ).tabular,
      ),
    );
  }
}

class _HeaderSpec extends StatelessWidget {
  const _HeaderSpec({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: s.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: s.textPrimary,
          ).tabular,
        ),
      ],
    );
  }
}

class _PartSpecsCard extends ConsumerWidget {
  const _PartSpecsCard({required this.vehicle, required this.spec});

  final Vehicle vehicle;
  final VehiclePartSpec? spec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final oilValue = spec == null
        ? ''
        : [
            if (spec!.oilViscosity != null && spec!.oilViscosity!.isNotEmpty)
              spec!.oilViscosity!,
            if (spec!.oilSpec != null && spec!.oilSpec!.isNotEmpty)
              '(${spec!.oilSpec!})',
            if (spec!.oilCapacityL != null) '· ${spec!.oilCapacityL!}L',
          ].join(' ');
    final wiperValue = spec == null ? '' : _wiperText(spec!);

    final rows = [
      (
        'オイル粘度・量',
        oilValue,
        MaintenanceCategory.engineOil,
      ),
      (
        'バッテリー',
        spec?.batteryModel ?? '',
        MaintenanceCategory.battery,
      ),
      (
        'ワイパーサイズ',
        wiperValue,
        MaintenanceCategory.wiperRubber,
      ),
      (
        'タイヤサイズ',
        spec?.tireSize ?? '',
        MaintenanceCategory.tire,
      ),
      if (spec?.sparkPlugModel != null && spec!.sparkPlugModel!.isNotEmpty)
        (
          'スパークプラグ',
          spec!.sparkPlugModel!,
          MaintenanceCategory.sparkPlug,
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'よく使うパーツ型番',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.push(Routes.vehiclePartSpec(vehicle.id)),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('編集'),
                ),
              ],
            ),
            if (spec == null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10, right: 4),
                child: Text(
                  'オイル粘度やワイパーサイズ、バッテリー型番を登録すると、コピーやAmazon検索がワンタップで行えます。',
                  style: TextStyle(fontSize: 12.5, color: s.textSecondary),
                ),
              )
            else
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(),
                _PartSpecRow(
                  vehicle: vehicle,
                  label: rows[i].$1,
                  value: rows[i].$2,
                  category: rows[i].$3,
                ),
              ],
          ],
        ),
      ),
    );
  }

  static String _wiperText(VehiclePartSpec spec) {
    final parts = <String>[
      if (spec.wiperDriverMm != null) '運 ${spec.wiperDriverMm}mm',
      if (spec.wiperPassengerMm != null) '助 ${spec.wiperPassengerMm}mm',
      if (spec.wiperRearMm != null) '後 ${spec.wiperRearMm}mm',
    ];
    return parts.join(' / ');
  }
}

class _PartSpecRow extends ConsumerWidget {
  const _PartSpecRow({
    required this.vehicle,
    required this.label,
    required this.value,
    required this.category,
  });

  final Vehicle vehicle;
  final String label;
  final String value;
  final MaintenanceCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final hasValue = value.trim().isNotEmpty;
    final resolver = ref.watch(partsLinkResolverProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: s.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  hasValue ? value : '未登録',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: hasValue ? s.textPrimary : s.textSecondary,
                  ).tabular,
                ),
              ],
            ),
          ),
          if (hasValue) ...[
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: '型番をコピー',
              icon: Icon(Icons.copy_rounded, size: 17, color: s.textSecondary),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('「$value」をコピーしました')),
                );
              },
            ),
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () async {
                final spec = await ref
                    .read(vehicleRepositoryProvider)
                    .getPartSpec(vehicle.id);
                final url = resolver.buildSearchUrl(
                  vehicle: vehicle,
                  spec: spec,
                  category: category,
                );
                if (url != null) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: s.card,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: s.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Amazon',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: s.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.north_east_rounded,
                      size: 11.5,
                      color: s.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KurumaKarteEntryCard extends ConsumerWidget {
  const _KurumaKarteEntryCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final catalog = ref.watch(kurumaKarteCatalogProvider).value;
    final entry = catalog?.matchVehicle(
      modelCode: vehicle.modelCode,
      maker: vehicle.maker,
      model: vehicle.model,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.vehicleKarte(vehicle.id)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: s.sisterNavy),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: s.sisterNavy.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.shield_outlined,
                          size: 20,
                          color: s.sisterNavy,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry == null
                                  ? 'クルマ点検カルテ（Web連携）'
                                  : '点検カルテ連携 · 型式 ${entry.modelCode} 一致',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: s.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry == null
                                  ? 'リコール確認・WLTC燃費DBを参照'
                                  : 'WLTC ${entry.wltcKmL.toStringAsFixed(1)} km/L · 重点確認 ${entry.combinedCheckItems.length}件',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: s.textSecondary,
                              ).tabular,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: s.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObdStatusCard extends ConsumerWidget {
  const _ObdStatusCard({required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final state = ref.watch(obdControllerProvider);
    final settings = ref.watch(settingsProvider);
    final codes = ref.watch(activeTroubleCodesProvider(vehicleId)).value ?? const [];

    final connected = state is ObdConnected;
    final deviceLabel = connected
        ? state.deviceName
        : (settings.obdLastDeviceName ?? '未登録');
    final coolant = connected ? state.values[ObdPid.coolantTemp] : null;
    final voltage = connected ? state.values[ObdPid.moduleVoltage] : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'OBD2 連携ステータス',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                    ),
                  ),
                ),
                InfoBadge(
                  label: connected ? '接続中' : '未接続',
                  color: connected
                      ? context.statusColors.ok
                      : context.statusColors.neutral,
                  icon: connected
                      ? Icons.check_circle_outline
                      : Icons.bluetooth_disabled_rounded,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.bluetooth_rounded,
                  size: 16,
                  color: connected ? s.primary : s.textSecondary,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '$deviceLabel · 自動接続 ${settings.obdAutoConnect ? 'ON' : 'OFF'}',
                    style: TextStyle(fontSize: 12, color: s.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ObdTile(
                    label: '水温',
                    value: coolant == null
                        ? '—'
                        : '${coolant.toStringAsFixed(0)} ℃',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ObdTile(
                    label: '電圧',
                    value: voltage == null
                        ? '—'
                        : '${voltage.toStringAsFixed(1)} V',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ObdTile(
                    label: '故障コード',
                    value: codes.isEmpty ? '0件 正常' : '${codes.length}件',
                    icon: codes.isEmpty
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: codes.isEmpty
                        ? context.statusColors.ok
                        : context.statusColors.overdue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.push(Routes.obd),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: s.primary),
              ),
              child: const Text('OBD2リアルタイム計測・診断を開く ›'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ObdTile extends StatelessWidget {
  const _ObdTile({
    required this.label,
    required this.value,
    this.icon,
    this.color,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: s.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: s.border),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10.5, color: s.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13.5, color: color ?? s.textPrimary),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color ?? s.textPrimary,
                  ).tabular,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProPromoCard extends StatelessWidget {
  const _ProPromoCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [s.primary, s.primaryDark],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.workspace_premium_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'GarageNote Pro（買い切り）',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '広告を完全非表示・車／バイクの登録台数が無制限',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: s.primary,
            ),
            child: const Text('Proの詳細を見る'),
          ),
        ],
      ),
    );
  }
}
