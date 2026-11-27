import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/constants/app_assets.dart';
import '../../../data/database/database_service.dart';
import '../../../data/models/car_model.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/models/achievement_model.dart';

enum ViewMode { listView, grid2, denseGrid }

class GarageController extends GetxController {
  final DatabaseService _dbService = DatabaseService.instance;

  // View Mode State (Default: 2 grid)
  final Rx<ViewMode> viewMode = ViewMode.grid2.obs;

  void setViewMode(ViewMode mode) {
    viewMode.value = mode;
  }

  // Reactive list of diecast cars
  final RxList<CarModel> cars = <CarModel>[].obs;

  // Reactive Wishlist
  final RxList<WishlistModel> wishlist = <WishlistModel>[
    WishlistModel(
      id: 'w_1',
      name: 'Bugatti Chiron Pur Sport',
      series: 'HW Exotics',
      targetPrice: '\$15.00',
      availability: 'In Stock',
      imagePath: AppAssets.car01,
    ),
    WishlistModel(
      id: 'w_2',
      name: 'McLaren 720S Spider',
      series: 'HW Supercars',
      targetPrice: '\$22.50',
      availability: 'Rare',
      imagePath: AppAssets.car02,
    ),
  ].obs;

  // Reactive Achievements
  final RxList<AchievementModel> achievements = <AchievementModel>[
    AchievementModel(
      id: 'a_1',
      title: 'First Ignition',
      description: 'Add your first car to the garage',
      icon: AppAssets.iconGarage,
      isUnlocked: true,
      progress: 1,
      totalRequired: 1,
      unlockedDate: 'Oct 12, 2024',
    ),
    AchievementModel(
      id: 'a_2',
      title: 'Track Master',
      description: 'Collect 10 Mainline series cars',
      icon: AppAssets.iconStats,
      isUnlocked: true,
      progress: 10,
      totalRequired: 10,
      unlockedDate: 'Nov 04, 2024',
    ),
    AchievementModel(
      id: 'a_3',
      title: 'Treasure Hunter',
      description: 'Find and add a Treasure Hunt (TH) diecast',
      icon: AppAssets.iconHeart,
      isUnlocked: true,
      progress: 1,
      totalRequired: 1,
      unlockedDate: 'Dec 15, 2024',
    ),
    AchievementModel(
      id: 'a_4',
      title: 'Century Club',
      description: 'Reach 100 total cars in your garage',
      icon: AppAssets.iconAdd,
      isUnlocked: false,
      progress: 4,
      totalRequired: 100,
    ),
  ].obs;

