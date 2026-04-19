import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';

class RoomCard extends StatelessWidget {
  final String roomName;
  final String roomNumber;
  final String status;
  final String description;
  final String createdOn;
  final String imagePath;

  const RoomCard({
    super.key,
    required this.roomName,
    required this.roomNumber,
    required this.status,
    required this.description,
    required this.createdOn,
    required this.imagePath,
  });

  Color get _statusBg {
    switch (status.toLowerCase()) {
      case "available":
      case "active":
        return const Color(0xFFF4FFF1);
      case "inactive":
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFF1F1F1);
    }
  }

  Color get _statusBorder {
    switch (status.toLowerCase()) {
      case "available":
      case "active":
        return const Color(0xFFD7F2CD);
      case "inactive":
        return const Color(0xFFF8C8C8);
      default:
        return const Color(0xFFE0E0E0);
    }
  }

  Color get _statusText {
    switch (status.toLowerCase()) {
      case "available":
      case "active":
        return const Color(0xFF1FA155);
      case "inactive":
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFF666666);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      margin: EdgeInsets.only(bottom: 11.h),
      padding: EdgeInsets.all(5.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image.network(
              '${BaseUrl.imageUrl}$imagePath',
              width: isTablet ? 50.w : 70.w,
              height: isTablet ? 50.h :55.h,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/rooms.png',
                  width:isTablet ? 50.w : 70.w,
                  height:isTablet ? 50.h :55.h,
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            roomNumber,
                            style: TextStyle(
                              fontSize:isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF1FA155),
                            ),
                          ),
                        ),
                        Container(
                          constraints: BoxConstraints(minWidth: 50.w),
                          padding: EdgeInsets.fromLTRB(5.w, 1.h, 5.w, 1.h),
                          decoration: BoxDecoration(
                            color: _statusBg,
                            borderRadius: BorderRadius.circular(5.r),
                            border: Border.all(color: _statusBorder, width: 1),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize:isTablet ? 7.sp : 9.sp,
                              fontWeight: FontWeight.w500,
                              color: _statusText,
                              height: 20 / 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Transform.translate(
                      offset: Offset(0, -3.h),
                      child: Text(
                        roomName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp :12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF121319),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 1.5.h),
                  child: Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp :11.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF666666),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
