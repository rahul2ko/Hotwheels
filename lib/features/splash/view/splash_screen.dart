import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../controller/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SplashController());

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      body: Obx(
        () {
          if (controller.isInitialized.value) {
            return SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.videoController.value.size.width,
                  height: controller.videoController.value.size.height,
                  child: VideoPlayer(controller.videoController),
                ),
              ),
            );
          }

          if (controller.hasError.value) {
            return _buildFallbackSplash();
          }

          // Minimal dark loading state during video initialization
          return Container(
            color: HwGarageColors.background,
          );
        },
      ),
    );
  }

  Widget _buildFallbackSplash() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          AppAssets.loginBackground,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: HwGarageColors.background,
          ),
        ),
        Container(
          color: HwGarageColors.background.withOpacity(0.6),
        ),
      ],
    );
  }
}
