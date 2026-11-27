import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../data/models/catalog_model.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../global_widgets/car_card.dart';
import '../../../global_widgets/svg_icon.dart';
import '../../garage/controller/garage_controller.dart';
import 'filters_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final CatalogRepository _catalogRepository = CatalogRepository();

  List<CatalogModel> _searchResults = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  final int _pageSize = 30;
  String _selectedCategory = 'All';
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _performSearch(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _performSearch(reset: false);
    }
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _performSearch(reset: true);
    });
  }

  Future<void> _performSearch({required bool reset}) async {
    if (_isLoading) return;

    if (reset) {
      setState(() {
        _offset = 0;
        _hasMore = true;
        _searchResults.clear();
        _isLoading = true;
      });
    } else {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final results = await _catalogRepository.searchCatalog(
        query: _searchController.text,
        category: _selectedCategory,
        limit: _pageSize,
        offset: _offset,
      );

      setState(() {
        if (reset) {
          _searchResults = results;
        } else {
          _searchResults.addAll(results);
        }
        _offset += results.length;
        _hasMore = results.length >= _pageSize;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _openFiltersSheet() {
    Get.bottomSheet(
      const FiltersSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _addCatalogCarToGarage(CatalogModel catalogCar) {
    final garageController = Get.find<GarageController>();
    final carModel = catalogCar.toCarModel();
    garageController.addCar(carModel);

    Get.snackbar(
      'Added to Garage',
      '${catalogCar.title} added to your Hot Wheels collection!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: HwGarageColors.surface,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle_rounded, color: HwGarageColors.badgeGreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Master Catalog Search"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input & Filter Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: false,
                      style: const TextStyle(color: Colors.white),
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: "Search 100,000+ Hot Wheels cars, series, SKU...",
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: SvgIconWidget(
                            assetPath: AppAssets.iconSearch,
                            size: 18,
                            color: HwGarageColors.primary,
                          ),
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: HwGarageColors.textSecondary),
                                onPressed: () {
                                  _searchController.clear();
                                  _performSearch(reset: true);
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _openFiltersSheet,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: HwGarageColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: HwGarageColors.cardBorder),
                      ),
                      child: Center(
                        child: SvgIconWidget(
                          assetPath: AppAssets.iconFilter,
                          size: 20,
                          color: HwGarageColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Category Filters Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
              child: Row(
                children: ['All', 'Mainline', 'Premium', 'TH', 'Exotics'].map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (sel) {
                        if (sel) {
                          setState(() {
                            _selectedCategory = cat;
                          });
                          _performSearch(reset: true);
                        }
                      },
                      selectedColor: HwGarageColors.primary,
                      backgroundColor: HwGarageColors.surface,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : HwGarageColors.textSecondary,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 8),

            // Results Count Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
              child: Row(
                children: [
                  Text(
                    "Catalog Results (${_searchResults.length})",
                    style: const TextStyle(
                      color: HwGarageColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Grid Results List
            Expanded(
              child: _searchResults.isEmpty && !_isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            AppAssets.searchCatalog,
                            width: 130,
                            fit: BoxFit.contain,
                            errorBuilder: (ctx, err, stack) => const Icon(
                              Icons.search_off_rounded,
                              size: 56,
                              color: HwGarageColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "No Hot Wheels cars found",
                            style: TextStyle(
                              color: HwGarageColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Try searching by casting, SKU, or series name.",
                            style: TextStyle(
                              color: HwGarageColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14.0,
                        crossAxisSpacing: 14.0,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: _searchResults.length + (_isLoading ? 2 : 0),
                      itemBuilder: (context, index) {
                        if (index >= _searchResults.length) {
                          return Container(
                            decoration: BoxDecoration(
                              color: HwGarageColors.surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: HwGarageColors.primary,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        }

                        final catalogItem = _searchResults[index];
                        final carModel = catalogItem.toCarModel();

                        return Stack(
                          children: [
                            CarCardWidget(car: carModel),
                            // Quick Add Button overlay at bottom of card
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () => _addCatalogCarToGarage(catalogItem),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: HwGarageColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.4),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add_rounded, size: 14, color: Colors.white),
                                      SizedBox(width: 2),
                                      Text(
                                        "Add",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
