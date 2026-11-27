import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/car_model.dart';
import '../../garage/controller/garage_controller.dart';
import '../../manual_entry/view/manual_entry_screen.dart';

class CarDetailsScreen extends StatelessWidget {
  final CarModel car;

  const CarDetailsScreen({
    super.key,
    required this.car,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFile = car.imagePath.startsWith('/') || car.imagePath.startsWith('file:');
    final garageCtrl = Get.find<GarageController>();

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Car Details"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              Get.snackbar(
                'Share',
                'Car details link copied!',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: HwGarageColors.surface,
                colorText: Colors.white,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 240,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: isFile
                                  ? Image.file(File(car.imagePath), fit: BoxFit.contain)
                                  : Image.asset(car.imagePath, fit: BoxFit.contain),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: HwGarageColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                car.series,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      car.name,
                      style: const TextStyle(
                        color: HwGarageColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${car.series} • ${car.year} • ${car.seriesNumber}",
                      style: const TextStyle(
                        color: HwGarageColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "My Collection Status",
                            style: TextStyle(
                              color: HwGarageColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Quantity Owned",
                                style: TextStyle(color: HwGarageColors.textSecondary),
                              ),
                              Obx(
                                () {
                                  final currentCar = garageCtrl.cars.firstWhere(
                                    (c) => c.id == car.id,
                                    orElse: () => car,
                                  );
                                  return Row(
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          garageCtrl.updateCarQuantity(car.id, -1);
                                        },
                                        icon: const Icon(Icons.remove_circle_outline, color: HwGarageColors.primary),
                                      ),
                                      Text(
                                        "${currentCar.quantity}",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          garageCtrl.updateCarQuantity(car.id, 1);
                                        },
                                        icon: const Icon(Icons.add_circle_outline, color: HwGarageColors.primary),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                          const Divider(color: HwGarageColors.divider),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Condition", style: TextStyle(color: HwGarageColors.textSecondary)),
                              Text(
                                car.condition,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Packaging", style: TextStyle(color: HwGarageColors.textSecondary)),
                              Text(
                                car.packaging,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Diecast Specifications",
                            style: TextStyle(
                              color: HwGarageColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow("Manufacturer", car.manufacturer),
                          const Divider(color: HwGarageColors.divider),
                          _buildDetailRow("Casting", car.casting),
                          const Divider(color: HwGarageColors.divider),
                          _buildDetailRow("Color", car.color),
                          const Divider(color: HwGarageColors.divider),
                          _buildDetailRow("Category", car.category),
                          const Divider(color: HwGarageColors.divider),
                          _buildDetailRow("Collector #", car.collectorNumber),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Get.to(() => ManualEntryScreen(initialCar: car));
                        },
                        icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                        label: const Text(
                          "Edit",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: HwGarageColors.surface,
                          side: const BorderSide(color: HwGarageColors.cardBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _showDeleteConfirmation(context);
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.white, size: 18),
                        label: const Text(
                          "Delete",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HwGarageColors.accentRed,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: HwGarageColors.surface,
        title: const Text("Delete Car?", style: TextStyle(color: Colors.white)),
        content: Text(
          "Are you sure you want to remove ${car.name} from your garage?",
          style: const TextStyle(color: HwGarageColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: HwGarageColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Get.find<GarageController>().deleteCar(car.id);
              Get.back(); // close dialog
              Get.back(); // return to garage
            },
            child: const Text("Delete", style: TextStyle(color: HwGarageColors.accentRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: HwGarageColors.textSecondary, fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
