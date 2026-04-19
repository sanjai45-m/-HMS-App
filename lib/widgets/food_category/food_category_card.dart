import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/food_category/food_category_model.dart';
import '../../views/food_catageory/food_category_detail.dart';

class FoodCategoryCard extends StatelessWidget {
  final FoodCategoryModel foodCategory;
  final String hotelAsset;
  final bool canEditAndDelete;

  const FoodCategoryCard({
    super.key,
    required this.foodCategory,
    required this.hotelAsset,
    required this.canEditAndDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FoodCategoryDetailScreen(
                  foodCategory: foodCategory,
                  hotelAsset: hotelAsset,
                  canEditAndDelete: canEditAndDelete,
                ),
              ),
            );
          },
          child: Container(
            margin: EdgeInsets.only(bottom: isTablet ? 5.h : 3.h),
            padding: EdgeInsets.fromLTRB(
              isTablet ? 12.w : 11.w,
              isTablet ? 8.h : 8.h,
              isTablet ? 12.w : 11.w,
              isTablet ? 8.h : 8.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: CachedNetworkImage(
                    imageUrl: foodCategory.fullImageUrl,
                    width: isTablet ? 45.w : 50.w,
                    height: isTablet ? 45.w : 50.h,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: isTablet ? 45.w : 50.w,
                      height: isTablet ? 45.w : 50.h,
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.fastfood,
                        size: isTablet ? 20.w : 24.w,
                        color: Colors.grey[400],
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: isTablet ? 45.w : 50.w,
                      height: isTablet ? 45.w : 50.h,
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.fastfood,
                        size: isTablet ? 20.w : 24.w,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                ),

                SizedBox(width: isTablet ? 10.w : 12.w),

                // ---------------- NAME + RESTAURANT ----------------
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // NAME
                      Text(
                        foodCategory.foodCategoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF121319),
                          height: 1.1,
                        ),
                      ),

                      SizedBox(height: isTablet ? 3.h : 4.h),

                      Row(
                        children: [
                          // ------------ HOTEL ICON ------------
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3.r),
                            child: Image.asset(
                              hotelAsset,
                              width: isTablet ? 12.w : 15.w,
                              height: isTablet ? 12.h : 15.h,
                              fit: BoxFit.contain,
                            ),
                          ),

                          SizedBox(width: isTablet ? 2.w : 6.w),

                          Expanded(
                            child: Text(
                              foodCategory.restaurantName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF5F5F5F),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ---------------- STATUS BADGE ----------------
                Container(
                  height: isTablet ? 20.h : 24.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 6.w : 8.w,
                    vertical: isTablet ? 1.5.h : 2.h,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: foodCategory.statusBackgroundColor,
                    border: Border.all(color: foodCategory.statusBorderColor, width: 1),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Text(
                    foodCategory.statusText,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      fontWeight: FontWeight.w500,
                      color: foodCategory.statusColor,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}