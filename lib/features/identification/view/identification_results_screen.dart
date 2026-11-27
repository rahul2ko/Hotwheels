import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/car_model.dart';
import '../../../data/models/catalog_model.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../garage/controller/garage_controller.dart';
import '../../main_navigation/view/main_navigation_screen.dart';
import '../../manual_entry/view/manual_entry_screen.dart';

class IdentificationResultsScreen extends StatefulWidget {
  final String frontImagePath;
  final String backImagePath;
  final CatalogModel? matchedCatalogCar;
  final List<CatalogModel> candidateMatches;

  const IdentificationResultsScreen({
    super.key,
    required this.frontImagePath,
    required this.backImagePath,
    this.matchedCatalogCar,
    this.candidateMatches = const [],
  });

  @override
  State<IdentificationResultsScreen> createState() => _IdentificationResultsScreenState();
}

class _IdentificationResultsScreenState extends State<IdentificationResultsScreen> {
  int _activePhotoIndex = 0; // 0 = Front Photo, 1 = Back Photo
  late CarModel _detectedCar;
  bool _isMatchedFromCatalog = false;

  final CatalogRepository _catalogRepository = CatalogRepository();
  final TextEditingController _catalogSearchController = TextEditingController();
  List<CatalogModel> _searchResults = [];
  bool _isSearchingCatalog = false;

