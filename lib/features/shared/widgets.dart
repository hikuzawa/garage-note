import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../data/database/database.dart';
import '../../services/vehicle_icon_service.dart';
import '../pro/pro_upgrade_sheet.dart';

/// ステータスを色 **とアイコンとラベル** で示すチップ。
///
/// 色だけに意味を持たせないのは、色覚特性のあるユーザーにも
/// 同じ情報が伝わるようにするため。
class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key, this.compact = false});

  final MaintenanceStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = context.statusColors.forStatus(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 3.5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            StatusColors.iconFor(status),
            size: compact ? 12.5 : 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            context.l10n.maintenanceStatusLabel(status),
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// 任意のラベルと色・アイコンで表示する色覚配慮バッジ。
class InfoBadge extends StatelessWidget {
  const InfoBadge({
    required this.label,
    required this.color,
    super.key,
    this.icon,
    this.compact = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 7 : 9,
      vertical: compact ? 2 : 3.5,
    ),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.11),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: 0.32)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: compact ? 12 : 13.5, color: color),
          const SizedBox(width: 3.5),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: compact ? 10.5 : 11.5,
            fontWeight: FontWeight.w700,
            color: color,
            height: 1.2,
          ).tabular,
        ),
      ],
    ),
  );
}

/// Apple HIG 風の洗練されたセグメント切替。
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onSelected,
    super.key,
    this.compact = false,
  });

  final List<(T value, String label)> segments;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Container(
      padding: EdgeInsets.all(compact ? 2.5 : 3),
      decoration: BoxDecoration(
        color: s.cardMuted,
        borderRadius: BorderRadius.circular(compact ? 9 : 11),
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          for (final seg in segments)
            _buildSegment(context, seg.$1, seg.$2, seg.$1 == selected),
        ],
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context,
    T value,
    String label,
    bool isSelected,
  ) {
    final s = context.surfaces;
    final child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelected(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 5 : 7.5,
        ),
        decoration: BoxDecoration(
          color: isSelected ? s.card : Colors.transparent,
          borderRadius: BorderRadius.circular(compact ? 7 : 8.5),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: compact ? 11.5 : 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? s.textPrimary : s.textSecondary,
          ),
        ),
      ),
    );
    return compact ? child : Expanded(child: child);
  }
}

/// 残距離・残期間それぞれのデュアル進捗バーの1行分。
class DualMetricProgressBar extends StatelessWidget {
  const DualMetricProgressBar({
    required this.label,
    required this.valueText,
    required this.progress,
    required this.color,
    super.key,
    this.caption,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: s.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                valueText,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: s.textPrimary,
                ).tabular,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: s.cardMuted,
            color: color,
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 3),
          Text(
            caption!,
            style: TextStyle(fontSize: 10.5, color: s.textSecondary).tabular,
          ),
        ],
      ],
    );
  }
}

/// データがないときの案内。
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    super.key,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: context.surfaces.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, size: 34, color: context.surfaces.primary),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: context.texts.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.surfaces.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(
              message!,
              style: context.texts.bodyMedium?.copyWith(
                color: context.surfaces.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) const SizedBox(height: 24),
          ?action,
        ],
      ),
    ),
  );
}

/// 見出し付きのカード。画面の構成要素として繰り返し使う。
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.title,
    required this.child,
    super.key,
    this.icon,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 16),
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: context.surfaces.primary),
                const SizedBox(width: 7),
              ],
              Expanded(
                child: Text(
                  title,
                  style: context.texts.titleSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.surfaces.textPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

/// ラベルと値の1行。
class LabeledValue extends StatelessWidget {
  const LabeledValue({
    required this.label,
    required this.value,
    super.key,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: context.texts.bodySmall?.copyWith(
              fontSize: 12.5,
              color: context.surfaces.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style:
                (emphasize
                        ? context.texts.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          )
                        : context.texts.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ))
                    ?.tabular,
          ),
        ),
      ],
    ),
  );
}

