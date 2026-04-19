import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/food/food_item_model.dart';
import 'package:hms_backoffice/views/food_beverage/update_food_beverage.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/food_beverage/food_beverage_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import 'food_beverage_management.dart';

class FoodBeverageDetailScreen extends StatelessWidget {
  final String imageAsset;
  final String name;
  final String restaurant;
  final String calories;
  final String status;
  final double price;
  final double discountPercent;
  final int quantity;
  final int? restaurantid;
  final String category;
  final String description;
  final String createdon;
  final String lastupdatedon;
  final List<FoodType> foodtype;
  final int foodbeverageid;
  final double taxwithdiscountprice;
  final bool isVegg;
  final List<ResponseTaxMapping>? taxmapping;
  final bool canEditAndDelete;
  static const String kDummyDescription =
      "Maintain an organized list of food items with complete details to ensure smooth menu operations and customer satisfaction.";

  static const String kDummyCreatedOn = "31 Oct 2025";
  static const String kDummyUpdatedOn = "31 Oct 2025";

  const FoodBeverageDetailScreen({
    super.key,
    required this.imageAsset,
    required this.name,
    required this.restaurant,
    required this.status,
    required this.price,
    required this.discountPercent,
    required this.quantity,
    required this.category,
    required this.description,
    required this.createdon,
    required this.lastupdatedon,
    required this.foodtype,
    required this.foodbeverageid,
    required this.taxwithdiscountprice,
    required this.calories,
    this.restaurantid,
    this.taxmapping,
    required this.isVegg,
    required this.canEditAndDelete,
  });

  double get discountedPrice => price - (price * (discountPercent / 100));

