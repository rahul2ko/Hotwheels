import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../global_widgets/svg_icon.dart';
import '../../identification/view/identification_progress_screen.dart';

class RealCameraScreen extends StatefulWidget {
  const RealCameraScreen({super.key});

  @override
  State<RealCameraScreen> createState() => _RealCameraScreenState();
}

class _RealCameraScreenState extends State<RealCameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isInitialized = false;
  bool _isPermissionDenied = false;
  bool _isCapturing = false;
  FlashMode _currentFlashMode = FlashMode.off;

  String? _frontImagePath;
  String? _backImagePath;
  int _currentStep = 1; // Step 1: Front, Step 2: Back

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _isPermissionDenied = true;
        });
        return;
      }

      await _onCameraSelected(_cameras[_selectedCameraIndex]);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPermissionDenied = true;
        });
      }
    }
  }

  Future<void> _onCameraSelected(CameraDescription cameraDescription) async {
    if (_controller != null) {
      await _controller!.dispose();
    }

    final CameraController cameraController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
    );

    _controller = cameraController;

    try {
      await cameraController.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isPermissionDenied = false;
        });
      }
    } on CameraException catch (_) {
      if (mounted) {
        setState(() {
          _isPermissionDenied = true;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _onCameraSelected(cameraController.description);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    FlashMode newMode;
    switch (_currentFlashMode) {
      case FlashMode.off:
        newMode = FlashMode.torch;
        break;
      case FlashMode.torch:
        newMode = FlashMode.auto;
        break;
      default:
        newMode = FlashMode.off;
        break;
    }

    try {
      await _controller!.setFlashMode(newMode);
      setState(() {
        _currentFlashMode = newMode;
      });
    } catch (_) {}
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _onCameraSelected(_cameras[_selectedCameraIndex]);
  }

  Future<String> _saveCapturedImage(XFile image) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'hw_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = p.join(appDir.path, fileName);
      await File(image.path).copy(savedPath);
      return savedPath;
    } catch (_) {
      return image.path;
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isCapturing) {
      return;
    }

    try {
      setState(() {
        _isCapturing = true;
      });

      final XFile image = await _controller!.takePicture();
      final String savedPath = await _saveCapturedImage(image);

      if (_currentStep == 1) {
        setState(() {
          _frontImagePath = savedPath;
          _currentStep = 2;
          _isCapturing = false;
        });

        Get.snackbar(
          'Front Photo Captured ✓',
          'Now capture the BACK of the card/packaging (toy number & details)',
          snackPosition: SnackPosition.TOP,
          backgroundColor: HwGarageColors.surface,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.check_circle_rounded, color: HwGarageColors.badgeGreen),
        );
      } else {
        setState(() {
          _backImagePath = savedPath;
          _isCapturing = false;
        });

        // Both photos captured -> Navigate to auto detection progress screen
        Get.off(() => IdentificationProgressScreen(
              frontImagePath: _frontImagePath!,
              backImagePath: _backImagePath!,
            ));
      }
    } catch (e) {
      Get.snackbar(
        'Camera Error',
        'Failed to capture photo: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: HwGarageColors.surface,
        colorText: Colors.white,
      );
      setState(() {
        _isCapturing = false;
      });
    }
  }

  Future<void> _openGallery() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final String savedPath = await _saveCapturedImage(image);
      if (_currentStep == 1) {
        setState(() {
          _frontImagePath = savedPath;
          _currentStep = 2;
        });
        Get.snackbar(
          'Front Photo Selected ✓',
          'Now select or capture the BACK of the card',
          snackPosition: SnackPosition.TOP,
          backgroundColor: HwGarageColors.surface,
          colorText: Colors.white,
        );
      } else {
        setState(() {
          _backImagePath = savedPath;
        });
        Get.off(() => IdentificationProgressScreen(
              frontImagePath: _frontImagePath!,
              backImagePath: _backImagePath!,
            ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _isPermissionDenied || !_isInitialized
            ? _buildFallbackOrErrorView()
            : Stack(
                fit: StackFit.expand,
                children: [
                  CameraPreview(_controller!),
                  _buildFramingOverlay(),
                  // Top Action Bar & Step Progress Header
                  Positioned(
                    top: 16,
                    left: 20,
                    right: 20,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Get.back(),
                              icon: const Icon(Icons.close, color: Colors.white, size: 28),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: HwGarageColors.primary),
                              ),
                              child: Text(
                                _currentStep == 1 ? "STEP 1/2: FRONT PHOTO" : "STEP 2/2: BACK PHOTO",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _toggleFlash,
                              icon: Icon(
                                _currentFlashMode == FlashMode.torch
                                    ? Icons.flash_on
                                    : _currentFlashMode == FlashMode.auto
                                        ? Icons.flash_auto
                                        : Icons.flash_off,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Bottom Capture Button & Controls
                  Positioned(
                    bottom: 30,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: _openGallery,
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: HwGarageColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: HwGarageColors.cardBorder, width: 1.5),
                              ),
                              child: Center(
                                child: SvgIconWidget(
                                  assetPath: AppAssets.iconGallery,
                                  size: 22,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _takePicture,
                            child: Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: HwGarageColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: _isCapturing
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : null,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _switchCamera,
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: HwGarageColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: HwGarageColors.cardBorder, width: 1.5),
                              ),
                              child: const Center(
                                child: Icon(Icons.flip_camera_ios, color: Colors.white, size: 22),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFramingOverlay() {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.82,
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: HwGarageColors.primary, width: 2.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _currentStep == 1
                    ? "📷 Align FRONT of Hot Wheels card or car"
                    : "🔄 Flip & align BACK of card (toy # & barcode)",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackOrErrorView() {
    return Container(
      color: HwGarageColors.background,
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt_outlined, size: 64, color: HwGarageColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            _currentStep == 1 ? "Capture Front Photo" : "Capture Back Photo",
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            _currentStep == 1
                ? "Select Front photo of Hot Wheels card from gallery"
                : "Select Back photo of Hot Wheels card from gallery",
            textAlign: TextAlign.center,
            style: const TextStyle(color: HwGarageColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openGallery,
            icon: const Icon(Icons.photo_library),
            label: Text(_currentStep == 1 ? "Select Front Photo" : "Select Back Photo"),
            style: ElevatedButton.styleFrom(
              backgroundColor: HwGarageColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              Get.off(() => const IdentificationProgressScreen(
                    frontImagePath: AppAssets.car01,
                    backImagePath: AppAssets.car02,
                  ));
            },
            child: const Text(
              "Use Sample Front & Back Photos",
              style: TextStyle(color: HwGarageColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
