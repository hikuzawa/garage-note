import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';

/// Pro（買い切り）へのアップグレードを促すシート。
///
/// [reason] は「なぜ今表示されたか」の一言（例：車両登録数の上限に達した時）。
Future<void> showProUpgradeSheet(BuildContext context, {String? reason}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _ProUpgradeSheet(reason: reason),
    );

class _ProUpgradeSheet extends ConsumerWidget {
  const _ProUpgradeSheet({this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isPro = ref.watch(settingsProvider.select((s) => s.isPro));
    final purchase = ref.watch(proPurchaseControllerProvider);
    final productAsync = ref.watch(proProductProvider);

    // 購入・復元が成立したら自動で閉じる。
    ref.listen(settingsProvider.select((s) => s.isPro), (prev, next) {
      if (next && !(prev ?? false) && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.surfaces.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.workspace_premium,
                  color: context.surfaces.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.t(
                    'GarageNote Pro（買い切り）',
                    'GarageNote Pro (One-Time)',
                  ),
                  style: context.texts.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (reason != null) ...[
            const SizedBox(height: 8),
            Text(
              reason!,
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (isPro)
            _BenefitRow(
              text: l10n.t(
                'Pro版をご利用中です。ご購入ありがとうございます。',
                'You have GarageNote Pro. Thank you for your support!',
              ),
            )
          else ...[
            _BenefitRow(
              text: l10n.t('広告が表示されなくなります', 'Remove all ads permanently'),
            ),
            _BenefitRow(
              text: l10n.t(
                '登録できる車両の台数が無制限になります',
                'Register unlimited cars and motorcycles',
              ),
            ),
            const SizedBox(height: 20),
            productAsync.when(
              data: (product) {
                if (product == null) {
                  return Text(
                    l10n.t(
                      'ストアから商品情報を取得できませんでした。時間を置いて再度お試しください。',
                      'Could not load product details from the store. Please try again later.',
                    ),
                  );
                }
                final purchasing = purchase.isPurchasing;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      onPressed: purchasing
                          ? null
                          : () => ref
                                .read(proPurchaseControllerProvider.notifier)
                                .buy(product),
                      child: purchasing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              l10n.t(
                                '${product.price} で購入する（買い切り）',
                                'Buy for ${product.price} (One-Time)',
                              ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: purchasing
                          ? null
                          : () => ref
                                .read(proPurchaseControllerProvider.notifier)
                                .restore(),
                      child: Text(l10n.t('購入を復元する', 'Restore Purchase')),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Text(
                l10n.t('ストアに接続できませんでした。', 'Could not connect to the store.'),
              ),
            ),
            if (purchase.hasError) ...[
              const SizedBox(height: 8),
              Text(
                l10n.t(
                  '購入処理でエラーが発生しました。もう一度お試しください。',
                  'An error occurred during purchase. Please try again.',
                ),
                style: TextStyle(color: context.colors.error),
              ),
              if (purchase.message case final message?) ...[
                const SizedBox(height: 4),
                Text(
                  message,
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Icon(Icons.check_circle, size: 18, color: context.statusColors.ok),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
