import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/dashboard/revenue_screen.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../providers/branch/selected_branch_provider.dart';
import '../../../providers/dashboard/revenue_expense_summary_provider.dart';
import '../../core/utils/helpers.dart';
import '../../models/account/account_list_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/account_payment_tracker/account_payment_tracker_provider.dart';
import '../../providers/dashboard/account_dashboard_provider.dart';
import '../../providers/dashboard/cashbook_provider.dart';
import '../account_payment_tracker/account_payment_tracker_screen.dart';
import 'account_balance_details.dart';
import 'cashbalance_details.dart';

class RevenueCardWidget extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;

  const RevenueCardWidget({super.key, this.startDate, this.endDate});

  @override
  State<RevenueCardWidget> createState() => _RevenueCardWidgetState();
}

class _RevenueCardWidgetState extends State<RevenueCardWidget> {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  int? _selectedAccountId;

  @override
  void initState() {
    super.initState();
    _selectedCashRange = DateTimeRange(
      start: DateTime.now(),
      end: DateTime.now(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _fetchSummary();
      _fetchCashBookData();

      // final accountProvider = Provider.of<AccountsListProvider>(
      //   context,
      //   listen: false,
      // );
      // final activeAccounts = accountProvider.accounts
      //     .where((a) => a.status == true)
      //     .toList();
      //
      // if (activeAccounts.isNotEmpty) {
      //   setState(() {
      //     _selectedAccountId = activeAccounts.first.accountId;
      //   });
      //   _fetchAccountDashboard();
      // }
    });
  }

  DateTimeRange? _selectedCashRange;

  Future<void> _selectCashRange(BuildContext context) async {
    final picked = await _showCustomDatePicker(context, _selectedCashRange);

    if (picked != null) {
      setState(() {
        _selectedCashRange = picked;
      });

      Provider.of<CashBookProvider>(
        context,
        listen: false,
      ).fetchCashBookTransactions(
        context: context,
        fromDate: picked.start,
        toDate: picked.end,
      );

      _fetchAccountDashboard();
    }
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

  @override
  void didUpdateWidget(covariant RevenueCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.startDate != widget.startDate ||
        oldWidget.endDate != widget.endDate) {
      _fetchSummary();
      _fetchCashBookData();
    }
  }

  Future<void> _fetchAccountDashboard() async {
    if (_selectedAccountId == null) {
      print('No account selected');
      return;
    }
    if (_selectedAccountId == null || _selectedCashRange == null) {
      return;
    }

    print('Fetching dashboard for account ID: $_selectedAccountId');

    final provider = Provider.of<AccountDashboardProvider>(
      context,
      listen: false,
    );

    provider.clearData();

    final success = await provider.fetchAccountDashboardDetails(
      accountId: _selectedAccountId!,
      fromDate: _selectedCashRange!.start,
      toDate: _selectedCashRange!.end,
      context: context,
      forceRefresh: true,
    );

    if (!success) {
      print('Failed to fetch account dashboard: ${provider.errorMessage}');
    } else {
      print('Successfully fetched dashboard for account $_selectedAccountId');
      print(
        'Opening: ${provider.accountDashboardData?.accountDetails.openingBalance}',
      );
      print(
        'Closing: ${provider.accountDashboardData?.accountDetails.closingBalance}',
      );
    }
  }

  Future<void> _fetchSummary() async {
    final branchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    final provider = Provider.of<RevenueExpenseSummaryProvider>(
      context,
      listen: false,
    );

    final branchId = int.tryParse(branchProvider.selectedBranchId ?? '') ?? 1;

    bool isForToday = widget.startDate == null && widget.endDate == null;

    if (!isForToday && widget.startDate != null && widget.endDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final start = DateTime(
        widget.startDate!.year,
        widget.startDate!.month,
        widget.startDate!.day,
      );
      final end = DateTime(
        widget.endDate!.year,
        widget.endDate!.month,
        widget.endDate!.day,
      );

      isForToday = start == today && end == today;
    }

    await provider.getRevenueExpenseSummary(
      branchId: branchId,
      startDate: widget.startDate?.toIso8601String(),
      endDate: widget.endDate?.toIso8601String(),
    );
  }

