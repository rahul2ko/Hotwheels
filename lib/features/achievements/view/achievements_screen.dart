import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../global_widgets/svg_icon.dart';
import '../../garage/controller/garage_controller.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GarageController>();

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Collector Achievements"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Obx(
          () {
            final achievements = controller.achievements;
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: achievements.length,
              itemBuilder: (context, index) {
                final ach = achievements[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: HwGarageColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ach.isUnlocked
                          ? HwGarageColors.primary.withOpacity(0.4)
                          : HwGarageColors.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: ach.isUnlocked
                              ? HwGarageColors.primary.withOpacity(0.15)
                              : HwGarageColors.background,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: SvgIconWidget(
                            assetPath: ach.icon,
                            size: 24,
                            color: ach.isUnlocked
                                ? HwGarageColors.primary
                                : HwGarageColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  ach.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (ach.isUnlocked)
                                  const Icon(
                                    Icons.verified,
                                    color: HwGarageColors.primary,
                                    size: 18,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              ach.description,
                              style: const TextStyle(
                                color: HwGarageColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: ach.progress / ach.totalRequired,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                              backgroundColor: HwGarageColors.background,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                ach.isUnlocked ? HwGarageColors.primary : HwGarageColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
