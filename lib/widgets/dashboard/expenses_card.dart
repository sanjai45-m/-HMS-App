// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class ExpensesCard extends StatefulWidget {
//   const ExpensesCard({super.key,});
//
//   @override
//   State<ExpensesCard> createState() => _ExpensesCardState();
// }
//
// class _ExpensesCardState extends State<ExpensesCard> {
//
//
//   @override
//   void initState() {
//     super.initState();
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//     final height = MediaQuery.of(context).size.height;
//
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 4.h),
//       child: Container(
//         padding: EdgeInsets.all(12.w),
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Color(0xFFF7F3D2), Color(0xFFFFF9C3)],
//           ),
//           borderRadius: BorderRadius.circular(8.r),
//           boxShadow: const [
//             BoxShadow(
//               color: Color(0x26000000),
//               offset: Offset(0, 4),
//               blurRadius: 4,
//               spreadRadius: 0,
//             ),
//           ],
//         ),
//
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   flex: 6,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Total Expenses',
//                         style: TextStyle(
//                           fontSize: 12.sp,
//                           fontWeight: FontWeight.w700,
//                           color: const Color(0xFF3D3D3D),
//                         ),
//                       ),
//                       SizedBox(height: 4.h),
//                       ConstrainedBox(
//                         constraints: BoxConstraints(maxWidth: 180.w),
//                         child: FittedBox(
//                           fit: BoxFit.scaleDown,
//                           alignment: Alignment.centerRight,
//                           child: Text(
//                             _currentTotal,
//                             style: TextStyle(
//                               fontSize: 18.sp,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 Expanded(
//                   flex: 4,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//
//                       SizedBox(height: height * 0.01),
//
//                       Align(
//                         alignment: Alignment.centerRight,
//                         child: SizedBox(
//                           height: height * 0.08,
//                           width: width * 0.4,
//                           child: Image.asset(
//                             'assets/images/expenses.png',
//                             fit: BoxFit.contain,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
