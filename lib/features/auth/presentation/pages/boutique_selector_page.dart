import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_card.dart';
import '../controllers/boutique_selector_controller.dart';

class BoutiqueSelectorPage extends GetView<BoutiqueSelectorController> {
  const BoutiqueSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Choisir une boutique'),
      ),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SectionCard(
                title: 'Boutiques affectées',
                subtitle: 'Sélectionnez la boutique dont vous voulez consulter les ventes et statistiques.',
                child: Column(
                  children: controller.boutiques
                      .map(
                        (boutique) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: controller.isSubmitting.value
                                ? null
                                : () => controller.selectBoutique(boutique),
                            child: Ink(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: controller.currentBoutique?.id == boutique.id
                                    ? AppColors.surfaceTint
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: controller.currentBoutique?.id == boutique.id
                                      ? AppColors.accent
                                      : AppColors.line,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      Icons.storefront_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          boutique.nom,
                                          style: Theme.of(context).textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          boutique.role?.nom ?? 'Utilisateur mobile',
                                          style: Theme.of(context).textTheme.bodyMedium,
                                        ),
                                        if ((boutique.adresse ?? '').isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            boutique.adresse!,
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (controller.currentBoutique?.id == boutique.id)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.success,
                                    )
                                  else
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.inkSoft,
                                    ),
                                ],
                              ),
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
      ),
    );
  }
}
