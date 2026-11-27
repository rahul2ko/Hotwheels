class WishlistModel {
  final String id;
  final String name;
  final String series;
  final String targetPrice;
  final String availability; // In Stock, Rare, Pre-order
  final String imagePath;

  WishlistModel({
    required this.id,
    required this.name,
    required this.series,
    required this.targetPrice,
    required this.availability,
    required this.imagePath,
  });
}
