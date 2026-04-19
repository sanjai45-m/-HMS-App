import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'restaurant_management_controller.dart';

class SortBottomSheet extends StatefulWidget {
  final RestaurantManagementController controller;

  const SortBottomSheet({super.key, required this.controller});

  @override
  State<SortBottomSheet> createState() => _SortBottomSheetState();
}

class _SortBottomSheetState extends State<SortBottomSheet> {
  String? selectedOrderBy;
  String? selectedOrder;

  @override
  void initState() {
    super.initState();
    selectedOrderBy = widget.controller.selectedOrderBy;
    selectedOrder = widget.controller.selectedOrder;
  }

  bool get isTablet => MediaQuery.of(context).size.width > 600;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: isTablet ? -48.h : -55.h,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(isTablet ? 18.r : 22.5.r),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: isTablet ? 32.w : 45.w,
                height: isTablet ? 32.h : 45.h,
                decoration: const BoxDecoration(
                  color: Color(0xFF484640),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: isTablet ? 10.sp : 16.sp,
                  ),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(13.r),
                  ),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12.w : 18.w,
                  vertical: isTablet ? 8.h : 15.h,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/sort.png',
                                width: isTablet ? 14.w : 18.w,
                                height: isTablet ? 14.h : 18.h,
                              ),
                              SizedBox(width: isTablet ? 4.w : 6.w),
                              Text(
                                "Sort By",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(6.r),
                            onTap: () => Navigator.pop(context),
                            child: Padding(
                              padding: EdgeInsets.all(isTablet ? 5.w : 6.w),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 12.w : 20.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isTablet ? 12.h : 18.h),
                      _buildSortRow(
                        title: "Restaurant Name",
                        field: "restaurantName",
                        ascText: "A to Z",
                        descText: "Z to A",
                      ),
                      SizedBox(height: isTablet ? 5.h : 6.h),
                      _buildSortRow(
                        title: "Created Date",
                        field: "createdDate",
                        ascText: "Old to New",
                        descText: "New to Old",
                      ),
                      SizedBox(height: isTablet ? 8.h : 8.h),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  isTablet ? 12.w : 18.w,
                  isTablet ? 6.h : 10.h,
                  isTablet ? 12.w : 18.w,
                  isTablet ? 8.h : 12.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      offset: Offset(0, -3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Selected Sorting",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            color: const Color(0xFF90929E),
                          ),
                        ),
                        SizedBox(height: isTablet ? 1.h : 3.h),
                        Row(
                          children: [
                            Text(
                              selectedOrderBy == 'name'
                                  ? "Restaurant Name"
                                  : selectedOrderBy == 'createdDate'
                                  ? "Created Date"
                                  : "None",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: isTablet ? 4.w : 6.w),
                            if (selectedOrderBy != null)
                              Text(
                                selectedOrder == 'asc'
                                    ? (selectedOrderBy == 'name'
                                          ? "A–Z"
                                          : "Old–New")
                                    : (selectedOrderBy == 'name'
                                          ? "Z–A"
                                          : "New–Old"),
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: Colors.black.withOpacity(0.6),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        widget.controller.updateSorting(
                          selectedOrderBy,
                          selectedOrder,
                        );
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: isTablet ? 26.h : 34.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 16.w : 20.w,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF75985E),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Center(
                          child: Text(
                            "Apply",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 7.sp : 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSortRow({
    required String title,
    required String field,
    required String ascText,
    required String descText,
  }) {
    final isSelected = selectedOrderBy == field;
    final nextOrder = isSelected
        ? (selectedOrder == 'asc' ? 'desc' : 'asc')
        : 'asc';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: () => setState(() {
          selectedOrderBy = field;
          selectedOrder = nextOrder;
        }),
        child: Ink(
          width: double.infinity,
          height: isTablet ? 30.h : 35.h,
          padding: EdgeInsets.only(
            left: isTablet ? 8.w : 10.w,
            right: isTablet ? 6.w : 8.w,
          ),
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
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: const Color(0xFF121319),
                ),
              ),
              Row(
                children: [
                  Text(
                    isSelected
                        ? (selectedOrder == 'desc' ? descText : ascText)
                        : "",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF90929E),
                      height: 1.1,
                    ),
                  ),
                  SizedBox(width: isTablet ? 2.w : 4.w),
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
}
