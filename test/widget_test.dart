import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:hwcollection/main.dart';
import 'package:hwcollection/features/garage/controller/garage_controller.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App launches smoke test', (WidgetTester tester) async {
    Get.put(GarageController());
    await tester.pumpWidget(const HWGarageApp());
    expect(find.byType(HWGarageApp), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });
}