  @override
  void initState() {
    super.initState();
    if (widget.matchedCatalogCar != null) {
      _isMatchedFromCatalog = true;
      _detectedCar = widget.matchedCatalogCar!.toCarModel(
        customId: DateTime.now().millisecondsSinceEpoch.toString(),
      );
      _detectedCar = _detectedCar.copyWith(imagePath: widget.frontImagePath);
    } else if (widget.candidateMatches.isNotEmpty) {
      _isMatchedFromCatalog = true;
      _detectedCar = widget.candidateMatches.first.toCarModel(
        customId: DateTime.now().millisecondsSinceEpoch.toString(),
      ).copyWith(imagePath: widget.frontImagePath);
    } else {
      _isMatchedFromCatalog = false;
      _detectedCar = CarModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Scanned Hot Wheels Car',
        manufacturer: 'Hot Wheels',
        casting: 'Scanned Model',
        series: 'Mainline',
        seriesNumber: '1/10',
        year: 2025,
        collectorNumber: 'HW-SCAN',
        color: 'Custom',
        category: 'Mainline',
        quantity: 1,
        condition: 'Mint',
        packaging: 'Carded',
        imagePath: widget.frontImagePath,
      );
    }
  }

  @override
  void dispose() {
    _catalogSearchController.dispose();
    super.dispose();
  }

  Future<void> _searchLocalCatalog(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _isSearchingCatalog = true);
    final results = await _catalogRepository.searchCatalog(query: query, limit: 5);
    setState(() {
      _searchResults = results;
      _isSearchingCatalog = false;
    });
  }

  void _selectCatalogMatch(CatalogModel catalogCar) {
    setState(() {
      _isMatchedFromCatalog = true;
      _detectedCar = catalogCar.toCarModel(
        customId: DateTime.now().millisecondsSinceEpoch.toString(),
      ).copyWith(imagePath: widget.frontImagePath);
      _searchResults.clear();
      _catalogSearchController.clear();
    });

    Get.snackbar(
      'Catalog Item Selected',
      'Set to ${catalogCar.title}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: HwGarageColors.surface,
      colorText: Colors.white,
    );
  }

  void _addDetectedCarToGarage() {
    Get.find<GarageController>().addCar(_detectedCar);

    Get.snackbar(
      'Added to Garage ✓',
      '${_detectedCar.name} added to your Hot Wheels collection!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: HwGarageColors.surface,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle_rounded, color: HwGarageColors.badgeGreen),
    );

    Get.offAll(() => const MainNavigationScreen(initialIndex: 0));
  }

  @override
  Widget build(BuildContext context) {
    final String activeImagePath =
        _activePhotoIndex == 0 ? widget.frontImagePath : widget.backImagePath;
    final bool isFile =
        activeImagePath.startsWith('/') || activeImagePath.startsWith('file:');

    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Scanned Hot Wheels"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Captured Photos Display Box with Front/Back Toggle Tabs
                    Container(
                      height: 220,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: isFile
                                ? Image.file(File(activeImagePath), fit: BoxFit.contain)
                                : Image.asset(activeImagePath, fit: BoxFit.contain),
                          ),

                          // Top-Left Front/Back Tab Switcher
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.75),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  _buildPhotoTab("Front Photo", 0),
                                  _buildPhotoTab("Back Photo", 1),
                                ],
                              ),
                            ),
                          ),

                          // Top-Right Match Status Badge
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _isMatchedFromCatalog
                                    ? HwGarageColors.badgeGreen
                                    : HwGarageColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isMatchedFromCatalog ? Icons.verified_rounded : Icons.camera_alt_rounded,
                                    size: 14,
                                    color: Colors.black,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _isMatchedFromCatalog ? "Catalog Matched" : "Photos Captured",
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Detected Car Name & Series Banner
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _detectedCar.name,
                                style: const TextStyle(
                                  color: HwGarageColors.textPrimary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${_detectedCar.series} • ${_detectedCar.year}",
                                style: const TextStyle(
                                  color: HwGarageColors.textSecondary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _detectedCar.category == 'TH'
                                ? HwGarageColors.accentRed
                                : HwGarageColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _detectedCar.category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Candidate Variations if multiple matches found
                    if (widget.candidateMatches.length > 1) ...[
                      const SizedBox(height: 16),
                      const Text(
                        "Alternative Candidates Found in Catalog",
                        style: TextStyle(
                          color: HwGarageColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        children: widget.candidateMatches.map((cand) {
                          final isSelected = cand.title == _detectedCar.name;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: HwGarageColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? HwGarageColors.primary : HwGarageColors.cardBorder,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                cand.title,
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "${cand.series} • ${cand.releaseYear}",
                                style: const TextStyle(color: HwGarageColors.textSecondary, fontSize: 11),
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle, color: HwGarageColors.primary, size: 20)
                                  : OutlinedButton(
                                      onPressed: () => _selectCatalogMatch(cand),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                      ),
                                      child: const Text("Select", style: TextStyle(fontSize: 11)),
                                    ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Optional Manual Catalog Search Bar if user wants to search specific term
                    TextField(
                      controller: _catalogSearchController,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      onSubmitted: _searchLocalCatalog,
                      decoration: InputDecoration(
                        hintText: "Search master catalog to select exact casting...",
                        prefixIcon: const Icon(Icons.search_rounded, color: HwGarageColors.primary, size: 18),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward_rounded, color: HwGarageColors.primary, size: 18),
                          onPressed: () => _searchLocalCatalog(_catalogSearchController.text),
                        ),
                      ),
                    ),

                    if (_isSearchingCatalog)
                      const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Center(child: CircularProgressIndicator(color: HwGarageColors.primary)),
                      )
                    else if (_searchResults.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Column(
                        children: _searchResults.map((catCar) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: HwGarageColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: HwGarageColors.cardBorder),
                            ),
                            child: ListTile(
                              title: Text(
                                catCar.title,
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "${catCar.series} • ${catCar.releaseYear} • SKU: ${catCar.sku}",
                                style: const TextStyle(color: HwGarageColors.textSecondary, fontSize: 11),
                              ),
                              trailing: ElevatedButton(
                                onPressed: () => _selectCatalogMatch(catCar),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: HwGarageColors.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text("Select", style: TextStyle(fontSize: 11, color: Colors.white)),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 24),

                    const Text(
                      "Detected Hot Wheels Specifications",
                      style: TextStyle(
                        color: HwGarageColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Extracted Specifications Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          _buildSpecRow("Manufacturer / OEM", _detectedCar.manufacturer),
                          const Divider(color: HwGarageColors.divider),
                          _buildSpecRow("Casting Name", _detectedCar.casting),
                          const Divider(color: HwGarageColors.divider),
                          _buildSpecRow("Series & Number", "${_detectedCar.series} (${_detectedCar.seriesNumber})"),
                          const Divider(color: HwGarageColors.divider),
                          _buildSpecRow("Release Year", "${_detectedCar.year}"),
                          const Divider(color: HwGarageColors.divider),
                          _buildSpecRow("Collector SKU", _detectedCar.collectorNumber),
                          const Divider(color: HwGarageColors.divider),
                          _buildSpecRow("Color", _detectedCar.color),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Confirm & Add to Garage Button Bar
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52.0,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: HwGarageColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14.0),
                        boxShadow: [
                          BoxShadow(
                            color: HwGarageColors.accentRed.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _addDetectedCarToGarage,
                        icon: const Icon(Icons.check_rounded, color: Colors.white, size: 22),
                        label: const Text(
                          "Confirm & Add to My Garage",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  SizedBox(
                    width: double.infinity,
                    height: 48.0,
                    child: OutlinedButton(
                      onPressed: () {
                        Get.to(() => ManualEntryScreen(initialCar: _detectedCar));
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: HwGarageColors.surface,
                        side: const BorderSide(color: HwGarageColors.cardBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.0),
                        ),
                      ),
                      child: const Text(
                        "Edit Details Manually",
                        style: TextStyle(
                          color: HwGarageColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoTab(String label, int index) {
    final bool isSelected = _activePhotoIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activePhotoIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? HwGarageColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : HwGarageColors.textSecondary,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: HwGarageColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: HwGarageColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
