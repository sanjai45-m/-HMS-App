import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FilterDropdowns extends StatelessWidget {
  final String hint;
  final String? selectedValue;
  final Function(String?) onChanged;
  final double width;
  final List<String> items;

  const FilterDropdowns({
    super.key,
    required this.hint,
    required this.selectedValue,
    required this.onChanged,
    required this.width,
    this.items = const [], // Default empty list
    this.isTablet = false,
  });

  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: PopupMenuButton<String>(
        offset: const Offset(0, 35),
        constraints: BoxConstraints(minWidth: width, maxWidth: width),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
        color: Colors.white,
        elevation: 4,
        padding: EdgeInsets.zero,
        itemBuilder: (BuildContext context) {
          if (items.isEmpty) {
            // Return default options if no items provided
            return [
              PopupMenuItem(
                value: 'All',
                height: 35.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: const Text('All'),
              ),
              PopupMenuItem(
                value: 'Option 1',
                height: 35.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: const Text('Option 1'),
              ),
              PopupMenuItem(
                value: 'Option 2',
                height: 35.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: const Text('Option 2'),
              ),
            ];
          }

          // Build menu items from the provided list
          return items.map((item) {
            return PopupMenuItem(
              value: item,
              height: 35.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(
                item,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: const Color(0xFF45474C),
                ),
              ),
            );
          }).toList();
        },
        onSelected: onChanged,
        child: Container(
          height: 30.h,
          padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedValue ?? hint,
                  style: TextStyle(
                    color: const Color(0xFF45474C),
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: selectedValue != null ? FontWeight.w500 : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF45474C), size: 18),
            ],
          ),
        ),
      ),
    );
  }
}