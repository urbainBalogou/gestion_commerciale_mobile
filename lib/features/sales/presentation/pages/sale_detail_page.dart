import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/section_card.dart';
import '../../data/models/sales_models.dart';
import '../controllers/sale_detail_controller.dart';

class SaleDetailPage extends GetView<SaleDetailController> {
  const SaleDetailPage({super.key});

  static const _paymentModes = [
    'cash',
    'mobile money',
    'carte',
    'virement',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sale = controller.sale.value;

      if (controller.isLoading.value && sale == null) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      if (sale == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Detail de vente')),
          body: AsyncStateView(
            message: controller.errorMessage.value ?? 'Impossible de charger la vente.',
            icon: Icons.receipt_long_outlined,
            actionLabel: 'Recharger',
            onAction: () => controller.fetchSale(),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: Text(sale.numeroFacture),
        ),
        bottomNavigationBar: sale.reste <= 0
            ? null
            : SafeArea(
                minimum: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: FilledButton.icon(
                  onPressed: controller.isSubmittingPayment.value
                      ? null
                      : () => _showPaymentSheet(context, sale),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: controller.isSubmittingPayment.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Icon(Icons.payments_rounded),
                  label: const Text('Enregistrer un paiement'),
                ),
              ),
        body: RefreshIndicator(
          onRefresh: () => controller.fetchSale(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primarySoft],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale.clientLabel,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formatCurrency(sale.total),
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _DetailMiniCard(
                            label: 'Encaisse',
                            value: formatCurrency(sale.montantPaye),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailMiniCard(
                            label: 'Reste',
                            value: formatCurrency(sale.reste),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionCard(
                title: 'Synthese',
                child: Column(
                  children: [
                    _InfoRow(label: 'Statut', value: sale.statut),
                    _InfoRow(label: 'Mode paiement', value: sale.modePaiement),
                    _InfoRow(label: 'Remise', value: formatCurrency(sale.remise)),
                    _InfoRow(label: 'Date', value: formatShortDate(sale.createdAt)),
                    if (sale.notes != null && sale.notes!.trim().isNotEmpty)
                      _InfoRow(label: 'Notes', value: sale.notes!),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionCard(
                title: 'Lignes facture',
                child: Column(
                  children: sale.lignes
                      .map(
                        (line) => Padding(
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
                                Text(
                                  line.produit?.nom ?? 'Produit',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${line.quantite} x ${formatCurrency(line.prixUnitaire)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  formatCurrency(line.totalLigne),
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 18),
              SectionCard(
                title: 'Paiements',
                subtitle: 'Historique des reglements',
                child: Column(
                  children: sale.paiements.isEmpty
                      ? [
                          const Text('Aucun paiement enregistre pour le moment.'),
                        ]
                      : sale.paiements
                          .map(
                            (payment) => Padding(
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
                                          Text(
                                            payment.modePaiement,
                                            style: Theme.of(context).textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            formatShortDate(payment.datePaiement ?? payment.createdAt),
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      formatCurrency(payment.montant),
                                      style: Theme.of(context).textTheme.titleSmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Future<void> _showPaymentSheet(BuildContext context, SaleModel sale) async {
    final amountController = TextEditingController(text: sale.reste.toStringAsFixed(0));
    var paymentMode = _paymentModes.first;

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ajouter un paiement',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Montant',
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: paymentMode,
                      items: _paymentModes
                          .map(
                            (mode) => DropdownMenuItem<String>(
                              value: mode,
                              child: Text(mode),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => paymentMode = value);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Mode de paiement',
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final success = await controller.registerPayment(
                            CreatePaymentPayload(
                              montant: double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0,
                              modePaiement: paymentMode,
                              datePaiement: formatIsoDate(DateTime.now()),
                            ),
                          );

                          if (success && context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Confirmer'),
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

class _DetailMiniCard extends StatelessWidget {
  const _DetailMiniCard({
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
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.76),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