  Future<void> _fetchCashBookData() async {
    final cashBookProvider = Provider.of<CashBookProvider>(
      context,
      listen: false,
    );
    DateTime dateToFetch;
    if (widget.startDate != null && widget.endDate != null) {
      dateToFetch = widget.endDate!;
    } else {
      dateToFetch = DateTime.now();
    }

    final range =
        _selectedCashRange ??
        DateTimeRange(start: DateTime.now(), end: DateTime.now());

    await cashBookProvider.fetchCashBookTransactions(
      context: context,
      fromDate: range.start,
      toDate: range.end,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<
      RevenueExpenseSummaryProvider,
      CashBookProvider,
      AccountDashboardProvider
    >(
      builder:
          (
            context,
            summaryProvider,
            cashBookProvider,
            accountDashboardProvider,
            _,
          ) {
            final summary = summaryProvider.summary;
            final cashBookData = cashBookProvider.cashBookData;

            final accountData =
                accountDashboardProvider.accountDashboardData?.accountDetails;
            final accountDetails =
                accountDashboardProvider.accountDashboardData?.accountDetails;
            return Column(
              children: [
                _buildRevenueCard(
                  dailyRevenue: summary?.dailyRevenue ?? 0,
                  dailyActualRevenue: summary?.dailyActualRevenue ?? 0,
                  dailyPending: summary?.dailyPending ?? 0,
                  monthlyRevenue: summary?.monthlyRevenue ?? 0,
                  monthlyActualRevenue: summary?.monthlyActualRevenue ?? 0,
                  monthlyPending: summary?.monthlyPending ?? 0,
                ),
                SizedBox(height: isTablet ? 6.h : 8.h),
                _buildBalanceCard(
                  cashOpening: cashBookData?.openingBalance ?? 0,
                  cashClosing: cashBookData?.closingBalance ?? 0,
                  accountOpening: accountDetails?.openingBalance ?? 0.0,
                  accountClosing: accountDetails?.closingBalance ?? 0.0,
                ),
                SizedBox(height: isTablet ? 6.h : 8.h),
                _buildExpenseCard(
                  dailyExpense: summary?.dailyExpense ?? 0,
                  monthlyExpense: summary?.monthlyExpense ?? 0,
                ),
                SizedBox(height: isTablet ? 6.h : 8.h),
              ],
            );
          },
    );
  }

  Widget _buildRevenueCard({
    required double dailyRevenue,
    required double dailyActualRevenue,
    required double dailyPending,
    required double monthlyRevenue,
    required double monthlyActualRevenue,
    required double monthlyPending,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 12.w : 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8ED),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFDFDAD2)),
      ),
      child: Column(
        children: [
          _sectionHeader("Revenue", "assets/images/reven.png"),

          GestureDetector(
            // onTap: () async {
            //   final now = DateTime.now();
            //   final DateTime start = widget.startDate ?? DateTime(now.year, now.month, now.day);
            //   final DateTime end = widget.endDate ?? DateTime(now.year,now.month, now.day, 23, 59, 59);
            //   await pushFast(
            //     context,
            //     RevenueDrillDownScreen(
            //       initialStartDate: start,
            //       initialEndDate: end,
            //     ),
            //     ms: 100,
            //   );
            // },
            onTap: () {},
            child: _revenueBlocks(
              title: "TODAY REVENUE",
              revenue: dailyActualRevenue,
              actual: dailyRevenue,
              pending: dailyPending,
            ),
          ),

          GestureDetector(
            onTap: () {
              // final now = DateTime.now();
              // final DateTime start =
              //     widget.startDate ?? DateTime(now.year, now.month, 1);
              //
              // final DateTime end =
              //     widget.endDate ??
              //     DateTime(now.year, now.month + 1, 0, 23, 59, 59);
              //
              // await pushFast(
              //   context,
              //   RevenueDrillDownScreen(
              //     initialStartDate: start,
              //     initialEndDate: end,
              //   ),
              //   ms: 100,
              // );
            },
            child: _revenueBlock(
              title: "MONTHLY REVENUE",
              revenue: monthlyActualRevenue,
              actual: monthlyRevenue,
              pending: monthlyPending,
            ),
          ),
        ],
      ),
    );
  }

  Widget _revenueBlock({
    required String title,
    required double revenue,
    required double actual,
    required double pending,
  }) {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final today = DateTime(now.year, now.month, now.day);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
      decoration: const BoxDecoration(color: Color(0xFFFFF9F0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 6.h : 10.h),

          _rowItem(
            "Revenue",
            revenue,
            onTap: () => _navigateToDetails(firstDay, today, "Revenue"),
          ),
          _rowItem(
            "Collected",
            actual,
            onTap: () => _navigateToDetails(firstDay, today, "Collected"),
          ),
          _rowItem(
            "Pending Amount",
            pending,
            isPending: true,
            onTap: () => _navigateToDetails(firstDay, today, "Pending"),
          ),
        ],
      ),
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

  Widget _revenueBlocks({
    required String title,
    required double revenue,
    required double actual,
    required double pending,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
      decoration: const BoxDecoration(color: Color(0xFFFFF2DE)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w700,
              color: Colors.orange,
            ),
          ),
          SizedBox(height: isTablet ? 6.h : 10.h),

          _rowItem(
            "Revenue",
            revenue,
            onTap: () => _navigateToDetails(today, today, "Revenue"),
          ),
          _rowItem(
            "Collected",
            actual,
            onTap: () => _navigateToDetails(today, today, "Collected"),
          ),
          _rowItem(
            "Pending Amount",
            pending,
            isPending: true,
            onTap: () => _navigateToDetails(today, today, "Pending"),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard({
    required double dailyExpense,
    required double monthlyExpense,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 12.w : 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2DE),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFDFDAD2)),
      ),
      child: Column(
        children: [
          _sectionHeader("Expenses", "assets/images/expensess.png"),

          _expenseRow("Today Expenses", dailyExpense),
          _expenseRow("Monthly Expenses", monthlyExpense),
        ],
      ),
    );
  }

  Widget _buildBalanceCard({
    required double cashOpening,
    required double cashClosing,
    required double accountOpening,
    required double accountClosing,
  }) {
    final r =
        _selectedCashRange ??
        DateTimeRange(start: DateTime.now(), end: DateTime.now());

    final isCurrentDate = _isRangeIncludingCurrentDate(r);
    final closingLabel = isCurrentDate ? "Current" : "Closing";

    return Container(
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 12.w : 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2DE),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFDFDAD2)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              pushFast(
                context,
                CashBalanceDetailsScreen(
                  initialRange:
                      _selectedCashRange ??
                      DateTimeRange(start: DateTime.now(), end: DateTime.now()),
                ),
                ms: 100,
              );
            },
            child: _sectionHeader(
              "Cash Balance",
              "assets/images/cash.png",
              trailing: InkWell(
                onTap: () => _selectCashRange(context),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Row(
                    children: [
                      Text(
                        "${r.start.day}/${r.start.month}/${r.start.year} - "
                        "${r.end.day}/${r.end.month}/${r.end.year}",
                        style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.calendar_today,
                        size: isTablet ? 10.sp : 14.sp,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              pushFast(
                context,
                CashBalanceDetailsScreen(
                  initialRange:
                      _selectedCashRange ??
                      DateTimeRange(start: DateTime.now(), end: DateTime.now()),
                ),
                ms: 100,
              );
            },
            child: _expenseRow("Opening", cashOpening),
          ),

          GestureDetector(
            onTap: () {
              pushFast(
                context,
                CashBalanceDetailsScreen(
                  initialRange:
                      _selectedCashRange ??
                      DateTimeRange(start: DateTime.now(), end: DateTime.now()),
                ),
                ms: 100,
              );
            },
            // Change this line:
            child: _expenseRow(closingLabel, cashClosing),
          ),

          Divider(color: Colors.grey.shade300, height: 1),

          GestureDetector(
            onTap: () {
              pushFast(
                context,
                AccountBalanceDetails(
                  initialRange:
                      _selectedCashRange ??
                      DateTimeRange(start: DateTime.now(), end: DateTime.now()),
                  initialAccountId: _selectedAccountId,
                ),
                ms: 100,
              );
            },
            child: Column(
              children: [
                _sectionHeader(
                  "Account Balance",
                  "assets/images/bank.png",
                  trailing: _buildAccountDropdown(),
                ),
                _expenseRow("Opening", accountOpening),
                _expenseRow(closingLabel, accountClosing),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String iconPath, {Widget? trailing}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 8.w : 10.w,
        vertical: isTablet ? 6.h : 8.h,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isTablet ? 3.w : 4.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Image.asset(iconPath, width: isTablet ? 14.w : 18.w),
              ),
              SizedBox(width: isTablet ? 6.w : 10.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildAccountDropdown() {
    return Consumer<AccountsListProvider>(
      builder: (context, accountProvider, child) {
        final activeAccounts = accountProvider.accounts
            .where((a) => a.status == true)
            .toList();

        if (activeAccounts.isEmpty) {
          return Text(
            "No accounts",
            style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
          );
        }

        // Find the currently selected account
        AccountModel? selectedAccount;
        if (_selectedAccountId != null) {
          selectedAccount = activeAccounts.firstWhere(
            (a) => a.accountId == _selectedAccountId,
            orElse: () => activeAccounts.first,
          );
        } else {
          selectedAccount = activeAccounts.first;
          // Initialize if not set
          Future.microtask(() {
            if (mounted) {
              setState(() {
                _selectedAccountId = selectedAccount!.accountId;
              });
              _fetchAccountDashboard();
            }
          });
        }

        return FilterDropdownsPaymentTracker(
          hint: "Select Account",
          selectedValue: selectedAccount.bankName,
          width: 120.w,
          options: activeAccounts.map((a) => a.bankName).toList(),
          onChanged: (value) {
            if (value == null) return;

            final selected = activeAccounts.firstWhere(
              (a) => a.bankName == value,
            );

            // Clear previous data immediately
            Provider.of<AccountDashboardProvider>(
              context,
              listen: false,
            ).clearData();

            setState(() {
              _selectedAccountId = selected.accountId;
            });

            // Force refresh with the new account
            _fetchAccountDashboard();

            // Also update payment tracker if needed
            final paymentProvider = context
                .read<AccountPaymentTrackerProvider>();
            paymentProvider.updateAccountId(_selectedAccountId);
            paymentProvider.fetchAccountPayments();
          },
        );
      },
    );
  }

  void _navigateToDetails(DateTime start, DateTime end, String type) {
    pushFast(
      context,
      RevenueScreen(
        initialStartDate: start,
        initialEndDate: end,
        initialType: type,
      ),
      ms: 100,
    );
  }

  Widget _rowItem(
    String label,
    double value, {
    bool isPending = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isTablet ? 3.h : 4.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: Colors.blueGrey,
              ),
            ),
            Text(
              "₹${value.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 13.sp,
                fontWeight: FontWeight.w700,
                color: isPending ? Colors.red : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _expenseRow(String label, double amount) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 8.w : 12.w,
        vertical: isTablet ? 6.h : 10.h,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isTablet ? 7.sp : 13.sp)),
          Text(
            "₹${amount.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
