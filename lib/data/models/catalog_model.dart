import 'car_model.dart';

class CatalogModel {
  final String objectID;
  final String title;
  final String series;
  final String castingNumber;
  final String sku;
  final String skuVariation;
  final int releaseYear;
  final String releaseDate;
  final String modelYear;
  final String segment;
  final String assortment;
  final String assortmentNumber;
  final String scale;
  final String rarity;
  final String baseColor;
  final String baseColorDetailed;
  final String wheelType;
  final String model;
  final String oem;
  final String countryOfOrigin;
  final String artDirector;
  final String castingDesigner;
  final String mainlineIndex;
  final String seriesIndex;
  final String variantGroup;
  final String variantGroupCount;
  final String tags;

  CatalogModel({
    required this.objectID,
    required this.title,
    required this.series,
    required this.castingNumber,
    required this.sku,
    required this.skuVariation,
    required this.releaseYear,
    required this.releaseDate,
    required this.modelYear,
    required this.segment,
    required this.assortment,
    required this.assortmentNumber,
    required this.scale,
    required this.rarity,
    required this.baseColor,
    required this.baseColorDetailed,
    required this.wheelType,
    required this.model,
    required this.oem,
    required this.countryOfOrigin,
    required this.artDirector,
    required this.castingDesigner,
    required this.mainlineIndex,
    required this.seriesIndex,
    required this.variantGroup,
    required this.variantGroupCount,
    required this.tags,
  });

  factory CatalogModel.fromCsvRow(List<dynamic> row) {
    String str(int index) {
      if (index >= row.length || row[index] == null) return '';
      return row[index].toString().trim();
    }

    int parseYear(int index) {
      final val = str(index);
      if (val.isEmpty) return 0;
      return int.tryParse(val) ?? 0;
    }

    return CatalogModel(
      objectID: str(0),
      title: str(1),
      series: str(2),
      castingNumber: str(3),
      sku: str(4),
      skuVariation: str(5),
      releaseYear: parseYear(6),
      releaseDate: str(7),
      modelYear: str(8),
      segment: str(9),
      assortment: str(10),
      assortmentNumber: str(11),
      scale: str(12),
      rarity: str(13),
      baseColor: str(14),
      baseColorDetailed: str(15),
      wheelType: str(16),
      model: str(17),
      oem: str(18),
      countryOfOrigin: str(19),
      artDirector: str(20),
      castingDesigner: str(21),
      mainlineIndex: str(22),
      seriesIndex: str(23),
      variantGroup: str(24),
      variantGroupCount: str(25),
      tags: str(26),
    );
  }

