import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OtaCard extends StatelessWidget {
  final String name;
  final int rooms;
  final Widget revenue;
  final Widget collected;
  final Widget pending;
  final Widget commission;
  final Widget net;
  final Widget gst;

  const OtaCard({
    super.key,
    required this.name,
    required this.rooms,
    required this.revenue,
    required this.collected,
    required this.pending,
    required this.commission,
    required this.net,
    required this.gst,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE0E4F2)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _logo(),
              SizedBox(width: 8.w),
              Expanded(child: _headerInfo()),
              Text(
                "$rooms Nights ",
                style: TextStyle(
                  fontSize: isTablet ? 7.8.sp : 11.sp,
                  color: Color(0xff2D312A),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _statItem(
                  icon: "assets/images/rev1.png",
                  color: const Color(0xFF4F7CFF),
                  title: "Collected",
                  value: collected,
                ),
              ),
              Expanded(
                child: _statItem(
                  icon: "assets/images/rev2.png",
                  color: const Color(0xFFEF4444),
                  title: "Pending",
                  value: pending,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _statItem(
                  icon: "assets/images/rev3.png",
                  color: const Color(0xFFFF7A2F),
                  title: "Commission",
                  value: commission,
                ),
              ),
              Expanded(
                child: _statItem(
                  icon: "assets/images/rev4.png",
                  color: const Color(0xFF4B7BE5),
                  title: "Net Payout",
                  value: net,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _statItem(
                  icon: "assets/images/discounts.png",
                  color: const Color(0xFFFF7A2F),
                  title: "GST",
                  value: gst,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _logo() {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      width: isTablet ? 30.sp : 42.w,
      height: isTablet ? 30.sp : 42.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF003580),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        name[0],
        style: TextStyle(
          color: Colors.white,
          fontSize: isTablet ? 8.5.sp : 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _headerInfo() {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: TextStyle(
            fontSize: isTablet ? 8.5.sp : 13.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 3.h),
        revenue,
      ],
    );
  }

  Widget _statItem({
    required String icon,
    required Color color,
    required String title,
    required Widget value,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Row(
      children: [
        Image.asset(
          icon,
          height: isTablet ? 15.sp : 18.h,
          width: isTablet ? 15.sp : 18.w,
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 7.8.sp : 12.sp,
                color: const Color(0xff3A3C43),
              ),
            ),
            SizedBox(height: 2.h),
            value,
          ],
        ),
      ],
    );
  }
}

// class OtaCard extends StatelessWidget {
//   final String name;
//   final int bookings;
//   final int nights;
//   final String revenue;
//   final String commissionPercent;
//   final String gross;
//   final String commissionAmount;
//   final String net;
//
//   const OtaCard({
//     super.key,
//     required this.name,
//     required this.bookings,
//     required this.nights,
//     required this.revenue,
//     required this.commissionPercent,
//     required this.gross,
//     required this.commissionAmount,
//     required this.net,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//
//     return Container(
//       margin: EdgeInsets.symmetric(
//         horizontal: isTablet ? 10.w : 14.w,
//         vertical: isTablet ? 4.h : 6.h,
//       ),
//       padding: EdgeInsets.all(isTablet ? 10.r : 14.r),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(8.r),
//         border: Border.all(color: Colors.grey.shade300),
//         color: Colors.white,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _logo(),
//               SizedBox(width: isTablet ? 8.w : 10.w),
//               Expanded(child: _headerInfo()),
//             ],
//           ),
//
//           SizedBox(height: isTablet ? 4.h : 5.h),
//
//           _row("TOTAL GROSS", gross),
//           _row(
//             "Commission ($commissionPercent)",
//             commissionAmount,
//             valueColor: Colors.red,
//           ),
//           Divider(height: 1, color: Colors.grey.shade300),
//
//           _row("Net Revenue", net, bold: true),
//         ],
//       ),
//     );
//   }
//
//   /// OTA LOGO PLACEHOLDER
//   Widget _logo() {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//
//     return Container(
//       width: isTablet ? 28.w : 36.w,
//       height: isTablet ? 28.w : 36.w,
//       alignment: Alignment.center,
//       decoration: BoxDecoration(
//         color: Colors.blue.shade800,
//         borderRadius: BorderRadius.circular(6.r),
//       ),
//       child: Text(
//         name[0],
//         style: TextStyle(
//           color: Colors.white,
//           fontWeight: FontWeight.bold,
//           fontSize: isTablet ? 10.sp : 14.sp,
//         ),
//       ),
//     );
//   }
//
//   Widget _headerInfo() {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           name,
//           style: TextStyle(
//             fontSize: isTablet ? 8.sp : 13.sp,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         SizedBox(height: 2.h),
//         Row(
//           children: [
//             _chip("$bookings Bookings"),
//             SizedBox(width: isTablet ? 4.w : 6.w),
//             _chip("$nights Nights"),
//           ],
//         ),
//         SizedBox(height: 2.h),
//
//         Text(
//           revenue,
//           style: TextStyle(
//             fontSize: isTablet ? 9.sp : 15.sp,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _chip(String text) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//
//     return Container(
//       padding: EdgeInsets.symmetric(
//         horizontal: isTablet ? 6.w : 8.w,
//         vertical: isTablet ? 1.h : 2.h,
//       ),
//       decoration: BoxDecoration(
//         color: Color(0xFFECF5F8),
//         borderRadius: BorderRadius.circular(4.r),
//       ),
//       child: Text(
//         text,
//         style: TextStyle(fontSize: isTablet ? 7.sp : 10.sp),
//       ),
//     );
//   }
//
//   /// ROW
//   Widget _row(
//     String label,
//     String value, {
//     bool bold = false,
//     Color? valueColor,
//   }) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: isTablet ? 3.h : 4.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: isTablet ? 7.sp : 11.sp,
//               fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
//               color: valueColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
