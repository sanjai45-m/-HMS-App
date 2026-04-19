import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';

Widget fixedImage(String imgPath) {
  // If no image path provided or it's empty, show placeholder
  if (imgPath.isEmpty) {
    return _buildPlaceholder();
  }

  String imageUrl = imgPath;

  if (!imgPath.startsWith('http://') && !imgPath.startsWith('https://')) {
    imageUrl = '${BaseUrl.imageUrl}$imgPath'.trim();
  }

  return ClipRRect(
    borderRadius: BorderRadius.circular(16.r),
    child: Image.network(
      imageUrl,
      width: 76.w,
      height: 76.h,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder();
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildLoadingPlaceholder();
      },
    ),
  );
}

Widget _buildPlaceholder() {
  return Container(
    width: 76.w,
    height: 76.h,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16.r),
      color: const Color(0xFFF5F5F5),
    ),
    child: Icon(Icons.restaurant, size: 30.sp, color: const Color(0xFF9E9E9E)),
  );
}

Widget _buildLoadingPlaceholder() {
  return Container(
    width: 76.w,
    height: 76.h,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16.r),
      color: const Color(0xFFF5F5F5),
    ),
    child: Center(
      child: SizedBox(
        width: 20.w,
        height: 20.h,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF75985E)),
        ),
      ),
    ),
  );
}
