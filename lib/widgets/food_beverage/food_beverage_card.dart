import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/food_beverage/food_beverage_model.dart';
import '../../views/food_beverage/food_beverage_detail_screen.dart';

class FoodBeverageCard extends StatefulWidget {
  final FoodBeverageModel item;
  final int? restaurantid;
  final bool canEditAndDelete;

  const FoodBeverageCard({super.key, required this.item, this.restaurantid,required this.canEditAndDelete,});

  @override
  State<FoodBeverageCard> createState() => _FoodBeverageCardState();
}

class _FoodBeverageCardState extends State<FoodBeverageCard> {
  Color get _statusBg => widget.item.status == "Active"
      ? const Color(0xFFF4FFF1)
      : const Color(0xFFFFF1F1);

  Color get _statusBorder => widget.item.status == "Active"
      ? const Color(0xFFD7F2CD)
      : const Color(0xFFF8C8C8);

  Color get _statusText => widget.item.status == "Active"
      ? const Color(0xFF1FA155)
      : const Color(0xFFD32F2F);
  double get discountedPrice =>
      widget.item.price -
      (widget.item.price * (widget.item.discountPercent / 100));
  double get taxPercentage {
    if (widget.item.taxmapping == null) return 0.0;
    return widget.item.taxmapping!.fold(
      0.0,
      (sum, e) => sum + (e.percentage ?? 0.0),
    );
  }

  double get taxAmount => discountedPrice * taxPercentage / 100;
  double get discountedPricewithTax => discountedPrice + taxAmount;

  Widget _buildImage() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final imagePath = widget.item.imageAsset;

    if (imagePath.startsWith('http')) {
      // Network image
      return Image.network(
        '$imagePath',
        width: isTablet ? 70.w : 80.w,
        height: isTablet ? 62.h : 70.h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Fallback widget if image fails to load
          return Container(
            width: isTablet ? 70.w : 80.w,
            height: isTablet ? 62.h : 70.h,
            color: Colors.grey[300],
            child: Icon(Icons.fastfood, color: Colors.grey[500]),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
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
      );
    } else {
      // Local asset image
      return Image.asset(
        imagePath,
        width: isTablet ? 70.w : 80.w,
        height: isTablet ? 62.h : 70.h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Fallback widget if asset fails to load
          return Container(
            width: isTablet ? 70.w : 80.w,
            height: isTablet ? 62.h : 70.h,
            color: Colors.grey[300],
            child: Icon(Icons.fastfood, color: Colors.grey[500]),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        print('restaurantid is ${widget.restaurantid}');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodBeverageDetailScreen(
              restaurantid: widget.restaurantid,
              imageAsset: widget.item.imageAsset,
              name: widget.item.name,
              restaurant: widget.item.hotelName,
              status: widget.item.status,
              price: widget.item.price,
              discountPercent: widget.item.discountPercent,
              quantity: widget.item.quantity,
              category: widget.item.category,
              description: widget.item.description,
              createdon: widget.item.createddt,
              lastupdatedon: widget.item.lastupdt,
              foodtype: widget.item.foodtype!,
              foodbeverageid: widget.item.foodbeverageid,
              taxwithdiscountprice: widget.item.priceAfterTax,
              calories: widget.item.calories,
              taxmapping: widget.item.taxmapping,
              isVegg: widget.item.isVeg,
              canEditAndDelete: widget.canEditAndDelete,
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 25,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: _buildImage(),
                ),

                SizedBox(width: 12.w),

                // TEXT COLUMN
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 2.h),

                      // NAME
                      Text(
                        widget.item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF121319),
                          letterSpacing: 0.3,
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // CATEGORY
                      Text(
                        widget.item.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: const Color(0xFF797979),
                        ),
                      ),

                      SizedBox(height: 4.h), // ← Moved price higher
                      // PRICE ROW
                      Row(
                        children: [
                          Text(
                            "₹ ${widget.item.priceAfterTax}",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1FA155),
                            ),
                          ),
                          if (widget.item.discountPercent > 0) ...[
                            SizedBox(width: 6.w),
                            Text(
                              "₹ ${widget.item.price.toStringAsFixed(0)}",
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 10.sp,
                                color: const Color(0xFF9E9E9E),
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),

                      SizedBox(height: 2.h), // ← Hotel row now higher
                      // HOTEL + DISCOUNT + QUANTITY
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/hotel.png",
                            width: isTablet ? 12.w : 14.w,
                            height: isTablet ? 12.h : 14.h,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            flex: 3,
                            child: Text(
                              widget.item.hotelName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 9.sp,
                                color: const Color(0xFF5F5F5F),
                              ),
                            ),
                          ),

                          Image.asset(
                            "assets/images/discount.png",
                            width: isTablet ? 12.w : 14.w,
                            height: isTablet ? 12.h : 14.h,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            "${widget.item.discountPercent.toStringAsFixed(0)}%",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 9.sp,
                              color: const Color(0xFF5F5F5F),
                            ),
                          ),

                          SizedBox(width: 8.w),

                          Image.asset(
                            "assets/images/quantity.png",
                            width: isTablet ? 12.w : 14.w,
                            height: isTablet ? 12.h : 14.h,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            widget.item.quantity.toString().padLeft(2, '0'),
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 9.sp,
                              color: const Color(0xFF5F5F5F),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ACTIVE BADGE
            Positioned(
              top: 8.h,
              right: 8.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _statusBg,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: _statusBorder, width: 1),
                ),
                child: Text(
                  widget.item.status,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    fontWeight: FontWeight.w600,
                    color: _statusText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
