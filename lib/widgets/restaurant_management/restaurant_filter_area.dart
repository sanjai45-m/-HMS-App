import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:hms_backoffice/widgets/restaurant_management/sort_bottomsheet.dart';
import 'restaurant_management_controller.dart';

class RestaurantFilterArea extends StatelessWidget {
  final RestaurantManagementController controller;
  final bool isTablet;

  const RestaurantFilterArea({
    super.key,
    required this.controller,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle ddHint = TextStyle(
      fontSize: isTablet ? 7.sp : 13.sp,
      color: const Color(0xFF121319),
      height: isTablet ? 18 / 11 : 20 / 13,
      fontWeight: FontWeight.w400,
    );

    final TextStyle ddItem = TextStyle(
      fontSize: isTablet ? 7.sp : 13.sp,
      color: const Color(0xFF121319),
      fontWeight: FontWeight.w400,
      height: isTablet ? 18 / 11 : 20 / 13,
    );

    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(15.w, 12.h, 15.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Create and control all restaurant activities, including food items, pricing, discounts, and stock tracking.",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF303030),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _showSortBottomSheet(context),
                child: Container(
                  height: isTablet ? 22.h : 30.h,
                  width: isTablet ? 22.w : 30.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                  child: Image.asset('assets/images/sort.png'),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              SizedBox(
                height: isTablet ? 28.h : 30.h,
                width: isTablet ? 90.w : 110.w,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    value: controller.selectedStatus,
                    hint: Text("By Status", style: ddHint),
                    selectedItemBuilder: (context) {
                      return ["By Status", "Active", "Inactive"]
                          .map(
                            (item) => Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                item,
                                overflow: TextOverflow.ellipsis,
                                style: ddItem,
                              ),
                            ),
                          )
                          .toList();
                    },
                    items: [
                      DropdownMenuItem(
                        value: "By Status",
                        child: Text("By Status", style: ddItem),
                      ),
                      DropdownMenuItem(
                        value: "Active",
                        child: Text("Active", style: ddItem),
                      ),
                      DropdownMenuItem(
                        value: "Inactive",
                        child: Text("Inactive", style: ddItem),
                      ),
                    ],
                    onChanged: (value) {
                      controller.updateStatus(value);
                    },
                    buttonStyleData: ButtonStyleData(
                      height: isTablet ? 28.h : 30.h,
                      width: isTablet ? 90.w : 110.w,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9F9),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: const Color(0xFFE3E3E3),
                          width: 1,
                        ),
                      ),
                    ),
                    iconStyleData: IconStyleData(
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: isTablet ? 10.sp : 18.sp,
                        color: const Color(0xFF707070),
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: 180.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: const Color(0xFFE3E3E3),
                          width: 1,
                        ),
                      ),
                    ),
                    menuItemStyleData: MenuItemStyleData(
                      height: 36.h,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) => SortBottomSheet(controller: controller),
    );
  }
}
