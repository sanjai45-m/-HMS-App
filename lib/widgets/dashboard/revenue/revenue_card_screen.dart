// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:provider/provider.dart';
// import '../../../core/utils/helpers.dart';
// import '../../../providers/branch/selected_branch_provider.dart';
// import '../../../providers/revenue/monthly_revenue_provider.dart';
//
// class RevenueCardWidget extends StatefulWidget {
//   final DateTime startDate;
//   final DateTime endDate;
//
//   const RevenueCardWidget({
//     super.key,
//     required this.startDate,
//     required this.endDate,
//   });
//
//   @override
//   State<RevenueCardWidget> createState() => _RevenueCardWidgetState();
// }
//
// class _RevenueCardWidgetState extends State<RevenueCardWidget> {
//   @override
//   void initState() {
//     super.initState();
//     _fetchRevenue();
//   }
//
//   @override
//   void didUpdateWidget(covariant RevenueCardWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.startDate != widget.startDate ||
//         oldWidget.endDate != widget.endDate) {
//       _fetchRevenue();
//     }
//   }
//
//   Future<void> _fetchRevenue() async {
//     final selectedBranchProvider =
//     Provider.of<SelectedBranchProvider>(context, listen: false);
//     final branchId = int.tryParse(selectedBranchProvider.selectedBranchId ?? '');
//
//     // if (branchId == null) {
//     //   ScaffoldMessenger.of(context).showSnackBar(
//     //     const SnackBar(
//     //       content: Text("Please select a branch before fetching revenue."),
//     //       backgroundColor: Colors.red,
//     //     ),
//     //   );
//     //   return;
//     // }
//
//     final startDateStr = widget.startDate.toIso8601String();
//     final endDateStr = widget.endDate.toIso8601String();
//
//     await Provider.of<MonthlyRevenueProvider>(context, listen: false)
//         .getMonthlyRevenue(
//       branchId: branchId ?? 1,
//       startDate: startDateStr,
//       endDate: endDateStr,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final height = MediaQuery.of(context).size.height;
//     final width = MediaQuery.of(context).size.width;
//
//     return Consumer<MonthlyRevenueProvider>(
//       builder: (context, revenueProvider, child) {
//         final revenue = revenueProvider.monthlyRevenue?.revenue ?? 0.0;
//         final expenses = revenueProvider.monthlyRevenue?.expenseAmount ?? 0.0;
//
//         return Container(
//           margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
//           decoration: BoxDecoration(
//             color: const Color(0xFFFFF2DE),
//             borderRadius: BorderRadius.circular(13.r),
//           ),
//           child: Column(
//             children: [
//               _buildSection(
//                 title: "Total Revenue",
//                 amount: revenue,
//                 iconPath: "assets/images/revenues.png",
//                 height: height,
//               ),
//               const DashedDivider(color: Color(0xffE5DBCB), dashSpace: 9, dashWidth: 9),
//
//               _buildSection(
//                 title: "Total Expenses",
//                 amount: expenses,
//                 iconPath: "assets/images/dashexp.png",
//                 height: height,
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildSection({
//     required String title,
//     required double amount,
//     required String iconPath,
//     required double height,
//   }) {
//     bool isTablet = ScreenUtil().screenWidth > 600;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 9.h),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: isTablet ? 8.sp : 13.sp,
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF3D3D3D),
//                   ),
//                 ),
//                 SizedBox(height: 6.h),
//                 Text(
//                   "₹${amount.toStringAsFixed(2)}",
//                   style: TextStyle(
//                     fontSize: isTablet ? 9.sp : 16.sp,
//                     fontWeight: FontWeight.w900,
//                     color: Colors.black,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Image.asset(
//             iconPath,
//             height:  isTablet ? height * 0.06 : height * 0.08,
//             fit: BoxFit.contain,
//           ),
//         ],
//       ),
//     );
//   }
// }
//
