import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/dashboard/cashbook_transaction_model.dart';
import '../../providers/dashboard/cashbook_provider.dart';
import '../../widgets/reports/filter_chip.dart';

class CashBalanceDetailsScreen extends StatefulWidget {
  final DateTimeRange? initialRange;

  const CashBalanceDetailsScreen({super.key, this.initialRange});

  @override
  State<CashBalanceDetailsScreen> createState() =>
      _CashBalanceDetailsScreenState();
}

class _CashBalanceDetailsScreenState extends State<CashBalanceDetailsScreen> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _selectedPaymentType = 'All Types';
  DateTimeRange? _selectedRange;
  String _dateLabel = "Select Date Range";

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);

    _selectedRange =
        widget.initialRange ??
        DateTimeRange(start: DateTime.now(), end: DateTime.now());
    _updateDateLabel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialData();
    });
  }

  void _fetchInitialData() {
    final provider = context.read<CashBookProvider>();
    if (_selectedRange != null) {
      provider.fetchCashBookTransactions(
        context: context,
        fromDate: _selectedRange!.start,
        toDate: _selectedRange!.end,
      );
    }
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {}
  }

  void _handleSearch(String query) {
    setState(() {});
  }

  void _updateDateLabel() {
    if (_selectedRange == null) {
      _dateLabel = "Select Date Range";
      return;
    }

    final r = _selectedRange!;
    setState(() {
      _dateLabel =
          "${DateFormat('dd MMM yyyy').format(r.start)} - "
          "${DateFormat('dd MMM yyyy').format(r.end)}";
    });
  }

  Future<void> _openDatePickerDialog() async {
    final provider = context.read<CashBookProvider>();

    final picked = await _showCustomDatePicker(context, _selectedRange);

    if (picked == null) return;

    setState(() {
      _selectedRange = picked;
      _updateDateLabel();
    });

    provider.fetchCashBookTransactions(
      context: context,
      fromDate: picked.start,
      toDate: picked.end,
    );
  }

  bool _isRangeIncludingCurrentDate(DateTimeRange? range) {
    if (range == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final start = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    );
    final end = DateTime(range.end.year, range.end.month, range.end.day);

    return (today.isAtSameMomentAs(start) || today.isAfter(start)) &&
        (today.isAtSameMomentAs(end) || today.isBefore(end));
  }

  Future<DateTimeRange?> _showCustomDatePicker(
    BuildContext context,
    DateTimeRange? selectedDateRange,
  ) async {
    DateTime? rangeStart = selectedDateRange?.start != null
        ? DateTime(
            selectedDateRange!.start.year,
            selectedDateRange!.start.month,
            selectedDateRange!.start.day,
          )
        : null;
    DateTime? rangeEnd = selectedDateRange?.end != null
        ? DateTime(
            selectedDateRange!.end.year,
            selectedDateRange!.end.month,
            selectedDateRange!.end.day,
          )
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              final year = displayedMonth.year;
              final month = displayedMonth.month;
              final firstOfMonth = DateTime(year, month, 1);
              final firstWeekdayIndex = firstOfMonth.weekday % 7;
              final daysInMonth = DateTime(
                year,
                month + 1,
                1,
              ).subtract(const Duration(days: 1)).day;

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
                          icon: Icon(
                            Icons.chevron_left,
                            size: isTablet ? 18.sp : 22,
                          ),
                          onPressed: () {
                            setState(() {
                              displayedMonth = DateTime(
                                displayedMonth.year,
                                displayedMonth.month - 1,
                                1,
                              );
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
                          icon: Icon(
                            Icons.chevron_right,
                            size: isTablet ? 18.sp : 22,
                          ),
                          onPressed: () {
                            setState(() {
                              displayedMonth = DateTime(
                                displayedMonth.year,
                                displayedMonth.month + 1,
                                1,
                              );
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
                          const weekdayNames = [
                            'Sun',
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                          ];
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
                                final dayNumber =
                                    cellIndex - firstWeekdayIndex + 1;
                                if (cellIndex < firstWeekdayIndex ||
                                    dayNumber > daysInMonth) {
                                  return Expanded(child: SizedBox());
                                }
                                final dayDate = DateTime(
                                  year,
                                  month,
                                  dayNumber,
                                );
                                final today = _dateOnly(DateTime.now());
                                final isToday = _isSameDay(dayDate, today);
                                final start = rangeStart;
                                final end = rangeEnd;
                                final inRange =
                                    start != null &&
                                    end != null &&
                                    (dayDate.isAfter(start) &&
                                        dayDate.isBefore(end));
                                final isStart =
                                    start != null && _isSameDay(dayDate, start);
                                final isEnd =
                                    end != null && _isSameDay(dayDate, end);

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
                                      border: Border.all(
                                        color: headerColor,
                                        width: 1.4,
                                      ),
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
            },
          ),
        );
      },
    );
  }

  Widget _buildTransactionCard(
    BuildContext context,
    CashBookTransaction transaction,
    bool isLast,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('hh:mm a');
    final isCredit = transaction.paymentType.toLowerCase() == 'credit';

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xffEDEDED)),
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Title + Credit/Debit
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  transaction.purpose.length > 35
                      ? '${transaction.purpose.substring(0, 30)}...'
                      : transaction.purpose,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF101828),
                  ),
                  maxLines: 1,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: isTablet ? 2.h : 4.h),
                decoration: BoxDecoration(
                  color: isCredit
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFFEF5350),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  transaction.paymentType.toUpperCase(),
                  style: TextStyle(
                    fontSize: isTablet ? 5.sp : 10.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 7.h),

          /// Amount + Running Balance (TOP)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Amount',
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 11.sp,
                      color: const Color(0xFF667085),
                    ),
                  ),
                  Text(
                    '₹ ${transaction.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w700,
                      color: isCredit
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFEF5350),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Running Balance',
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 11.sp,
                      color: const Color(0xFF667085),
                    ),
                  ),
                  Text(
                    '₹ ${transaction.runningBalance.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF101828),
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 6.h),
          Divider(height: 1.h, color: Colors.grey[300]),
          SizedBox(height: 6.h),

          /// Date + Time (BOTTOM)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date',
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 11.sp,
                      color: const Color(0xFF667085),
                    ),
                  ),
                  Text(
                    dateFormat.format(transaction.enteredDate),
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF101828),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Time',
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 11.sp,
                      color: const Color(0xFF667085),
                    ),
                  ),
                  Text(
                    timeFormat.format(transaction.createdDate),
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF101828),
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

  Widget _filters(CashBookProvider provider) {
    return Container(
      padding: EdgeInsets.all(14.r),
      color: Colors.white,
      child: Row(
        children: [
          FilterChipWidget(label: _dateLabel, onTap: _openDatePickerDialog),
          SizedBox(width: 12.w),
          _buildPaymentTypeFilter(),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }

  Widget _buildPaymentTypeFilter() {
    final isTablet = ScreenUtil().screenWidth > 600;
    final paymentTypes = ['All Types', 'Credit', 'Debit'];

    return SizedBox(
      width: 120.w,
      child: PopupMenuButton<String>(
        offset: const Offset(0, 35),
        constraints: BoxConstraints(minWidth: 120.w, maxWidth: 120.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
        color: Colors.white,
        elevation: 2,
        padding: EdgeInsets.zero,
        itemBuilder: (BuildContext context) {
          return paymentTypes.map((type) {
            return PopupMenuItem(
              value: type,
              height: 35.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(
                type,
                style: TextStyle(fontSize: isTablet ? 8.sp : 11.sp),
              ),
            );
          }).toList();
        },
        onSelected: (value) {
          setState(() {
            _selectedPaymentType = value;
          });
        },
        child: Container(
          height: 30.h,
          padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _selectedPaymentType,
                  style: TextStyle(
                    color: const Color(0xFF45474C),
                    fontSize: isTablet ? 8.sp : 11.sp,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF45474C),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceSummary(CashBookProvider provider) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final data = provider.cashBookData;

    if (data == null) return const SizedBox();
    final isCurrentDate = _isRangeIncludingCurrentDate(_selectedRange);
    final closingLabel = isCurrentDate ? 'Current Balance' : 'Closing Balance';

    return Container(
      padding: EdgeInsets.all(12.w),
      color: Colors.white,
      margin: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            label: 'Opening Balance',
            value: '₹ ${data.openingBalance.toStringAsFixed(2)}',
            color: const Color(0xFF101828),
            isTablet: isTablet,
          ),
          _buildStatItem(
            label: closingLabel,
            value: '₹ ${data.closingBalance.toStringAsFixed(2)}',
            color: const Color(0xFF4CAF50),
            isTablet: isTablet,
          ),
          // _buildStatItem(
          //   label: 'Net Change',
          //   value: '₹ ${(data.closingBalance - data.openingBalance).toStringAsFixed(2)}',
          //   color: const Color(0xFF2196F3),
          //   isTablet: isTablet,
          // ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
    required bool isTablet,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 6.sp : 10.sp,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return ResponsiveBuilder(
      builder: (context, _) {
        return Consumer<CashBookProvider>(
          builder: (context, provider, child) {
            final data = provider.cashBookData;
            List<CashBookTransaction> filteredTransactions = data?.data ?? [];

            // Apply search filter
            if (_searchController.text.isNotEmpty) {
              filteredTransactions = filteredTransactions.where((transaction) {
                return transaction.purpose.toLowerCase().contains(
                      _searchController.text.toLowerCase(),
                    ) ||
                    transaction.paymentType.toLowerCase().contains(
                      _searchController.text.toLowerCase(),
                    );
              }).toList();
            }

            // Apply payment type filter
            if (_selectedPaymentType != 'All Types') {
              filteredTransactions = filteredTransactions.where((transaction) {
                return transaction.paymentType.toLowerCase() ==
                    _selectedPaymentType.toLowerCase();
              }).toList();
            }

            return Scaffold(
              backgroundColor: const Color(0xFFF9FAFB),
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF75985E), Color(0xFF75985E)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  padding: isTablet
                      ? EdgeInsets.only(
                          top: 45.h,
                          left: 12.w,
                          right: 12.w,
                          bottom: 5.h,
                        )
                      : EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 10.h,
                          left: 16.w,
                          right: 16.w,
                          bottom: 10.h,
                        ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_showSearch) {
                            setState(() {
                              _showSearch = false;
                              _searchController.clear();
                              _handleSearch('');
                            });
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          width: isTablet ? 20.w : 26.w,
                          height: isTablet ? 20.h : 26.h,
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: _showSearch
                              ? Container(
                                  key: const ValueKey('search'),
                                  height: isTablet ? 28.h : 30.h,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: TextField(
                                    controller: _searchController,
                                    autofocus: true,
                                    cursorColor: Colors.white,
                                    textAlign: TextAlign.start,
                                    textAlignVertical: TextAlignVertical.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Search Transactions",
                                      hintStyle: TextStyle(
                                        color: Colors.white70,
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: Icon(
                                                Icons.close,
                                                color: Colors.white,
                                                size: isTablet ? 10.sp : 18,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                _handleSearch('');
                                              },
                                            )
                                          : null,
                                    ),
                                    onChanged: _handleSearch,
                                  ),
                                )
                              : Text(
                                  "Cash Book Transactions",
                                  key: const ValueKey('title'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                  ),
                                ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _showSearch = !_showSearch;
                            if (!_showSearch) {
                              _searchController.clear();
                              _handleSearch('');
                            }
                          });
                        },
                        child: Image.asset(
                          'assets/images/header_search.png',
                          height: isTablet ? 20.h : 26.h,
                          width: isTablet ? 20.w : 26.w,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              body: Column(
                children: [
                  _filters(provider),

                  if (provider.isLoading) ...[
                    Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: const Color(0xFF75985E),
                        ),
                      ),
                    ),
                  ] else if (provider.errorMessage != null) ...[
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 40.w,
                              color: Colors.red,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              provider.errorMessage!,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: Colors.red,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12.h),
                            ElevatedButton(
                              onPressed: _fetchInitialData,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF75985E),
                              ),
                              child: Text(
                                'Retry',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    _buildBalanceSummary(provider),
                    Expanded(
                      child: filteredTransactions.isEmpty
                          ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/no_feedback.png',
                              width: 200.w,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              "No Cash Book Transactions Found",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                          : ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 16.h),
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = filteredTransactions[index];
                          final isLast =
                              index == filteredTransactions.length - 1;
                          return _buildTransactionCard(
                            context,
                            transaction,
                            isLast,
                          );
                        },
                      ),
                    ),
                  ]

                ],
              ),
            );
          },
        );
      },
    );
  }
}
