import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../global_widgets/custom_bottom_nav.dart';
import '../controller/navigation_controller.dart';
import '../../garage/view/garage_dashboard_screen.dart';
import '../../add_car/view/add_car_screen.dart';
import '../../profile/view/profile_screen.dart';

class MainNavigationScreen extends StatelessWidget {
  final int initialIndex;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final navCtrl = Get.put(NavigationController());
    if (initialIndex != 0) {
      navCtrl.changePage(initialIndex);
    }

    final List<Widget> pages = const [
      GarageDashboardScreen(),
      AddCarScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: navCtrl.currentIndex.value,
          children: pages,
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(),
    );
  }
}