/// 大きな数値をひとつ見せるタイル。
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    super.key,
    this.sublabel,
    this.color,
  });

  final String label;
  final String value;
  final String? sublabel;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: context.texts.labelMedium?.copyWith(
          fontSize: 11.5,
          color: context.surfaces.textSecondary,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: context.texts.headlineSmall
            ?.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: color ?? context.surfaces.textPrimary,
              letterSpacing: -0.3,
            )
            .tabular,
      ),
      if (sublabel != null) ...[
        const SizedBox(height: 2),
        Text(
          sublabel!,
          style: context.texts.bodySmall
              ?.copyWith(
                fontSize: 11,
                color: context.surfaces.textSecondary,
              )
              .tabular,
        ),
      ],
    ],
  );
}

/// 上部の車両セレクタ。全タブ共通で使う。
///
/// 愛車写真アバター＋名称のピル表示。ホーム画面では 2 台目のクイック切替
/// チップも横に表示し、車・バイク複数台所有の体験を高める。
class VehicleSelector extends ConsumerWidget {
  const VehicleSelector({super.key, this.showQuickSwitchChips = false});

  final bool showQuickSwitchChips;

  static const _addValue = '__add__';
  static const _manageValue = '__manage__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
    final current = ref.watch(currentVehicleProvider);
    final s = context.surfaces;
    final l10n = context.l10n;

    if (current == null) {
      return TextButton.icon(
        onPressed: () => addVehicleOrShowPaywall(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.t('車両を登録', 'Add Vehicle')),
      );
    }