  Color get _statusBg =>
      status == "Active" ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);

  Color get _statusBorder =>
      status == "Active" ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);

  Color get _statusText =>
      status == "Active" ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);
  String _formatDate(String date) {
    if (date.isEmpty) return "";
    try {
      final DateTime rawdate = DateTime.parse(date);
      const months = [
        "Jan",
        "Feb",
        "Mar",
        "Apr",
        "May",
        "Jun",
        "Jul",
        "Aug",
        "Sep",
        "Oct",
        "Nov",
        "Dec",
      ];
      return "${rawdate.day} ${months[rawdate.month - 1]} ${rawdate.year}";
    } catch (e) {
      return "Invalid Date";
    }
  }

  String get foodTypeNames {
    if (foodtype.isEmpty) return "No food types";
    return foodtype.map((type) => type.foodTypeName ?? 'Unknown').join(', ');
  }

  Widget _buildImage() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final imagePath = imageAsset;

    String cleanUrl = imagePath.trim();

    if (cleanUrl.startsWith('http')) {
      return _buildNetworkImageWidget(cleanUrl, isTablet);
    } else {
      return _buildFallbackImage(isTablet);
    }
  }

  Widget _buildNetworkImageWidget(String url, bool isTablet) {
    return Image.network(
      url,
      width: isTablet ? 70.w : 80.w,
      height: isTablet ? 62.h : 70.h,
      fit: BoxFit.cover,

      cacheWidth: (isTablet ? 70.w : 80.w).toInt(),
      cacheHeight: (isTablet ? 62.h : 70.h).toInt(),

      errorBuilder: (context, error, stackTrace) {
        print('Stack trace: $stackTrace');
        return _buildFallbackImage(isTablet);
      },

      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          print('✅ Image loaded successfully');
          return child;
        }

        return Container(
          width: isTablet ? 70.w : 80.w,
          height: isTablet ? 62.h : 70.h,
          color: Colors.grey[300],
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },

      headers: {'User-Agent': 'Flutter App'},
    );
  }

  Widget _buildFallbackImage(bool isTablet) {
    return Container(
      width: isTablet ? 70.w : 80.w,
      height: isTablet ? 62.h : 70.h,
      color: Colors.grey[300],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Icon(Icons.fastfood, color: Colors.grey[500], size: 30)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FoodBeverageManagementScreen(),
            ),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final bool isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          final double horizontalPad = isTablet ? 40.w : 16.w;

          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),

            appBar: GradientAppBar(
              title: "Food & Beverages Details",
              onBack: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const FoodBeverageManagementScreen(),
                ),
              ),
            ),

            body: SingleChildScrollView(
              child: Container(
                color: Colors.white,
                padding: EdgeInsets.only(bottom: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        10.h,
                        horizontalPad,
                        4.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF121319),
                              ),
                            ),
                          ),
                          if (canEditAndDelete) ...[
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UpdateFoodBeverageScreen(
                                      restaurantid: restaurantid,
                                      initialName: name,
                                      initialPrice: price.toString(),
                                      initialFoodType: foodTypeNames,
                                      initialFoodCategory: category,
                                      initialDescription: description,
                                      initialImage: imageAsset,
                                      foodbeverageid: foodbeverageid,
                                      initialcalories: calories,
                                      foodstatus: status,
                                      price: price,
                                      quantity: quantity,
                                      discountPercent: discountPercent,
                                      createdon: createdon,
                                      lastupdatedon: lastupdatedon,
                                      foodtype: foodtype,
                                      restaurant: restaurant,
                                      taxwithdiscountprice:
                                          taxwithdiscountprice,
                                      initialTaxMappings: taxmapping,
                                      isVegg: isVegg,
                                      canEditAndDelete: canEditAndDelete,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/edit.png',
                                      width: isTablet ? 15.w : 18.w,
                                      height: isTablet ? 10.h : 12.h,
                                      color: const Color.fromARGB(
                                        255,
                                        65,
                                        97,
                                        192,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      "Edit",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF4260BA),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const Divider(color: Color(0xFFE0E0E0), thickness: 1),

                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        10.h,
                        horizontalPad,
                        0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: _buildImage(),
                              ),
                              SizedBox(width: 12.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Restaurant Name",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF4B5563),
                                    ),
                                  ),
                                  Text(
                                    restaurant,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "₹ ${taxwithdiscountprice}",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1FA155),
                                ),
                              ),
                              if (discountPercent > 0)
                                Text(
                                  "₹ ${price.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 10.sp,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildBox(
                              title: "Discount",
                              icon: "assets/images/discount.png",
                              value: "${discountPercent.toStringAsFixed(0)}%",
                              bgColor: const Color(0xFFFFF7ED),
                              borderColor: const Color(0xFFF2994A),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildBox(
                              title: "Quantity",
                              icon: "assets/images/quantity.png",
                              value: "$quantity",
                              bgColor: const Color(0xFFEEF3FF),
                              borderColor: const Color(0xFF475CB2),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),

                    _sectionText(
                      "Food & Beverage Category:",
                      category,
                      horizontalPad,
                    ),

                    if (description.isEmpty) SizedBox(height: 10.h),

                    if (description.isEmpty)
                      _sectionText("Description", description, horizontalPad),

                    SizedBox(height: 10.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Status",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: _statusBg,
                              borderRadius: BorderRadius.circular(5.r),
                              border: Border.all(color: _statusBorder),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 10.sp,
                                fontWeight: FontWeight.w600,
                                color: _statusText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildInfo(
                              "Created On",
                              _formatDate(createdon),
                            ),
                          ),
                          SizedBox(width: 40.w),
                          Expanded(
                            child: _buildInfo(
                              "Last Updated On",
                              lastupdatedon != null
                                  ? _formatDate(lastupdatedon)
                                  : '',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBox({
    required String title,
    required String icon,
    required String value,
    required Color bgColor,
    required Color borderColor,
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4B5563),
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Image.asset(
                icon,
                width: isTablet ? 14.w : 16.w,
                height: isTablet ? 14.h : 16.h,
              ),
              SizedBox(width: 6.w),
              Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF121319),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(String title, String value) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xFF4B5563),
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _sectionText(String title, String value, double pad) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xFF4B5563),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }
}
