import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_pages.dart';
import '../../../global_widgets/svg_icon.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.04), // Subtle, smooth drop effect
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HwGarageColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background AE86 Garage Image Layer (Matches MP4 Final Frame)
          Image.asset(
            AppAssets.loginBackground,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: HwGarageColors.background,
            ),
          ),

          // Gradient Overlay Layer for crisp UI text contrast
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.30),
                  Colors.black.withOpacity(0.65),
                  HwGarageColors.background.withOpacity(0.92),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.65, 1.0],
              ),
            ),
          ),

          // Foreground Animated UI Content Layer with Smooth Drop & Fade
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 16.0),

                      // Logo Branding
                      Image.asset(
                        AppAssets.primaryLogo,
                        width: 200.0,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 24.0),

                      // Title Headline
                      const Text(
                        "Your collection.\nYour garage.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: HwGarageColors.textPrimary,
                          fontSize: 28.0,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 12.0),

                      // Intro Subtitle
                      const Text(
                        "Keep every Hot Wheels car in one place. Track values, series completion, and duplicates seamlessly.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: HwGarageColors.textSecondary,
                          fontSize: 14.0,
                          height: 1.4,
                        ),
                      ),

                      // Responsive Spacer to push button & footer cleanly to the bottom
                      // const Spacer(),
                      const SizedBox(height: 46.0),
                      // Continue with Google Button
                      Container(
                        width: double.infinity,
                        height: 52.0,
                        decoration: BoxDecoration(
                          gradient: HwGarageColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14.0),
                          boxShadow: [
                            BoxShadow(
                              color: HwGarageColors.accentRed.withOpacity(0.35),
                              blurRadius: 12.0,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Get.offAllNamed(Routes.mainNav);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.0),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5.0),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const SvgIconWidget(
                                  assetPath: AppAssets.iconGoogle,
                                  size: 16.0,
                                ),
                              ),
                              const SizedBox(width: 12.0),
                              const Text(
                                "Continue with Google",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16.0),

                      // Terms & Privacy
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              "Terms of Service",
                              style: TextStyle(
                                color: HwGarageColors.textSecondary,
                                fontSize: 12.0,
                              ),
                            ),
                          ),
                          const Text(
                            " • ",
                            style: TextStyle(color: HwGarageColors.textSecondary),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              "Privacy Policy",
                              style: TextStyle(
                                color: HwGarageColors.textSecondary,
                                fontSize: 12.0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
