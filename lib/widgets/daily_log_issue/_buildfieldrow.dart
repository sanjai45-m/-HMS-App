import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../core/utils/helpers.dart';

Widget buildRowItem(
  String title, {
  bool isTablet = false,
  bool? iseditable,
  String? createdtime,
  TextEditingController? controller,
  int maxLines = 1,
  String? hint,
  double? maxheight,
  bool isDropdown = false,
  String? dropdownValue,
  List<String>? items,
  Function(String?)? onChanged,
      FocusNode? focusNode,
      bool isRequired = false,
}) {
  return Padding(
    padding: EdgeInsets.only(bottom: isTablet ? 3.h : 4.h),
    child: SizedBox(
      width: isTablet ? 300.w : 341.w,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF4B5563),
                  fontSize: isTablet ? 7.sp : 13.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              if(isRequired == true)...[
              Text(
                '*',
                style: AppTextStyles.baseTextStyle().copyWith(
                  color: const Color(0xffEF4444),
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              )]
            ],
          ),
          SizedBox(height: isTablet ? 3.h : 4.h),
          if (iseditable == false) ...[
            Container(
              height: isTablet ? 24.h : 30.h,
              width: isTablet ? 300.w : 341.w,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(isTablet ? 4.r : 5.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: isTablet ? 6.w : 8.w),
              child: Text(
                createdtime!,
                style: TextStyle(
                  color: const Color(0xFF000000),
                  fontSize: isTablet ? 7.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          if (iseditable == true) ...[
            // ... inside _buildRowItem ...
            if (isDropdown)
              Container(
                height: isTablet ? 24.h : 30.h,
                width: isTablet ? 300.w : 341.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(isTablet ? 4.r : 5.r),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField2<String>(
                    value: dropdownValue,

                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.only(
                        right: isTablet ? 8.w : 16.w,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          isTablet ? 4.r : 5.r,
                        ),
                        borderSide: BorderSide.none

                      ),
//
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                    ),
                    hint: Text(
                      hint ?? 'Select Status',
                      style: AppTextStyles.baseTextStyle().copyWith(
                        fontSize: isTablet ? 7.8.sp : 12.sp,
                        color: const Color(0xff727A84),
                      ),
                    ),
                    style: TextStyle(
                      color: const Color(0xFF4B5563),
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w400,

                    ),
                    items: items?.map((item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        child: Text(
                          item,
                          style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
                        ),
                      );
                    }).toList(),
                    onChanged: onChanged,
                    buttonStyleData: ButtonStyleData(
                      padding: EdgeInsets.only(left: 0, right: 0),
                      // Remove padding here
                      height: isTablet ? 24.h : 30.h,
                    ),
                    iconStyleData: IconStyleData(
                      icon: Icon(Icons.keyboard_arrow_down_rounded),
                      iconEnabledColor: const Color(0xff727A84),
                      iconSize: isTablet ? 16.sp : 20.sp,
                    ),
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: isTablet ? 150.h : 200.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          isTablet ? 8.r : 12.r,
                        ),
                        color: Colors.white,
                      ),
                    ),
                    menuItemStyleData: MenuItemStyleData(
                      height: isTablet ? 32.h : 40.h,
                    ),
                    selectedItemBuilder: (context) {
                      return items!.map((item) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              color: const Color(0xFF4B5563),
                            ),
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              )
            else
              GestureDetector(
                behavior: HitTestBehavior.opaque,  // Makes entire area tappable
                onTap: () {
                  if (focusNode!.hasFocus) {
                    focusNode.unfocus();
                  } else {
                    focusNode.requestFocus();
                  }
                },
                child: SizedBox(
                  height: maxheight,
                  width: isTablet ? 300.w : 341.w,
                  child: IgnorePointer(  // Changed from AbsorbPointer to IgnorePointer
                    ignoring: !focusNode!.hasFocus,  // Ignore only when not focused
                    child: TextFormField(
                      focusNode: focusNode,
                      controller: controller,
                      maxLines: maxLines,
                      style: TextStyle(
                        color: const Color(0xFF4B5563),
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        hintText: hint ?? 'Enter $title',
                        hintStyle: TextStyle(
                          color: const Color(0xFF4B5563),
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(isTablet ? 4.r : 5.r),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: isTablet ? 6.h : 8.h,
                          horizontal: isTablet ? 8.w : 10.w,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    ),
  );
}
