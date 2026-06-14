import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/section_card.dart';
import '../../data/models/catalog_models.dart';
import '../controllers/catalog_controller.dart';

class CatalogPage extends GetView<CatalogController> {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.products.isEmpty && controller.clients.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value != null &&
          controller.products.isEmpty &&
          controller.clients.isEmpty) {
        return AsyncStateView(
          message: controller.errorMessage.value!,
          icon: Icons.inventory_2_outlined,
          actionLabel: 'Recharger',
          onAction: () => controller.fetchCatalog(),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.fetchCatalog(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: _CatalogMetric(
                    title: 'Produits en vente',
                    value: '${controller.products.length}',
                    icon: Icons.phone_android_rounded,
                    accent: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CatalogMetric(
                    title: 'Clients',
                    value: '${controller.clients.length}',
                    icon: Icons.people_alt_rounded,
                    accent: AppColors.accent,
                  ),
                ),
              ],
            ),
            if (controller.errorMessage.value != null) ...[
              const SizedBox(height: 16),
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
            SectionCard(
              title: 'Produits vendables',
              subtitle: 'Les references disponibles cote mobile',
              child: Column(
                children: controller.products.isEmpty
                    ? [
                        const Text('Aucun produit disponible.'),
                      ]
                    : controller.products
                        .map((product) => _ProductRow(product: product))
                        .toList(),
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Clients',
              subtitle: 'Selection optionnelle lors de la vente',
              child: Column(
                children: controller.clients.isEmpty
                    ? [
                        const Text('Aucun client enregistre.'),
                      ]
                    : controller.clients
                        .map((client) => _ClientRow(client: client))
                        .toList(),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _CatalogMetric extends StatelessWidget {
  const _CatalogMetric({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color accent;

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
          Icon(icon, color: accent),
          const SizedBox(height: 18),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final ProductModel product;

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
                color: product.stockFaible
                    ? AppColors.warning.withValues(alpha: 0.18)
                    : AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                product.stockFaible ? Icons.warning_amber_rounded : Icons.shopping_bag_rounded,
                color: product.stockFaible ? AppColors.warning : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.nom, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    '${formatCurrency(product.prixVente)} • stock ${product.stock}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              product.stockFaible ? 'Faible' : 'OK',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: product.stockFaible ? AppColors.warning : AppColors.success,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientRow extends StatelessWidget {
  const _ClientRow({required this.client});

  final ClientModel client;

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
            CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.14),
              foregroundColor: AppColors.primary,
              child: Text(
                client.nomComplet.isNotEmpty ? client.nomComplet.characters.first.toUpperCase() : '?',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client.nomComplet, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    client.telephone ?? 'Numero non renseigne',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
