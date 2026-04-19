// import 'package:calendar_date_picker2/calendar_date_picker2.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart';
//
// import '../../widgets/custom/gradient_app_bar.dart';
// import '../../widgets/reports/filter_chip.dart';
// import '../../widgets/reports/invoice_card.dart';
// import '../../widgets/reports/summary_card.dart';
//
// class TaxReport extends StatefulWidget {
//   const TaxReport({super.key});
//
//   @override
//   State<TaxReport> createState() => _TaxReportState();
// }
//
// class _TaxReportState extends State<TaxReport> {
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String _dateRangeLabel = "Date Range";
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF3F3F3),
//       appBar: const GradientAppBar(title: "Tax Report (GST)"),
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _filters(),
//             _summaryGrid(),
//             _otaHeader(),
//             _exportButton(),
//             SizedBox(height: 5.h),
//             InvoiceCard(
//               date: "26 Sep 2025",
//               invoiceNo: "#INV-9921",
//               guestName: "SANJAY J",
//               taxableAmount: "₹ 4,500.00",
//               cgst: "450",
//               sgst: "450",
//               totalGst: "₹ 2,40,000.00",
//             ),
//             InvoiceCard(
//               date: "26 Sep 2025",
//               invoiceNo: "#INV-9921",
//               guestName: "SANJAY J",
//               taxableAmount: "₹ 4,500.00",
//               cgst: "450",
//               sgst: "450",
//               totalGst: "₹ 2,40,000.00",
//             ),
//             InvoiceCard(
//               date: "26 Sep 2025",
//               invoiceNo: "#INV-9921",
//               guestName: "SANJAY J",
//               taxableAmount: "₹ 4,500.00",
//               cgst: "450",
//               sgst: "450",
//               totalGst: "₹ 2,40,000.00",
//             ),
//
//             SizedBox(height: 20.h),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _filters() {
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
//     // 1. Prepare Initial Data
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
//         fontSize: 14.sp,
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
//
//         TimeOfDay fromTime = TimeOfDay.fromDateTime(
//           selectedDates.isNotEmpty && selectedDates[0] != null
//               ? selectedDates[0]!
//               : DateTime.now(),
//         );
//
//         TimeOfDay toTime = TimeOfDay.fromDateTime(
//           selectedDates.length > 1 && selectedDates[1] != null
//               ? selectedDates[1]!
//               : DateTime.now().add(const Duration(hours: 2)),
//         );
//
//         return Theme(
//           data: Theme.of(ctx).copyWith(
//             splashFactory: NoSplash.splashFactory,
//             highlightColor: Colors.transparent,
//             splashColor: Colors.transparent,
//             hoverColor: Colors.transparent,
//             colorScheme: const ColorScheme.light(
//               primary: Color(0xFF75985E),
//             ), // For TimePicker
//           ),
//           child: Center(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(16.r),
//               child: Material(
//                 elevation: 10,
//                 color: Colors.white,
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(
//                     maxWidth: 340.w,
//                     maxHeight: 350.h,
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
//                                   onValueChanged: (dates) {
//                                     setStateSB(() {
//                                       selectedDates = List.from(dates);
//                                     });
//                                   },
//                                 ),
//                               ),
//                             ),
//
//                             SizedBox(height: 12.h),
//
//                             Container(
//                               padding: EdgeInsets.symmetric(vertical: 8.h),
//                               margin: EdgeInsets.symmetric(horizontal: 10.w),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFEBFAF2),
//                                 borderRadius: BorderRadius.circular(8.r),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceAround,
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
//                                         if (picked != null) {
//                                           setStateSB(() => fromTime = picked);
//                                         }
//                                       },
//                                     ),
//                                   ),
//
//                                   Container(
//                                     width: 1,
//                                     height: 30.h,
//                                     color: Colors.grey.withOpacity(0.3),
//                                   ),
//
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
//                                         if (picked != null) {
//                                           setStateSB(() => toTime = picked);
//                                         }
//                                       },
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//
//                             SizedBox(height: 12.h),
//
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
//                                     } else {
//                                       if (selectedDates.length < 2) {
//                                         ScaffoldMessenger.of(
//                                           context,
//                                         ).showSnackBar(
//                                           const SnackBar(
//                                             content: Text(
//                                               "Please select a check-out date.",
//                                             ),
//                                           ),
//                                         );
//                                         return;
//                                       }
//                                     }
//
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
//       });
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
//   Widget _summaryGrid() {
//     return Container(
//       padding: EdgeInsets.all(14.r),
//       child: GridView.count(
//         crossAxisCount: 2,
//         crossAxisSpacing: 8.w,
//         mainAxisSpacing: 8.h,
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         childAspectRatio: 2.2,
//         children: const [
//           SummaryCard(
//             title: "TOTAL TAXABLE",
//             value: "186",
//             imagePath: 'assets/images/cash.png',
//           ),
//           SummaryCard(
//             title: "TOTAL GST",
//             value: "₹ 28.45L",
//             imagePath: 'assets/images/blue_cash.png',
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _otaHeader() {
//     return Container(
//       padding: EdgeInsets.only(top: 1.r, left: 14.r, right: 14.r, bottom: 5.r),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             "TRANSACTION",
//             style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.sp),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _exportButton() {
//     return Container(
//       padding: EdgeInsets.only(left: 14.r, right: 14.r, top: 1.r, bottom: 1.r),
//       width: double.infinity,
//       child: ElevatedButton.icon(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF7DA15D),
//           padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8.r),
//           ),
//         ),
//         icon: Icon(Icons.download, color: Colors.white, size: 20.sp),
//         label: Text(
//           "Export Invoice",
//           style: TextStyle(color: Colors.white, fontSize: 11.sp),
//         ),
//         onPressed: () {},
//       ),
//     );
//   }
// }
