import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../main_navigation/controller/navigation_controller.dart';
import '../../main_navigation/view/main_navigation_screen.dart';

class EmptyGarageScreen extends StatelessWidget {
  final bool isEmbedded;

  const EmptyGarageScreen({
    super.key,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppAssets.emptyGarage,
              width: 220.0,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.garage_outlined,
                size: 80,
                color: HwGarageColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28.0),
            const Text(
              "Your garage is empty!",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HwGarageColors.textPrimary,
                fontSize: 22.0,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10.0),
            const Text(
              "Start building your ultimate Hot Wheels collection by adding your first car.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HwGarageColors.textSecondary,
                fontSize: 14.0,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32.0),
            Container(
              width: double.infinity,
              height: 52.0,
              decoration: BoxDecoration(
                gradient: HwGarageColors.primaryGradient,
                borderRadius: BorderRadius.circular(14.0),
                boxShadow: [
                  BoxShadow(
                    color: HwGarageColors.accentRed.withOpacity(0.35),
                    blurRadius: 12.0,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  if (Get.isRegistered<NavigationController>()) {
                    Get.find<NavigationController>().changePage(1);
                  } else {
                    Get.offAll(() => const MainNavigationScreen(initialIndex: 1));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                ),
                child: const Text(
                  "Add Your First Car",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (isEmbedded) return content;

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Empty Garage"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(child: content),
    );
  }
}
