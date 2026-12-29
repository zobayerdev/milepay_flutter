import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class FilterOption {
  final String value;
  final String label;

  const FilterOption({required this.value, required this.label});
}

class FilterChipRow extends StatelessWidget {
  final List<FilterOption> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  const FilterChipRow({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(options.length, (index) {
          final option = options[index];
          final isSelected = option.value == selectedValue;

          return Padding(
            padding: EdgeInsets.only(
              right: index == options.length - 1 ? 0 : 8.w,
            ),
            child: InkWell(
              onTap: () => onSelected(option.value),
              borderRadius: BorderRadius.circular(24.r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.c10B981 : AppColors.cFFFFFF,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: isSelected ? AppColors.c10B981 : AppColors.cE5E7EB,
                  ),
                ),
                child: Text(
                  option.label,
                  style: TextFontStyle.textStyle13c141A37Urbanist600.copyWith(
                    color: isSelected ? AppColors.cFFFFFF : AppColors.c344054,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextFontStyle.textStyle16c141A37Urbanist800),
        if (actionLabel != null && onAction != null) ...[
          UIHelper.horizontalSpace(8.w),
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Text(
                actionLabel!,
                style: TextFontStyle.textStyle14c00BC7DUrbanist600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
