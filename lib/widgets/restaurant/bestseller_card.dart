import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';

class BestsellerCard extends StatelessWidget {
  final String title;
  //final String subtitle;
  final double price;
  final double? originalPrice;
  final double? discountPercentage;
  final String image;
  final bool isTablet;
  final VoidCallback? onTap;
  final String imagePath;

  const BestsellerCard({
    super.key,
    required this.title,
    //required this.subtitle,
    required this.price,
    this.originalPrice,
    this.discountPercentage,
    required this.image,
    required this.isTablet,
    this.onTap,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    print("${BaseUrl.imageUrl}$imagePath");
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isTablet ? 120.w : 140.w,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: isTablet ? 4.h : 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              padding: EdgeInsets.all(5.r),
              child: Container(
                height: isTablet ? 120.h : 70.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.network(
                    '${BaseUrl.imageUrl}$imagePath',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: Text(
                            'No Image',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: EdgeInsets.fromLTRB(
                8.w,
                0,
                8.w,
                isTablet ? 2.w : 8.w,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (discountPercentage != null && discountPercentage! > 0)
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        margin: EdgeInsets.all(isTablet ? 2.r : 4.r),
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 4.w : 6.w,
                          vertical: isTablet ? 1.h : 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          '${discountPercentage!.toStringAsFixed(0)}% OFF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 6.sp : 8.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  // Text(
                  //   subtitle,
                  //   style: TextStyle(
                  //     fontSize: isTablet ? 12.sp : 10.sp,
                  //     color: Colors.grey[600],
                  //   ),
                  //   maxLines: 2,
                  //   overflow: TextOverflow.ellipsis,
                  // ),
                  // SizedBox(height: 8.h),
                  Row(
                    children: [
                      Text(
                        '₹${price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      if (originalPrice != null) ...[
                        SizedBox(width: 4.w),
                        Text(
                          '₹${originalPrice!.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 10.sp,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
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

/*
                  image: DecorationImage(
                    image: NetworkImage('${BaseUrl.imageUrl2}/$imagePath'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: EdgeInsets.fromLTRB(
                8.w,
                0,
                8.w,
                8.w,
              ), // Adjust padding to remove top space
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (discountPercentage != null && discountPercentage! > 0)
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        margin: EdgeInsets.all(4.r),
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          '${discountPercentage!.toStringAsFixed(0)}% OFF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 10.sp : 8.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isTablet ? 14.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isTablet ? 12.sp : 10.sp,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Text(
                        '₹${price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: isTablet ? 14.sp : 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      if (originalPrice != null) ...[
                        SizedBox(width: 4.w),
                        Text(
                          '₹${originalPrice!.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: isTablet ? 12.sp : 10.sp,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}*/
