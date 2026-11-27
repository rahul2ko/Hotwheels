import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_pages.dart';
import 'features/garage/controller/garage_controller.dart';
import 'features/splash/view/splash_screen.dart';
import 'features/auth/view/auth_screen.dart';
import 'features/main_navigation/view/main_navigation_screen.dart';
import 'features/add_car/view/add_car_screen.dart';
import 'features/camera/view/real_camera_screen.dart';
import 'features/manual_entry/view/manual_entry_screen.dart';
import 'features/search/view/search_screen.dart';
import 'features/profile/view/profile_screen.dart';
import 'features/stats/view/collection_stats_screen.dart';
import 'features/wishlist/view/wishlist_screen.dart';
import 'features/achievements/view/achievements_screen.dart';
import 'features/settings/view/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: HwGarageColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  Get.put(GarageController());

  runApp(const HWGarageApp());
}

class HWGarageApp extends StatelessWidget {
  const HWGarageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'HW Garage',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: Routes.splash,
      getPages: [
        GetPage(
          name: Routes.splash,
          page: () => const SplashScreen(),
        ),
        GetPage(
          name: Routes.auth,
          page: () => const AuthScreen(),
          transition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 900),
        ),
        GetPage(
          name: Routes.mainNav,
          page: () => const MainNavigationScreen(),
        ),
        GetPage(name: Routes.addCar, page: () => const AddCarScreen()),
        GetPage(name: Routes.camera, page: () => const RealCameraScreen()),
        GetPage(name: Routes.manualEntry, page: () => const ManualEntryScreen()),
        GetPage(name: Routes.search, page: () => const SearchScreen()),
        GetPage(name: Routes.profile, page: () => const ProfileScreen()),
        GetPage(name: Routes.stats, page: () => const CollectionStatsScreen()),
        GetPage(name: Routes.wishlist, page: () => const WishlistScreen()),
        GetPage(name: Routes.achievements, page: () => const AchievementsScreen()),
        GetPage(name: Routes.settings, page: () => const SettingsScreen()),
      ],
    );
  }
}
