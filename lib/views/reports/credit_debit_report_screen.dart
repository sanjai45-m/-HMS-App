import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/reports_model/credit_debit_report.dart';
import '../../models/reports_model/credit_debit_screen_request_model.dart';
import '../../providers/reports/credit_debit_report_provider.dart';
import '../../providers/reports/credit_debit_screen_report_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';


class CreditDebitReportScreen extends StatefulWidget {
  const CreditDebitReportScreen({super.key});

  @override
  State<CreditDebitReportScreen> createState() => _CreditDebitReportScreenState();
}

class _CreditDebitReportScreenState extends State<CreditDebitReportScreen> {
  late CreditDebitScreenReportProvider _provider;
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  String _headerMonthLabel = "";
  String _headerRangeLabel = "";
  late CreditDebitReportProvider _pdfProvider;
  Uint8List? _reportPdfBytes;
  bool _isSharing = false;


  @override
  void initState() {
    super.initState();
    _provider = CreditDebitScreenReportProvider();
    _pdfProvider = CreditDebitReportProvider();

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    _selectedDateRange = DateTimeRange(start: start, end: end);

    _fromDate = _formatDate(start);
    _toDate = _formatDate(end);

    _updateHeaderLabels();

    Future.microtask(() async {
      await _provider.getAllCreditDebit(
        CreditDebitScreenRequestModel(
          fromDate: _fromDate,
          toDate: _toDate,
        ),
      );

      await _fetchPdf();
    });
  }

