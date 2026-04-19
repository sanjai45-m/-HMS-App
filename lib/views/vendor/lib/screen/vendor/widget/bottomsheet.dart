import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/sortlisttile.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart';

class MyBottomSheet extends StatefulWidget {
  final String selectedcategory;
  final String selectedfilter;
  const MyBottomSheet({
    super.key,
    required this.selectedcategory,
    required this.selectedfilter,
  });

  @override
  State<MyBottomSheet> createState() => _MyBottomSheetState();
}

class _MyBottomSheetState extends State<MyBottomSheet> {
  String selectedCategory = "";
  String selectedFilter = "";
  @override
  void initState() {
    selectedCategory = widget.selectedcategory;
    selectedFilter = widget.selectedfilter;
    super.initState();
  }

  void togglevendor() {
    setState(() {
      selectedCategory = "vendor";
      selectedFilter = "AtoZ";
    });
  }

  void togglePerson() {
    setState(() {
      selectedCategory = "person";
      selectedFilter = "AtoZ";
    });
  }

  void togglePrice() {
    setState(() {
      selectedCategory = "price";
      selectedFilter = "lowToHigh";
    });
  }

  void togglecreatedDt() {
    setState(() {
      selectedCategory = "createdDt";
      selectedFilter = "lowToHigh";
    });
  }

  void toggleFilterVendor() {
    setState(() {
      selectedFilter = selectedFilter == "AtoZ" ? "ZtoA" : "AtoZ";
    });
  }

  void toggleFilterPerson() {
    setState(() {
      selectedFilter = selectedFilter == "AtoZ" ? "ZtoA" : "AtoZ";
    });
  }

  void toggleFilterPrice() {
    setState(() {
      selectedFilter = selectedFilter == "lowToHigh"
          ? "highToLow"
          : "lowToHigh";
    });
  }

  void toggleFiltercreateddt() {
    setState(() {
      selectedFilter = selectedFilter == "lowToHigh"
          ? "highToLow"
          : "lowToHigh";
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      height: isTablet ? 325.h : 423.h,
      width: MediaQuery.sizeOf(context).height,

      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            Container(
              height: isTablet ? 50.h : 70.h,
              color: Colors.transparent,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: CircleAvatar(
                  radius: isTablet ? 18.r : 23.r,
                  backgroundColor: Color(0xFF484640),
                  child: Center(
                    child: Icon(
                      Icons.close_rounded,
                      size: isTablet ? 15.sp : 10.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              height: isTablet ? 285.h : 368.h,
              width: isTablet ? double.infinity : 402.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Container(
                    height: isTablet ? 36.h : 46.h,
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            SizedBox(width: 10.w),
                            Image(
                              image: AssetImage('assets/images/sort.png'),
                              height: isTablet ? 12.h : 20.h,
                              width: isTablet ? 12.w : 20.w,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              'Sort By',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 10.w),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.close,
                              size: isTablet ? 14.w : 16.w,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Padding(
                    padding: const EdgeInsets.only(left: 10.0,right: 10),
                    child: SizedBox(
                      height: isTablet ? 155.h : 174.h,
                      width: double.infinity,
                      child: Column(
                        children: [
                          sortlisttile(
                            togglevendor,
                            'Vendor Name',
                            'A to Z',
                            'Z to A',
                            selectedCategory == "vendor",
                            selectedFilter == "ZtoA",
                            toggleFilterVendor,
                          ),
                          SizedBox(height: 8.h),
                          sortlisttile(
                            togglePerson,
                            'Contact Person',
                            'A to Z',
                            'Z to A',
                            selectedCategory == "person",
                            selectedFilter == "ZtoA",
                            toggleFilterPerson,
                          ),
                          SizedBox(height: 8.h),
                          sortlisttile(
                            togglePrice,
                            'Pending Amount',
                            'low to high',
                            'high to low',
                            selectedCategory == "price",
                            selectedFilter == "highToLow",
                            toggleFilterPrice,
                          ),
                          SizedBox(height: 8.h),
                          sortlisttile(
                            togglecreatedDt,
                            'Created Date',
                            'low to high',
                            'high to low',
                            selectedCategory == "createdDt",
                            selectedFilter == "highToLow",
                            toggleFiltercreateddt,
                          ),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: isTablet ? 55.h : 75.h,
                    width: double.infinity,
                    child: Column(
                      children: [
                        Divider(color: Color(0xFFF4F4F6), thickness: 2),
                        SizedBox(height: 14.h),
                        Container(
                          height: isTablet ? 32.h : 41.h,
                          child: Row(
                            children: [
                              SizedBox(width: 24.w),
                              Container(
                                height: isTablet ? 32.h : 41.h,
                                width: isTablet ? 130.w : 155.w,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Selected Sorting',
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: Color(0xFF90929E),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    Text(
                                      selectedCategory == "vendor"
                                          ? (selectedFilter == "ZtoA"
                                          ? 'Vendor Name  Z to A'
                                          : 'Vendor Name  A to Z')
                                          : selectedCategory == "person"
                                          ? (selectedFilter == "ZtoA"
                                          ? 'Contact Person  Z to A'
                                          : 'Contact Person  A to Z')
                                          : selectedCategory == "price"
                                          ? (selectedFilter == "highToLow"
                                          ? 'Price  high to low'
                                          : 'Price  low to high')
                                          : selectedCategory == "createdDt"
                                          ? (selectedFilter == "highToLow"
                                          ? 'Created Date  high to low'
                                          : 'Created Date  low to high')
                                          : 'Selected Vendor Name',
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: Color(0xFF020202),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Spacer(),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pop(context, {
                                    'category': selectedCategory,
                                    'filter': selectedFilter,
                                  });
                                },
                                child: Container(
                                  width: isTablet ? 90.w : 105.w,
                                  height: isTablet ? 28.h : 41.h,
                                  decoration: BoxDecoration(
                                    color: Apptheme.appbarbackgroundcolor,
                                    borderRadius: BorderRadius.circular(5.r),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Apply',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 24.w),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
