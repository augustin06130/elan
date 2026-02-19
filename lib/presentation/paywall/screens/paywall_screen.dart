import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/subscription_provider.dart';

class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionState = ref.watch(subscriptionProvider);

    ref.listen<SubscriptionState>(subscriptionProvider, (previous, next) {
      if (previous?.isPremium != true && next.isPremium) {
        Navigator.of(context).pop();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Premium'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            Icon(
              Icons.workspace_premium,
              size: 64,
              color: AppColors.badgeGold,
            ),
            const SizedBox(height: 16),
            Text(
              'Passez à Premium',
              style: Theme.of(context).textTheme.displayMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Débloquez tout le potentiel d\'Élan',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 42),
            // Features list
            ..._features.map((feature) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        feature,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 42),
            // Pricing options
            _PricingCard(
              title: 'Annuel',
              price: subscriptionState.annualPackage?.storeProduct.priceString ??
                  '29,99 €',
              subtitle: subscriptionState.annualPackage != null
                  ? '${(subscriptionState.annualPackage!.storeProduct.price / 12).toStringAsFixed(2)} €/mois'
                  : '2,50 €/mois',
              period: '/an',
              isRecommended: true,
              onTap: subscriptionState.isLoading
                  ? null
                  : () {
                      ref.read(subscriptionProvider.notifier).purchaseAnnual();
                    },
            ),
            const SizedBox(height: 12),
            _PricingCard(
              title: 'Mensuel',
              price: subscriptionState.monthlyPackage?.storeProduct.priceString ??
                  '4,99 €',
              subtitle: '',
              period: '/mois',
              isRecommended: false,
              onTap: subscriptionState.isLoading
                  ? null
                  : () {
                      ref.read(subscriptionProvider.notifier).purchaseMonthly();
                    },
            ),
            const SizedBox(height: 24),
            if (subscriptionState.isLoading)
              const CircularProgressIndicator(color: AppColors.primary),
            if (subscriptionState.error != null)
              Text(
                subscriptionState.error!,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.error),
              ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                ref.read(subscriptionProvider.notifier).restorePurchases();
              },
              child: const Text('Restaurer mes achats'),
            ),
          ],
        ),
      ),
    );
  }

  static const _features = [
    'Durée de lecture au choix (10-30 min)',
    'Choix du livre',
    'Continuité narrative',
    'Streak illimité',
    'Historique complet et statistiques',
  ];
}

class _PricingCard extends StatelessWidget {
  final String title;
  final String price;
  final String subtitle;
  final String period;
  final bool isRecommended;
  final VoidCallback? onTap;

  const _PricingCard({
    required this.title,
    required this.price,
    required this.subtitle,
    required this.period,
    required this.isRecommended,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isRecommended
              ? AppColors.primary.withValues(alpha: 0.05)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRecommended ? AppColors.primary : AppColors.cardBorder,
            width: isRecommended ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (isRecommended) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Recommandé',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                ],
              ),
            ),
            Text(
              '$price$period',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