    final selectorPill = PopupMenuButton<String>(
      tooltip: l10n.t('車両の切り替え・追加', 'Switch or add vehicle'),
      position: PopupMenuPosition.under,
      color: s.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: s.border),
      ),
      onSelected: (value) => switch (value) {
        _addValue => addVehicleOrShowPaywall(context, ref),
        _manageValue => context.push(Routes.vehicles),
        _ => ref.read(settingsProvider.notifier).selectVehicle(value),
      },
      itemBuilder: (context) => [
        for (final vehicle in vehicles)
          PopupMenuItem(
            value: vehicle.id,
            child: Row(
              children: [
                VehiclePhoto(
                  photoPath: vehicle.photoPath,
                  kind: vehicle.kind,
                  size: 26,
                  shape: VehicleIconShape.circle,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    vehicle.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: vehicle.id == current.id
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: s.textPrimary,
                    ),
                  ),
                ),
                if (vehicle.id == current.id)
                  Icon(Icons.check_rounded, size: 18, color: s.primary),
              ],
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: _addValue,
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, size: 20, color: s.primary),
              const SizedBox(width: 10),
              Text(
                l10n.t('車両を追加', 'Add Vehicle'),
                style: TextStyle(color: s.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: _manageValue,
          child: Row(
            children: [
              Icon(Icons.garage_outlined, size: 20, color: s.textSecondary),
              const SizedBox(width: 10),
              Text(
                l10n.t('車両を管理', 'Manage Vehicles'),
                style: TextStyle(color: s.textPrimary),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(5, 4, 8, 4),
        decoration: BoxDecoration(
          color: s.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: s.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VehiclePhoto(
              photoPath: current.photoPath,
              kind: current.kind,
              size: 24,
              shape: VehicleIconShape.circle,
              showBorder: false,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                current.name,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: s.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: s.textSecondary,
            ),
          ],
        ),
      ),
    );

    if (!showQuickSwitchChips || vehicles.length < 2) {
      return selectorPill;
    }

    final other = vehicles.firstWhere(
      (v) => v.id != current.id,
      orElse: () => current,
    );
    if (other.id == current.id) return selectorPill;

    return LayoutBuilder(
      builder: (context, constraints) {
        final canShowQuickChip = constraints.maxWidth >= 230;
        if (!canShowQuickChip) return selectorPill;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(flex: 3, child: selectorPill),
            const SizedBox(width: 6),
            Flexible(
              flex: 2,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => ref
                    .read(settingsProvider.notifier)
                    .selectVehicle(other.id),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
                  decoration: BoxDecoration(
                    color: s.cardMuted,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: s.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VehiclePhoto(
                        photoPath: other.photoPath,
                        kind: other.kind,
                        size: 20,
                        shape: VehicleIconShape.circle,
                        showBorder: false,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          other.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: s.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 設定画面などで 2 台以上の愛車をコンパクトに重ね表示するアバター群。
class VehicleAvatarStack extends StatelessWidget {
  const VehicleAvatarStack({required this.vehicles, super.key});

  final List<Vehicle> vehicles;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    if (vehicles.isEmpty) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: s.primarySoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.garage_outlined, size: 18, color: s.primary),
      );
    }

    final shown = vehicles.take(2).toList();
    final width = shown.length == 1 ? 30.0 : 48.0;
    return SizedBox(
      width: width,
      height: 30,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * 18.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: s.card, width: 1.5),
                ),
                child: VehiclePhoto(
                  photoPath: shown[i].photoPath,
                  kind: shown[i].kind,
                  size: 27,
                  shape: VehicleIconShape.circle,
                  showBorder: false,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

IconData vehicleIcon(VehicleKind kind) => switch (kind) {
  VehicleKind.car => Icons.directions_car_rounded,
  VehicleKind.kei => Icons.directions_car_filled_rounded,
  VehicleKind.motorcycle => Icons.two_wheeler_rounded,
  VehicleKind.truck => Icons.local_shipping_rounded,
  VehicleKind.other => Icons.commute_rounded,
};

/// 車両追加の入口はここに集約する。
///
/// 無料版は登録台数に上限があるため、上限に達していたら追加画面へは行かせず、
/// 先にPro版への案内を出す。
/// Web版は課金機能自体が無いため、台数制限も課さない。
Future<void> addVehicleOrShowPaywall(BuildContext context, WidgetRef ref) async {
  final isPro = ref.read(settingsProvider).isPro;
  if (!isPro && !kIsWeb) {
    final count = await ref.read(vehicleRepositoryProvider).count();
    if (count >= freeVehicleLimit) {
      if (context.mounted) {
        final l10n = context.l10n;
        await showProUpgradeSheet(
          context,
          reason: l10n.t(
            '無料版で登録できる車両は$freeVehicleLimit台までです。Proにすると台数無制限になります。',
            'The free plan supports up to $freeVehicleLimit vehicles. Upgrade to Pro for unlimited vehicles.',
          ),
        );
      }
      return;
    }
  }
  if (context.mounted) context.push(Routes.vehicleNew);
}

/// 車両の写真またはアイコン。形状（角丸スクエア / サークル / プレート風）に対応。
class VehiclePhoto extends StatelessWidget {
  const VehiclePhoto({
    required this.photoPath,
    required this.kind,
    super.key,
    this.size = 40,
    this.shape = VehicleIconShape.roundedSquare,
    this.showBorder = true,
  });

  final String? photoPath;
  final VehicleKind kind;
  final double size;
  final VehicleIconShape shape;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final image = _imageFor(photoPath);
    final s = context.surfaces;
    final radius = shape.borderRadiusFor(size);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: showBorder ? Border.all(color: s.border) : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: image == null
            ? ColoredBox(
                color: s.primarySoft,
                child: Icon(
                  vehicleIcon(kind),
                  size: size * 0.54,
                  color: s.primary,
                ),
              )
            : Image(image: image, fit: BoxFit.cover),
      ),
    );
  }

  /// 保存形式は `VehiclePhotoService` を参照。
  static ImageProvider? _imageFor(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('data:')) {
      final idx = path.indexOf(',');
      if (idx < 0) return null;
      return MemoryImage(base64Decode(path.substring(idx + 1)));
    }
    if (kIsWeb) return null;
    return FileImage(File(path));
  }
}

/// 非同期データの共通ハンドリング。エラーを握りつぶさない。
class AsyncBuilder<T> extends StatelessWidget {
  const AsyncBuilder({
    required this.value,
    required this.builder,
    super.key,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final Widget? loading;

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () =>
        loading ?? const Center(child: CircularProgressIndicator()),
    error: (error, stack) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: context.colors.error, size: 40),
            const SizedBox(height: 12),
            Text(
              context.l10n.t('読み込みに失敗しました', 'Failed to load data'),
              style: context.texts.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              '$error',
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

/// 破棄確認のダイアログ。フォームで共通利用する。
Future<bool> confirmDiscard(BuildContext context) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.t('編集内容を破棄しますか？', 'Discard changes?')),
      content: Text(
        l10n.t('保存していない変更は失われます。', 'Unsaved changes will be lost.'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.t('編集を続ける', 'Keep Editing')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.t('破棄する', 'Discard')),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// 削除確認のダイアログ。
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: context.colors.error,
            foregroundColor: context.colors.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}
