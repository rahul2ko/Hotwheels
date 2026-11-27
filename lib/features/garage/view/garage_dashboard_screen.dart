import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../global_widgets/stat_card.dart';
import '../../../global_widgets/car_card.dart';
import '../../../global_widgets/svg_icon.dart';
import '../controller/garage_controller.dart';
import '../../search/view/search_screen.dart';
import 'empty_garage_screen.dart';

class GarageDashboardScreen extends StatelessWidget {
  const GarageDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GarageController>();

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      body: SafeArea(
        child: Obx(
          () {
            final cars = controller.filteredCars;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top Header Bar: App Name & Profile Avatar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) =>
                                      HwGarageColors.primaryGradient.createShader(bounds),
                                  child: const Text(
                                    "HW GARAGE",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22.0,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8.0),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6.0,
                                    vertical: 2.0,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: HwGarageColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(6.0),
                                  ),
                                  child: const Text(
                                    "VAULT",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.0,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2.0),
                            const Text(
                              "Die-cast Collection Dashboard",
                              style: TextStyle(
                                color: HwGarageColors.textSecondary,
                                fontSize: 12.0,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        // Profile Avatar
                        Container(
                          width: 42,
                          height: 42,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: HwGarageColors.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color: HwGarageColors.accentRed.withOpacity(0.3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const CircleAvatar(
                            backgroundColor: HwGarageColors.surface,
                            child: Icon(
                              Icons.person,
                              color: HwGarageColors.textPrimary,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Collection Stats Overview Cards
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        StatCardWidget(
                          icon: Icons.directions_car_rounded,
                          value: '${controller.totalCars}',
                          label: 'Total Cars',
                        ),
                        const SizedBox(width: 10.0),
                        StatCardWidget(
                          icon: Icons.star_rounded,
                          value: '${controller.uniqueCars}',
                          label: 'Unique',
                        ),
                        const SizedBox(width: 10.0),
                        StatCardWidget(
                          icon: Icons.copy_rounded,
                          value: '${controller.duplicateCars}',
                          label: 'Duplicates',
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 16.0),
                ),

                // Search Bar Container
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: GestureDetector(
                      onTap: () {
                        Get.to(() => const SearchScreen());
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 13.0,
                        ),
                        decoration: BoxDecoration(
                          color: HwGarageColors.surface,
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: HwGarageColors.cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            SvgIconWidget(
                              assetPath: AppAssets.iconSearch,
                              size: 18.0,
                              color: HwGarageColors.primary,
                            ),
                            const SizedBox(width: 12.0),
                            const Expanded(
                              child: Text(
                                "Search your collection...",
                                style: TextStyle(
                                  color: HwGarageColors.textSecondary,
                                  fontSize: 14.0,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6.0),
                              decoration: BoxDecoration(
                                color: HwGarageColors.cardBorder,
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: const Icon(
                                Icons.tune_rounded,
                                size: 16.0,
                                color: HwGarageColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 16.0),
                ),

                // Category Filter Pills
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: ['All', 'Mainline', 'Premium', 'TH'].map((cat) {
                        final bool isSelected =
                            controller.selectedCategory.value == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: GestureDetector(
                            onTap: () => controller.setCategory(cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 8.0,
                              ),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? HwGarageColors.primaryGradient
                                    : null,
                                color: isSelected ? null : HwGarageColors.surface,
                                borderRadius: BorderRadius.circular(20.0),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.transparent
                                      : HwGarageColors.cardBorder,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: HwGarageColors.accentRed
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : HwGarageColors.textSecondary,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontSize: 13.0,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 18.0),
                ),

                // Header Bar: Item Count & 3-Way Layout Switcher
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 2.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text(
                              "My Collection",
                              style: TextStyle(
                                color: HwGarageColors.textPrimary,
                                fontSize: 16.0,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                                vertical: 2.0,
                              ),
                              decoration: BoxDecoration(
                                color: HwGarageColors.surface,
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(color: HwGarageColors.cardBorder),
                              ),
                              child: Text(
                                "${cars.length}",
                                style: const TextStyle(
                                  color: HwGarageColors.primary,
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        // 3-Way Segmented View Mode Control (List / 2-Grid / 20x20 Dense Grid)
                        Container(
                          padding: const EdgeInsets.all(3.0),
                          decoration: BoxDecoration(
                            color: HwGarageColors.surface,
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(color: HwGarageColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              _buildViewModeOption(
                                icon: Icons.view_list_rounded,
                                mode: ViewMode.listView,
                                currentMode: controller.viewMode.value,
                                onTap: () => controller.setViewMode(ViewMode.listView),
                              ),
                              _buildViewModeOption(
                                icon: Icons.grid_view_rounded,
                                mode: ViewMode.grid2,
                                currentMode: controller.viewMode.value,
                                onTap: () => controller.setViewMode(ViewMode.grid2),
                              ),
                              _buildViewModeOption(
                                icon: Icons.grid_on_rounded,
                                mode: ViewMode.denseGrid,
                                currentMode: controller.viewMode.value,
                                onTap: () => controller.setViewMode(ViewMode.denseGrid),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 14.0),
                ),

                // Main Collection Grid/List View Modes
                if (cars.isEmpty)
                  const SliverFillRemaining(
                    child: EmptyGarageScreen(isEmbedded: true),
                  )
                else if (controller.viewMode.value == ViewMode.listView)
                  // 1. List View Mode
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: CarCardWidget(
                              car: cars[index],
                              viewMode: ViewMode.listView,
                            ),
                          );
                        },
                        childCount: cars.length,
                      ),
                    ),
                  )
                else if (controller.viewMode.value == ViewMode.denseGrid)
                  // 2. 20x20 Dense Grid Mode (4-Column Micro Gallery, Full Image with Overlay Title)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8.0,
                        crossAxisSpacing: 8.0,
                        childAspectRatio: 0.88,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return CarCardWidget(
                            car: cars[index],
                            viewMode: ViewMode.denseGrid,
                          );
                        },
                        childCount: cars.length,
                      ),
                    ),
                  )
                else
                  // 3. Default: 2-Column Grid Mode
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14.0,
                        crossAxisSpacing: 14.0,
                        childAspectRatio: 0.76,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return CarCardWidget(
                            car: cars[index],
                            viewMode: ViewMode.grid2,
                          );
                        },
                        childCount: cars.length,
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 28.0),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildViewModeOption({
    required IconData icon,
    required ViewMode mode,
    required ViewMode currentMode,
    required VoidCallback onTap,
  }) {
    final bool isSelected = currentMode == mode;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(6.0),
        decoration: BoxDecoration(
          gradient: isSelected ? HwGarageColors.primaryGradient : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(7.0),
        ),
        child: Icon(
          icon,
          size: 18.0,
          color: isSelected ? Colors.white : HwGarageColors.textSecondary,
        ),
      ),
    );
  }
}
