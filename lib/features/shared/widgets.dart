import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/database/database.dart';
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
        horizontal: compact ? 6 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(StatusColors.iconFor(status), size: compact ? 13 : 15, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: (compact
                    ? context.texts.labelSmall
                    : context.texts.labelMedium)
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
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
          Icon(icon, size: 56, color: context.colors.outline),
          const SizedBox(height: 16),
          Text(
            title,
            style: context.texts.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(
              message!,
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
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
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                Icon(icon, size: 18, color: context.colors.primary),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: context.texts.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 116,
          child: Text(
            label,
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: emphasize
                ? context.texts.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : context.texts.bodyMedium,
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
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: context.texts.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
      if (sublabel != null)
        Text(
          sublabel!,
          style: context.texts.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
    ],
  );
}

/// 上部の車両セレクタ。全タブ共通で使う。
///
/// 車両の切り替えだけでなく、**追加と管理への入口も兼ねる**。
/// 車両の追加が右上の小さいアイコンにしかないと見つけてもらえないため、
/// どのタブからでもここから追加できるようにしている。
class VehicleSelector extends ConsumerWidget {
  const VehicleSelector({super.key});

  static const _addValue = '__add__';
  static const _manageValue = '__manage__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
    final current = ref.watch(currentVehicleProvider);

    if (current == null) {
      // 1台もないときは「追加」そのものをボタンにする。
      return TextButton.icon(
        onPressed: () => addVehicleOrShowPaywall(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('車両を登録'),
      );
    }

    return PopupMenuButton<String>(
      tooltip: '車両の切り替え・追加',
      position: PopupMenuPosition.under,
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
                Icon(
                  vehicleIcon(vehicle.kind),
                  size: 20,
                  color: vehicle.id == current.id
                      ? context.colors.primary
                      : context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(vehicle.name)),
                if (vehicle.id == current.id)
                  Icon(Icons.check, size: 18, color: context.colors.primary),
              ],
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: _addValue,
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, size: 20, color: context.colors.primary),
              const SizedBox(width: 12),
              Text(
                '車両を追加',
                style: TextStyle(color: context.colors.primary),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: _manageValue,
          child: Row(
            children: [
              Icon(Icons.garage_outlined, size: 20),
              SizedBox(width: 12),
              Text('車両を管理'),
            ],
          ),
        ),
      ],
      // 押せる場所だと分かるように、枠と背景を付けたチップにする。
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(vehicleIcon(current.kind), size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                current.name,
                style: context.texts.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}

IconData vehicleIcon(VehicleKind kind) => switch (kind) {
  VehicleKind.car => Icons.directions_car,
  VehicleKind.kei => Icons.directions_car_filled,
  VehicleKind.motorcycle => Icons.two_wheeler,
  VehicleKind.truck => Icons.local_shipping,
  VehicleKind.other => Icons.commute,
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
        await showProUpgradeSheet(
          context,
          reason: '無料版で登録できる車両は$freeVehicleLimit台までです。Proにすると台数無制限になります。',
        );
      }
      return;
    }
  }
  if (context.mounted) context.push(Routes.vehicleNew);
}

/// 車両の写真。無ければ種別アイコンを丸く表示する。
class VehiclePhoto extends StatelessWidget {
  const VehiclePhoto({
    required this.photoPath,
    required this.kind,
    super.key,
    this.size = 40,
  });

  final String? photoPath;
  final VehicleKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = _imageFor(photoPath);

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: SizedBox(
        width: size,
        height: size,
        child: image == null
            ? ColoredBox(
                color: context.colors.primaryContainer,
                child: Icon(
                  vehicleIcon(kind),
                  size: size * 0.55,
                  color: context.colors.onPrimaryContainer,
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
      return MemoryImage(base64Decode(path.substring(path.indexOf(',') + 1)));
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
            Text('読み込みに失敗しました', style: context.texts.titleSmall),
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
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('編集内容を破棄しますか？'),
      content: const Text('保存していない変更は失われます。'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('編集を続ける'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('破棄する'),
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
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: context.colors.error,
            foregroundColor: context.colors.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('削除'),
        ),
      ],
    ),
  );
  return result ?? false;
}
