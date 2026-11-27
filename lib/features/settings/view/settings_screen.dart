import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../catalog_setup/view/catalog_setup_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _cloudBackup = true;
  String _recordCount = 'Loading...';
  String _lastUpdated = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadCatalogStats();
  }

  Future<void> _loadCatalogStats() async {
    final stats = await CatalogRepository().getCatalogStats();
    if (mounted) {
      setState(() {
        _recordCount = '${stats['record_count']} cars';
        _lastUpdated = stats['last_updated'] ?? 'Never';
      });
    }
  }

  void _triggerCatalogUpdate() async {
    await Get.to(() => const CatalogSetupScreen(isManualUpdate: true));
    _loadCatalogStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HwGarageColors.background,
      appBar: AppBar(
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Section 1: Master Catalog Settings
            const Text(
              "Local Master Catalog",
              style: TextStyle(
                color: HwGarageColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: HwGarageColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: HwGarageColors.cardBorder),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.dataset_rounded, color: HwGarageColors.primary),
                    title: const Text("Catalog Size", style: TextStyle(color: Colors.white, fontSize: 14)),
                    subtitle: Text(
                      _recordCount,
                      style: const TextStyle(color: HwGarageColors.textSecondary, fontSize: 12),
                    ),
                  ),
                  const Divider(color: HwGarageColors.divider),
                  ListTile(
                    leading: const Icon(Icons.cloud_download_outlined, color: HwGarageColors.primary),
                    title: const Text("Update Master Catalog", style: TextStyle(color: Colors.white, fontSize: 14)),
                    subtitle: const Text(
                      "Re-sync master catalog from GitHub repo",
                      style: TextStyle(color: HwGarageColors.textSecondary, fontSize: 12),
                    ),
                    trailing: const Icon(Icons.sync_rounded, color: HwGarageColors.primary),
                    onTap: _triggerCatalogUpdate,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 2: App Preferences
            const Text(
              "App Preferences",
              style: TextStyle(
                color: HwGarageColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: HwGarageColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: HwGarageColors.cardBorder),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text("Collection Notifications", style: TextStyle(color: Colors.white, fontSize: 14)),
                    value: _notifications,
                    activeColor: HwGarageColors.primary,
                    onChanged: (val) => setState(() => _notifications = val),
                  ),
                  const Divider(color: HwGarageColors.divider),
                  SwitchListTile(
                    title: const Text("Automatic Cloud Backup", style: TextStyle(color: Colors.white, fontSize: 14)),
                    value: _cloudBackup,
                    activeColor: HwGarageColors.primary,
                    onChanged: (val) => setState(() => _cloudBackup = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 3: Data & Export
            const Text(
              "Data & Export",
              style: TextStyle(
                color: HwGarageColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: HwGarageColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: HwGarageColors.cardBorder),
              ),
              child: ListTile(
                leading: const Icon(Icons.file_download_outlined, color: HwGarageColors.primary),
                title: const Text("Export Garage to CSV", style: TextStyle(color: Colors.white, fontSize: 14)),
                trailing: const Icon(Icons.chevron_right, color: HwGarageColors.textSecondary),
                onTap: () {
                  Get.snackbar(
                    'Export Data',
                    'Exporting collection data to CSV...',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: HwGarageColors.surface,
                    colorText: Colors.white,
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
