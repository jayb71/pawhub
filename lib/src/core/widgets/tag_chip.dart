import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class TagChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  const TagChip({super.key, required this.label, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label,
          style: TextStyle(color: isSelected ? Colors.white : AppColors.text)),
      backgroundColor:
          isSelected ? AppColors.primaryBlue : AppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
