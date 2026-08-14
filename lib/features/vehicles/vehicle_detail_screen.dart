import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../services/vehicle_photo_service.dart';
import '../shared/widgets.dart';

class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicleAsync = ref.watch(vehicleProvider(vehicleId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('車両の詳細'),
        actions: [
          IconButton(
            tooltip: '編集',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.vehicleEdit(vehicleId)),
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

  Widget _menu(BuildContext context, WidgetRef ref) =>
      Consumer(
        builder: (context, ref, _) {
          final vehicle = ref.watch(vehicleProvider(vehicleId)).value;
          if (vehicle == null) return const SizedBox.shrink();

          return PopupMenuButton<String>(
            onSelected: (value) async {
              final repo = ref.read(vehicleRepositoryProvider);
              switch (value) {
                case 'parts':
                  if (context.mounted) {
                    context.push(Routes.vehiclePartSpec(vehicleId));
                  }
                case 'archive':
                  await repo.archive(
                    vehicleId,
                    archived: !vehicle.isArchived,
                  );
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
                  title: Text(
                    vehicle.isArchived ? 'アーカイブを解除' : 'アーカイブする',
                  ),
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
    final unit = ref.watch(distanceUnitProvider);
    final spec = ref.watch(vehiclePartSpecProvider(vehicle.id)).value;

    final plate = [
      vehicle.plateRegion,
      vehicle.plateClass,
      vehicle.plateKana,
      vehicle.plateNumber,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                VehiclePhoto(
                  photoPath: vehicle.photoPath,
                  kind: vehicle.kind,
                  size: 56,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.name,
                        style: context.texts.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        Fmt.distance(vehicle.currentOdometerKm, unit: unit),
                        style: context.texts.titleMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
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
              if (vehicle.displacementCc != null)
                LabeledValue(
                  label: '排気量',
                  value: '${vehicle.displacementCc} cc',
                ),
              LabeledValue(label: 'ナンバー', value: plate.isEmpty ? '—' : plate),
              LabeledValue(label: '色', value: vehicle.color ?? '—'),
              LabeledValue(label: '燃料', value: vehicle.fuelType.label),
              LabeledValue(
                label: 'タンク容量',
                value: vehicle.tankCapacityL == null
                    ? '—'
                    : Fmt.volume(
                        vehicle.tankCapacityL,
                        unit: vehicle.fuelType.unit,
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
        const SizedBox(height: 16),
        SectionCard(
          title: 'パーツ適合情報',
          icon: Icons.settings_suggest_outlined,
          trailing: TextButton(
            onPressed: () => context.push(Routes.vehiclePartSpec(vehicle.id)),
            child: const Text('編集'),
          ),
          child: spec == null
              ? Text(
                  'ワイパーのサイズやバッテリーの型番を登録しておくと、'
                  '交換時期が来たときに合うパーツを探しやすくなります。',
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                )
              : Column(
                  children: [
                    LabeledValue(
                      label: 'ワイパー',
                      value: _wiperText(spec),
                    ),
                    LabeledValue(
                      label: 'バッテリー',
                      value: spec.batteryModel ?? '—',
                    ),
                    LabeledValue(
                      label: 'オイル',
                      value: [
                        spec.oilViscosity,
                        spec.oilSpec,
                      ].whereType<String>().join(' ').trim().isEmpty
                          ? '—'
                          : [
                              spec.oilViscosity,
                              spec.oilSpec,
                            ].whereType<String>().join(' '),
                    ),
                    LabeledValue(
                      label: 'タイヤサイズ',
                      value: spec.tireSize ?? '—',
                    ),
                  ],
                ),
        ),
        if (vehicle.note != null && vehicle.note!.isNotEmpty) ...[
          const SizedBox(height: 16),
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

  static String _wiperText(VehiclePartSpec spec) {
    final parts = <String>[
      if (spec.wiperDriverMm != null) '運転席 ${spec.wiperDriverMm}mm',
      if (spec.wiperPassengerMm != null) '助手席 ${spec.wiperPassengerMm}mm',
      if (spec.wiperRearMm != null) 'リア ${spec.wiperRearMm}mm',
    ];
    return parts.isEmpty ? '—' : parts.join(' / ');
  }
}
