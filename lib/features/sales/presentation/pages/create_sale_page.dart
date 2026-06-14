import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/parsing.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../catalog/data/models/catalog_models.dart';
import '../controllers/create_sale_controller.dart';

class CreateSalePage extends GetView<CreateSaleController> {
  const CreateSalePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.products.isEmpty) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.errorMessage.value != null && controller.products.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Nouvelle vente')),
          body: AsyncStateView(
            message: controller.errorMessage.value!,
            icon: Icons.cloud_off_rounded,
            actionLabel: 'Recharger',
            onAction: () => controller.loadCatalog(),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text('Nouvelle vente'),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total a facturer',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatCurrency(controller.total),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton(
                  onPressed: controller.isSubmitting.value ? null : controller.submitSale,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  ),
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Text('Valider'),
                ),
              ],
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.surfaceTint, AppColors.card],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Poste de vente mobile',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Composez le panier, choisissez un client si besoin, puis validez la facture.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Client',
              subtitle: 'La vente peut rester anonyme',
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: controller.anonymousSale.value,
                    onChanged: controller.toggleAnonymous,
                    title: const Text('Vente anonyme'),
                    subtitle: const Text('Aucun client obligatoire pour cette facture'),
                  ),
                  if (!controller.anonymousSale.value) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ClientModel>(
                      initialValue: controller.selectedClient.value,
                      isExpanded: true,
                      items: controller.clients
                          .map(
                            (client) => DropdownMenuItem<ClientModel>(
                              value: client,
                              child: Text(client.nomComplet),
                            ),
                          )
                          .toList(),
                      onChanged: controller.selectClient,
                      decoration: const InputDecoration(
                        labelText: 'Choisir un client',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Reglement et remise',
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: controller.selectedPaymentMode.value,
                    decoration: const InputDecoration(labelText: 'Mode de paiement'),
                    items: controller.paymentModes
                        .map(
                          (mode) => DropdownMenuItem<String>(
                            value: mode,
                            child: Text(mode),
                          ),
                        )
                        .toList(),
                    onChanged: controller.selectPaymentMode,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: controller.remiseController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Remise',
                      hintText: '0',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: controller.notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Observation libre sur la vente',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Produits',
              subtitle: 'Ajoutez une ou plusieurs lignes',
              trailing: TextButton.icon(
                onPressed: () => _showProductPicker(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Ajouter'),
              ),
              child: controller.draftLines.isEmpty
                  ? const AsyncStateView(
                      message: 'Aucun produit dans le panier pour le moment.',
                      icon: Icons.add_shopping_cart_rounded,
                    )
                  : Column(
                      children: controller.draftLines
                          .map((line) => _DraftLineCard(line: line))
                          .toList(),
                    ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Recapitulatif',
              child: Column(
                children: [
                  _SummaryRow(label: 'Sous-total', value: formatCurrency(controller.subtotal)),
                  _SummaryRow(label: 'Remise', value: formatCurrency(controller.remiseValue.value)),
                  const Divider(height: 28),
                  _SummaryRow(
                    label: 'Total',
                    value: formatCurrency(controller.total),
                    emphasize: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _showProductPicker(BuildContext context) async {
    var query = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final filteredProducts = controller.products.where((product) {
              if (query.isEmpty) {
                return true;
              }

              final text = '${product.nom} ${product.reference ?? ''}'.toLowerCase();
              return text.contains(query.toLowerCase());
            }).toList();

            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Rechercher un produit',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (value) => setState(() => query = value),
                    ),
                    const SizedBox(height: 18),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: filteredProducts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              controller.addProduct(product);
                              Navigator.of(context).pop();
                            },
                            child: Ink(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Row(
                                children: [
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
                                  const Icon(Icons.add_circle_outline_rounded),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DraftLineCard extends GetView<CreateSaleController> {
  const _DraftLineCard({required this.line});

  final DraftSaleLine line;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.product.nom, style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Stock ${line.product.stock} • ${formatCurrency(line.unitPrice)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => controller.removeLine(line),
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _QuantityButton(
                  icon: Icons.remove_rounded,
                  onTap: () => controller.decreaseQuantity(line),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text('${line.quantity}', style: Theme.of(context).textTheme.titleMedium),
                ),
                _QuantityButton(
                  icon: Icons.add_rounded,
                  onTap: () => controller.increaseQuantity(line),
                ),
                const Spacer(),
                FilledButton.tonal(
                  onPressed: () => _showPriceDialog(context),
                  child: const Text('Modifier prix'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SummaryRow(
              label: 'Total ligne',
              value: formatCurrency(line.lineTotal),
              emphasize: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPriceDialog(BuildContext context) async {
    final priceController = TextEditingController(text: line.unitPrice.toStringAsFixed(0));

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier le prix'),
          content: TextField(
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Prix unitaire',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                final value = asDouble(priceController.text.replaceAll(',', '.'));
                if (value > 0) {
                  controller.updateUnitPrice(line, value);
                }
                Navigator.of(context).pop();
              },
              child: const Text('Appliquer'),
            ),
          ],
        );
      },
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyLarge;

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}
