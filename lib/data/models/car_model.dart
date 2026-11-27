class CarModel {
  final String id;
  final String name;
  final String manufacturer;
  final String casting;
  final String series;
  final String seriesNumber;
  final int year;
  final String collectorNumber;
  final String color;
  final String category; // Mainline, Premium, TH, Exotics
  int quantity;
  final String condition; // Mint, Good, Played
  final String packaging; // Carded, Loose
  final String imagePath;
  final bool isFavorite;
  final String notes;

  CarModel({
    required this.id,
    required this.name,
    required this.manufacturer,
    required this.casting,
    required this.series,
    required this.seriesNumber,
    required this.year,
    required this.collectorNumber,
    required this.color,
    required this.category,
    this.quantity = 1,
    this.condition = 'Mint',
    this.packaging = 'Carded',
    required this.imagePath,
    this.isFavorite = false,
    this.notes = '',
  });

  CarModel copyWith({
    String? id,
    String? name,
    String? manufacturer,
    String? casting,
    String? series,
    String? seriesNumber,
    int? year,
    String? collectorNumber,
    String? color,
    String? category,
    int? quantity,
    String? condition,
    String? packaging,
    String? imagePath,
    bool? isFavorite,
    String? notes,
  }) {
    return CarModel(
      id: id ?? this.id,
      name: name ?? this.name,
      manufacturer: manufacturer ?? this.manufacturer,
      casting: casting ?? this.casting,
      series: series ?? this.series,
      seriesNumber: seriesNumber ?? this.seriesNumber,
      year: year ?? this.year,
      collectorNumber: collectorNumber ?? this.collectorNumber,
      color: color ?? this.color,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      condition: condition ?? this.condition,
      packaging: packaging ?? this.packaging,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
      notes: notes ?? this.notes,
    );
  }
}
