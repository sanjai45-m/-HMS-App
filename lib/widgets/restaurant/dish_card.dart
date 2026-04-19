import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../models/food/food_item_model.dart';
import '../../providers/cart/cart_provider.dart';

class DishCard extends StatefulWidget {
  final bool showDiscount;
  final String dishName;
  final String description;
  final String price;
  final String imagePath;
  final String? originalPrice;
  final String? discountPercentage;
  final bool? isVeg;
  final String? calories;
  final bool isNetworkImage;
  final FoodItem foodItem;
  final bool isTablet;

  const DishCard({
    super.key,
    this.showDiscount = false,
    required this.dishName,
    required this.description,
    required this.price,
    required this.imagePath,
    this.originalPrice,
    this.discountPercentage,
    this.isVeg = true,
    this.calories,
    this.isNetworkImage = false,
    required this.foodItem,
    this.isTablet = false,
  });

  @override
  State<DishCard> createState() => _DishCardState();
}

class _DishCardState extends State<DishCard> {
  String _getEncodedImageUrl(String url) {
    try {
      final decodedUrl = Uri.decodeFull(url);
      final encodedUrl = Uri.encodeFull(decodedUrl);
      return encodedUrl;
    } catch (e) {
      print('Error encoding URL: $e');
      return url;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final cartProvider = Provider.of<CartProvider>(context);
    final quantity = cartProvider.getItemQuantity(widget.foodItem);

    final encodedImageUrl =
    // widget.isNetworkImage
    //     ? _getEncodedImageUrl(widget.imagePath)
    //     :
    widget.imagePath;


    return Container(
      width: 374.w,
      margin: EdgeInsets.symmetric(
        horizontal: 14.w,
      ).copyWith(top: 6.h, bottom: 6.h),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0x1F000000),
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: isTablet ? 10.w : 15.w,
                      height: isTablet ? 10.h : 15.h,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: widget.isVeg == true
                              ? Colors.green
                              : Colors.red,
                          width: 1.5.w,
                        ),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                      child: Center(
                        child: Container(
                          width: isTablet ? 4.w : 6.w,
                          height: isTablet ? 4.h : 6.h,
                          decoration: BoxDecoration(
                            color: widget.isVeg == true
                                ? Colors.green
                                : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 5.w),

                    if (widget.showDiscount &&
                        widget.discountPercentage != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 2.h,
                          horizontal: 5.w,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBF0BB),
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                        child: Text(
                          widget.discountPercentage!,
                          style: GoogleFonts.inter(
                            fontSize: isTablet ? 7.sp : 9.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                            height: 1.0,
                          ),
                        ),
                      ),

                    if (widget.calories != null) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 2.h,
                          horizontal: 5.w,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E8),
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                        child: Text(
                          widget.calories!,
                          style: GoogleFonts.inter(
                            fontSize: isTablet ? 7.sp : 9.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF00A651),
                            height: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 5.h),

                Text(
                  widget.dishName,
                  style: GoogleFonts.inter(
                    fontSize: isTablet ? 7.sp : 14.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    height: 1.0,
                    letterSpacing: 0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),

                Text(
                  widget.description,
                  style: GoogleFonts.inter(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[700],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 5.h),

                _buildPriceSection(isTablet),
              ],
            ),
          ),
          SizedBox(width: 7.w),

          _buildImageSection(quantity, cartProvider, encodedImageUrl, isTablet),
        ],
      ),
    );
  }

  Widget _buildPriceSection(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showDiscount && widget.originalPrice != null)
          Row(
            children: [
              Text(
                widget.originalPrice!,
                style: GoogleFonts.inter(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              SizedBox(width: 5.w),
            ],
          ),
        Text(
          widget.price,
          style: GoogleFonts.inter(
            fontSize: isTablet ? 8.sp : 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF00A651),
          ),
        ),
      ],
    );
  }

  Widget _buildImageSection(
      int quantity,
      CartProvider cartProvider,
      String imageUrl,
      bool isTablet,
      ) {
    final double imageHeight = isTablet ? 70.h : 94.h;
    final double imageWidth = isTablet ? 85.w : 126.w;
    final double quantityWidth = isTablet ? 50.w : 83.w;
    final double quantityHeight = isTablet ? 20.h : 27.h;

    return SizedBox(
      width: imageWidth,
      height: imageHeight + (quantityHeight / 2) + 5.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15.r),
              child: widget.imagePath !=null
                  ?
              Image.network(
                imageUrl,
                width: imageWidth,
                height: imageHeight,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  print('Image loading error: $error');
                  return Container(
                    width: imageWidth,
                    height: imageHeight,
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.fastfood,
                      size: isTablet ? 20.sp : 30.sp,
                      color: Colors.grey[400],
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: imageWidth,
                    height: imageHeight,
                    color: Colors.grey[200],
                    child: Center(
                      child: SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    ),
                  );
                },
                headers: {'Accept': 'image/*'},
              )
                  : Image.asset(
                imageUrl,
                width: imageWidth,
                height: imageHeight,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: imageWidth,
                    height: imageHeight,
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.fastfood,
                      size: isTablet ? 20.sp : 30.sp,
                      color: Colors.grey[400],
                    ),
                  );
                },
              ),
            ),
          ),

          Positioned(
            top: imageHeight - (quantityHeight / 2),
            left: (imageWidth - quantityWidth) / 2,
            child: _buildQuantityControl(quantity, cartProvider, isTablet),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControl(int quantity, CartProvider cartProvider, bool isTablet) {
    final bool isOutOfStock = widget.foodItem.quantity == 0;

    return Container(
      width: isTablet ? 50.w : 83.w,
      height: isTablet ? 20.h : 27.h,
      decoration: BoxDecoration(
        color: isOutOfStock ? Colors.grey[300] : Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isOutOfStock ? Colors.grey : const Color(0xFFF36D27),
          width: 1,
        ),
        boxShadow: isOutOfStock
            ? []
            : [
          BoxShadow(
            color: const Color(0x26000000),
            blurRadius: 4.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: isOutOfStock
          ? Center(
        child: Text(
          "Not Available",
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: isTablet ? 6.sp : 9.sp,
            color: Colors.grey[600],
          ),
        ),
      )
          : quantity == 0
          ? GestureDetector(
        onTap: () {
          print("ADD button clicked for ${widget.dishName}");
          cartProvider.addItem(widget.foodItem);
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: Center(
            child: Text(
              "ADD",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: isTablet ? 7.sp : 12.sp,
                color: const Color(0xFFF36D27),
              ),
            ),
          ),
        ),
      )
          : Row(
        children: [
          Expanded(
            flex: 4,
            child: GestureDetector(
              onTap: () => cartProvider.removeItem(widget.foodItem),
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: Icon(
                  Icons.remove,
                  size: isTablet ? 10.sp : 16.sp,
                  color: const Color(0xFFF36D27),
                ),
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                "$quantity",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black,
                ),
              ),
            ),
          ),

          Expanded(
            flex: 4,
            child: GestureDetector(
              onTap: () => cartProvider.addItem(widget.foodItem),
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: Icon(
                  Icons.add,
                  size: isTablet ? 10.sp : 16.sp,
                  color: const Color(0xFFF36D27),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}