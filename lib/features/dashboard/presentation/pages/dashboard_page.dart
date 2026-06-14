import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/section_card.dart';
import '../../data/models/dashboard_summary_model.dart';
import '../../../sales/data/models/sales_models.dart';
import '../controllers/dashboard_controller.dart';

class DashboardPage extends GetView<DashboardController> {
  const DashboardPage({super.key});

  static const _periodOptions = <String, String>{
    'today': 'Aujourd\'hui',
    'week': 'Semaine',
    'month': 'Mois',
    'year': 'Annee',
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final summary = controller.summary.value;

      if (controller.isLoading.value && summary == null) {
        return const Center(child: CircularProgressIndicator());
      }

      if (summary == null) {
        return AsyncStateView(
          message: controller.errorMessage.value ?? 'Aucune statistique disponible.',
          icon: Icons.analytics_outlined,
          actionLabel: 'Reessayer',
          onAction: () => controller.fetchDashboard(),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.fetchDashboard(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            _OverviewHero(summary: summary),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _periodOptions.entries.map((entry) {
                  final selected = controller.selectedPeriod.value == entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(entry.value),
                      selected: selected,
                      onSelected: (_) => controller.changePeriod(entry.key),
                      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: selected ? Colors.white : AppColors.ink,
                          ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (controller.errorMessage.value != null) ...[
              const SizedBox(height: 14),
              _InlineWarning(message: controller.errorMessage.value!),
            ],
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                _MetricCard(
                  title: 'Ventes',
                  value: '${summary.ventesCount}',
                  accent: AppColors.primary,
                  icon: Icons.receipt_long_rounded,
                  subtitle: '${summary.articlesVendus} articles vendus',
                ),
                _MetricCard(
                  title: 'Clients actifs',
                  value: '${summary.clientsActifs}',
                  accent: AppColors.accent,
                  icon: Icons.people_alt_rounded,
                  subtitle: 'sur ${summary.periodLabel}',
                ),
                _MetricCard(
                  title: 'Benefice estime',
                  value: formatCurrency(summary.beneficeEstime),
                  accent: AppColors.success,
                  icon: Icons.trending_up_rounded,
                  subtitle: 'cout deduit sur ventes',
                ),
                _MetricCard(
                  title: 'Panier moyen',
                  value: formatCurrency(summary.panierMoyen),
                  accent: AppColors.warning,
                  icon: Icons.shopping_bag_rounded,
                  subtitle: 'ticket moyen de vente',
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Statut des factures',
              subtitle: 'Repartition des ventes sur la periode',
              child: Column(
                children: summary.statusBreakdown
                    .map(
                      (item) => _LabeledAmountRow(
                        label: item.statut,
                        value: '${item.ventes} vente(s)',
                        trailing: formatCurrency(item.resteTotal),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Modes de paiement',
              subtitle: 'Encaissements recenses',
              child: Column(
                children: summary.paymentBreakdown.isEmpty
                    ? [
                        const _EmptyInline(message: 'Aucun paiement sur la periode.'),
                      ]
                    : summary.paymentBreakdown
                        .map(
                          (item) => _LabeledAmountRow(
                            label: item.modePaiement,
                            value: '${item.transactions} transaction(s)',
                            trailing: formatCurrency(item.montantTotal),
                          ),
                        )
                        .toList(),
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Top produits',
              subtitle: 'References les plus vendues',
              child: Column(
                children: summary.topProducts.isEmpty
                    ? [
                        const _EmptyInline(message: 'Aucun produit vendu sur la periode.'),
                      ]
                    : summary.topProducts
                        .map(
                          (item) => _TopProductTile(item: item),
                        )
                        .toList(),
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Dernieres ventes',
              subtitle: 'Historique recent',
              child: Column(
                children: summary.recentSales.isEmpty
                    ? [
                        const _EmptyInline(message: 'Aucune vente recente.'),
                      ]
                    : summary.recentSales
                        .map(
                          (sale) => _RecentSaleTile(sale: sale),
                        )
                        .toList(),
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Alerte stock',
              subtitle:
                  '${summary.stockAlerts.stockFaibleCount} produit(s) faible(s), ${summary.stockAlerts.ruptureCount} rupture(s)',
              child: Column(
                children: summary.stockAlerts.products.isEmpty
                    ? [
                        const _EmptyInline(message: 'Le stock ne presente aucune alerte.'),
                      ]
                    : summary.stockAlerts.products
                        .map(
                          (item) => _LabeledAmountRow(
                            label: item.nom,
                            value: 'Seuil ${item.seuilAlerte}',
                            trailing: '${item.stock} en stock',
                          ),
                        )
                        .toList(),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _OverviewHero extends StatelessWidget {
  const _OverviewHero({required this.summary});

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primarySoft],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A163B50),
            blurRadius: 24,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chiffre d\'affaires',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                ),
          ),
          const SizedBox(height: 10),
          Text(
            formatCurrency(summary.chiffreAffaires),
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _HeroMiniStat(
                  label: 'Encaisse',
                  value: formatCurrency(summary.encaisse),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMiniStat(
                  label: 'A encaisser',
                  value: formatCurrency(summary.resteAEncaisser),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMiniStat extends StatelessWidget {
  const _HeroMiniStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.accent,
    required this.icon,
    required this.subtitle,
  });

  final String title;
  final String value;
  final Color accent;
  final IconData icon;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent),
          ),
          const Spacer(),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _TopProductTile extends StatelessWidget {
  const _TopProductTile({required this.item});

  final TopProductModel item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: item.stockFaible
                    ? AppColors.warning.withValues(alpha: 0.18)
                    : AppColors.success.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                item.stockFaible ? Icons.warning_rounded : Icons.phone_android_rounded,
                color: item.stockFaible ? AppColors.warning : AppColors.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.nom, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    '${item.quantiteVendue} vendus • stock ${item.stock}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatCurrency(item.chiffreAffaires),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSaleTile extends StatelessWidget {
  const _RecentSaleTile({required this.sale});

  final SaleModel sale;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(sale.statut);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sale.numeroFacture, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    sale.clientLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  sale.totalLabel,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    sale.statut,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledAmountRow extends StatelessWidget {
  const _LabeledAmountRow({
    required this.label,
    required this.value,
    required this.trailing,
  });

  final String label;
  final String value;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Text(trailing, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _InlineWarning extends StatelessWidget {
  const _InlineWarning({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyInline extends StatelessWidget {
  const _EmptyInline({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

Color _statusColor(String status) {
  return switch (status) {
    'payé' => AppColors.success,
    'partiel' => AppColors.warning,
    _ => AppColors.danger,
  };
}
