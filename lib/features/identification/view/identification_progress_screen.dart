import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/catalog_model.dart';
import '../../../data/services/local_ocr_scanner_service.dart';
import 'identification_results_screen.dart';

class IdentificationProgressScreen extends StatefulWidget {
  final String frontImagePath;
  final String backImagePath;

  const IdentificationProgressScreen({
    super.key,
    required this.frontImagePath,
    required this.backImagePath,
  });

  @override
  State<IdentificationProgressScreen> createState() => _IdentificationProgressScreenState();
}

class _IdentificationProgressScreenState extends State<IdentificationProgressScreen> {
  int _currentStep = 0;
  bool _hasNavigated = false;
  final LocalOcrScannerService _ocrScannerService = LocalOcrScannerService();

  @override
  void initState() {
    super.initState();
    _startAutoDetection();
  }

  Future<void> _startAutoDetection() async {
    // Visual step animations
    Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _currentStep = 1);
    });
    Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _currentStep = 2);
    });

    // Hard fallback timer at 2.5 seconds to guarantee transition
    Timer(const Duration(milliseconds: 2500), () {
      _navigateToResults([]);
    });

    try {
      // Execute fast on-device OCR + SQLite query
      final List<CatalogModel> matches =
          await _ocrScannerService.scanAndMatchHotWheelsCandidates(
        frontImagePath: widget.frontImagePath,
        backImagePath: widget.backImagePath,
      );

      _navigateToResults(matches);
    } catch (_) {
      _navigateToResults([]);
    }
  }

  void _navigateToResults(List<CatalogModel> candidateMatches) {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final matchedCar = candidateMatches.isNotEmpty ? candidateMatches.first : null;

    Get.off(() => IdentificationResultsScreen(
          frontImagePath: widget.frontImagePath,
          backImagePath: widget.backImagePath,
          matchedCatalogCar: matchedCar,
          candidateMatches: candidateMatches,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HwGarageColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: CircularProgressIndicator(
                        strokeWidth: 4.5,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          HwGarageColors.primary,
                        ),
                        backgroundColor: HwGarageColors.primary.withOpacity(0.15),
                      ),
                    ),
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.document_scanner_rounded,
                          size: 46,
                          color: HwGarageColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36.0),
                const Text(
                  "Scanning Hot Wheels Photos...",
                  style: TextStyle(
                    color: HwGarageColors.textPrimary,
                    fontSize: 22.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8.0),
                const Text(
                  "On-Device OCR & Local SQLite Matching",
                  style: TextStyle(
                    color: HwGarageColors.textSecondary,
                    fontSize: 13.0,
                  ),
                ),
                const SizedBox(height: 32.0),
                _buildProgressStep("Analyzing Front Card Photo", _currentStep >= 0),
                const SizedBox(height: 12.0),
                _buildProgressStep("Scanning Back Toy # & Barcode Text", _currentStep >= 1),
                const SizedBox(height: 12.0),
                _buildProgressStep("Matching with 100,000+ Local Catalog", _currentStep >= 2),
                const SizedBox(height: 32.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressStep(String label, bool isDone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDone
            ? HwGarageColors.primary.withOpacity(0.1)
            : HwGarageColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDone
              ? HwGarageColors.primary.withOpacity(0.4)
              : HwGarageColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isDone ? HwGarageColors.primary : HwGarageColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: isDone
                  ? HwGarageColors.textPrimary
                  : HwGarageColors.textSecondary,
              fontSize: 14,
              fontWeight: isDone ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
