import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../data/models/sales_models.dart';
import '../controllers/sales_controller.dart';

class SalesPage extends GetView<SalesController> {
  const SalesPage({super.key});

  static const _statuses = <String, String>{
    '': 'Tous',
    'payé': 'Paye',
    'partiel': 'Partiel',
    'non payé': 'Non paye',
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.sales.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value != null && controller.sales.isEmpty) {
        return AsyncStateView(
          message: controller.errorMessage.value!,
          icon: Icons.receipt_long_outlined,
          actionLabel: 'Recharger',
          onAction: () => controller.fetchSales(),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.fetchSales(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: controller.searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => controller.fetchSales(),
              decoration: InputDecoration(
                hintText: 'Rechercher une facture ou un client',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  onPressed: controller.clearFilters,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _statuses.entries.map((entry) {
                  final selected = controller.selectedStatus.value == entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(entry.value),
                      selected: selected,
                      onSelected: (_) => controller.changeStatus(entry.key),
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
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  controller.errorMessage.value!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.ink),
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (controller.sales.isEmpty)
              const AsyncStateView(
                message: 'Aucune vente ne correspond aux filtres courants.',
                icon: Icons.receipt_long_outlined,
              )
            else
              ...controller.sales.map(
                (sale) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SaleCard(sale: sale),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _SaleCard extends StatelessWidget {
  const _SaleCard({required this.sale});

  final SaleModel sale;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (sale.statut) {
      'payé' => AppColors.success,
      'partiel' => AppColors.warning,
      _ => AppColors.danger,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Get.toNamed(AppRoutes.saleDetailPath(sale.id)),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    sale.numeroFacture,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    sale.statut,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(sale.clientLabel, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 4),
            Text(
              'Mode ${sale.modePaiement}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _AmountBlock(
                    label: 'Total',
                    value: formatCurrency(sale.total),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _AmountBlock(
                    label: 'Reste',
                    value: formatCurrency(sale.reste),
                  ),
                ),
              ],
            ),
            if (sale.createdAt != null) ...[
              const SizedBox(height: 12),
              Text(
                formatShortDate(sale.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AmountBlock extends StatelessWidget {
  const _AmountBlock({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
