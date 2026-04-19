import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget sortRow({
  required String title,
  required String field,
  required String ascText,
  required String descText,
  required String? selectedOrderBy,
  required String? selectedOrder,
  required void Function(String by, String ord) onChange,
}) {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  final isSelected = selectedOrderBy == field;
  final nextOrder = isSelected
      ? (selectedOrder == 'asc' ? 'desc' : 'asc')
      : 'asc';

  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: () => onChange(field, nextOrder),
      child: Ink(
        height: isTablet ? 26.h : 30.h,
        padding: EdgeInsets.only(left: 10.w, right: 8.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF121319),
                fontWeight: FontWeight.w400,
              ),
            ),
            Row(
              children: [
                Text(
                  isSelected
                      ? (selectedOrder == 'desc' ? descText : ascText)
                      : "",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF90929E),
                    height: 1.1,
                  ),
                ),
                SizedBox(width: 4.w),
                if (isSelected)
                  Icon(
                    selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: isTablet ? 10.sp : 14.sp,
                    color: const Color(0xFF90929E),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
