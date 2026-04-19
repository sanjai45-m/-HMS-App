import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../providers/reports/stock_report_provider.dart';

class LedgerReportScreen extends StatefulWidget {
  const LedgerReportScreen({super.key});

  @override
  State<LedgerReportScreen> createState() =>
      _LedgerReportScreenState();
}

class _LedgerReportScreenState
    extends State<LedgerReportScreen> {
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  String _headerMonthLabel = "";
  String _headerRangeLabel = "";
  late final ScrollController _scrollController;
  bool _isSharing = false;
  String? _selectedItem;
  int? _selectedItemId;
  String? _selectedActivity;
  bool _isDateSelected = false;
  Uint8List? _reportPdfBytes;

  final List<Map<String, dynamic>> _stocks = List.generate(
    20,
        (i) => {
      "item": "Rice",
      "activity": i % 2 == 0 ? "Stock In" : "Stock Out",
      "qty": 5 + i,
      "date": DateTime.now().subtract(Duration(days: i)),
    },
  );

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    _scrollController = ScrollController();

    _selectedDateRange = DateTimeRange(start: start, end: end);
    _fromDate = _formatDate(start);
    _toDate = _formatDate(end);
    _updateHeaderLabels();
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

  Future<void> _fetchPdf() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _reportPdfBytes = Uint8List.fromList([]);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return ResponsiveBuilder(builder: (context, sizingInfo) {
      final isTablet =
          sizingInfo.deviceScreenType == DeviceScreenType.tablet;

      return GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: const Color(0xffF3F3F3),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(120.h),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF75985E), Color(0xFF75985E)],
                ),
              ),
              padding: EdgeInsets.only(
                top: 45.h,
                left: 12.w,
                right: 12.w,
                bottom: 5.h,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      height: isTablet ? 20.h : 28.h,
                      width: isTablet ? 20.w : 28.w,
                      child: Image.asset(
                        'assets/images/white_back_button.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Ledger Reports',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: isTablet ? 20.h : 28.h,
                    width: isTablet ? 20.w : 28.w,
                  ),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              Container(
                padding:
                EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: "Date",
                      isSelected: _isDateSelected,
                      isTablet: isTablet,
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
                            _isDateSelected = true;
                          });

                          final provider = context.read<StockReportProvider>();
                          provider.setFilters(
                            itemId: _selectedItemId ?? 0,
                            activity: _selectedActivity,
                            fromDate: _fromDate,
                            toDate: _toDate,
                          );

                          await provider.fetchStockReport();
                        }
                      },
                      onClear: () async {
                        setState(() {
                          _isDateSelected = false;
                          _selectedDateRange = null;
                        });

                        final provider = context.read<StockReportProvider>();
                        provider.setFilters(
                          itemId: _selectedItemId ?? 0,
                          activity: _selectedActivity,
                          fromDate: null,
                          toDate: null,
                        );

                        await provider.fetchStockReport();
                      },
                    ),
                    SizedBox(width: 10.w),
                    _buildFilterChip(
                      label: "Ledger type",
                      isSelected: _selectedActivity != null,
                      onTap: () => _showActivityBottomSheet(context),
                      isTablet: isTablet,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 12.w,
                          vertical: isTablet ? 10.h : 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: Color(0xFFDDE6FF)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/cash.png',
                                  width: isTablet ? 14.w : 18.w,
                                  height: isTablet ? 14.w : 18.w,
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  "OPENING BALANCE",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              "₹ 28.45L",
                              style: TextStyle(
                                fontSize: isTablet ? 12.sp : 14.sp,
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
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 12.w,
                          vertical: isTablet ? 10.h : 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: Color(0xFFDDE6FF)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/blueflag.png',
                                  width: isTablet ? 14.w : 18.w,
                                  height: isTablet ? 14.w : 18.w,
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  "CLOSING BALANCE",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              "₹ 24.18L",
                              style: TextStyle(
                                fontSize: isTablet ? 12.sp : 14.sp,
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
              ),
              SizedBox(height: 8.h),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "TRANSACTION",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.5.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Expanded(
                        child: Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: isTablet ? 30.h : 34.h,
                              child: ElevatedButton.icon(
                                onPressed: _isSharing
                                    ? null
                                    : () async {
                                  setState(() => _isSharing = true);
                                  await _fetchPdf();
                                  setState(() => _isSharing = false);
                                },
                                icon: Icon(Icons.download,
                                    size: isTablet ? 14.sp : 18.sp,
                                    color: Colors.white),
                                label: Text(
                                  'Export Invoice',
                                  style: TextStyle(
                                    fontSize:
                                    isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  const Color(0xFF75985E),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(5.r),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Expanded(
                              child: ListView.builder(
                                controller: _scrollController,
                                itemCount: _stocks.length,
                                itemBuilder: (context, index) {
                                  return SettlementReportCard(isTablet: isTablet);
                                },
                              ),
                            ),
                            SizedBox(height: 8.h),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isTablet,
    VoidCallback? onClear,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minWidth: 60.w),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 8.w : 10.w,
          vertical: isTablet ? 5.h : 6.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF75985E)
                : Colors.grey.shade300,
            width: 1.5,
          ),
          color: isSelected
              ? const Color(0xFF75985E).withOpacity(0.12)
              : Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? const Color(0xFF75985E)
                    : Colors.black,
              ),
            ),
            SizedBox(width: 4.w),
            if (isSelected && onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.close,
                  size: 14.sp,
                  color: const Color(0xFF75985E),
                ),
              )
            else
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: isTablet ? 14.sp : 18.sp,
                color: isSelected
                    ? const Color(0xFF75985E)
                    : Colors.black,
              ),
          ],
        ),
      ),
    );
  }

  void _showActivityBottomSheet(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    String? tempSelected = _selectedActivity;

    const activities = [
      "Cash",
      "Bank",
      "Room Revenue",
      "Food & Beverage Revenue",
      "OTA Commission",
      "Salaries Expense",
      "GST Output",
      "GST Input",
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (_) {
        return SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 15.w : 18.w,
                  vertical: isTablet ? 12.h : 15.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.vertical(top: Radius.circular(14.r)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: activities.map(
                                (activity) => _filterTile(
                              activity,
                              tempSelected,
                              isTablet,
                                  (v) async {
                                setState(() {
                                  _selectedActivity = v;
                                });

                                final provider = context.read<StockReportProvider>();
                                provider.setFilters(
                                  itemId: _selectedItemId ?? 0,
                                  activity: v,
                                  fromDate: _fromDate,
                                  toDate: _toDate,
                                );

                                await provider.fetchStockReport();
                                Navigator.pop(context);
                              },
                            ),
                          ).toList(),
                        ),
                      ),
                    ),

                    SizedBox(height: 8.h),

                    if (_selectedActivity != null)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () async {
                            setState(() {
                              _selectedActivity = null;
                            });

                            final provider = context.read<StockReportProvider>();
                            provider.setFilters(
                              itemId: _selectedItemId ?? 0,
                              activity: null,
                              fromDate: _fromDate,
                              toDate: _toDate,
                            );

                            await provider.fetchStockReport();
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.grey,
                            side: BorderSide(color: Colors.grey.shade400),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                          child: Text(
                            'Clear',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

              );
            },
          ),
        );
      },
    );
  }

}

