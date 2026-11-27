import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../garage/controller/garage_controller.dart';

class FiltersSheet extends StatefulWidget {
  const FiltersSheet({super.key});

  @override
  State<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<FiltersSheet> {
  late String _series;
  late String _condition;
  late String _packaging;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<GarageController>();
    _series = controller.selectedSeries.value;
    _condition = controller.selectedCondition.value;
    _packaging = controller.selectedPackaging.value;
    _sortBy = controller.sortBy.value;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: HwGarageColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Filters & Sorting",
                  style: TextStyle(
                    color: HwGarageColors.textPrimary,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: HwGarageColors.textSecondary),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 20.0),
            const Text(
              "Series",
              style: TextStyle(color: HwGarageColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['All', 'HW Race Day', 'HW Exotics', 'HW J-Imports', 'HW Muscle Mania'].map((s) {
                final isSel = _series == s;
                return ChoiceChip(
                  label: Text(s),
                  selected: isSel,
                  onSelected: (sel) {
                    if (sel) setState(() => _series = s);
                  },
                  selectedColor: HwGarageColors.primary,
                  backgroundColor: HwGarageColors.background,
                  labelStyle: TextStyle(color: isSel ? Colors.white : HwGarageColors.textSecondary),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 20.0),
            const Text(
              "Condition",
              style: TextStyle(color: HwGarageColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 8,
              children: ['All', 'Mint', 'Good', 'Played'].map((c) {
                final isSel = _condition == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: isSel,
                  onSelected: (sel) {
                    if (sel) setState(() => _condition = c);
                  },
                  selectedColor: HwGarageColors.primary,
                  backgroundColor: HwGarageColors.background,
                  labelStyle: TextStyle(color: isSel ? Colors.white : HwGarageColors.textSecondary),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 20.0),
            const Text(
              "Packaging",
              style: TextStyle(color: HwGarageColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 8,
              children: ['All', 'Carded', 'Loose'].map((p) {
                final isSel = _packaging == p;
                return ChoiceChip(
                  label: Text(p),
                  selected: isSel,
                  onSelected: (sel) {
                    if (sel) setState(() => _packaging = p);
                  },
                  selectedColor: HwGarageColors.primary,
                  backgroundColor: HwGarageColors.background,
                  labelStyle: TextStyle(color: isSel ? Colors.white : HwGarageColors.textSecondary),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 24.0),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        Get.find<GarageController>().resetFilters();
                        Get.back();
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: HwGarageColors.cardBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text("Reset", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.find<GarageController>().applyFilters(
                          series: _series,
                          condition: _condition,
                          packaging: _packaging,
                          sort: _sortBy,
                        );
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HwGarageColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text("Apply", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
