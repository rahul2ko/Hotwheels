import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../global_widgets/svg_icon.dart';
import '../../camera/view/real_camera_screen.dart';
import '../../photo_preview/view/photo_preview_screen.dart';
import '../../manual_entry/view/manual_entry_screen.dart';

class AddCarScreen extends StatelessWidget {
  const AddCarScreen({super.key});

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      Get.to(() => PhotoPreviewScreen(imagePath: image.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Add Car"),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Framing Guidance Box
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: HwGarageColors.surface,
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(color: HwGarageColors.cardBorder),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: HwGarageColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: HwGarageColors.primary.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: SvgIconWidget(
                          assetPath: AppAssets.iconCamera,
                          size: 36,
                          color: HwGarageColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Add to your garage",
                      style: TextStyle(
                        color: HwGarageColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Take a clear photo of the Hot Wheels packaging card or loose car for automatic identification.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: HwGarageColors.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28.0),

              // Action Button 1: Take a Photo (Real Camera)
              SizedBox(
                height: 54.0,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.to(() => const RealCameraScreen());
                  },
                  icon: SvgIconWidget(
                    assetPath: AppAssets.iconCamera,
                    size: 20,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Take a Photo",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HwGarageColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14.0),

              // Action Button 2: Choose from Gallery
              SizedBox(
                height: 54.0,
                child: OutlinedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: SvgIconWidget(
                    assetPath: AppAssets.iconGallery,
                    size: 20,
                    color: HwGarageColors.textPrimary,
                  ),
                  label: const Text(
                    "Choose from Gallery",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: HwGarageColors.textPrimary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: HwGarageColors.surface,
                    side: const BorderSide(color: HwGarageColors.cardBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Action Button 3: Add Manually
              TextButton.icon(
                onPressed: () {
                  Get.to(() => const ManualEntryScreen());
                },
                icon: SvgIconWidget(
                  assetPath: AppAssets.iconEdit,
                  size: 18,
                  color: HwGarageColors.primary,
                ),
                label: const Text(
                  "Add Car Manually",
                  style: TextStyle(
                    color: HwGarageColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
            ],
          ),
        ),
      ),
    );
  }
}
