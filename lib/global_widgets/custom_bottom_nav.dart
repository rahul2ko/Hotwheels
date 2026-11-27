import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_assets.dart';
import '../features/main_navigation/controller/navigation_controller.dart';
import 'svg_icon.dart';

class CustomBottomNav extends StatelessWidget {
  const CustomBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final navCtrl = Get.find<NavigationController>();

    return Container(
      decoration: const BoxDecoration(
        color: HwGarageColors.surface,
        border: Border(
          top: BorderSide(color: HwGarageColors.divider, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 64.0,
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // 1. Garage Tab
                _buildNavItem(
                  index: 0,
                  label: 'Garage',
                  iconPath: AppAssets.iconGarage,
                  currentIndex: navCtrl.currentIndex.value,
                  onTap: navCtrl.changePage,
                ),

                // 2. Add Car Tab (Center featured item)
                GestureDetector(
                  onTap: () => navCtrl.changePage(1),
                  child: Container(
                    width: 46.0,
                    height: 46.0,
                    decoration: BoxDecoration(
                      gradient: HwGarageColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: HwGarageColors.accentRed.withOpacity(0.4),
                          blurRadius: 10.0,
                          spreadRadius: 1.0,
                        ),
                      ],
                    ),
                    child: Center(
                      child: SvgIconWidget(
                        assetPath: AppAssets.iconAdd,
                        size: 24.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // 3. Profile Tab
                _buildNavItem(
                  index: 2,
                  label: 'Profile',
                  iconPath: AppAssets.iconProfile,
                  currentIndex: navCtrl.currentIndex.value,
                  onTap: navCtrl.changePage,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required String iconPath,
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) {
    final bool isSelected = currentIndex == index;
    final Color iconColor = isSelected
        ? HwGarageColors.primary
        : HwGarageColors.textSecondary;

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIconWidget(
              assetPath: iconPath,
              size: 22.0,
              color: iconColor,
            ),
            const SizedBox(height: 4.0),
            Text(
              label,
              style: TextStyle(
                color: iconColor,
                fontSize: 11.0,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
