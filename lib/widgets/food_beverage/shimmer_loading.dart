import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

Widget buildShimmerLoading() {
  return ListView.builder(
    padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
    physics: const BouncingScrollPhysics(),
    itemCount: 6,
    itemBuilder: (context, index) {
      return Padding(
        padding: EdgeInsets.only(bottom: 10.h),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            width: 382.w,
            height: 106.h, // match FoodBeverageCard height
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 25,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
