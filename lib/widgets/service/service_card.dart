import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/service/get_service_model.dart';
import '../../views/service/service_detail_screen.dart';

class ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final bool canEditAndDelete;
  const ServiceCard({super.key, required this.service,required this.canEditAndDelete,});

  Color get _statusBg =>
      service.status ? const Color(0xFFE9F9E5) : const Color(0xFFFFE5E5);
  Color get _statusBorder =>
      service.status ? const Color(0xFFB7E5AF) : const Color(0xFFF2CDCD);
  Color get _statusText =>
      service.status ? const Color(0xFF2E7D32) : const Color(0xFFB3261E);


  String get _statusDisplay => service.statusText;
  double get _priceWithTax => service.totalPrice;


  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ServiceDetailScreen(service: service, canEditAndDelete: canEditAndDelete,),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 5.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: isTablet ? 8.h :12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    service.serviceName,
                    style: TextStyle(
                      fontSize:isTablet ? 8.sp :12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF121319),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: _statusBg,
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: _statusBorder),
                  ),
                  child: Text(
                    _statusDisplay,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp :10.sp,
                      fontWeight: FontWeight.w600,
                      color: _statusText,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Text(
                  '$_priceWithTax', // Use total price instead of base price
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp :12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                SizedBox(width: 8.w),
                if (service.isFreeService) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F9E5),
                      borderRadius: BorderRadius.circular(4.r),
                      border: Border.all(color: const Color(0xFFB7E5AF)),
                    ),
                    child: Text(
                      "Free Service",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp :8.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              service.serviceCategoryName,
              style: TextStyle(
                fontSize:isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFE85829),
              ),
            ),
            if (service.description.isNotEmpty) ...[
              SizedBox(height: 5.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      service.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp :12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF666666),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
