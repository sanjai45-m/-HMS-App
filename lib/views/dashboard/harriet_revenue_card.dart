import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/expenses/expenses_screen.dart';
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
import '../reports/ota_booking_and_revenue_report.dart';
import 'account_balance_details.dart';
import 'cashbalance_details.dart';

class HarrietRevenueCard extends StatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;

  const HarrietRevenueCard({super.key, this.startDate, this.endDate});

  @override
  State<HarrietRevenueCard> createState() => _HarrietRevenueCardState();
}

class _HarrietRevenueCardState extends State<HarrietRevenueCard> {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  int? _selectedAccountId;
  late AccountsListProvider _accountsProvider;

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
      _accountsProvider = context.read<AccountsListProvider>();
      _accountsProvider.addListener(_onAccountsLoaded);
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

  void _onAccountsLoaded() {
    if (!mounted) return;

    final accounts = _accountsProvider.accounts
        .where((a) => a.status == true)
        .toList();

    if (accounts.isEmpty) return;

    if (_selectedAccountId == null) {
      setState(() {
        _selectedAccountId = accounts.first.accountId;
      });

      _fetchAccountDashboard();
    }
  }

  @override
  void dispose() {
    _accountsProvider.removeListener(_onAccountsLoaded);
    super.dispose();
  }

