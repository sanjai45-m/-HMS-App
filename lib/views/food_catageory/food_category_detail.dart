import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/food_catageory/food_category_management_screen.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/food_category/food_category_model.dart';
import 'update_food_category.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class FoodCategoryDetailScreen extends StatelessWidget {
  final FoodCategoryModel foodCategory;
  final String hotelAsset;
  final bool canEditAndDelete;

  const FoodCategoryDetailScreen({
    super.key,
    required this.foodCategory,
    required this.hotelAsset,
    required this.canEditAndDelete,
  });

  String _formatDate(DateTime date) {
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;
    return "$day $month $year";
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FoodCategoryManagementScreen()),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final bool isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;
      
          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: GradientAppBar(
              title: "Food Category Details",
              onBack: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const FoodCategoryManagementScreen())
              ),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Container(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleAndEditButton(isTablet, context),
                    const Divider(color: Color(0xFFE0E0E0)),
                    _buildImageWithRestaurant(isTablet),
                    SizedBox(height: 16.h),
                    _buildItem("Food Category", foodCategory.foodCategoryName, isTablet),
                    SizedBox(height: 16.h),
                    _buildItem("Description:", foodCategory.description, isTablet),
                    SizedBox(height: 16.h),
                    _buildStatus(isTablet),
                    SizedBox(height: 18.h),
                    _buildCreatedUpdated(isTablet),
                    SizedBox(height: 15.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }



  Widget _buildTitleAndEditButton(bool isTablet, BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              foodCategory.foodCategoryName,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF121319),
              ),
            ),
          ),
        if(canEditAndDelete)
          ...[
            GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpdateFoodCategoryScreen(
                    foodCategory: foodCategory,
                    canEditAndDelete: canEditAndDelete,
                  ),
                ),
              );
            },
            child: Container(
              height: isTablet ? 24.h : 32.h,
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 10.w : 10.w,
                vertical: isTablet ? 4.h : 6.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/edit.png',
                    width: isTablet ? 10.w : 15.w,
                    height: isTablet ? 10.h : 15.h,
                    color: const Color(0xFF4260BA),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    "Edit",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4260BA),
                    ),
                  ),
                ],
              ),
            ),
          ),]
        ],
      ),
    );
  }

  Widget _buildImageWithRestaurant(bool isTablet) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CachedNetworkImage(
              imageUrl: foodCategory.fullImageUrl,
              width: isTablet ? 50.w : 56.w,
              height: isTablet ? 50.w : 56.w,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: isTablet ? 50.w : 56.w,
                height: isTablet ? 50.w : 56.w,
                color: Colors.grey[200],
                child: Icon(
                  Icons.fastfood,
                  size: isTablet ? 20.w : 24.w,
                  color: Colors.grey[400],
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: isTablet ? 50.w : 56.w,
                height: isTablet ? 50.w : 56.w,
                color: Colors.grey[200],
                child: Icon(
                  Icons.fastfood,
                  size: isTablet ? 20.w : 24.w,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Restaurant Name",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF4B5563),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                foodCategory.restaurantName,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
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

  Widget _buildItem(String title, String value, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF4B5563),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value.isNotEmpty ? value : "No description provided",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF121319),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Status",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF4B5563),
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 5.h,
            ),
            decoration: BoxDecoration(
              color: foodCategory.statusBackgroundColor,
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: foodCategory.statusBorderColor),
            ),
            child: Text(
              foodCategory.statusText,
              style: TextStyle(
                fontSize: isTablet ? 6.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: foodCategory.statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatedUpdated(bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(
            child: _buildInfo(
                "Created On",
                _formatDate(foodCategory.createdDate),
                isTablet
            ),
          ),
          SizedBox(width: 40.w),
          Expanded(
            child: _buildInfo(
                "Last Updated On",
                foodCategory.updatedDate != null
                    ? _formatDate(foodCategory.updatedDate!)
                    : "Not updated",
                isTablet
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(String title, String value, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF4B5563),
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF121319),
          ),
        ),
      ],
    );
  }
}