Widget _filterTile(
    String label,
    String? selected,
    bool isTablet,
    ValueChanged<String> onTap,
    ) {
  final isSelected = selected == label;
  return GestureDetector(
    onTap: () => onTap(label),
    child: Container(
      margin: EdgeInsets.only(bottom: isTablet ? 5.h : 6.h),
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 10.w : 12.w,
        vertical: isTablet ? 10.h : 12.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.r),
        color: isSelected
            ? const Color(0xFF75985E).withOpacity(0.1)
            : Colors.transparent,
        border: isSelected
            ? Border.all(color: const Color(0xFF75985E))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check_circle,
              color: const Color(0xFF75985E),
              size: isTablet ? 14.sp : 18.sp,
            ),
        ],
      ),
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

class SettlementReportCard extends StatelessWidget {
  final bool isTablet;

  const SettlementReportCard({super.key, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE6EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/dircal.png',
                width:isTablet ? 12.w :  16.w,
                height: isTablet ? 12.h : 16.h,
                fit: BoxFit.contain,
                color: Color(0xffAEB2C0),
              ),
              SizedBox(width: 6.w),
              Text(
                '26 Sep 2025',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  color: Color(0xffAEB2C0),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  '#INV-9921',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 10.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isTablet ? 26.w : 32.w,
                height: isTablet ? 26.w : 32.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9F9EF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/cash.png',
                  width: isTablet ? 14.w : 18.w,
                  height: isTablet ? 14.w : 18.w,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ROOM NO - 23',
                    style: TextStyle(
                      fontSize: isTablet ? 10.sp : 12.5.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 2.5.h),
                  Text(
                    'FRONT DESK SETTLEMENT',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 10.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF37474F),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Divider(color: const Color(0xFFE5E7EB)),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AMOUNT',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 10.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6E717C),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/arrup.png',
                          width: isTablet ? 14.w : 18.w,
                          height: isTablet ? 14.w : 18.w,
                          fit: BoxFit.contain,
                          color: Color(0xff1FA155),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '₹ 2,40,000.00',
                          style: TextStyle(
                            fontSize: isTablet ? 9.sp : 12.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'BALANCE',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 10.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6E717C),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    '₹ 2,40,000.00',
                    style: TextStyle(
                      fontSize: isTablet ? 9.sp : 12.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}





