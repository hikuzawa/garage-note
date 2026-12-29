import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../shared/widgets.dart';

/// 「この消耗品にはこれを使う」の登録。
class PartPresetsScreen extends ConsumerWidget {
  const PartPresetsScreen({
    required this.vehicleId,
    required this.maintenanceItemId,
    required this.title,
    super.key,
  });

  final String vehicleId;
  final String maintenanceItemId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t('使う部品・購入先', 'Saved Parts & Links')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add),
        label: Text(l10n.t('部品を登録', 'Add Part')),
      ),
      body: AsyncBuilder(
        value: ref.watch(partPresetsProvider(maintenanceItemId)),
        builder: (presets) {
          if (presets.isEmpty) {
            return EmptyState(
              icon: Icons.bookmark_border,
              title: l10n.t('まだ登録がありません', 'No saved parts yet'),
              message: l10n.t(
                'いつも使っている部品や購入先を登録しておくと、\n'
                '交換時期が来たときにすぐ買いに行けます。\n'
                '「冬場はこれ」のような使い分けも残せます。',
                'Save your preferred parts, part numbers, and store links\n'
                'so reordering is effortless when service is due.',
              ),
              action: FilledButton.icon(
                onPressed: () => _edit(context, ref, null),
                icon: const Icon(Icons.add),
                label: Text(l10n.t('部品を登録する', 'Add Part')),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              for (final preset in presets)
                _PresetCard(
                  preset: preset,
                  maintenanceItemId: maintenanceItemId,
                  onEdit: () => _edit(context, ref, preset),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    PartPreset? preset,
  ) async {
    final result = await showModalBottomSheet<_PresetInput>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _PresetSheet(preset: preset),
    );
    if (result == null) return;

    final repo = ref.read(maintenanceRepositoryProvider);

    if (result.delete) {
      await repo.deletePreset(preset!.id);
      return;
    }

    final companion = PartPresetsCompanion(
      vehicleId: Value(vehicleId),
      maintenanceItemId: Value(maintenanceItemId),
      title: Value(result.title),
      url: Value(result.url),
      shopName: Value(result.shopName),
      partNumber: Value(result.partNumber),
      price: Value(result.price),
      note: Value(result.note),
    );

    if (preset == null) {
      await repo.createPreset(companion);
    } else {
      await repo.updatePreset(preset.id, companion);
    }
  }
}

class _PresetCard extends ConsumerWidget {
  const _PresetCard({
    required this.preset,
    required this.maintenanceItemId,
    required this.onEdit,
  });

  final PartPreset preset;
  final String maintenanceItemId;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subtitle = [
      preset.shopName,
      preset.partNumber,
      if (preset.price != null) Fmt.yen(preset.price, isEn: l10n.isEnglish),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (preset.isPreferred) ...[
                  Icon(Icons.star, size: 18, color: context.colors.primary),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    preset.title,
                    style: context.texts.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  subtitle,
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            if (preset.note != null && preset.note!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.sticky_note_2_outlined,
                      size: 16,
                      color: context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        preset.note!,
                        style: context.texts.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!preset.isPreferred)
                  TextButton.icon(
                    onPressed: () => ref
                        .read(maintenanceRepositoryProvider)
                        .setPreferredPreset(
                          id: preset.id,
                          maintenanceItemId: maintenanceItemId,
                        ),
                    icon: const Icon(Icons.star_border, size: 18),
                    label: Text(l10n.t('第一候補にする', 'Set Primary')),
                  ),
                TextButton(onPressed: onEdit, child: Text(l10n.edit)),
                if (preset.url != null && preset.url!.isNotEmpty)
                  _OpenLinkButton(url: preset.url!),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OpenLinkButton extends StatelessWidget {
  const _OpenLinkButton({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () async {
      final target = Uri.tryParse(url);
      if (target == null) return;
      await launchUrl(target, mode: LaunchMode.externalApplication);
    },
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.l10n.open),
        const SizedBox(width: 4),
        const Icon(Icons.open_in_new, size: 15),
      ],
    ),
  );
}

class _PresetInput {
  const _PresetInput({
    required this.title,
    this.url,
    this.shopName,
    this.partNumber,
    this.price,
    this.note,
    this.delete = false,
  });

  const _PresetInput.delete() : this(title: '', delete: true);

  final String title;
  final String? url;
  final String? shopName;
  final String? partNumber;
  final int? price;
  final String? note;
  final bool delete;
}

class _PresetSheet extends StatefulWidget {
  const _PresetSheet({this.preset});

  final PartPreset? preset;

  @override
  State<_PresetSheet> createState() => _PresetSheetState();
}

class _PresetSheetState extends State<_PresetSheet> {
  late final _title = TextEditingController(text: widget.preset?.title ?? '');
  late final _url = TextEditingController(text: widget.preset?.url ?? '');
  late final _shop = TextEditingController(text: widget.preset?.shopName ?? '');
  late final _partNumber = TextEditingController(
    text: widget.preset?.partNumber ?? '',
  );
  late final _price = TextEditingController(
    text: widget.preset?.price?.toString() ?? '',
  );
  late final _note = TextEditingController(text: widget.preset?.note ?? '');

  @override
  void dispose() {
    for (final c in [_title, _url, _shop, _partNumber, _price, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.preset == null
                  ? l10n.t('部品を登録', 'Add Part')
                  : l10n.t('部品を編集', 'Edit Part'),
              style: context.texts.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _title,
              autofocus: widget.preset == null,
              decoration: InputDecoration(
                labelText: l10n.t('部品名 *', 'Part Name *'),
                hintText: l10n.t('モービル1 0W-20', 'Mobil 1 0W-20'),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              decoration: InputDecoration(
                labelText: l10n.notes,
                hintText: l10n.t(
                  '冬場はこれを使う / オイル交換2回に1回はエレメントも',
                  'e.g. Winter grade / replace filter every 2nd change',
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _url,
              decoration: InputDecoration(
                labelText: l10n.t('購入先のURL', 'Store Link URL'),
                hintText: 'https://...',
                helperText: l10n.t(
                  '商品ページのリンクを貼っておけます',
                  'Paste a direct product page link',
                ),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _shop,
                    decoration: InputDecoration(
                      labelText: l10n.t('購入先', 'Store / Shop'),
                      hintText: l10n.t('オートバックス', 'AutoZone / Amazon'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _price,
                    decoration: InputDecoration(
                      labelText: l10n.t('価格', 'Price'),
                      prefixText: l10n.currencySymbol,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _partNumber,
              decoration: InputDecoration(
                labelText: l10n.t('品番・型番', 'Part Number'),
                hintText: 'V9111-0105',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                if (_title.text.trim().isEmpty) return;
                Navigator.pop(
                  context,
                  _PresetInput(
                    title: _title.text.trim(),
                    url: _text(_url),
                    shopName: _text(_shop),
                    partNumber: _text(_partNumber),
                    price: int.tryParse(_price.text.trim()),
                    note: _text(_note),
                  ),
                );
              },
              child: Text(l10n.save),
            ),
            if (widget.preset != null) ...[
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                onPressed: () async {
                  final ok = await confirmDelete(
                    context,
                    title: l10n.t('この部品の登録を削除しますか？', 'Delete this saved part?'),
                    message: l10n.t(
                      '整備の記録は消えません。',
                      'Your maintenance history will not be affected.',
                    ),
                  );
                  if (ok && context.mounted) {
                    Navigator.pop(context, const _PresetInput.delete());
                  }
                },
                child: Text(l10n.delete),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
