import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../services/vehicle_icon_service.dart';
import '../shared/widgets.dart';

class VehicleListScreen extends ConsumerWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final vehicles = ref.watch(vehiclesProvider);
    final archived = ref.watch(archivedVehiclesProvider).value ?? const [];
    final currentId = ref.watch(currentVehicleIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t('車両', 'Vehicles')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: FilledButton.icon(
              onPressed: () => addVehicleOrShowPaywall(context, ref),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(l10n.t('車両を追加', 'Add Vehicle')),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: AsyncBuilder(
        value: vehicles,
        builder: (list) {
          if (list.isEmpty && archived.isEmpty) {
            return EmptyState(
              icon: Icons.garage_outlined,
              title: l10n.t('登録された車両がありません', 'No vehicles registered'),
              action: FilledButton.icon(
                onPressed: () => context.push(Routes.vehicleNew),
                icon: const Icon(Icons.add),
                label: Text(l10n.t('車両を登録する', 'Add Vehicle')),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              for (final vehicle in list) ...[
                _VehicleCard(
                  vehicle: vehicle,
                  isCurrent: vehicle.id == currentId,
                ),
                const SizedBox(height: 12),
              ],
              if (archived.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.t('アーカイブ済み', 'Archived'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.surfaces.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                for (final vehicle in archived) ...[
                  Opacity(
                    opacity: 0.6,
                    child: _VehicleCard(vehicle: vehicle, isCurrent: false),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _VehicleCard extends ConsumerWidget {
  const _VehicleCard({required this.vehicle, required this.isCurrent});

  final Vehicle vehicle;
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final unit = ref.watch(distanceUnitProvider);
    final shape =
        ref.watch(vehicleIconShapeProvider(vehicle.id)).value ??
        VehicleIconShape.roundedSquare;
    final subtitle = [
      vehicle.maker,
      vehicle.model,
      vehicle.grade,
    ].whereType<String>().where((v) => v.isNotEmpty).join(' ');

    return Card(
      color: isCurrent ? s.primarySoft.withValues(alpha: 0.6) : s.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isCurrent ? s.primary : s.border,
          width: isCurrent ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push(Routes.vehicleDetail(vehicle.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              VehiclePhoto(
                photoPath: vehicle.photoPath,
                kind: vehicle.kind,
                size: 52,
                shape: shape,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            vehicle.name,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: s.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: s.primary,
                          ),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: s.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.distance(
                        vehicle.currentOdometerKm,
                        unit: unit,
                        isEn: l10n.isEnglish,
                      ),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: s.textPrimary,
                      ).tabular,
                    ),
                  ],
                ),
              ),
              if (!isCurrent && !vehicle.isArchived)
                OutlinedButton(
                  onPressed: () => ref
                      .read(settingsProvider.notifier)
                      .selectVehicle(vehicle.id),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(
                    l10n.t('選択', 'Select'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
