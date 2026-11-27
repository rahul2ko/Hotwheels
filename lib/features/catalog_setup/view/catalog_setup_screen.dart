import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_pages.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../global_widgets/svg_icon.dart';

class CatalogSetupScreen extends StatefulWidget {
  final bool isManualUpdate;

  const CatalogSetupScreen({
    super.key,
    this.isManualUpdate = false,
  });

  @override
  State<CatalogSetupScreen> createState() => _CatalogSetupScreenState();
}

class _CatalogSetupScreenState extends State<CatalogSetupScreen> {
  final CatalogRepository _repository = CatalogRepository();

  double _progress = 0.0;
  String _statusText = 'Initializing local Hot Wheels database...';
  String _countText = '0 records';
  bool _isDownloading = false;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _startCatalogImport();
  }

  Future<void> _startCatalogImport() async {
    setState(() {
      _isDownloading = true;
      _hasError = false;
      _progress = 0.0;
      _statusText = 'Connecting to Hot Wheels Catalog Repository...';
    });

    try {
      final totalImported = await _repository.downloadAndImportCatalog(
        onProgress: (imported, total, status) {
          if (mounted) {
            setState(() {
              _statusText = status;
              if (total > 0) {
                _progress = imported / total;
                _countText = '$imported / $total records';
              } else {
                _progress = 0.05;
                _countText = '$imported records';
              }
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _statusText = 'Catalog setup complete! ($totalImported cars loaded)';
          _progress = 1.0;
          _isDownloading = false;
        });

        await Future.delayed(const Duration(milliseconds: 900));

        if (widget.isManualUpdate) {
          Get.back();
          Get.snackbar(
            'Catalog Updated',
            'Master catalog updated with $totalImported records!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: HwGarageColors.surface,
            colorText: Colors.white,
          );
        } else {
          Get.offAllNamed(Routes.auth);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _hasError = true;
          _errorMessage =
              'Could not download catalog. Please check your internet connection and try again.\n\nError: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _skipToOfflineMode() async {
    final hasCatalog = await _repository.hasLocalCatalog();
    if (hasCatalog) {
      Get.offAllNamed(Routes.auth);
    } else {
      Get.snackbar(
        'Catalog Missing',
        'No offline catalog available yet. Please connect to internet to complete initial setup.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: HwGarageColors.accentRed,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HwGarageColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Hot Wheels Logo / Header Icon
              Container(
                width: 90,
                height: 90,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: HwGarageColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: HwGarageColors.accentRed.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const SvgIconWidget(
                  assetPath: AppAssets.iconGarage,
                  size: 48,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 28),

              ShaderMask(
                shaderCallback: (bounds) =>
                    HwGarageColors.primaryGradient.createShader(bounds),
                child: const Text(
                  "HOT WHEELS VAULT",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Setting up local master catalog (1968 - 2026)",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HwGarageColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const Spacer(),

              if (_isDownloading) ...[
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _progress > 0 ? _progress : null,
                    minHeight: 10,
                    backgroundColor: HwGarageColors.surface,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      HwGarageColors.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  _statusText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: HwGarageColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  _countText,
                  style: const TextStyle(
                    color: HwGarageColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],

              if (_hasError) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: HwGarageColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: HwGarageColors.accentRed),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        color: HwGarageColors.accentRed,
                        size: 36,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Catalog Setup Offline",
                        style: TextStyle(
                          color: HwGarageColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: HwGarageColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: HwGarageColors.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ElevatedButton(
                      onPressed: _startCatalogImport,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: const Text(
                        "Retry Download",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: _skipToOfflineMode,
                  child: const Text(
                    "Continue Offline with Cached Data",
                    style: TextStyle(
                      color: HwGarageColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
