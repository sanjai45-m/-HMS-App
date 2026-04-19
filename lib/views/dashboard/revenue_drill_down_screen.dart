//
// import 'package:calendar_date_picker2/calendar_date_picker2.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import '../../core/utils/helpers.dart';
// import '../../models/dashboard/revenue_drill_down_model.dart';
// import '../../providers/branch/selected_branch_provider.dart';
// import '../../providers/dashboard/revenue_drill_down_provider.dart';
// import '../../widgets/custom/gradient_app_bar.dart';
// import '../../widgets/reports/filter_chip.dart';
// import '../../widgets/reports/summary_card.dart';
//
//
// class RevenueDrillDownScreen extends StatefulWidget {
//   final int? initialOtaId;
//   final String? initialOtaName;
//   final DateTime? initialStartDate;
//   final DateTime? initialEndDate;
//
//   const RevenueDrillDownScreen({
//     super.key,
//     this.initialOtaId,
//     this.initialOtaName,
//     this.initialStartDate,
//     this.initialEndDate,
//   });
//
//   @override
//   State<RevenueDrillDownScreen> createState() => _RevenueDrillDownScreenState();
// }
//
// class _RevenueDrillDownScreenState
//     extends State<RevenueDrillDownScreen> {
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String _dateRangeLabel = "Date Range";
//   OverlayEntry? _dropdownOverlayEntry;
//   bool _isInitialFilterApplied = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     if (widget.initialStartDate != null && widget.initialEndDate != null) {
//       _startDate = widget.initialStartDate;
//       _endDate = widget.initialEndDate;
//     } else {
//       final now = DateTime.now();
//       _endDate = now;
//       _startDate = now.subtract(const Duration(days: 1));
//     }
//
//     _updateDateRangeLabel();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _fetchRevenue();
//     });
//   }
//
//   Future<void> _fetchRevenue() async {
//     if (_startDate == null || _endDate == null) return;
//
//     final branchProvider =
//     Provider.of<SelectedBranchProvider>(context, listen: false);
//     final provider =
//     Provider.of<RevenueDrillDownProvider>(context, listen: false);
//
//     final branchId =
//         int.tryParse(branchProvider.selectedBranchId ?? '') ?? 1;
//
//     await provider.fetchRevenueSourceSummary(
//       branchId: branchId,
//       startDate: _startDate!.toIso8601String(),
//       endDate: _endDate!.toIso8601String(),
//     );
//   }
//
//
//   @override
//   void dispose() {
//     _closeDropdown();
//     super.dispose();
//   }
//
//   void _closeDropdown() {
//     if (_dropdownOverlayEntry != null) {
//       _dropdownOverlayEntry?.remove();
//       _dropdownOverlayEntry = null;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF3F3F3),
//       appBar: const GradientAppBar(title: "Revenue Report"),
//       body: Consumer<RevenueDrillDownProvider>(
//         builder: (context, provider, _) {
//           if (provider.isLoading) {
//             return Padding(
//               padding: EdgeInsets.all(20.r),
//               child: Center(
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   valueColor: AlwaysStoppedAnimation<Color>(
//                     const Color(0xFF75985E),
//                   ),
//                 ),
//               ),
//             );
//           }
//
//           if (provider.summary == null) {
//             return _emptyState();
//           }
//
//           return SingleChildScrollView(
//             child: Column(
//               children: [
//                 _filters(provider),
//                 _summaryGrid(provider.summary!),
//                 _sourceBreakdown(provider.summary!.sourceWiseDetails),
//                 SizedBox(height: 20.h),
//               ],
//             ),
//           );
//         },
//       ),
//
//     );
//   }
//
//   Widget _sourceBreakdown(List<SourceWiseDetail> details) {
//     if (details.isEmpty) return _noDataWidget();
//
//     bool isTablet = ScreenUtil().screenWidth > 600;
//
//     return Column(
//       children: details.map((e) {
//         return Container(
//           margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
//           padding: EdgeInsets.all(14.w),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12.r),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 6,
//                 offset: const Offset(0, 3),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Container(
//                     padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFEBFAF2),
//                       borderRadius: BorderRadius.circular(20.r),
//                     ),
//                     child: Text(
//                       e.source.toUpperCase(),
//                       style: TextStyle(
//                         fontSize: isTablet ? 7.sp : 11.sp,
//                         fontWeight: FontWeight.w700,
//                         color: const Color(0xFF75985E),
//                       ),
//                     ),
//                   ),
//                   const Spacer(),
//                   Text(
//                     "Rooms: ${e.totalRooms > 0 ? e.totalRooms : "--"}",
//                     style: TextStyle(
//                       fontSize: isTablet ? 7.sp : 11.sp,
//                       color: Colors.grey[700],
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 8.h),
//               _amountRow(
//                 "Gross Revenue",
//                 _formatCurrency(e.grossRevenue),
//                 Colors.black,
//                 isTablet,
//               ),
//               _amountRow(
//                 "Commission",
//                 _formatCurrency(e.commission),
//                 Colors.redAccent,
//                 isTablet,
//               ),
//               SizedBox(height: 2.h,),
//               DashedDivider(color: Color(0xffE1E5E1), dashSpace: 8, dashWidth: 8),
//               SizedBox(height: 2.h,),
//               _amountRow(
//                 "Net Revenue",
//                 _formatCurrency(e.netRevenue),
//                 const Color(0xFF2E7D32),
//                 isTablet,
//                 isBold: true,
//               ),
//             ],
//           ),
//         );
//       }).toList(),
//     );
//   }
//   Widget _amountRow(
//       String label,
//       String value,
//       Color color,
//       bool isTablet, {
//         bool isBold = false,
//       }) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: isTablet ? 8.sp : 12.sp,
//               color: Colors.grey[700],
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: isTablet ? 9.sp : 13.sp,
//               fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   Widget _row(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: TextStyle(fontSize: 12.sp)),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 12.sp,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _emptyState() {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           padding: EdgeInsets.all(isTablet ? 10.r : 14.r),
//           child: GridView.count(
//             crossAxisCount: 2,
//             crossAxisSpacing: isTablet ? 6.w : 8.w,
//             mainAxisSpacing: isTablet ? 6.h : 8.h,
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             childAspectRatio: 2.2,
//             children: const [
//               SummaryCard(
//                 title: "BOOKINGS",
//                 value: "--",
//                 imagePath: 'assets/images/red_date.png',
//               ),
//               SummaryCard(
//                 title: "GROSS",
//                 value: "--",
//                 imagePath: 'assets/images/cash.png',
//               ),
//               SummaryCard(
//                 title: "COMMISSION",
//                 value: "--",
//                 imagePath: 'assets/images/commission.png',
//               ),
//               SummaryCard(
//                 title: "NET REVENUE",
//                 value: "--",
//                 imagePath: 'assets/images/blue_cash.png',
//               ),
//             ],
//           ),
//         ),
//         Container(
//           padding: EdgeInsets.only(
//             top: 1.r,
//             left: isTablet ? 10.r : 14.r,
//             right: isTablet ? 10.r : 14.r,
//             bottom: isTablet ? 4.r : 5.r,
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "OTA BREAKDOWN",
//                 style: TextStyle(fontWeight: FontWeight.w600, fontSize: isTablet ? 8.sp : 12.sp),
//               ),
//               Text(
//                 "SELECT DATE RANGE",
//                 style: TextStyle(color: Colors.grey[600], fontSize: isTablet ? 7.sp : 10.sp),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: 5.h),
//         _noDataWidget(),
//       ],
//     );
//   }
//
//   Widget _summaryGrid(RevenueSourceSummary summary) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     return Container(
//       padding: EdgeInsets.all(isTablet ? 10.r : 14.r),
//       child: GridView.count(
//         crossAxisCount: 2,
//         crossAxisSpacing: isTablet ? 6.w : 8.w,
//         mainAxisSpacing: isTablet ? 6.h : 8.h,
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         childAspectRatio: 2.2,
//         children: [
//           SummaryCard(
//             title: "GROSS",
//             value: _formatCurrency(summary.totalGrossRevenue),
//             imagePath: 'assets/images/cash.png',
//           ),
//           SummaryCard(
//             title: "NET",
//             value: _formatCurrency(summary.totalNetRevenue),
//             imagePath: 'assets/images/blue_cash.png',
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   Widget _noDataWidget() {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: isTablet ? 10.r : 14.r, vertical: isTablet ? 8.r : 10.r),
//       padding: EdgeInsets.all(isTablet ? 16.r : 20.r),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10.r),
//       ),
//       child: Center(
//         child: Text(
//           "No Revenue Summary data found",
//           style: TextStyle(
//             fontSize: isTablet ? 8.sp : 12.sp,
//             color: Colors.grey[600],
//           ),
//         ),
//       ),
//     );
//   }
//
//   String _formatCurrency(double amount) {
//     if (amount >= 100000) {
//       return "₹ ${(amount / 100000).toStringAsFixed(2)}L";
//     } else if (amount >= 1000) {
//       return "₹ ${(amount / 1000).toStringAsFixed(2)}K";
//     } else {
//       return "₹ ${amount.toStringAsFixed(2)}";
//     }
//   }
//
//   void _updateDateRangeLabel() {
//     if (_startDate != null && _endDate != null) {
//       final startFormat = DateFormat('dd MMM').format(_startDate!);
//       final endFormat = DateFormat('dd MMM').format(_endDate!);
//       setState(() {
//         _dateRangeLabel = "$startFormat - $endFormat";
//       });
//     }
//   }
//
//   Widget _filters( RevenueDrillDownProvider provider) {
//     return Container(
//       padding: EdgeInsets.all(14.r),
//       color: Colors.white,
//       child: Row(
//         children: [
//           FilterChipWidget(
//             label: _dateRangeLabel,
//             onTap: _openCustomCalendarDialog,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _openCustomCalendarDialog() async {
//     final isTablet = ScreenUtil().screenWidth > 600;
//
//     List<DateTime?> initialDates = [];
//     if (_startDate != null) initialDates.add(_startDate);
//     if (_endDate != null) initialDates.add(_endDate);
//
//     final config = CalendarDatePicker2Config(
//       calendarType: CalendarDatePicker2Type.range,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2030),
//       currentDate: DateTime.now(),
//       controlsTextStyle: TextStyle(
//         fontWeight: FontWeight.w600,
//         fontSize: isTablet ? 8.sp : 14.sp,
//       ),
//       selectedRangeHighlightColor: const Color(0xFF75985E).withOpacity(0.15),
//       selectedRangeDayTextStyle: const TextStyle(
//         color: Colors.white,
//         fontWeight: FontWeight.bold,
//       ),
//       selectedDayHighlightColor: const Color(0xFF75985E),
//       dayTextStyle: const TextStyle(color: Colors.black),
//       weekdayLabelTextStyle: const TextStyle(
//         fontWeight: FontWeight.w600,
//         color: Colors.black,
//       ),
//     );
//
//     final result = await showDialog<List<DateTime?>>(
//       context: context,
//       builder: (ctx) {
//         List<DateTime?> selectedDates = List.from(initialDates);
//         TimeOfDay fromTime = TimeOfDay.fromDateTime(
//           _startDate ?? DateTime.now(),
//         );
//         TimeOfDay toTime = TimeOfDay.fromDateTime(_endDate ?? DateTime.now());
//
//         return Theme(
//           data: Theme.of(ctx).copyWith(
//             splashFactory: NoSplash.splashFactory,
//             highlightColor: Colors.transparent,
//             splashColor: Colors.transparent,
//             hoverColor: Colors.transparent,
//             colorScheme: const ColorScheme.light(primary: Color(0xFF75985E)),
//           ),
//           child: Center(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(16.r),
//               child: Material(
//                 elevation: 10,
//                 color: Colors.white,
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(
//                     maxWidth: isTablet ? 300.w : 340.w,
//                     maxHeight: isTablet ? 310.h : 350.h,
//                   ),
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: 8.w,
//                       vertical: 12.h,
//                     ),
//                     child: StatefulBuilder(
//                       builder: (contextSB, setStateSB) {
//                         return Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Expanded(
//                               child: SingleChildScrollView(
//                                 physics: const BouncingScrollPhysics(),
//                                 child: CalendarDatePicker2(
//                                   config: config,
//                                   value: selectedDates,
//                                   onValueChanged: (dates) => setStateSB(
//                                         () => selectedDates = List.from(dates),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             SizedBox(height: 12.h),
//                             Container(
//                               padding: EdgeInsets.symmetric(vertical: 8.h),
//                               margin: EdgeInsets.symmetric(horizontal: 10.w),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFEBFAF2),
//                                 borderRadius: BorderRadius.circular(8.r),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                                 children: [
//                                   Expanded(
//                                     child: _buildTimeSelector(
//                                       context: context,
//                                       title: "From",
//                                       date: selectedDates.isNotEmpty
//                                           ? selectedDates[0]
//                                           : null,
//                                       time: fromTime,
//                                       isTablet: isTablet,
//                                       onTimeTap: () async {
//                                         final picked = await showTimePicker(
//                                           context: context,
//                                           initialTime: fromTime,
//                                         );
//                                         if (picked != null)
//                                           setStateSB(() => fromTime = picked);
//                                       },
//                                     ),
//                                   ),
//                                   Container(
//                                     width: 1,
//                                     height: 30.h,
//                                     color: Colors.grey.withOpacity(0.3),
//                                   ),
//                                   Expanded(
//                                     child: _buildTimeSelector(
//                                       context: context,
//                                       title: "To",
//                                       date: selectedDates.length > 1
//                                           ? selectedDates[1]
//                                           : null,
//                                       time: toTime,
//                                       isTablet: isTablet,
//                                       onTimeTap: () async {
//                                         final picked = await showTimePicker(
//                                           context: context,
//                                           initialTime: toTime,
//                                         );
//                                         if (picked != null)
//                                           setStateSB(() => toTime = picked);
//                                       },
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             SizedBox(height: 12.h),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.end,
//                               children: [
//                                 TextButton(
//                                   onPressed: () => Navigator.of(ctx).pop(null),
//                                   child: Text(
//                                     'CANCEL',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.w500,
//                                       color: Colors.grey[700],
//                                       fontSize: isTablet ? 8.sp : 13.sp,
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 8.w),
//                                 TextButton(
//                                   onPressed: () {
//                                     if (selectedDates.isEmpty) {
//                                       Navigator.of(ctx).pop(null);
//                                       return;
//                                     }
//
//                                     DateTime? start = selectedDates[0];
//                                     DateTime? end = selectedDates.length > 1
//                                         ? selectedDates[1]
//                                         : null;
//
//                                     if (start != null) {
//                                       start = DateTime(
//                                         start.year,
//                                         start.month,
//                                         start.day,
//                                         fromTime.hour,
//                                         fromTime.minute,
//                                       );
//                                     }
//                                     if (end != null) {
//                                       end = DateTime(
//                                         end.year,
//                                         end.month,
//                                         end.day,
//                                         toTime.hour,
//                                         toTime.minute,
//                                       );
//                                     } else if (selectedDates.length < 2) {
//                                       ScaffoldMessenger.of(
//                                         context,
//                                       ).showSnackBar(
//                                         const SnackBar(
//                                           content: Text(
//                                             "Please select a check-out date.",
//                                           ),
//                                         ),
//                                       );
//                                       return;
//                                     }
//                                     Navigator.of(ctx).pop([start, end]);
//                                   },
//                                   child: Text(
//                                     'OK',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.w700,
//                                       color: const Color(0xFF75985E),
//                                       fontSize: isTablet ? 8.sp : 13.sp,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//
//     if (result != null && result.isNotEmpty) {
//       setState(() {
//         _startDate = result[0];
//         _endDate = result.length > 1 ? result[1] : null;
//         _updateDateRangeLabel();
//         _isInitialFilterApplied = false;
//       });
//
//       if (_startDate != null && _endDate != null) {
//         _fetchRevenue();
//       }
//     }
//   }
//
//   Widget _buildTimeSelector({
//     required BuildContext context,
//     required String title,
//     required DateTime? date,
//     required TimeOfDay time,
//     required bool isTablet,
//     required VoidCallback onTimeTap,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         Text(
//           date != null
//               ? '$title: ${DateFormat('dd MMM').format(date)}'
//               : '$title: -',
//           style: TextStyle(
//             fontSize: isTablet ? 8.sp : 12.sp,
//             color: Colors.grey[700],
//           ),
//         ),
//         SizedBox(height: 4.h),
//         GestureDetector(
//           onTap: onTimeTap,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.access_time,
//                 size: isTablet ? 12.sp : 14.sp,
//                 color: const Color(0xFF75985E),
//               ),
//               SizedBox(width: 4.w),
//               Text(
//                 time.format(context),
//                 style: TextStyle(
//                   fontSize: isTablet ? 8.sp : 13.sp,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }