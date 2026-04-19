// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class DashboardOverviewWidget extends StatefulWidget {
//   const DashboardOverviewWidget({super.key});
//
//   @override
//   State<DashboardOverviewWidget> createState() =>
//       _DashboardOverviewWidgetState();
// }
//
// class _DashboardOverviewWidgetState extends State<DashboardOverviewWidget> {
//   String? _selectedTimeframe;
//
//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//     final height = MediaQuery.of(context).size.height;
//
//     return SingleChildScrollView(
//       padding: EdgeInsets.all(width * 0.04),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ==================== Today's Rate ====================
//           _buildSectionHeader(context, 'Today\'s Rate', true),
//           SizedBox(height: height * 0.015),
//
//           // Room Cards Row
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _roomCard(
//                 context,
//                 'assets/images/room-1.png',
//                 'Standard',
//                 '₹287,000',
//               ),
//               _roomCard(
//                 context,
//                 'assets/images/room-2.png',
//                 'Deluxe',
//                 '₹350,000',
//               ),
//               _roomCard(
//                 context,
//                 'assets/images/room-3.png',
//                 'Suite',
//                 '₹450,000',
//               ),
//             ],
//           ),
//
//           SizedBox(height: height * 0.03),
//
//           // ==================== Expenses ====================
//           Container(
//             width: double.infinity,
//             padding: EdgeInsets.all(width * 0.04),
//             decoration: BoxDecoration(
//               color: const Color(0xFFFFFBED),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Color(0xFFE5E6E8)),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildSectionHeader(context, 'Expenses', true),
//                 SizedBox(height: height * 0.015),
//
//                 Container(
//                   padding: EdgeInsets.only(left: 20.w, top: 10.h, bottom: 10.h),
//                   width: double.infinity,
//                   color: Colors.white,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Total Expenses
//                       Text(
//                         'Total Expenses',
//                         style: TextStyle(
//                           fontSize: 13.sp,
//                           fontWeight: FontWeight.w600,
//                           color: Color(0xFF4B4C4F),
//                         ),
//                       ),
//                       SizedBox(height: height * 0.003),
//                       Text(
//                         '₹0.00',
//                         style: TextStyle(
//                           fontSize: 22.sp,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black,
//                         ),
//                       ),
//                       SizedBox(height: height * 0.005),
//                       Text(
//                         '(₹0.00) vs. Yesterday',
//                         style: TextStyle(
//                           fontSize: 13.sp,
//                           color: Color(0xFF1FA155),
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(height: height * 0.02),
//
//                 // Expense Items
//                 _expenseItem('Gas and cooking fuel', '₹0', width),
//                 _expenseItem('Bar supplies', '₹0', width),
//                 _expenseItem('Beverages', '₹0', width),
//                 _expenseItem('Raw materials', '₹0', width),
//                 _expenseItem('Restaurant maintenance', '₹0', width),
//               ],
//             ),
//           ),
//
//           SizedBox(height: height * 0.03),
//         ],
//       ),
//     );
//   }
//
//   // Header Widget (Title + Dropdown)
//   Widget _buildSectionHeader(
//       BuildContext context,
//       String title,
//       bool isDropdown,
//       ) {
//     final List<String> timeframes = [
//       'vs Yesterday',
//       'vs same day last week',
//       'vs same day last year',
//     ];
//     final width = MediaQuery.of(context).size.width;
//
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
//         ),
//         if (isDropdown)
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: width * 0.03),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               border: Border.all(color: Color(0xFFEAECF0)),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<String>(
//                 dropdownColor: Colors.white,
//                 value: _selectedTimeframe,
//                 hint: Text(
//                   timeframes.first, // Default hint
//                   style: TextStyle(
//                     fontSize: 11.sp,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 icon: const Icon(
//                   Icons.keyboard_arrow_down_sharp,
//                   color: Colors.black54,
//                 ),
//                 items: timeframes.map((String value) {
//                   return DropdownMenuItem<String>(
//                     value: value,
//                     child: Text(
//                       value,
//                       style: TextStyle(
//                         fontSize: 11.sp,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   );
//                 }).toList(),
//                 onChanged: (newValue) {
//                   setState(() {
//                     _selectedTimeframe = newValue;
//                   });
//                 },
//               ),
//             ),
//           ),
//       ],
//     );
//   }
//
//   // Room Card Widget
//   Widget _roomCard(
//       BuildContext context,
//       String image,
//       String title,
//       String price,
//       ) {
//     final width = MediaQuery.of(context).size.width;
//     final height = MediaQuery.of(context).size.height;
//
//     return Expanded(
//       child: Card(
//         color: Color(0xFFF9F9F9),
//         elevation: 0,
//         margin: EdgeInsets.symmetric(horizontal: width * 0.008),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//           side: BorderSide(color: Color(0xFFECECEC)),
//         ),
//         clipBehavior: Clip.antiAlias,
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Column(
//             children: [
//               AspectRatio(
//                 aspectRatio: 16 / 9,
//                 child: Container(
//                   height: height * 0.1, // Fixed height
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(8),
//                     image: DecorationImage(
//                       image: AssetImage(image),
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(height: height * 0.01),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: width * 0.01),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: TextStyle(
//                         fontSize: 13.sp,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     SizedBox(height: height * 0.004),
//                     Text(
//                       price,
//                       style: TextStyle(
//                         fontSize: 15.sp,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: height * 0.004),
//                     Text(
//                       'Per Room Rate',
//                       style: TextStyle(
//                         fontSize: 11.sp,
//                         color: Color(0xFF8B8B8B),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Expense Row Widget
//   Widget _expenseItem(String title, String amount, double width) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: width * 0.015),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: TextStyle(fontSize: 13.sp, color: Colors.black87),
//           ),
//           Text(
//             amount,
//             style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
//           ),
//         ],
//       ),
//     );
//   }
// }