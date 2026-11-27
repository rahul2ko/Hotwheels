import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class StatCardWidget extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const StatCardWidget({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 10.0),
        decoration: BoxDecoration(
          color: HwGarageColors.surface,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: HwGarageColors.cardBorder),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20.0,
              color: HwGarageColors.primary,
            ),
            const SizedBox(height: 6.0),
            Text(
              value,
              style: const TextStyle(
                color: HwGarageColors.textPrimary,
                fontSize: 18.0,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              label,
              style: const TextStyle(
                color: HwGarageColors.textSecondary,
                fontSize: 11.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
