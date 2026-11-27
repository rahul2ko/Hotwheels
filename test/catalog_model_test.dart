import 'package:flutter_test/flutter_test.dart';
import 'package:hwcollection/data/models/catalog_model.dart';

void main() {
  group('CatalogModel Tests', () {
    test('Correctly parses 27 CSV columns into CatalogModel', () {
      final sampleCsvRow = [
        'bltfffa8b32aaabdd3e', // 0: objectID
        'JJJ44_1 HOTO ROTO', // 1: title
        'HW Compact Kings (2026)', // 2: series
        'HYW33', // 3: casting_number
        'JJJ44', // 4: sku
        '1', // 5: sku_variation
        '2026', // 6: release_year
        '2025-12-23', // 7: release_date
        '1970', // 8: model_year
        'Hot Wheels', // 9: segment
        'Mainline', // 10: assortment
        'L2593', // 11: assortment_number
        '1/64', // 12: scale
        'TH', // 13: rarity
        'Black', // 14: base_color
        'Black Gloss', // 15: base_color_detailed
        'SK5SP', // 16: wheel_type
        'Hoto Roto', // 17: model
        'Mattel', // 18: oem
        'Malaysia', // 19: country_of_origin
        'Mike McClone', // 20: art_director
        'Bryan Zhao', // 21: casting_designer
        '79', // 22: mainline_index
        '2/10', // 23: series_index
        'grp123', // 24: variantGroup
        '1', // 25: variant_group_count
        'hot rod; dragster', // 26: tags
      ];

      final catalogItem = CatalogModel.fromCsvRow(sampleCsvRow);

      expect(catalogItem.objectID, 'bltfffa8b32aaabdd3e');
      expect(catalogItem.title, 'JJJ44_1 HOTO ROTO');
      expect(catalogItem.series, 'HW Compact Kings (2026)');
      expect(catalogItem.castingNumber, 'HYW33');
      expect(catalogItem.sku, 'JJJ44');
      expect(catalogItem.releaseYear, 2026);
      expect(catalogItem.rarity, 'TH');
      expect(catalogItem.baseColor, 'Black');
    });

    test('Converts CatalogModel to CarModel for User Garage display', () {
      final catalogItem = CatalogModel(
        objectID: 'cat_001',
        title: 'Porsche 911 GT3',
        series: 'HW Race Day',
        castingNumber: 'HYW88',
        sku: 'P911',
        skuVariation: '1',
        releaseYear: 2025,
        releaseDate: '2025-01-01',
        modelYear: '2025',
        segment: 'Hot Wheels',
        assortment: 'Mainline',
        assortmentNumber: 'L2593',
        scale: '1/64',
        rarity: 'Super Treasure Hunt',
        baseColor: 'Spectraflame Blue',
        baseColorDetailed: 'Blue',
        wheelType: 'Real Riders',
        model: '911 GT3',
        oem: 'Porsche',
        countryOfOrigin: 'Malaysia',
        artDirector: 'Mike',
        castingDesigner: 'Ryu',
        mainlineIndex: '10',
        seriesIndex: '1/10',
        variantGroup: 'v1',
        variantGroupCount: '1',
        tags: 'treasure hunt; real riders',
      );

      final carModel = catalogItem.toCarModel();

      expect(carModel.name, 'Porsche 911 GT3');
      expect(carModel.manufacturer, 'Porsche');
      expect(carModel.year, 2025);
      expect(carModel.category, 'TH');
    });
  });
}