  // Reactive Filter States
  final RxString selectedCategory = 'All'.obs;
  final RxString selectedSeries = 'All'.obs;
  final RxString selectedCondition = 'All'.obs;
  final RxString selectedPackaging = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'Recently Added'.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserGarage();
  }

  Future<void> loadUserGarage() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps =
        await db.query('user_garage', orderBy: 'date_added DESC');

    if (maps.isEmpty) {
      // Seed initial cars if garage is empty for first run
      await _seedInitialGarage();
      final List<Map<String, dynamic>> reseed =
          await db.query('user_garage', orderBy: 'date_added DESC');
      cars.assignAll(reseed.map((m) => _mapToCarModel(m)).toList());
    } else {
      cars.assignAll(maps.map((m) => _mapToCarModel(m)).toList());
    }
  }

  Future<void> _seedInitialGarage() async {
    final db = await _dbService.database;
    final initialCars = [
      CarModel(
        id: 'car_1',
        name: 'Porsche 911 GT3',
        manufacturer: 'Porsche',
        casting: 'Porsche 911 GT3',
        series: 'HW Race Day',
        seriesNumber: '7/10',
        year: 2025,
        collectorNumber: '2025',
        color: 'Blue',
        category: 'Mainline',
        quantity: 1,
        condition: 'Mint',
        packaging: 'Carded',
        imagePath: AppAssets.car01,
        isFavorite: true,
      ),
      CarModel(
        id: 'car_2',
        name: 'Nissan Skyline GT-R',
        manufacturer: 'Nissan',
        casting: 'Nissan Skyline GT-R (R34)',
        series: 'HW J-Imports',
        seriesNumber: '5/10',
        year: 2024,
        collectorNumber: '142',
        color: 'Custom Black',
        category: 'Premium',
        quantity: 2,
        condition: 'Mint',
        packaging: 'Carded',
        imagePath: AppAssets.car02,
        isFavorite: false,
      ),
      CarModel(
        id: 'car_3',
        name: "'70 Dodge Charger",
        manufacturer: 'Dodge',
        casting: "'70 Dodge Charger R/T",
        series: 'HW Muscle Mania',
        seriesNumber: '3/10',
        year: 2025,
        collectorNumber: '088',
        color: 'Gloss Black',
        category: 'TH',
        quantity: 1,
        condition: 'Mint',
        packaging: 'Loose',
        imagePath: AppAssets.car03,
        isFavorite: true,
      ),
      CarModel(
        id: 'car_4',
        name: 'Lamborghini Huracán',
        manufacturer: 'Lamborghini',
        casting: 'Huracán LP 610-4',
        series: 'HW Exotics',
        seriesNumber: '2/10',
        year: 2024,
        collectorNumber: '210',
        color: 'Yellow',
        category: 'Mainline',
        quantity: 1,
        condition: 'Good',
        packaging: 'Carded',
        imagePath: AppAssets.car04,
        isFavorite: false,
      ),
    ];

    for (final c in initialCars) {
      await db.insert(
        'user_garage',
        _carModelToMap(c),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  CarModel _mapToCarModel(Map<String, dynamic> m) {
    return CarModel(
      id: m['id'] ?? '',
      name: m['name'] ?? '',
      manufacturer: m['manufacturer'] ?? '',
      casting: m['casting'] ?? '',
      series: m['series'] ?? '',
      seriesNumber: m['series_number'] ?? '',
      year: m['year'] is int ? m['year'] : (int.tryParse(m['year']?.toString() ?? '') ?? 2024),
      collectorNumber: m['collector_number'] ?? '',
      color: m['color'] ?? '',
      category: m['category'] ?? 'Mainline',
      quantity: m['quantity'] ?? 1,
      condition: m['condition'] ?? 'Mint',
      packaging: m['packaging'] ?? 'Carded',
      imagePath: (m['image_path'] != null && (m['image_path'] as String).isNotEmpty)
          ? m['image_path']
          : AppAssets.car01,
      isFavorite: (m['is_favorite'] == 1),
      notes: m['notes'] ?? '',
    );
  }

  Map<String, dynamic> _carModelToMap(CarModel c) {
    return {
      'id': c.id,
      'catalog_object_id': c.id,
      'name': c.name,
      'manufacturer': c.manufacturer,
      'casting': c.casting,
      'series': c.series,
      'series_number': c.seriesNumber,
      'year': c.year,
      'collector_number': c.collectorNumber,
      'color': c.color,
      'category': c.category,
      'quantity': c.quantity,
      'condition': c.condition,
      'packaging': c.packaging,
      'image_path': c.imagePath,
      'is_favorite': c.isFavorite ? 1 : 0,
      'notes': c.notes,
      'date_added': DateTime.now().toIso8601String(),
    };
  }

  // Computed Properties
  int get totalCars => cars.fold(0, (sum, c) => sum + c.quantity);
  int get uniqueCars => cars.length;
  int get duplicateCars => cars.fold(0, (sum, c) => sum + (c.quantity > 1 ? (c.quantity - 1) : 0));

  List<CarModel> get filteredCars {
    return cars.where((car) {
      if (selectedCategory.value != 'All' && car.category != selectedCategory.value) {
        return false;
      }
      if (selectedSeries.value != 'All' && car.series != selectedSeries.value) {
        return false;
      }
      if (selectedCondition.value != 'All' && car.condition != selectedCondition.value) {
        return false;
      }
      if (selectedPackaging.value != 'All' && car.packaging != selectedPackaging.value) {
        return false;
      }
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        final matchesName = car.name.toLowerCase().contains(query);
        final matchesSeries = car.series.toLowerCase().contains(query);
        final matchesMfr = car.manufacturer.toLowerCase().contains(query);
        if (!matchesName && !matchesSeries && !matchesMfr) return false;
      }
      return true;
    }).toList();
  }

  void setCategory(String category) {
    selectedCategory.value = category;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void applyFilters({
    required String series,
    required String condition,
    required String packaging,
    required String sort,
  }) {
    selectedSeries.value = series;
    selectedCondition.value = condition;
    selectedPackaging.value = packaging;
    sortBy.value = sort;
  }

  void resetFilters() {
    selectedCategory.value = 'All';
    selectedSeries.value = 'All';
    selectedCondition.value = 'All';
    selectedPackaging.value = 'All';
    searchQuery.value = '';
    sortBy.value = 'Recently Added';
  }

  Future<void> addCar(CarModel car) async {
    final db = await _dbService.database;

    // Check if car already exists in user_garage (e.g. same casting/id or title)
    final existingIndex = cars.indexWhere((c) => c.id == car.id || c.name.toLowerCase() == car.name.toLowerCase());
    if (existingIndex != -1) {
      final existing = cars[existingIndex];
      final newQty = existing.quantity + car.quantity;
      final updated = existing.copyWith(quantity: newQty);
      cars[existingIndex] = updated;
      await db.update(
        'user_garage',
        _carModelToMap(updated),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    } else {
      cars.insert(0, car);
      await db.insert(
        'user_garage',
        _carModelToMap(car),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> updateCarQuantity(String id, int delta) async {
    final index = cars.indexWhere((c) => c.id == id);
    if (index != -1) {
      final current = cars[index];
      final newQty = current.quantity + delta;
      final db = await _dbService.database;
      if (newQty > 0) {
        final updated = current.copyWith(quantity: newQty);
        cars[index] = updated;
        await db.update(
          'user_garage',
          _carModelToMap(updated),
          where: 'id = ?',
          whereArgs: [id],
        );
      } else {
        cars.removeAt(index);
        await db.delete(
          'user_garage',
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    }
  }

  Future<void> deleteCar(String id) async {
    final db = await _dbService.database;
    cars.removeWhere((c) => c.id == id);
    await db.delete(
      'user_garage',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  void removeFromWishlist(String id) {
    wishlist.removeWhere((w) => w.id == id);
  }
}