  factory CatalogModel.fromMap(Map<String, dynamic> map) {
    return CatalogModel(
      objectID: map['objectID'] ?? '',
      title: map['title'] ?? '',
      series: map['series'] ?? '',
      castingNumber: map['casting_number'] ?? '',
      sku: map['sku'] ?? '',
      skuVariation: map['sku_variation'] ?? '',
      releaseYear: map['release_year'] is int
          ? map['release_year']
          : (int.tryParse(map['release_year']?.toString() ?? '') ?? 0),
      releaseDate: map['release_date'] ?? '',
      modelYear: map['model_year'] ?? '',
      segment: map['segment'] ?? '',
      assortment: map['assortment'] ?? '',
      assortmentNumber: map['assortment_number'] ?? '',
      scale: map['scale'] ?? '',
      rarity: map['rarity'] ?? '',
      baseColor: map['base_color'] ?? '',
      baseColorDetailed: map['base_color_detailed'] ?? '',
      wheelType: map['wheel_type'] ?? '',
      model: map['model'] ?? '',
      oem: map['oem'] ?? '',
      countryOfOrigin: map['country_of_origin'] ?? '',
      artDirector: map['art_director'] ?? '',
      castingDesigner: map['casting_designer'] ?? '',
      mainlineIndex: map['mainline_index'] ?? '',
      seriesIndex: map['series_index'] ?? '',
      variantGroup: map['variantGroup'] ?? '',
      variantGroupCount: map['variant_group_count'] ?? '',
      tags: map['tags'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'objectID': objectID,
      'title': title,
      'series': series,
      'casting_number': castingNumber,
      'sku': sku,
      'sku_variation': skuVariation,
      'release_year': releaseYear,
      'release_date': releaseDate,
      'model_year': modelYear,
      'segment': segment,
      'assortment': assortment,
      'assortment_number': assortmentNumber,
      'scale': scale,
      'rarity': rarity,
      'base_color': baseColor,
      'base_color_detailed': baseColorDetailed,
      'wheel_type': wheelType,
      'model': model,
      'oem': oem,
      'country_of_origin': countryOfOrigin,
      'art_director': artDirector,
      'casting_designer': castingDesigner,
      'mainline_index': mainlineIndex,
      'series_index': seriesIndex,
      'variantGroup': variantGroup,
      'variant_group_count': variantGroupCount,
      'tags': tags,
    };
  }

  static String getRealCarImageUrl({
    required String oem,
    required String title,
    required String series,
    required String model,
  }) {
    final lowerOem = oem.toLowerCase();
    final lowerTitle = title.toLowerCase();
    final lowerSeries = series.toLowerCase();

    if (lowerOem.contains('porsche') || lowerTitle.contains('porsche')) {
      return 'https://images.unsplash.com/photo-1614162692292-7ac56d7f7f1e?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('nissan') || lowerTitle.contains('skyline') || lowerTitle.contains('gt-r')) {
      return 'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('lamborghini') || lowerTitle.contains('hurac') || lowerTitle.contains('aventador')) {
      return 'https://images.unsplash.com/photo-1544829099-b9a0c07fad1a?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('ford') || lowerTitle.contains('mustang')) {
      return 'https://images.unsplash.com/photo-1584345604476-8ec5e12e42dd?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('chevrolet') || lowerOem.contains('chevy') || lowerTitle.contains('corvette') || lowerTitle.contains('camaro')) {
      return 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('dodge') || lowerTitle.contains('charger') || lowerTitle.contains('challenger')) {
      return 'https://images.unsplash.com/photo-1603584173870-7f23fdae1b7a?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('audi') || lowerTitle.contains('r8')) {
      return 'https://images.unsplash.com/photo-1606152421802-db97b9c7a11b?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('bmw')) {
      return 'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('toyota') || lowerTitle.contains('supra')) {
      return 'https://images.unsplash.com/photo-1619682817481-e994891cd1f5?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('honda') || lowerOem.contains('acura') || lowerTitle.contains('nsx') || lowerTitle.contains('civic')) {
      return 'https://images.unsplash.com/photo-1605559424843-9e4c228bf1c2?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('mercedes') || lowerOem.contains('amg')) {
      return 'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('ferrari') || lowerTitle.contains('ferrari')) {
      return 'https://images.unsplash.com/photo-1583121274602-3e2820c69888?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('mclaren') || lowerOem.contains('bugatti')) {
      return 'https://images.unsplash.com/photo-1621135802920-133df287f89c?w=600&auto=format&fit=crop';
    } else if (lowerOem.contains('jeep') || lowerSeries.contains('dirt') || lowerTitle.contains('truck')) {
      return 'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?w=600&auto=format&fit=crop';
    } else if (lowerSeries.contains('flames') || lowerSeries.contains('hot rod') || lowerTitle.contains('rod')) {
      return 'https://images.unsplash.com/photo-1563720223185-11003d516935?w=600&auto=format&fit=crop';
    } else {
      final photoPool = [
        'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?w=600&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=600&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1542282088-72c9c27ed0cd?w=600&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?w=600&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?w=600&auto=format&fit=crop',
      ];
      final hash = (title.hashCode + oem.hashCode).abs();
      return photoPool[hash % photoPool.length];
    }
  }

  // Convert to CarModel for display in User Garage & Search Cards
  CarModel toCarModel({
    String? customId,
    int quantity = 1,
    String condition = 'Mint',
    String packaging = 'Carded',
    bool isFavorite = false,
  }) {
    String categoryLabel = 'Mainline';
    if (rarity.toLowerCase().contains('th') ||
        title.toLowerCase().contains('th') ||
        tags.toLowerCase().contains('treasure hunt')) {
      categoryLabel = 'TH';
    } else if (assortment.toLowerCase().contains('premium') ||
        segment.toLowerCase().contains('premium')) {
      categoryLabel = 'Premium';
    } else if (series.toLowerCase().contains('exotics')) {
      categoryLabel = 'Exotics';
    }

    final realImageUrl = getRealCarImageUrl(
      oem: oem,
      title: title,
      series: series,
      model: model,
    );

    return CarModel(
      id: customId ?? objectID,
      name: title.isNotEmpty ? title : (model.isNotEmpty ? model : 'Hot Wheels Car'),
      manufacturer: oem.isNotEmpty ? oem : 'Hot Wheels',
      casting: castingNumber.isNotEmpty ? castingNumber : (model.isNotEmpty ? model : title),
      series: series.isNotEmpty ? series : 'Mainline',
      seriesNumber: seriesIndex.isNotEmpty ? seriesIndex : '1/10',
      year: releaseYear > 0 ? releaseYear : 2024,
      collectorNumber: sku.isNotEmpty ? sku : 'HW-01',
      color: baseColor.isNotEmpty ? baseColor : 'Multi',
      category: categoryLabel,
      quantity: quantity,
      condition: condition,
      packaging: packaging,
      imagePath: realImageUrl,
      isFavorite: isFavorite,
      notes: tags,
    );
  }
}