  DateTimeRange? _selectedCashRange;
  String _formatRangeShort(DateTimeRange r) {
    final start = r.start;
    final end = r.end;

    final sameMonth = start.year == end.year && start.month == end.month;

    if (sameMonth) {
      return "${DateFormat.MMM().format(start)} ${start.day}-"
          "${DateFormat.MMM().format(start)} ${end.day}";
    } else {
      return "${DateFormat.MMM().format(start)} ${start.day} - "
          "${DateFormat.MMM().format(end)} ${end.day}";
    }
  }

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
  void didUpdateWidget(covariant HarrietRevenueCard oldWidget) {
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
                  dailyRevenue: summary?.dailyActualRevenue ?? 0,
                  dailyCollected: summary?.dailyRevenue ?? 0,
                  dailyPending: summary?.dailyPending ?? 0,
                  dailyGst: summary?.dailyGst ?? 0,
                  dailyCommission: summary?.dailyCommission ?? 0,
                  dailyNet: summary?.dailyNetRevenue ?? 0,
                  monthlyRevenue: summary?.monthlyActualRevenue ?? 0,
                  monthlyCollected: summary?.monthlyRevenue ?? 0,
                  monthlyPending: summary?.monthlyPending ?? 0,
                  monthlyGst: summary?.monthlyGst ?? 0,
                  monthlyCommission: summary?.monthlyCommission ?? 0,
                  monthlyNet: summary?.monthlyNetRevenue ?? 0,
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
    required double dailyCollected,
    required double dailyPending,
    required double dailyGst,
    required double dailyCommission,
    required double dailyNet,
    required double monthlyRevenue,
    required double monthlyCollected,
    required double monthlyPending,
    required double monthlyNet,
    required double monthlyCommission,
    required double monthlyGst,
  }) {
    return DefaultTabController(
      length: 2,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w),
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5EA275), Color(0xFFCAE7C9), Color(0xFFFAEFD6)],
          ),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Revenue Summary",
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10.h),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  _buildTabBar(),
                  SizedBox(
                    height: 230.h,
                    child: TabBarView(
                      children: [
                        _revenueTabContent(
                          gross: dailyRevenue,
                          commission: dailyCommission,
                          gst: dailyGst,
                          net: dailyNet,
                          collected: dailyCollected,
                          pending: dailyPending,
                          isMonthly: false,
                        ),
                        _revenueTabContent(
                          gross: monthlyRevenue,
                          commission: monthlyCommission,
                          gst: monthlyGst,
                          net: monthlyNet,
                          collected: monthlyCollected,
                          pending: monthlyPending,
                          isMonthly: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorColor: Color(0xFF5EA275),
      labelColor: Color(0xFF5EA275),
      dividerColor: Color(0xFFDEDEDE),
      unselectedLabelColor: Colors.black54,
      labelStyle: TextStyle(fontWeight: FontWeight.w600),
      tabs: const [
        Tab(text: "Today"),
        Tab(text: "Monthly"),
      ],
    );
  }

  Widget _revenueTabContent({
    required double gross,
    required double commission,
    required double gst,
    required double net,
    required double collected,
    required double pending,
    required bool isMonthly,
  }) {
    return Padding(
      padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
      child: Column(
        children: [
          // Gross Revenue - Tappable
          GestureDetector(
            onTap: () {
              _openRevenueDetails("Revenue", isMonthly: isMonthly);
            },
            child: _row(
              "Gross Revenue",
              gross,
              "assets/images/reve.png",
              Colors.green,
            ),
          ),

          GestureDetector(
            onTap: () {
              _openRevenueDetails("Commission", isMonthly: isMonthly);
            },
            child: _row(
              "Commission",
              commission,
              "assets/images/rupees_blue.png",
              Colors.blue,
            ),
          ),

          GestureDetector(
            onTap: () {
              _openRevenueDetails("GST", isMonthly: isMonthly);
            },
            child: _row("GST", gst, "assets/images/redflag.png", Colors.red),
          ),

          SizedBox(height: isTablet ? 10.h : 8.h),

          Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 6.h : 10.h,
              horizontal: 12.w,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: const Color(0xFF5EA275),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset(
                      "assets/images/redflag.png",
                      width: isTablet ? 14.w : 20.w,
                      color: Colors.black87,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      "Net Revenue",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: isTablet ? 8.sp : 14.sp,
                      ),
                    ),
                  ],
                ),
                Text(
                  "₹ ${net.toInt()}",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 9.sp : 15.sp,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: isTablet ? 10.h : 8.h),

          GestureDetector(
            onTap: () {
              _openRevenueDetails("Collected", isMonthly: isMonthly);
            },
            child: _row(
              "Collected",
              collected,
              "assets/images/collected.png",
              Colors.blue,
            ),
          ),

          GestureDetector(
            onTap: () {
              _openRevenueDetails("Pending", isMonthly: isMonthly);
            },
            child: _row(
              "Pending",
              pending,
              "assets/images/pending_revenue.png",
              Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String title, double amount, String imagePath, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Image.asset(imagePath, width: isTablet ? 14.w : 20.w),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
            ),
          ),
          Text(
            "₹ ${amount.roundToDouble().toInt()}",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 8.sp : 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  void _openRevenueDetails(String type, {required bool isMonthly}) {
    final now = DateTime.now();

    final start = isMonthly
        ? DateTime(now.year, now.month, 1)
        : DateTime(now.year, now.month, now.day);

    final end = DateTime(now.year, now.month, now.day);

    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (_) => OtaBookingRevenuePendingPaymentScreen(
    //       fromDate: start,
    //       toDate: end,
    //       type: type,
    //       openAsFilter: true,
    //     ),
    //   ),
    // );
    pushFast(
      context,
      OtaBookingAndRevenueReportView(
        initialStartDate: start,
        initialEndDate: end,
        initialOtaName: null,
      ),
      ms: 100,
    );
  }

  Widget _headerText(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          isTablet ? 6.w : 4.w,
          isTablet ? 4.h : 6.h,
          isTablet ? 6.w : 45.w,
          isTablet ? 4.h : 6.h,
        ),
        decoration: BoxDecoration(color: const Color(0xFFF6F6F6)),
        child: Text(
          text,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 11.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _revenueRow({
    required String imagePath,
    required String label,
    required double todayAmount,
    required double monthlyAmount,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 3.h : 4.h),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                Container(
                  width: isTablet ? 24.w : 28.w,
                  height: isTablet ? 24.w : 28.w,
                  padding: EdgeInsets.all(isTablet ? 5.w : 6.w),
                  child: Image.asset(imagePath),
                ),
                SizedBox(width: isTablet ? 8.w : 8.w),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () {
                  _openRevenueDetails(label, isMonthly: false);
                },
                child: Text(
                  "₹ ${todayAmount.toStringAsFixed(0)}",
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () {
                  _openRevenueDetails(label, isMonthly: true);
                },
                child: Text(
                  "₹ ${monthlyAmount.toStringAsFixed(0)}",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(
    String label,
    Color color,
    double value, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp, color: color),
          ),
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              "₹${value.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.5.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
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

  Widget _buildExpenseCard({
    required double dailyExpense,
    required double monthlyExpense,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 8.w : 8.w),
      padding: EdgeInsets.all(isTablet ? 6.w : 8.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFFFFF6E8), Color(0xFFFFDFDF)],
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Expense Summary",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 14.sp,
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),

          SizedBox(height: isTablet ? 7.h : 7.h),

          Container(
            height: 68.h,
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 12.w : 18.w,
              vertical: isTablet ? 8.h : 8.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);

                    pushFast(
                      context,
                      ExpensesScreen(
                        fromdate: today,
                        todate: today,
                        fromDashboard: true,
                      ),
                      ms: 100,
                    );
                  },

                  child: SizedBox(
                    height: 35.h,
                    width: 160.5.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          "₹${dailyExpense.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: isTablet ? 10.sp : 14.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFF05959),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    final now = DateTime.now();
                    final firstDay = DateTime(now.year, now.month, 1);
                    final today = DateTime(now.year, now.month, now.day);

                    pushFast(
                      context,
                      ExpensesScreen(
                        fromdate: firstDay,
                        todate: today,
                        fromDashboard: true,
                      ),
                      ms: 100,
                    );
                  },

                  child: SizedBox(
                    height: 35.h,
                    width: 120.5.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Monthly",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          "₹${monthlyExpense.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: isTablet ? 10.sp : 14.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFF05959),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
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
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 8.w : 8.w),
      padding: EdgeInsets.all(isTablet ? 8.w : 8.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5EA275), Color(0xFFCAE7C9), Color(0xFFFAEFD6)],
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Balance Summary",
            style: TextStyle(
              color: Colors.white,
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: isTablet ? 8.h : 7.h),
          Container(
            padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    pushFast(
                      context,
                      CashBalanceDetailsScreen(initialRange: r),
                      ms: 100,
                    );
                  },
                  child: _balanceInnerCard(
                    icon: Icons.currency_rupee,
                    iconBg: const Color(0xFF1FA155),
                    title: "Cash Balance",
                    trailing: InkWell(
                      onTap: () => _selectCashRange(context),
                      child: _chip(
                        _formatRangeShort(r),
                        Icons.calendar_month_sharp,
                      ),
                    ),
                    opening: cashOpening,
                    closing: cashClosing,
                    closingLabel: closingLabel,
                  ),
                ),
                SizedBox(height: isTablet ? 8.h : 10.h),
                GestureDetector(
                  onTap: () {
                    pushFast(
                      context,
                      AccountBalanceDetails(
                        initialRange: r,
                        initialAccountId: _selectedAccountId,
                      ),
                      ms: 100,
                    );
                  },
                  child: _balanceInnerCard(
                    icon: Icons.account_balance,
                    iconBg: const Color(0xFFFF8C32),
                    title: "Account Balance",
                    trailing: _buildAccountDropdown(),
                    opening: accountOpening,
                    closing: accountClosing,
                    closingLabel: closingLabel,
                    plainIcon: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceInnerCard({
    required IconData icon,
    required Color iconBg,
    required String title,
    required Widget trailing,
    required double opening,
    required double closing,
    required String closingLabel,
    bool plainIcon = false,
  }) {
    return Column(
      children: [
        Row(
          children: [
            plainIcon
                ? Icon(icon, color: iconBg, size: isTablet ? 12.sp : 20.sp)
                : Container(
                    width: isTablet ? 12.w : 23.w,
                    height: isTablet ? 12.w : 23.w,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: isTablet ? 8.sp : 13.sp,
                    ),
                  ),

            SizedBox(width: 5.w),
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            trailing,
          ],
        ),

        SizedBox(height: isTablet ? 6.h : 7.h),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 8.w : 12.w,
            vertical: isTablet ? 8.h : 8.h,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _balanceValue("Opening", opening),
                ),
              ),

              Center(
                child: Container(
                  width: 1,
                  height: 40.h,
                  color: Colors.grey.shade300,
                ),
              ),

              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _balanceValue(closingLabel, closing),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _balanceValue(String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 6.sp : 12.sp,
            color: Color(0xff3A3C43),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          "₹${value.toStringAsFixed(2)}",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _chip(String text, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6.r),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Text(text, style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp)),
          SizedBox(width: 4.w),
          Icon(icon, size: isTablet ? 10.sp : 14.sp, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildAccountDropdown() {
    return Consumer<AccountsListProvider>(
      builder: (context, accountProvider, child) {
        final activeAccounts = accountProvider.accounts.where((a) => a.status == true).toList();

        if (activeAccounts.isEmpty) {
          return const SizedBox();
        }

        if (activeAccounts.length == 1) {
          return const SizedBox();
        }

        final AccountModel selectedAccount = _selectedAccountId != null
            ? activeAccounts.firstWhere(
                (a) => a.accountId == _selectedAccountId,
                orElse: () => activeAccounts.first,
              )
            : activeAccounts.first;

        return FilterDropdownsPaymentTracker(
          hint: "Select Account",
          selectedValue: selectedAccount.bankName,
          width: 120.w,
          options: activeAccounts.map((a) => a.bankName).toList(),
          onChanged: (value) {
            if (value == null) return;
            final selected = activeAccounts.firstWhere((a) => a.bankName == value,);
            context.read<AccountDashboardProvider>().clearData();

            setState(() {
              _selectedAccountId = selected.accountId;
            });

            _fetchAccountDashboard();

            final paymentProvider = context.read<AccountPaymentTrackerProvider>();
            paymentProvider.updateAccountId(_selectedAccountId);
            paymentProvider.fetchAccountPayments();
          },
        );
      },
    );
  }
}

class FilterDropdownsPaymentTracker extends StatelessWidget {
  final String hint;
  final String? selectedValue;
  final Function(String?) onChanged;
  final double width;
  final List<String> options;

  const FilterDropdownsPaymentTracker({
    super.key,
    required this.hint,
    required this.selectedValue,
    required this.onChanged,
    required this.width,
    required this.options,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return SizedBox(
      width: width,
      child: PopupMenuButton<String>(
        offset: const Offset(0, 35),
        constraints: BoxConstraints(minWidth: width, maxWidth: width),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
        color: Colors.white,
        elevation: 2,
        padding: EdgeInsets.zero,
        itemBuilder: (BuildContext context) {
          return options.map((option) {
            return PopupMenuItem(
              value: option,
              height: 35.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(option),
            );
          }).toList();
        },
        onSelected: onChanged,
        child: Container(
          height: 27.h,
          padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
          decoration: BoxDecoration(
            color: Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFEAECF0), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedValue ?? hint,
                  style: TextStyle(
                    color: Color(0xFF45474C),
                    fontSize: isTablet ? 8.sp : 12.sp,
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
}
