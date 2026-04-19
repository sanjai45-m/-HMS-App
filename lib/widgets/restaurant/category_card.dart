import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoryCard extends StatelessWidget {
  final String image;
  final String label;
  final bool isTablet;
  final bool isNetworkImage;
  final VoidCallback? onTap;

  const CategoryCard({
    super.key,
    required this.image,
    required this.label,
    this.isTablet = false,
    this.isNetworkImage = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isTablet ? 55.w : 65.w,
            height: isTablet ? 55.w : 65.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: isNetworkImage
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(Icons.fastfood, color: Colors.grey[400]),
                        );
                      },
                    )
                  : Image.asset(image, fit: BoxFit.cover),
            ),
          ),

          SizedBox(
            width: (isTablet ? 55.w : 65.w) + 8.w,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 8.5.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
