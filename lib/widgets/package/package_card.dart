import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/package/package_response_model.dart';
import '../../views/package/package_detail_screen.dart';

class PackageCard extends StatelessWidget {
  final PackageModel package;
  final bool canEditAndDelete;

  const PackageCard({super.key, required this.package,required this.canEditAndDelete,});

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final hasDiscount = package.discountPrice > 0;
    final Color statusColor = package.status == true
        ? const Color(0xFF2E7D32)
        : const Color(0xFFB3261E);
    final Color statusBg = package.status == true
        ? const Color(0xFFE8F5E9)
        : const Color(0xFFFFEBEE);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PackageDetailScreen(
              package: package,  canEditAndDelete: canEditAndDelete,
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🖼️ Package Image
            Container(
              width: isTablet ? 60.w : 70.w,
              height: isTablet ? 50.h : 60.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x1A000000),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: -2,
                  ),
                  BoxShadow(
                    color: const Color(0x1A000000),
                    offset: const Offset(0, 4),
                    blurRadius: 6,
                    spreadRadius: -1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: package.images.isNotEmpty
                    ? Image.network(
                        package.images.first.fullImageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                                strokeWidth: 2,
                                color: const Color(0xFF75985E),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            SizedBox(width: 16.w),

            // 🧾 Package Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Row 1: Name + Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          package.name,
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A1A1A),
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        "₹ ${package.totalAmountWithTax}",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E7D32),
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Row 2: Subtitle + Original Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          package.subtitle,
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF666666),
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // if (hasDiscount) ...[
                      //   SizedBox(width: 8.w),
                      //   Text(
                      //     "₹ ${package.price.toStringAsFixed(0)}",
                      //     style: TextStyle(
                      //       fontSize: 11.sp,
                      //       color: const Color(0xFF999999),
                      //       decoration: TextDecoration.lineThrough,
                      //       decorationColor: const Color(0xFF999999),
                      //       height: 1,
                      //     ),
                      //   ),
                      // ],
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Row 3: Duration + Discount + Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left: Duration + Discount Info
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              color: const Color(0xFFF57C00),
                              size: isTablet ? 11.sp : 13.sp,
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Text(
                                package.duration,
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 11.sp,
                                  color: const Color(0xFF424242),
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // if (hasDiscount) ...[
                            //   SizedBox(width: 10.w),
                            //   Image.asset(
                            //     'assets/images/discount.png',
                            //     width: 13.w,
                            //     height: 13.h,
                            //     color: const Color(0xFF7B61FF),
                            //     fit: BoxFit.contain,
                            //   ),
                            //   SizedBox(width: 4.w),
                            //   Text(
                            //     "${package.discountPrice.toStringAsFixed(0)}%",
                            //     style: TextStyle(
                            //       fontSize: 11.sp,
                            //       fontWeight: FontWeight.w600,
                            //       color: const Color(0xFF7B61FF),
                            //     ),
                            //   ),
                            // ],
                          ],
                        ),
                      ),
                      // Right: Status Badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          package.status == true ? "Active" : "Inactive",
                          style: TextStyle(
                            color: statusColor,
                            fontSize: isTablet ? 7.sp : 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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
