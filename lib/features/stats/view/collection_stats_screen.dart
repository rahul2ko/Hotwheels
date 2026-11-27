import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../garage/controller/garage_controller.dart';

class CollectionStatsScreen extends StatelessWidget {
  const CollectionStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GarageController>();

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Collection Stats"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(
                () => Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: HwGarageColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: HwGarageColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 100,
                              height: 100,
                              child: CircularProgressIndicator(
                                value: 0.78,
                                strokeWidth: 10,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  HwGarageColors.primary,
                                ),
                                backgroundColor: HwGarageColors.primary.withOpacity(0.15),
                              ),
                            ),
                            const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "78%",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  "Series",
                                  style: TextStyle(
                                    color: HwGarageColors.textSecondary,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatRow("${controller.totalCars}", "Total Cars"),
                            const SizedBox(height: 10),
                            _buildStatRow("14", "Series Completed"),
                            const SizedBox(height: 10),
                            _buildStatRow("${controller.duplicateCars}", "Duplicates"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "Cars by Year",
                style: TextStyle(
                  color: HwGarageColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 180,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: HwGarageColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: HwGarageColors.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildBarColumn("2021", 0.4),
                    _buildBarColumn("2022", 0.6),
                    _buildBarColumn("2023", 0.5),
                    _buildBarColumn("2024", 0.85),
                    _buildBarColumn("2025", 1.0),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "Category Distribution",
                style: TextStyle(
                  color: HwGarageColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: HwGarageColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: HwGarageColors.cardBorder),
                ),
                child: Column(
                  children: [
                    _buildCategoryProgress("Mainline", 0.60, "60%"),
                    const SizedBox(height: 16),
                    _buildCategoryProgress("Premium", 0.40, "40%"),
                    const SizedBox(height: 16),
                    _buildCategoryProgress("Treasure Hunt (TH)", 0.15, "15%"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String val, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          val,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: HwGarageColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildBarColumn(String year, double factor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 28,
          height: 100 * factor,
          decoration: BoxDecoration(
            color: HwGarageColors.primary,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          year,
          style: const TextStyle(color: HwGarageColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildCategoryProgress(String label, double val, String pct) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            Text(pct, style: const TextStyle(color: HwGarageColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: val,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: HwGarageColors.background,
          valueColor: const AlwaysStoppedAnimation<Color>(HwGarageColors.primary),
        ),
      ],
    );
  }
}
