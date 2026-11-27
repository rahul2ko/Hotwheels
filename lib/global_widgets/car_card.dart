import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/constants/app_colors.dart';
import '../data/models/car_model.dart';
import '../features/car_details/view/car_details_screen.dart';
import '../features/garage/controller/garage_controller.dart';

class CarImageWidget extends StatelessWidget {
  final String imagePath;
  final double iconSize;

  const CarImageWidget({
    super.key,
    required this.imagePath,
    this.iconSize = 36.0,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: HwGarageColors.primary,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.directions_car_rounded,
          size: iconSize,
          color: HwGarageColors.textSecondary,
        ),
      );
    } else if (imagePath.startsWith('/') || imagePath.startsWith('file:')) {
      return Image.file(
        File(imagePath),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.directions_car_rounded,
          size: iconSize,
          color: HwGarageColors.textSecondary,
        ),
      );
    } else {
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.directions_car_rounded,
          size: iconSize,
          color: HwGarageColors.textSecondary,
        ),
      );
    }
  }
}

class CarCardWidget extends StatelessWidget {
  final CarModel car;
  final ViewMode viewMode;

  const CarCardWidget({
    super.key,
    required this.car,
    this.viewMode = ViewMode.grid2,
  });

  @override
  Widget build(BuildContext context) {
    switch (viewMode) {
      case ViewMode.listView:
        return _buildListTileCard(context);
      case ViewMode.denseGrid:
        return _buildDenseGridCard(context);
      case ViewMode.grid2:
      default:
        return _build2GridCard(context);
    }
  }

  // 1. List View Card (1 per row)
  Widget _buildListTileCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => CarDetailsScreen(car: car)),
      child: Container(
        height: 90.0,
        decoration: BoxDecoration(
          color: HwGarageColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: car.category == 'TH'
                ? HwGarageColors.accentRed.withOpacity(0.5)
                : HwGarageColors.cardBorder,
            width: car.category == 'TH' ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            // Left Image Showcase Box
            Container(
              width: 90.0,
              height: 90.0,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.9,
                  colors: [
                    Color(0xFF222834),
                    Color(0xFF101318),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CarImageWidget(
                        imagePath: car.imagePath,
                        iconSize: 32,
                      ),
                    ),
                  ),
                  if (car.quantity > 1)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: HwGarageColors.primaryGradient,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          'x${car.quantity}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Right Info Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            car.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: HwGarageColors.textPrimary,
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (car.category == 'TH' || car.category == 'Premium') ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: car.category == 'TH'
                                  ? HwGarageColors.accentRed
                                  : const Color(0xFF3B82F6),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              car.category == 'TH' ? 'TH' : 'Premium',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3.0),
                    Text(
                      car.series,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HwGarageColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        Text(
                          '${car.year} • ${car.seriesNumber}',
                          style: const TextStyle(
                            color: HwGarageColors.primary,
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: HwGarageColors.cardBorder,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            car.condition,
                            style: const TextStyle(
                              color: HwGarageColors.textSecondary,
                              fontSize: 9.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 10.0),
              child: Icon(
                Icons.chevron_right_rounded,
                color: HwGarageColors.textSecondary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. Default 2-Grid Card
  Widget _build2GridCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(() => CarDetailsScreen(car: car));
      },
      child: Container(
        decoration: BoxDecoration(
          color: HwGarageColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: car.category == 'TH'
                ? HwGarageColors.accentRed.withOpacity(0.5)
                : HwGarageColors.cardBorder,
            width: car.category == 'TH' ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Showcase Stage Area
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 0.9,
                          colors: [
                            Color(0xFF222834),
                            Color(0xFF101318),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(12.0),
                      child: CarImageWidget(
                        imagePath: car.imagePath,
                        iconSize: 44,
                      ),
                    ),
                  ),

                  // Top Left: Category Badge (TH / Premium)
                  if (car.category == 'TH' || car.category == 'Premium')
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: car.category == 'TH'
                              ? HwGarageColors.accentRed
                              : const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Text(
                          car.category == 'TH' ? '🔥 TH' : '⭐ Premium',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),

                  // Top Right: Quantity Indicator Badge
                  if (car.quantity > 1)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: HwGarageColors.primaryGradient,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: HwGarageColors.accentRed.withOpacity(0.4),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Text(
                          'x${car.quantity}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Car Info Details
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: HwGarageColors.textPrimary,
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          car.series,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: HwGarageColors.textSecondary,
                            fontSize: 11.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        '${car.year}',
                        style: const TextStyle(
                          color: HwGarageColors.primary,
                          fontSize: 11.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Dense 20x20 Micro Grid Card (Full Image Tile with Name Overlay)
  Widget _buildDenseGridCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(() => CarDetailsScreen(car: car));
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF141820),
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(
            color: car.category == 'TH'
                ? HwGarageColors.accentRed.withOpacity(0.7)
                : HwGarageColors.cardBorder,
            width: car.category == 'TH' ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // 1. Full Image Showcase Area
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.95,
                    colors: [
                      Color(0xFF222834),
                      Color(0xFF0F1217),
                    ],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(4.0, 4.0, 4.0, 16.0),
                child: CarImageWidget(
                  imagePath: car.imagePath,
                  iconSize: 26,
                ),
              ),
            ),

            // 2. Bottom Gradient Overlay for High Contrast Text
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 28,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                      Colors.black.withOpacity(0.95),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 3. Car Name Text Overlay at Bottom
            Positioned(
              left: 3,
              right: 3,
              bottom: 3,
              child: Text(
                car.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.0,
                  fontWeight: FontWeight.w800,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
            ),

            // 4. Top-Right Quantity Badge
            if (car.quantity > 1)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                  decoration: BoxDecoration(
                    gradient: HwGarageColors.primaryGradient,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Text(
                    'x${car.quantity}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8.0,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),

            // 5. Top-Left Category Badge (TH / Premium)
            if (car.category == 'TH' || car.category == 'Premium')
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: car.category == 'TH'
                        ? HwGarageColors.accentRed
                        : const Color(0xFF3B82F6),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Text(
                    car.category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 7.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