  Future<void> _fetchPdf() async {
    final bytes = await _pdfProvider.fetchCreditDebitReportPdf(
      CreditDebitReportModel(
        fromDate: _fromDate,
        toDate: _toDate,
      ),
    );

    if (!mounted) return;

    setState(() {
      _reportPdfBytes = bytes;
    });
  }




  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void _updateHeaderLabels() {
    final range = _selectedDateRange!;
    _headerMonthLabel = DateFormat.yMMMM().format(range.start);
    _headerRangeLabel =
    "${DateFormat('dd/MM/yyyy').format(range.start)} - ${DateFormat('dd/MM/yyyy').format(range.end)}";
  }


  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<CreditDebitScreenReportProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Scaffold(
                  backgroundColor: Colors.white,
                  appBar: GradientAppBar(title: "Credit Debit Report"),
                  body: SafeArea(
                    bottom: false,
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xffF9F9F9),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(12.0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Color(0xffF9F9F9),
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(12.0),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.vertical(
                                                  top: Radius.circular(12.r),
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Padding(
                                                    padding: EdgeInsets.all(16.w),
                                                    child: Row(
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              GestureDetector(
                                                                onTap: () async {
                                                                  final picked = await _showCustomDatePicker(
                                                                    context,
                                                                    _selectedDateRange,
                                                                  );

                                                                  if (picked != null) {
                                                                    setState(() {
                                                                      _selectedDateRange = picked;
                                                                      _fromDate = _formatDate(picked.start);
                                                                      _toDate = _formatDate(picked.end);
                                                                      _updateHeaderLabels();
                                                                    });

                                                                    await _provider.getAllCreditDebit(
                                                                      CreditDebitScreenRequestModel(
                                                                        fromDate: _fromDate,
                                                                        toDate: _toDate,
                                                                      ),
                                                                    );

                                                                    await _fetchPdf();
                                                                  }
                                                                },
                                                                child: Row(
                                                                  mainAxisSize: MainAxisSize.min,
                                                                  children: [
                                                                    Text(
                                                                      _headerMonthLabel,
                                                                      style: TextStyle(
                                                                        fontSize: isTablet ? 8.sp : 14.sp,
                                                                        fontWeight: FontWeight.w600,
                                                                        color: Colors.black,
                                                                      ),
                                                                    ),
                                                                    SizedBox(width: 6.w),
                                                                    Icon(
                                                                      Icons.keyboard_arrow_down_rounded,
                                                                      size: isTablet ? 14.sp : 18.sp,
                                                                      color: Colors.black,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              SizedBox(height: 3.h),
                                                              Text(
                                                                _headerRangeLabel,
                                                                style: TextStyle(
                                                                  fontSize: isTablet ? 7.3.sp : 13.sp,
                                                                  color: Colors.grey.shade600,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        if (_reportPdfBytes != null && _reportPdfBytes!.isNotEmpty && provider.services.isNotEmpty)
                                                          Padding(
                                                            padding: EdgeInsets.only(left: 8.w),
                                                            child: ElevatedButton.icon(
                                                              onPressed: _isSharing ? null : () async {
                                                                setState(() => _isSharing = true);

                                                                final tempDir = await getTemporaryDirectory();
                                                                final file = File("${tempDir.path}/Credit_Debit_Report.pdf");
                                                                await file.writeAsBytes(_reportPdfBytes!);

                                                                await Share.shareXFiles(
                                                                  [XFile(file.path)],
                                                                  text: "Credit Debit Report ($_headerRangeLabel)",
                                                                );

                                                                setState(() => _isSharing = false);
                                                              },
                                                              icon: Icon(
                                                                Icons.share,
                                                                size: isTablet ? 10.sp : 16.sp,
                                                                color: Colors.white,
                                                              ),
                                                              label: Text(
                                                                "Share",
                                                                style: TextStyle(
                                                                  fontSize: isTablet ? 8.sp : 12.sp,
                                                                  color: Colors.white,
                                                                ),
                                                              ),
                                                              style: ElevatedButton.styleFrom(
                                                                backgroundColor: const Color(0xff75985E),
                                                                padding: EdgeInsets.symmetric(
                                                                  horizontal: 10.w,
                                                                  vertical: isTablet ? 4.h : 6.h,
                                                                ),
                                                                shape: RoundedRectangleBorder(
                                                                  borderRadius: BorderRadius.circular(6),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),

                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 5.h),
                                            Padding(
                                              padding: EdgeInsets.fromLTRB(12.w, 1.h, 12.w, 1.h),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Container(
                                                          padding: EdgeInsets.all(isTablet ? 8.w : 10.w),
                                                          decoration: BoxDecoration(
                                                            color: Colors.white,
                                                            borderRadius: BorderRadius.circular(14.r),
                                                          ),
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                children: [
                                                                  Text(
                                                                    "Credit",
                                                                    style: TextStyle(
                                                                      fontSize: isTablet ? 8.sp : 14.sp,
                                                                      fontWeight: FontWeight.w500,
                                                                      color: Colors.black,
                                                                    ),
                                                                  ),
                                                                  Container(
                                                                    width: 20.w,
                                                                    height: 20.w,
                                                                    decoration: BoxDecoration(
                                                                      color: Color(0xFF1FA155),
                                                                      shape: BoxShape.circle,
                                                                    ),
                                                                    child: Icon(
                                                                      Icons.arrow_downward_rounded,
                                                                      size: isTablet ? 10.sp : 14.sp,
                                                                      color: Colors.white,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(height: isTablet ? 3.h : 5.h),
                                                              Text(
                                                                "₹ ${provider.totalCredit.toStringAsFixed(2)}",
                                                                style: TextStyle(
                                                                  fontSize: isTablet ? 7.6.sp : 14.sp,
                                                                  fontWeight: FontWeight.w700,
                                                                  color: Colors.black,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 12.w),
                                                      Expanded(
                                                        child: Container(
                                                          padding: EdgeInsets.all(isTablet ? 8.w : 10.w),
                                                          decoration: BoxDecoration(
                                                            color: Colors.white,
                                                            borderRadius: BorderRadius.circular(14.r),
                                                          ),
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                children: [
                                                                  Text(
                                                                    "Debit",
                                                                    style: TextStyle(
                                                                      fontSize: isTablet ? 8.sp : 14.sp,
                                                                      fontWeight: FontWeight.w500,
                                                                      color: Colors.black,
                                                                    ),
                                                                  ),
                                                                  Container(
                                                                    width: 20.w,
                                                                    height: 20.w,
                                                                    decoration: BoxDecoration(
                                                                      color: Color(0xFFEB5569),
                                                                      shape: BoxShape.circle,
                                                                    ),
                                                                    child: Icon(
                                                                      Icons.arrow_upward_rounded,
                                                                      size: isTablet ? 10.sp : 14.sp,
                                                                      color: Colors.white,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(height: isTablet ? 3.h : 5.h),
                                                              Text(
                                                                "₹ ${provider.totalDebit.toStringAsFixed(2)}",
                                                                style: TextStyle(
                                                                  fontSize: isTablet ? 7.5.sp : 14.sp,
                                                                  fontWeight: FontWeight.w700,
                                                                  color: Colors.black,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 10.h),
                                                  Container(
                                                    width: double.infinity,
                                                    padding: EdgeInsets.all(isTablet ? 8.w : 10.w),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.circular(14.r),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Text(
                                                              "Net Balance",
                                                              style: TextStyle(
                                                                fontSize: isTablet ? 8.sp : 14.sp,
                                                                fontWeight: FontWeight.w500,
                                                                color: Colors.black,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(height: isTablet ? 3.h : 5.h),
                                                        Text(
                                                          "₹ ${provider.balance.toStringAsFixed(2)}",
                                                          style: TextStyle(
                                                            fontSize: isTablet ? 7.5.sp : 14.sp,
                                                            fontWeight: FontWeight.w700,
                                                            color: Colors.black,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 10.h),
                                            Expanded(
                                              child: Container(
                                                color: Colors.white,
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Padding(
                                                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                                                      child: Text(
                                                        "Credit & Debit Transaction",
                                                        style: TextStyle(
                                                          fontSize: isTablet ? 7.3.sp : 13.sp,
                                                          fontWeight: FontWeight.w600,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ),

                                                    Expanded(
                                                      child: provider.isLoading
                                                          ? Center(child: CircularProgressIndicator())
                                                          : provider.services.isEmpty
                                                          ? Center(
                                                        child: Text(
                                                          "No transactions found",
                                                          style: TextStyle(color: Colors.grey),
                                                        ),
                                                      )
                                                          : ListView.builder(
                                                        padding: EdgeInsets.zero,
                                                        itemCount: provider.services.length,
                                                        itemBuilder: (context, index) {
                                                          final tx = provider.services[index];
                                                          return transactionRow(
                                                            isCredit: tx.isCredit,
                                                            title: tx.description,
                                                            subtitle: tx.type,
                                                            time: DateFormat('dd-MM-yyyy  hh:mm a')
                                                                .format(tx.date),
                                                            amount: tx.isCredit
                                                                ? "₹ ${tx.credit.toStringAsFixed(2)}"
                                                                : "₹ ${tx.debit.toStringAsFixed(2)}",
                                                            paymentMode: tx.reference ?? "-",
                                                            backgroundColor: index.isEven
                                                                ? const Color(0xFFF8F9F8)
                                                                : const Color(0xFFFFFFFF),
                                                            isTablet: isTablet,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 10.h),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Widget transactionRow({
  required bool isCredit,
  required String title,
  required String subtitle,
  required String time,
  required String amount,
  required String paymentMode,
  required Color backgroundColor,
  bool isTablet = false,
}) {
  return Container(
    color: backgroundColor,
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 19.w,
          height: 19.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCredit ? Color(0xFF1FA155) : Color(0xFFEB5569),
          ),
          child: Icon(
            isCredit
                ? Icons.arrow_downward_rounded
                : Icons.arrow_upward_rounded,
            color: Colors.white,
            size: isTablet ? 12.sp : 15.sp,
          ),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isTablet ? 7.3.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    color: Color(0xff808080),
                  ),
                ),
              ],
            ),
          ),
        ),

        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: TextStyle(
                fontSize:isTablet ? 7.3.sp : 13.sp,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize:isTablet ? 7.5.sp : 12.sp,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Future<DateTimeRange?> _showCustomDatePicker(
    BuildContext context,
    DateTimeRange? selectedDateRange,
    ) async {
  DateTime? rangeStart = selectedDateRange?.start != null
      ? DateTime(selectedDateRange!.start.year, selectedDateRange!.start.month, selectedDateRange!.start.day)
      : null;
  DateTime? rangeEnd = selectedDateRange?.end != null
      ? DateTime(selectedDateRange!.end.year, selectedDateRange!.end.month, selectedDateRange!.end.day)
      : null;

  DateTime displayedMonth = DateTime(
    selectedDateRange?.start?.year ?? DateTime.now().year,
    selectedDateRange?.start?.month ?? DateTime.now().month,
    1,
  );

  final isTablet = ScreenUtil().screenWidth > 600;
  final headerColor = const Color(0xff75985E);
  final rangeFillColor = const Color(0x1AE85829);

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  return await showDialog<DateTimeRange>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        child: StatefulBuilder(builder: (context, setState) {
          final year = displayedMonth.year;
          final month = displayedMonth.month;
          final firstOfMonth = DateTime(year, month, 1);
          final firstWeekdayIndex = firstOfMonth.weekday % 7;
          final daysInMonth = DateTime(year, month + 1, 1).subtract(const Duration(days: 1)).day;

          final totalCells = (() {
            final raw = firstWeekdayIndex + daysInMonth;
            final rows = (raw / 7).ceil();
            return rows * 7;
          })();
          final rows = (totalCells / 7).ceil();
          final calendarHeight = isTablet ? 240.h : 210.h;
          final weekdayRowHeight = isTablet ? 40.h : 28.h;
          final dayGridHeight = calendarHeight - weekdayRowHeight;
          final cellHeight = dayGridHeight / rows;

          void _onDayTap(DateTime tapped) {
            final t = _dateOnly(tapped);
            setState(() {
              if (rangeStart == null) {
                rangeStart = t;
                rangeEnd = null;
              } else if (rangeStart != null && rangeEnd == null) {
                if (t.isBefore(rangeStart!)) {
                  rangeEnd = rangeStart;
                  rangeStart = t;
                } else {
                  rangeEnd = t;
                }
              } else {
                rangeStart = t;
                rangeEnd = null;
              }
            });
          }

          return Container(
            width: isTablet ? 220.w : 85.w,
            padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.chevron_left, size: isTablet ? 18.sp : 22),
                      onPressed: () {
                        setState(() {
                          displayedMonth = DateTime(displayedMonth.year, displayedMonth.month - 1, 1);
                        });
                      },
                    ),
                    Text(
                      DateFormat.yMMMM().format(displayedMonth),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.chevron_right, size: isTablet ? 18.sp : 22),
                      onPressed: () {
                        setState(() {
                          displayedMonth = DateTime(displayedMonth.year, displayedMonth.month + 1, 1);
                        });
                      },
                    ),
                  ],
                ),

                SizedBox(height: isTablet ? 4.h : 6.h),
                Container(
                  height: weekdayRowHeight,
                  child: Row(
                    children: List.generate(7, (i) {
                      const weekdayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                      return Expanded(
                        child: Center(
                          child: Text(
                            weekdayNames[i],
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(
                  height: calendarHeight - weekdayRowHeight,
                  child: Column(
                    children: List.generate(rows, (row) {
                      return SizedBox(
                        height: cellHeight,
                        child: Row(
                          children: List.generate(7, (col) {
                            final cellIndex = row * 7 + col;
                            final dayNumber = cellIndex - firstWeekdayIndex + 1;
                            if (cellIndex < firstWeekdayIndex || dayNumber > daysInMonth) {
                              return Expanded(child: SizedBox());
                            }
                            final dayDate = DateTime(year, month, dayNumber);
                            final today = _dateOnly(DateTime.now());
                            final isToday = _isSameDay(dayDate, today);
                            final start = rangeStart;
                            final end = rangeEnd;
                            final inRange = start != null && end != null && (dayDate.isAfter(start) && dayDate.isBefore(end));
                            final isStart = start != null && _isSameDay(dayDate, start);
                            final isEnd = end != null && _isSameDay(dayDate, end);

                            Widget cellChild;
                            if (isStart || isEnd) {
                              cellChild = Container(
                                width: isTablet ? 30.w : 36.w,
                                height: isTablet ? 30.w : 36.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: headerColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                              );
                            } else if (inRange) {
                              cellChild = Container(
                                width: isTablet ? 30.w : 36.w,
                                height: isTablet ? 30.w : 36.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: rangeFillColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                              );
                            } else if (isToday) {
                              cellChild = Container(
                                width: isTablet ? 30.w : 36.w,
                                height: isTablet ? 30.w : 36.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: headerColor, width: 1.4),
                                ),
                                child: Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            } else {
                              cellChild = Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              );
                            }
                            return Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18.r),
                                onTap: () => _onDayTap(dayDate),
                                child: Center(child: cellChild),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                  ),
                ),

                SizedBox(height: isTablet ? 14.h : 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: headerColor,
                          fontWeight: FontWeight.w500,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: isTablet ? 18.w : 12.w),
                    TextButton(
                      onPressed: () {
                        if (rangeStart == null) {
                          Navigator.of(dialogContext).pop(null);
                        } else {
                          final result = DateTimeRange(
                            start: _dateOnly(rangeStart!),
                            end: _dateOnly(rangeEnd ?? rangeStart!),
                          );
                          Navigator.of(dialogContext).pop(result);
                        }
                      },
                      child: Text(
                        'OK',
                        style: TextStyle(
                          color: headerColor,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      );
    },
  );
}