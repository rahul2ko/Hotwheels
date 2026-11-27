import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../identification/view/identification_progress_screen.dart';

class PhotoPreviewScreen extends StatelessWidget {
  final String imagePath;

  const PhotoPreviewScreen({
    super.key,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFile = imagePath.startsWith('/') || imagePath.startsWith('file:');

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Preview"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: HwGarageColors.surface,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: HwGarageColors.cardBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: isFile
                      ? Image.file(
                          File(imagePath),
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          imagePath,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
              const SizedBox(height: 24.0),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52.0,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: HwGarageColors.surface,
                          side: const BorderSide(color: HwGarageColors.cardBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                        ),
                        child: const Text(
                          "Retake",
                          style: TextStyle(
                            color: HwGarageColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: SizedBox(
                      height: 52.0,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.to(() => IdentificationProgressScreen(
                                frontImagePath: imagePath,
                                backImagePath: imagePath,
                              ));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HwGarageColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                        ),
                        child: const Text(
                          "Continue",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
