// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hms_backoffice/views/food_beverage/update_food_beverage.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// class FoodBeverageDetailScreen extends StatelessWidget {
//   final String imageAsset;
//   final String name;
//   final String restaurant;
//   final String status;
//   final double price;
//   final double discountPercent;
//   final int quantity;
//   final String category;
//
//   static const String kDummyDescription =
//       "Maintain an organized list of food items with complete details to ensure smooth menu operations and customer satisfaction.";
//
//   static const String kDummyCreatedOn = "31 Oct 2025";
//   static const String kDummyUpdatedOn = "31 Oct 2025";
//
//   const FoodBeverageDetailScreen({
//     super.key,
//     required this.imageAsset,
//     required this.name,
//     required this.restaurant,
//     required this.status,
//     required this.price,
//     required this.discountPercent,
//     required this.quantity,
//     required this.category,
//   });
//
//   double get discountedPrice => price - (price * (discountPercent / 100));
//
//   Color get _statusBg =>
//       status == "Active" ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);
//
//   Color get _statusBorder =>
//       status == "Active" ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);
//
//   Color get _statusText =>
//       status == "Active" ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);
//
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizingInfo) {
//         final bool isTablet =
//             sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//
//         final double horizontalPad = isTablet ? 40.w : 16.w;
//
//         return Scaffold(
//           backgroundColor: const Color(0xFFF4F5F4),
//
//           appBar: PreferredSize(
//             preferredSize: Size.fromHeight(80.h),
//             child: Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF75985E), Color(0xFF567A3F)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               child: SafeArea(
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: horizontalPad,
//                     vertical: 10.h,
//                   ),
//                   child: Row(
//                     children: [
//                       GestureDetector(
//                         onTap: () => Navigator.pop(context),
//                         child: Image.asset(
//                           'assets/images/white_back_button.png',
//                           width: 30.w,
//                           height: 30.h,
//                           color: Colors.white,
//                         ),
//                       ),
//                       Expanded(
//                         child: Text(
//                           "Food & Beverages Details",
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w500,
//                             fontSize: 12.sp,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 30),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//
//           body: SingleChildScrollView(
//             child: Container(
//               color: Colors.white,
//               padding: EdgeInsets.only(bottom: 16.h),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // -------------------- NAME + EDIT --------------------
//                   Padding(
//                     padding: EdgeInsets.fromLTRB(
//                       horizontalPad,
//                       10.h,
//                       horizontalPad,
//                       4.h,
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Text(
//                             name,
//                             style: TextStyle(
//                               fontSize: 12.sp,
//                               fontWeight: FontWeight.w600,
//                               color: const Color(0xFF121319),
//                             ),
//                           ),
//                         ),
//
//                         // -------------------- EDIT BUTTON --------------------
//                         GestureDetector(
//                           onTap: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) => UpdateFoodBeverageScreen(
//                                   initialName: name,
//                                   initialPrice: price.toString(),
//                                   initialFoodType: "",
//                                   initialFoodCategory: category,
//                                   initialDescription: kDummyDescription,
//                                   initialImage: imageAsset,
//                                 ),
//                               ),
//                             );
//                           },
//                           child: Container(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: 10.w,
//                               vertical: 6.h,
//                             ),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFEEF2FF),
//                               borderRadius: BorderRadius.circular(6.r),
//                             ),
//                             child: Row(
//                               children: [
//                                 Image.asset(
//                                   'assets/images/edit.png',
//                                   width: 18.w,
//                                   height: 12.h,
//                                   color: const Color.fromARGB(255, 65, 97, 192),
//                                 ),
//                                 SizedBox(width: 6.w),
//                                 Text(
//                                   "Edit",
//                                   style: TextStyle(
//                                     fontSize: 11.sp,
//                                     fontWeight: FontWeight.w500,
//                                     color: const Color(0xFF4260BA),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   const Divider(color: Color(0xFFE0E0E0), thickness: 1),
//
//                   // -------------------- IMAGE + RESTAURANT + PRICE --------------------
//                   Padding(
//                     padding: EdgeInsets.fromLTRB(
//                       horizontalPad,
//                       10.h,
//                       horizontalPad,
//                       0,
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(
//                           children: [
//                             ClipRRect(
//                               borderRadius: BorderRadius.circular(8.r),
//                               child: Image.asset(
//                                 imageAsset,
//                                 width: 50.w,
//                                 height: 40.h,
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                             SizedBox(width: 12.w),
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "Restaurant Name",
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     color: const Color(0xFF4B5563),
//                                   ),
//                                 ),
//                                 Text(
//                                   restaurant,
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             Text(
//                               "₹ ${discountedPrice.toStringAsFixed(2)}",
//                               style: TextStyle(
//                                 fontSize: 12.sp,
//                                 fontWeight: FontWeight.w700,
//                                 color: const Color(0xFF1FA155),
//                               ),
//                             ),
//                             if (discountPercent > 0)
//                               Text(
//                                 "₹ ${price.toStringAsFixed(2)}",
//                                 style: TextStyle(
//                                   fontSize: 10.sp,
//                                   color: Colors.grey,
//                                   decoration: TextDecoration.lineThrough,
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   SizedBox(height: 10.h),
//
//                   // -------------------- DISCOUNT + QUANTITY --------------------
//                   Padding(
//                     padding: EdgeInsets.symmetric(horizontal: horizontalPad),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: _buildBox(
//                             title: "Discount",
//                             icon: "assets/images/discount.png",
//                             value: "${discountPercent.toStringAsFixed(0)}%",
//                             bgColor: const Color(0xFFFFF7ED),
//                             borderColor: const Color(0xFFF2994A),
//                           ),
//                         ),
//                         SizedBox(width: 12.w),
//                         Expanded(
//                           child: _buildBox(
//                             title: "Quantity",
//                             icon: "assets/images/quantity.png",
//                             value: "$quantity",
//                             bgColor: const Color(0xFFEEF3FF),
//                             borderColor: const Color(0xFF475CB2),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   SizedBox(height: 10.h),
//
//                   _sectionText(
//                     "Food & Beverage Category:",
//                     category,
//                     horizontalPad,
//                   ),
//                   SizedBox(height: 10.h),
//                   _sectionText("Description", kDummyDescription, horizontalPad),
//
//                   SizedBox(height: 10.h),
//
//                   // -------------------- STATUS --------------------
//                   Padding(
//                     padding: EdgeInsets.symmetric(horizontal: horizontalPad),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Status",
//                           style: TextStyle(
//                             fontSize: 12.sp,
//                             color: Color(0xFF4B5563),
//                           ),
//                         ),
//                         SizedBox(height: 6.h),
//                         Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 12.w,
//                             vertical: 5.h,
//                           ),
//                           decoration: BoxDecoration(
//                             color: _statusBg,
//                             borderRadius: BorderRadius.circular(5.r),
//                             border: Border.all(color: _statusBorder),
//                           ),
//                           child: Text(
//                             status,
//                             style: TextStyle(
//                               fontSize: 10.sp,
//                               fontWeight: FontWeight.w600,
//                               color: _statusText,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   SizedBox(height: 10.h),
//
//                   // -------------------- CREATED / UPDATED --------------------
//                   Padding(
//                     padding: EdgeInsets.symmetric(horizontal: horizontalPad),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: _buildInfo("Created On", kDummyCreatedOn),
//                         ),
//                         SizedBox(width: 40.w),
//                         Expanded(
//                           child: _buildInfo("Last Updated On", kDummyUpdatedOn),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildBox({
//     required String title,
//     required String icon,
//     required String value,
//     required Color bgColor,
//     required Color borderColor,
//   }) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(8.r),
//         border: Border.all(color: borderColor),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 13.sp,
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF4B5563),
//             ),
//           ),
//           SizedBox(height: 4.h),
//           Row(
//             children: [
//               Image.asset(icon, width: 16.w, height: 16.h),
//               SizedBox(width: 6.w),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF121319),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfo(String title, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(fontSize: 12.sp, color: const Color(0xFF4B5563)),
//         ),
//         SizedBox(height: 3.h),
//         Text(
//           value,
//           style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
//         ),
//       ],
//     );
//   }
//
//   Widget _sectionText(String title, String value, double pad) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: pad),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: TextStyle(fontSize: 12.sp, color: const Color(0xFF4B5563)),
//           ),
//           SizedBox(height: 4.h),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 12.sp,
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF4B5563),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
