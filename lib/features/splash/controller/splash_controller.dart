import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_pages.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../catalog_setup/view/catalog_setup_screen.dart';

class SplashController extends GetxController with WidgetsBindingObserver {
  late VideoPlayerController videoController;
  final RxBool isInitialized = false.obs;
  final RxBool hasError = false.obs;
  final RxBool isTransitioning = false.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      videoController = VideoPlayerController.asset(AppAssets.splashVideo);
      await videoController.initialize();
      await videoController.setVolume(0.0); // Muted audio
      videoController.setLooping(false);

      videoController.addListener(_checkVideoProgress);

      isInitialized.value = true;
      await videoController.play();
    } catch (e) {
      hasError.value = true;
      _navigateToAuthWithFallback();
    }
  }

  void _checkVideoProgress() {
    if (!videoController.value.isInitialized) return;

    final position = videoController.value.position;
    final duration = videoController.value.duration;

    // Trigger transition as the video reaches end
    if (duration > Duration.zero && position >= (duration - const Duration(milliseconds: 150)) && !isTransitioning.value) {
      isTransitioning.value = true;
      _navigateToAuth();
    }
  }

  Future<void> _navigateToAuth() async {
    videoController.pause();
    final hasCatalog = await CatalogRepository().hasLocalCatalog();
    if (hasCatalog) {
      Get.offNamed(Routes.auth);
    } else {
      Get.off(() => const CatalogSetupScreen());
    }
  }

  void _navigateToAuthWithFallback() async {
    Future.delayed(const Duration(milliseconds: 1200), () async {
      if (!isTransitioning.value) {
        isTransitioning.value = true;
        final hasCatalog = await CatalogRepository().hasLocalCatalog();
        if (hasCatalog) {
          Get.offNamed(Routes.auth);
        } else {
          Get.off(() => const CatalogSetupScreen());
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!isInitialized.value) return;

    if (state == AppLifecycleState.paused) {
      videoController.pause();
    } else if (state == AppLifecycleState.resumed && !isTransitioning.value) {
      videoController.play();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    if (isInitialized.value) {
      videoController.removeListener(_checkVideoProgress);
      videoController.dispose();
    }
    super.onClose();
  }
}
