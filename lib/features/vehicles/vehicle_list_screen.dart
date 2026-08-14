import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../shared/widgets.dart';

class VehicleListScreen extends ConsumerWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehiclesProvider);
    final archived = ref.watch(archivedVehiclesProvider).value ?? const [];
    final currentId = ref.watch(currentVehicleIdProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('車両')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addVehicleOrShowPaywall(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('車両を追加'),
      ),
      body: AsyncBuilder(
        value: vehicles,
        builder: (list) {
          if (list.isEmpty && archived.isEmpty) {
            return EmptyState(
              icon: Icons.garage_outlined,
              title: '登録された車両がありません',
              action: FilledButton.icon(
                onPressed: () => context.push(Routes.vehicleNew),
                icon: const Icon(Icons.add),
                label: const Text('車両を登録する'),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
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
                  'アーカイブ済み',
                  style: context.texts.titleSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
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
    final unit = ref.watch(distanceUnitProvider);
    final subtitle = [
      vehicle.maker,
      vehicle.model,
      vehicle.grade,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' ');

    return Card(
      color: isCurrent ? context.colors.primaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(Routes.vehicleDetail(vehicle.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              VehiclePhoto(photoPath: vehicle.photoPath, kind: vehicle.kind),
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
                            style: context.texts.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.check_circle,
                            size: 16,
                            color: context.colors.primary,
                          ),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: context.texts.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.distance(vehicle.currentOdometerKm, unit: unit),
                      style: context.texts.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (!isCurrent && !vehicle.isArchived)
                TextButton(
                  onPressed: () => ref
                      .read(settingsProvider.notifier)
                      .selectVehicle(vehicle.id),
                  child: const Text('選択'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
