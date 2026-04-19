// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hms_backoffice/views/dashboard/revenue_screen.dart';
// import 'package:intl/intl.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../core/utils/helpers.dart';
//
// class RevenueDetailsScreen extends StatefulWidget {
//   final RevenueBookingModel booking;
//
//   const RevenueDetailsScreen({super.key, required this.booking});
//
//   @override
//   State<RevenueDetailsScreen> createState() => _RevenueDetailsScreenState();
// }
//
// class _RevenueDetailsScreenState extends State<RevenueDetailsScreen> {
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     final dateFormat = DateFormat('dd MMM yyyy');
//     final timeFormat = DateFormat('hh:mm a');
//
//     Color _getSourceColor(String source) {
//       switch (source.toLowerCase()) {
//         case 'agoda':
//           return const Color(0xFF4CAF50);
//         case 'makemytrip':
//           return const Color(0xFF2196F3);
//         case 'direct walk-in':
//           return const Color(0xFFFF9800);
//         default:
//           return const Color(0xFF9C27B0);
//       }
//     }
//
//     Widget _buildDetailRow(String label, String value, {IconData? icon}) {
//       return Padding(
//         padding: EdgeInsets.symmetric(vertical: 8.h),
//         child: Row(
//           children: [
//             if (icon != null) ...[
//               Icon(
//                 icon,
//                 size: isTablet ? 12.sp : 16.sp,
//                 color: Colors.grey.shade600,
//               ),
//               SizedBox(width: 12.w),
//             ],
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     label,
//                     style: TextStyle(
//                       fontSize: isTablet ? 8.sp : 12.sp,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                   SizedBox(height: 4.h),
//                   Text(
//                     value,
//                     style: TextStyle(
//                       fontSize: isTablet ? 10.sp : 16.sp,
//                       fontWeight: FontWeight.w600,
//                       color: const Color(0xFF101828),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFF9FAFB),
//       appBar: PreferredSize(
//         preferredSize: Size.fromHeight(isTablet ? 100.h : 70.h),
//         child: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF75985E), Color(0xFF75985E)],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//           padding: isTablet
//               ? EdgeInsets.only(
//             top: 30.h,
//             left: 16.w,
//             right: 16.w,
//             bottom: 10.h,
//           )
//               : EdgeInsets.only(
//             top: MediaQuery.of(context).padding.top + 10.h,
//             left: 16.w,
//             right: 16.w,
//             bottom: 10.h,
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               GestureDetector(
//                 onTap: () {
//                   Navigator.pop(context);
//                 },
//                 child: Image.asset(
//                   'assets/images/white_back_button.png',
//                   width: isTablet ? 20.w : 26.w,
//                   height: isTablet ? 20.h : 26.h,
//                 ),
//               ),
//               Text(
//                 "Booking Details",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                   fontSize: isTablet ? 10.sp : 16.sp,
//                 ),
//               ),
//               SizedBox(width: isTablet ? 20.w : 26.w), // For symmetry
//             ],
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16.w),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Customer Card
//             Container(
//               padding: EdgeInsets.all(16.w),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12.r),
//                 border: Border.all(color: Colors.grey.shade200),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 8,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     width: isTablet ? 50.w : 60.w,
//                     height: isTablet ? 50.h : 60.h,
//                     decoration: BoxDecoration(
//                       color: _getSourceColor(widget.booking.bookingSource)
//                           .withOpacity(0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Center(
//                       child: Icon(
//                         Icons.person,
//                         color: _getSourceColor(widget.booking.bookingSource),
//                         size: isTablet ? 24.sp : 32.sp,
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 16.w),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           widget.booking.customerName,
//                           style: TextStyle(
//                             fontSize: isTablet ? 12.sp : 20.sp,
//                             fontWeight: FontWeight.w700,
//                             color: const Color(0xFF101828),
//                           ),
//                         ),
//                         SizedBox(height: 4.h),
//                         Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 12.w,
//                             vertical: 4.h,
//                           ),
//                           decoration: BoxDecoration(
//                             color: _getSourceColor(widget.booking.bookingSource),
//                             borderRadius: BorderRadius.circular(20.r),
//                           ),
//                           child: Text(
//                             widget.booking.bookingSource.toUpperCase(),
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 12.sp,
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 20.h),
//
//             // Booking Details Card
//             Container(
//               padding: EdgeInsets.all(16.w),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12.r),
//                 border: Border.all(color: Colors.grey.shade200),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 8,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Booking Information',
//                     style: TextStyle(
//                       fontSize: isTablet ? 10.sp : 16.sp,
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFF101828),
//                     ),
//                   ),
//                   SizedBox(height: 16.h),
//
//                   // Booking ID & Phone
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildDetailRow(
//                           'Booking ID',
//                           widget.booking.bookingId.toString(),
//                           icon: Icons.confirmation_number,
//                         ),
//                       ),
//                       SizedBox(width: 16.w),
//                       Expanded(
//                         child: _buildDetailRow(
//                           'Phone Number',
//                           widget.booking.phoneNumber == 0
//                               ? 'N/A'
//                               : widget.booking.phoneNumber.toString(),
//                           icon: Icons.phone,
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   Divider(color: Colors.grey.shade300),
//
//                   // Rooms & Booking Code
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildDetailRow(
//                           'Total Rooms',
//                           '${widget.booking.totalNoOfRooms} room${widget.booking.totalNoOfRooms > 1 ? 's' : ''}',
//                           icon: Icons.meeting_room,
//                         ),
//                       ),
//                       SizedBox(width: 16.w),
//                       Expanded(
//                         child: _buildDetailRow(
//                           'Booking Code',
//                           widget.booking.bookingCode,
//                           icon: Icons.code,
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   Divider(color: Colors.grey.shade300),
//
//                   // Check-in Details
//                   _buildDetailRow(
//                     'Check-in Date & Time',
//                     '${dateFormat.format(widget.booking.checkinDate)} • ${timeFormat.format(widget.booking.checkinDate)}',
//                     icon: Icons.login,
//                   ),
//
//                   Divider(color: Colors.grey.shade300),
//
//                   // Check-out Details
//                   _buildDetailRow(
//                     'Check-out Date',
//                     dateFormat.format(widget.booking.checkoutDate),
//                     icon: Icons.logout,
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 20.h),
//
//             // Financial Details Card
//             Container(
//               padding: EdgeInsets.all(16.w),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12.r),
//                 border: Border.all(color: Colors.grey.shade200),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 8,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Financial Details',
//                     style: TextStyle(
//                       fontSize: isTablet ? 10.sp : 16.sp,
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFF101828),
//                     ),
//                   ),
//                   SizedBox(height: 16.h),
//
//                   // Grand Total
//                   Container(
//                     padding: EdgeInsets.all(12.w),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.shade50,
//                       borderRadius: BorderRadius.circular(8.r),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Grand Total',
//                           style: TextStyle(
//                             fontSize: isTablet ? 10.sp : 16.sp,
//                             fontWeight: FontWeight.w600,
//                             color: const Color(0xFF101828),
//                           ),
//                         ),
//                         Text(
//                           '₹ ${widget.booking.grandTotal.toStringAsFixed(2)}',
//                           style: TextStyle(
//                             fontSize: isTablet ? 12.sp : 20.sp,
//                             fontWeight: FontWeight.w700,
//                             color: const Color(0xFF2196F3),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: 12.h),
//
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Container(
//                           padding: EdgeInsets.all(12.w),
//                           decoration: BoxDecoration(
//                             color: Colors.green.shade50,
//                             borderRadius: BorderRadius.circular(8.r),
//                           ),
//                           child: Column(
//                             children: [
//                               Text(
//                                 'Paid Amount',
//                                 style: TextStyle(
//                                   fontSize: isTablet ? 8.sp : 12.sp,
//                                   color: Colors.green.shade700,
//                                 ),
//                               ),
//                               SizedBox(height: 4.h),
//                               Text(
//                                 '₹ ${widget.booking.paidAmount.toStringAsFixed(2)}',
//                                 style: TextStyle(
//                                   fontSize: isTablet ? 10.sp : 16.sp,
//                                   fontWeight: FontWeight.w700,
//                                   color: Colors.green.shade700,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: 12.w),
//                       Expanded(
//                         child: Container(
//                           padding: EdgeInsets.all(12.w),
//                           decoration: BoxDecoration(
//                             color: Colors.red.shade50,
//                             borderRadius: BorderRadius.circular(8.r),
//                           ),
//                           child: Column(
//                             children: [
//                               Text(
//                                 'Pending Amount',
//                                 style: TextStyle(
//                                   fontSize: isTablet ? 8.sp : 12.sp,
//                                   color: Colors.red.shade700,
//                                 ),
//                               ),
//                               SizedBox(height: 4.h),
//                               Text(
//                                 '₹ ${widget.booking.pendingAmount.toStringAsFixed(2)}',
//                                 style: TextStyle(
//                                   fontSize: isTablet ? 10.sp : 16.sp,
//                                   fontWeight: FontWeight.w700,
//                                   color: Colors.red.shade700,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 20.h),
//           ],
//         ),
//       ),
//     );
//   }
// }
