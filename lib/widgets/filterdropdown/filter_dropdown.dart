import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FilterDropdown extends StatelessWidget {
  final String? hint;
  final List<String> items;
  final String currentValue;
  final ValueChanged<String> onChanged;
  final bool isTablet;
  final double? dropdownWidth;

  const FilterDropdown({
    super.key,
    this.hint,
    required this.items,
    required this.currentValue,
    required this.onChanged,
    required this.isTablet,
    this.dropdownWidth,
  });

  @override
  Widget build(BuildContext context) {
    final uniqueItems = items.toSet().toList();

    final validValue = uniqueItems.contains(currentValue)
        ? currentValue
        : (uniqueItems.isNotEmpty ? uniqueItems.first : null);

    return DropdownButtonHideUnderline(
      child: DropdownButtonFormField2<String>(
        value: validValue,
        isExpanded: true,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.only(left: 1.w, right: 1.w),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.r),
            borderSide: const BorderSide(color: Color(0xffE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.r),
            borderSide: const BorderSide(color: Color(0xffE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.r),
            borderSide: const BorderSide(color: Color(0xFF1B7243), width: 1.5),
          ),
          labelText: hint,
          labelStyle: TextStyle(
            fontSize: isTablet ? 7.sp : 13.sp,
            color: const Color(0xff727A84),
          ),
        ),
        hint: hint != null
            ? Text(
                hint!,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: const Color(0xff727A84),
                ),
              )
            : null,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 14.sp,
          color: Colors.black,
        ),
        iconStyleData: const IconStyleData(
          icon: Icon(Icons.keyboard_arrow_down_rounded),
          iconEnabledColor: Color(0xff727A84),
        ),
        items: uniqueItems.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Tooltip(
              message: item,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  item,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
                ),
              ),
            ),
          );
        }).toList(),
        onChanged: (val) {
          if (val != null) onChanged(val);
        },
        buttonStyleData: ButtonStyleData(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          height: isTablet ? 29.h : 30.h,
        ),
        dropdownStyleData: DropdownStyleData(
          maxHeight: 200.h,
          width: dropdownWidth ?? MediaQuery.of(context).size.width * 0.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          padding: EdgeInsets.zero,
        ),
        menuItemStyleData: MenuItemStyleData(
          height: 40.h,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
