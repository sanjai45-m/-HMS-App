import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback? onSearchTap;
  final ValueChanged<String>? onChanged;

  const SearchBarWidget({
    super.key,
    required this.controller,
    this.onSearchTap,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: onSearchTap,
      child: SizedBox(
        // Reduced height for tablet (32.h) vs mobile (40.sp)
        height: isTablet ? 32.h : 40.sp, // fixed height to prevent expansion
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(8.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Row(
            children: [
              Image.asset(
                'assets/images/search-line 2.png',
                width: 17.w,
                height: 17.h,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  maxLines: 1, // force single line
                  minLines: 1, // keep height stable
                  textInputAction: TextInputAction.search,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    isDense: true, // tighter vertical metrics
                    border: InputBorder.none,
                    hintText: 'Search for Dishes',
                    // Added hintStyle to reduce hint text size on tablet
                    hintStyle: GoogleFonts.inter(
                      fontWeight: FontWeight.w400,
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: Colors.grey,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 0,
                    ), // center text
                  ),
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w400,
                    // Reduced font size for tablet (8.sp) vs mobile (12.sp)
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF252020),
                  ),
                ),
              ),
              if (controller.text.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.clear, size: 17.w),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(minWidth: 24.w, minHeight: 24.h),
                ),
            ],
          ),
        ),
      ),
    );
  }
}