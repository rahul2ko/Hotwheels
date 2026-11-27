import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_pages.dart';
import '../../../global_widgets/svg_icon.dart';
import '../../garage/controller/garage_controller.dart';
import '../../stats/view/collection_stats_screen.dart';
import '../../wishlist/view/wishlist_screen.dart';
import '../../achievements/view/achievements_screen.dart';
import '../../settings/view/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GarageController>();

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Profile"),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: SvgIconWidget(
              assetPath: AppAssets.iconSettings,
              size: 20,
              color: HwGarageColors.textPrimary,
            ),
            onPressed: () {
              Get.to(() => const SettingsScreen());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: HwGarageColors.primary, width: 2.5),
                      ),
                      child: const CircleAvatar(
                        backgroundColor: HwGarageColors.surface,
                        child: Icon(Icons.person, size: 48, color: HwGarageColors.textPrimary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Rahul Reddy",
                      style: TextStyle(
                        color: HwGarageColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      "rahul@gmail.com",
                      style: TextStyle(
                        color: HwGarageColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: BoxDecoration(
                    color: HwGarageColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: HwGarageColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryItem("${controller.totalCars}", "Cars"),
                      Container(width: 1, height: 30, color: HwGarageColors.divider),
                      _buildSummaryItem("${controller.uniqueCars}", "Unique"),
                      Container(width: 1, height: 30, color: HwGarageColors.divider),
                      _buildSummaryItem("14", "Series"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildMenuSection([
                _buildMenuItem(
                  icon: AppAssets.iconStats,
                  title: "Collection Statistics",
                  onTap: () => Get.to(() => const CollectionStatsScreen()),
                ),
                _buildMenuItem(
                  icon: AppAssets.iconHeart,
                  title: "Wishlist",
                  onTap: () => Get.to(() => const WishlistScreen()),
                ),
                _buildMenuItem(
                  icon: AppAssets.iconAdd,
                  title: "Achievements & Badges",
                  onTap: () => Get.to(() => const AchievementsScreen()),
                ),
              ]),
              const SizedBox(height: 16),
              _buildMenuSection([
                _buildMenuItem(
                  icon: AppAssets.iconSettings,
                  title: "Account & Preferences",
                  onTap: () => Get.to(() => const SettingsScreen()),
                ),
                _buildMenuItem(
                  icon: AppAssets.iconProfile,
                  title: "Privacy Policy",
                  onTap: () {},
                ),
                _buildMenuItem(
                  icon: AppAssets.iconGarage,
                  title: "Help & Support",
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton.icon(
                  onPressed: () {
                    Get.offAllNamed(Routes.auth);
                  },
                  icon: const Icon(Icons.logout, color: HwGarageColors.accentRed, size: 20),
                  label: const Text(
                    "Sign Out",
                    style: TextStyle(
                      color: HwGarageColors.accentRed,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: HwGarageColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection(List<Widget> children) {
    return Material(
      color: HwGarageColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: HwGarageColors.cardBorder),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: SvgIconWidget(
        assetPath: icon,
        size: 20,
        color: HwGarageColors.primary,
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: HwGarageColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: HwGarageColors.textSecondary,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}
