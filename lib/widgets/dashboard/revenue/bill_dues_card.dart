import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../models/dashboard/billdue_dashboard_model.dart';
import '../../../providers/dashboard/billdue_provider.dart';
import '../../../views/expenses/expenses_details_screen.dart';
import '../../../views/purchase_management/purchase_details_page.dart';
import '../../custom/gradient_app_bar.dart';

class AllDuesScreen extends StatefulWidget {
  final List<PurchaseDue> purchaseDues;
  final AllDuesType type;
  final List<ExpenseDue> expenseDues;
  final String timeframe;
  final NumberFormat currencyFmt;
  final int branchId;
  final DateTime? startDate;
  final DateTime? endDate;

  const AllDuesScreen({
    super.key,
    required this.type,
    required this.purchaseDues,
    required this.expenseDues,
    required this.timeframe,
    required this.currencyFmt,
    required this.branchId,
    this.startDate,
    this.endDate,
  });

  @override
  State<AllDuesScreen> createState() => _AllDuesScreenState();
}

class _AllDuesScreenState extends State<AllDuesScreen> {
  String _searchQuery = '';
  String _selectedTimeframe = '';
  List<ExpenseDue> _filteredExpenseDues = [];
  List<PurchaseDue> _filteredPurchaseDues = [];
  DateTimeRange? _customDateRange;
  String _displayTimeframe = '';

  @override
  void initState() {
    super.initState();

    if (widget.timeframe.contains('-')) {
      _selectedTimeframe = 'Custom Date';
      _displayTimeframe = widget.timeframe;

      if (widget.startDate != null && widget.endDate != null) {
        _customDateRange = DateTimeRange(
          start: widget.startDate!,
          end: widget.endDate!,
        );
      }
    } else {
      _selectedTimeframe = widget.timeframe;
      _displayTimeframe = widget.timeframe;
    }

    _filteredExpenseDues = widget.expenseDues;
    _filteredPurchaseDues = widget.purchaseDues;
  }

  Future<void> _onTimeframeSelected(String value) async {
    setState(() {
      _selectedTimeframe = value;
    });

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime startDate;
    DateTime endDate;

    switch (value) {
      case 'Overdue':
        _displayTimeframe = 'Overdue';
        startDate = DateTime(2000);
        endDate = today.subtract(const Duration(days: 1));
        break;

      case 'Next 7 Days':
        _displayTimeframe = 'Next 7 Days';
        startDate = today;
        endDate = today.add(const Duration(days: 7));
        break;

      case 'Next 15 Days':
        _displayTimeframe = 'Next 15 Days';
        startDate = today;
        endDate = today.add(const Duration(days: 15));
        break;

      case 'Next 30 Days':
        _displayTimeframe = 'Next 30 Days';
        startDate = today;
        endDate = today.add(const Duration(days: 30));
        break;

      case 'Custom Date':
        final range = await _showCustomDatePicker(context, _customDateRange);

        if (range == null) return;

        _customDateRange = range;

        final start = range.start;
        final end = range.end;
        final startFormatted = DateFormat('MMM d').format(start);
        final endFormatted = DateFormat('MMM d').format(end);

        if (start.year == end.year) {
          _displayTimeframe = '$startFormatted - $endFormatted';
        } else {
          final startFormattedWithYear = DateFormat(
            'MMM d, yyyy',
          ).format(start);
          final endFormattedWithYear = DateFormat('MMM d, yyyy').format(end);
          _displayTimeframe = '$startFormattedWithYear - $endFormattedWithYear';
        }

        startDate = range.start;
        endDate = range.end;
        break;

      default:
        _displayTimeframe = 'Next 7 Days';
        startDate = today;
        endDate = today.add(const Duration(days: 7));
    }

    _fetchDues(startDate, endDate);
  }

  DateTime _parseDueDate(String date) {
    final d = DateTime.parse(date);
    return DateTime(d.year, d.month, d.day);
  }

  Map<DateTime, List<ExpenseDue>> _groupExpenseDuesByDate(
      List<ExpenseDue> dues,
      ) {
    final Map<DateTime, List<ExpenseDue>> grouped = {};

    for (final due in dues) {
      final dateKey = _parseDueDate(due.dueDate);
      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(due);
    }

    final sortedKeys = grouped.keys.toList()..sort();
    return {
      for (final k in sortedKeys) k: grouped[k]!,
    };
  }

  Map<DateTime, List<PurchaseDue>> _groupPurchaseDuesByDate(
      List<PurchaseDue> dues,
      ) {
    final Map<DateTime, List<PurchaseDue>> grouped = {};

    for (final due in dues) {
      final dateKey = _parseDueDate(due.dueDate);
      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(due);
    }

    final sortedKeys = grouped.keys.toList()..sort();
    return {
      for (final k in sortedKeys) k: grouped[k]!,
    };
  }

  Widget _dueDateHeader(DateTime date, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Text(
        DateFormat('dd MMM yyyy').format(date),
        style: TextStyle(
          fontSize: isTablet ? 7.5.sp : 12.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF383A41),
        ),
      ),
    );
  }

  Future<void> _fetchDues(DateTime startDate, DateTime endDate) async {
    final provider = Provider.of<BillDueProvider>(context, listen: false);
    final success = await provider.fetchBillDueProvider(
      startDate,
      endDate,
      widget.branchId,
    );

    if (success && provider.billDueDashboardData != null) {
      setState(() {
        if (widget.type == AllDuesType.expenseOnly) {
          _filteredExpenseDues =
              provider.billDueDashboardData!.details.expenseDues;
          _filteredPurchaseDues = [];
        } else {
          _filteredExpenseDues = [];
          _filteredPurchaseDues =
              provider.billDueDashboardData!.details.purchaseDues;
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final groupedExpenseDues = _groupExpenseDuesByDate(_filteredExpenseDues);
    final groupedPurchaseDues = _groupPurchaseDuesByDate(_filteredPurchaseDues);
    return Scaffold(
      appBar: GradientAppBar(title: 'All Dues - $_displayTimeframe'),
      backgroundColor: const Color(0xFFF4F5F4),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter by Timeframe',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 8.sp : 14.sp,
                  ),
                ),
                Flexible(
                  child: Container(
                    height: 30.h,
                    width: 110.w,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey[300]!),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: DropdownButton<String>(
                      value: _displayTimeframe,
                      items: [
                        DropdownMenuItem<String>(
                          value: 'Overdue',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Overdue',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Next 7 Days',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Next 7 Days',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Next 15 Days',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Next 15 Days',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Next 30 Days',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Next 30 Days',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DropdownMenuItem<String>(
                          value: _displayTimeframe.contains('-')
                              ? _displayTimeframe
                              : 'Custom Date',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              _displayTimeframe.contains('-')
                                  ? _displayTimeframe
                                  : 'Custom Date',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          if (value.contains('-')) {
                            if (_customDateRange != null) {
                              _onTimeframeSelected('Custom Date');
                            }
                          } else {
                            _onTimeframeSelected(value);
                          }
                        }
                      },
                      isExpanded: true,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.grey[600],
                      ),
                      iconSize: 24,
                      underline: const SizedBox(),
                      borderRadius: BorderRadius.circular(8),
                      dropdownColor: Colors.white,
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      elevation: 4,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 12.h),

            if (widget.type == AllDuesType.expenseOnly ||
                widget.type == AllDuesType.purchaseOnly) ...[
              if (widget.type == AllDuesType.expenseOnly) ...[
                if (_filteredExpenseDues.isNotEmpty) ...[
                  Text(
                    'Expense Dues',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 8.sp : 14.sp,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  ...groupedExpenseDues.entries.map((entry) {
                    final dueDate = entry.key;
                    final dues = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _dueDateHeader(dueDate, isTablet),
                        ...dues.map(
                              (bill) => _expenseDueItem(
                            context,
                            bill.expenseCategoryName,
                            expense: bill,
                            widget.currencyFmt.format(bill.dueAmount),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ] else ...[
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 50.h),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: 60.sp,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No expense dues found',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 16.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Try selecting a different timeframe',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 14.sp,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],

              if (widget.type == AllDuesType.purchaseOnly) ...[
                if (_filteredPurchaseDues.isNotEmpty) ...[
                  Text(
                    'Purchase Dues',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 8.sp : 14.sp,
                    ),
                  ),
                   SizedBox(height: 4.h),
                  ...groupedPurchaseDues.entries.map((entry) {
                    final dueDate = entry.key;
                    final dues = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _dueDateHeader(dueDate, isTablet),
                        ...dues.map(
                              (bill) => _purchasedueItem(
                            context,
                            bill,
                            widget.currencyFmt.format(bill.dueAmount),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ] else ...[
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 50.h),
                      child: Column(
                        children: [
                          Icon(
                            Icons.shopping_cart,
                            size: 60.sp,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No purchase dues found',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 16.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Try selecting a different timeframe',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 14.sp,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ] else ...[
              if (_filteredExpenseDues.isNotEmpty) ...[
                Text(
                  'Expense Dues',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 8.sp : 14.sp,
                  ),
                ),
                const SizedBox(height: 16),
                ..._filteredExpenseDues
                    .map(
                      (bill) => _purchaseDueItem(
                        context,
                        bill.expenseCategoryName,
                        expense: bill,
                        widget.currencyFmt.format(bill.dueAmount),
                      ),
                    )
                    .toList(),
                const SizedBox(height: 24),
              ],

              if (_filteredPurchaseDues.isNotEmpty) ...[
                Text(
                  'Purchase Dues',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 8.sp : 14.sp,
                  ),
                ),
                const SizedBox(height: 16),
                ..._filteredPurchaseDues
                    .map(
                      (bill) => _purchasedueItem(
                        context,
                        bill,
                        widget.currencyFmt.format(bill.dueAmount),
                      ),
                    )
                    .toList(),
              ],

              if (_filteredExpenseDues.isEmpty &&
                  _filteredPurchaseDues.isEmpty) ...[
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 50.h),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 60.sp,
                          color: Colors.green[400],
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'No dues found',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 16.sp,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'All dues are cleared for the selected timeframe',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 14.sp,
                            color: Colors.grey[500],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: () {
                            _onTimeframeSelected('Next 7 Days');
                          },
                          child: Text('Try a different timeframe'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _expenseDueItem(
    BuildContext context,
    String title,
    String amount, {
    ExpenseDue? expense,
  }) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Column(
          children: [
            GestureDetector(
                onTap: () {
                  if (expense?.expenseId == null) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpenseDetailsLoaderScreen(
                        expenseId: expense!.expenseId,
                      ),
                    ),
                  );
                },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Expense Category",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF63687D),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                expense!.expenseCategoryName == null
                                    ? "No Category"
                                    : expense.expenseCategoryName,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF3A3C43),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 16.w),
                      ],
                    ),

                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Total Amount",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF63687D),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "₹ ${expense.totalAmount?.toStringAsFixed(2) ?? '0.00'}",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF3A3C43),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Paid Amount",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF63687D),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "₹ ${((expense!.totalAmount ?? 0) - (expense.dueAmount ?? 0)).toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "Pending Amount",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF63687D),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "₹ ${expense.dueAmount?.toStringAsFixed(2) ?? '0.00'}",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ),
            SizedBox(height: 6.h),
          ],
        );
      },
    );
  }

  Widget _purchaseDueItem(
      BuildContext context,
      String title,
      String amount, {
        ExpenseDue? expense,
      }) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Expense Category",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF63687D),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              expense!.expenseCategoryName == null
                                  ? "No Category"
                                  : expense.expenseCategoryName,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF3A3C43),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w),
                    ],
                  ),

                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Total Amount",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF63687D),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              "₹ ${expense.totalAmount?.toStringAsFixed(2) ?? '0.00'}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3A3C43),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Paid Amount",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF63687D),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              "₹ ${((expense!.totalAmount ?? 0) - (expense.dueAmount ?? 0)).toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Pending Amount",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF63687D),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              "₹ ${expense.dueAmount?.toStringAsFixed(2) ?? '0.00'}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 6.h),
          ],
        );
      },
    );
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

  Widget _purchasedueItem(
      BuildContext context,
      PurchaseDue purchase,
      String amount,
      ) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PurchaseDetailsLoaderScreen(
                  purchaseId: purchase.purchaseId,
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Purchase Number',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF63687D),
                        ),
                      ),
                      Text(
                        purchase.purchaseNumber,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "Pending Amount",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF63687D),
                      ),
                    ),
                    Text(
                      amount,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}

class BillDueWidget extends StatefulWidget {
  final int branchId;

  const BillDueWidget({super.key, required this.branchId});

  @override
  State<BillDueWidget> createState() => _BillDueWidgetState();
}

class _BillDueWidgetState extends State<BillDueWidget> {
  String? _selectedBillDueTimeframe;
  final currencyFmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  DateTimeRange? _customDateRange;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _selectedBillDueTimeframe = 'Next 7 Days';
      final now = DateTime.now();
      final today = _dateOnly(now);

      _fetchByRange(today, today.add(const Duration(days: 7)));
    });
  }

  DateTime _dateOnly(DateTime d) {
    return DateTime(d.year, d.month, d.day);
  }

  void _fetchByRange(DateTime start, DateTime end) {
    context.read<BillDueProvider>().fetchBillDueProvider(
      start,
      end,
      widget.branchId,
    );
  }

  @override
  void didUpdateWidget(covariant BillDueWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.branchId != widget.branchId && widget.branchId > 0) {
      _onTimeframeSelected(_selectedBillDueTimeframe ?? 'Next 7 Days');
    }
  }

  Future<void> _onTimeframeSelected(String value) async {
    setState(() {
      _selectedBillDueTimeframe = value;
    });

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime startDate;
    DateTime endDate;

    switch (value) {
      case 'Overdue':
        startDate = DateTime(2000);
        endDate = today.subtract(const Duration(days: 1));
        break;

      case 'Next 7 Days':
        startDate = today;
        endDate = today.add(const Duration(days: 7));
        break;

      case 'Next 15 Days':
        startDate = today;
        endDate = today.add(const Duration(days: 15));
        break;

      case 'Next 30 Days':
        startDate = today;
        endDate = today.add(const Duration(days: 30));
        break;

      case 'Custom Date':
        final range = await _showCustomDatePicker(context, _customDateRange);
        if (range == null) return;
        _customDateRange = range;
        startDate = range.start;
        endDate = range.end;
        break;

      default:
        startDate = today;
        endDate = today.add(const Duration(days: 7));
    }

    _fetchByRange(startDate, endDate);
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

  Widget _sectionLabel(
    String title,
    int itemCount,
    VoidCallback? onViewAllTap,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF3F3F3F),
          ),
        ),
        if (itemCount > 3 && onViewAllTap != null)
          GestureDetector(
            onTap: onViewAllTap,
            child: Row(
              children: [
                Text(
                  'View All',
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 10.sp,
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: isTablet ? 8.sp : 12.sp,
                  color: Colors.blue,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _expenseItem(
    String title,
    String amount,
    double width,
    String dueDate,
      int expenseId,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExpenseDetailsLoaderScreen(
              expenseId: expenseId,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: width * 0.02,
            horizontal: width * 0.03,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: width * 0.01),
                    Text(
                      dueDate,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF63687D),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                amount,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _purchaseItem(
      String title,
      String amount,
      double width,
      String dueDate,
      int purchaseId
      ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PurchaseDetailsLoaderScreen(
                purchaseId: purchaseId,
              ),
            ),
          );
        },

        child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: width * 0.02,
            horizontal: width * 0.03,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: width * 0.01),
                    Text(
                      dueDate,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF63687D),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                amount,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      )
    );
  }

  Widget _buildSectionHeader(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final width = MediaQuery.of(context).size.width;

    final List<String> billDueOptions = [
      'Overdue',
      'Next 7 Days',
      'Next 15 Days',
      'Next 30 Days',
      'Custom Date',
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Bill Due's",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        PopupMenuButton<String>(
          onSelected: _onTimeframeSelected,
          color: Colors.white,
          itemBuilder: (context) {
            return billDueOptions
                .map(
                  (choice) => PopupMenuItem<String>(
                    value: choice,
                    child: Text(
                      choice,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList();
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: width * 0.03),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              children: [
                Text(
                  _formatDateRange(_selectedBillDueTimeframe, _customDateRange),
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDateRangeForDisplay(
    String selectedTimeframe,
    DateTimeRange? customRange,
  ) {
    if (selectedTimeframe != 'Custom Date' || customRange == null) {
      return selectedTimeframe;
    }

    final start = customRange.start;
    final end = customRange.end;

    final startFormatted = DateFormat('MMM d').format(start);
    final endFormatted = DateFormat('MMM d').format(end);

    if (start.year == end.year) {
      return '$startFormatted - $endFormatted';
    } else {
      final startFormattedWithYear = DateFormat('MMM d, yyyy').format(start);
      final endFormattedWithYear = DateFormat('MMM d, yyyy').format(end);
      return '$startFormattedWithYear - $endFormattedWithYear';
    }
  }

  String _formatDateRange(
    String? selectedTimeframe,
    DateTimeRange? customRange,
  ) {
    if (selectedTimeframe != 'Custom Date' || customRange == null) {
      return selectedTimeframe ?? 'Next 7 Days';
    }

    final start = customRange.start;
    final end = customRange.end;

    final startFormatted = DateFormat('MMM d').format(start);
    final endFormatted = DateFormat('MMM d').format(end);

    if (start.year == end.year) {
      return '$startFormatted - $endFormatted';
    } else {
      final startFormattedWithYear = DateFormat('MMM d, yyyy').format(start);
      final endFormattedWithYear = DateFormat('MMM d, yyyy').format(end);
      return '$startFormattedWithYear - $endFormattedWithYear';
    }
  }

  void _openAllDuesScreen(
    BuildContext context,
    List<ExpenseDue> expenseDues,
    List<PurchaseDue> purchaseDues,
    AllDuesType type,
  ) {
    String displayTimeframe = _formatDateRange(
      _selectedBillDueTimeframe,
      _customDateRange,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AllDuesScreen(
          type: type,
          purchaseDues: purchaseDues,
          expenseDues: expenseDues,
          timeframe: displayTimeframe,
          currencyFmt: currencyFmt,
          branchId: widget.branchId,
          startDate: _customDateRange?.start,
          endDate: _customDateRange?.end,
        ),
      ),
    );
  }

  String formatDate(String date) {
    final parsedDate = DateTime.parse(date);
    return DateFormat('dd MMM yyyy').format(parsedDate);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final width = MediaQuery.of(context).size.width;

    return Consumer<BillDueProvider>(
      builder: (context, provider, child) {
        final isLoading = provider.isLoading;
        final error = provider.errorMessage;

        final details = provider.billDueDashboardData?.details;
        final purchaseDues = details?.purchaseDues ?? [];
        final expenseDues = details?.expenseDues ?? [];
        final hasData = purchaseDues.isNotEmpty || expenseDues.isNotEmpty;

        final limitedExpenseDues = expenseDues.take(3).toList();
        final limitedPurchaseDues = purchaseDues.take(3).toList();

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(width * 0.04),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 4,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildSectionHeader(context),
              SizedBox(height: 8.h),

              if (isLoading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: SizedBox(
                    height: 28.h,
                    width: 28.h,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (error != null)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: isTablet ? 8.sp : 12.sp,
                    ),
                  ),
                )
              else if (!hasData)
                Column(
                  children: [
                    SizedBox(height: 8.h),
                    Text(
                      'No dues in the selected timeframe',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Colors.black54,
                      ),
                    ),
                    SizedBox(height: 8.h),
                  ],
                )
              else
                Column(
                  children: [
                    if (expenseDues.isNotEmpty) ...[
                      _sectionLabel(
                        "Expense Dues",
                        expenseDues.length,
                        expenseDues.length > 3
                            ? () => _openAllDuesScreen(context, expenseDues, [], AllDuesType.expenseOnly,)
                            : null,
                      ),
                      SizedBox(height: 6.h),
                      for (final bill in limitedExpenseDues) ...[
                        _expenseItem(
                          bill.expenseCategoryName,
                          currencyFmt.format(bill.dueAmount),
                          width,
                          formatDate(bill.dueDate),
                          bill.expenseId,
                        ),
                        SizedBox(height: width * 0.01),
                      ],
                      SizedBox(height: 10.h),
                    ],
                    if (purchaseDues.isNotEmpty) ...[
                      _sectionLabel(
                        "Purchase Dues",
                        purchaseDues.length,
                        purchaseDues.length > 3
                            ? () => _openAllDuesScreen(
                                context,
                                [],
                                purchaseDues,
                                AllDuesType.purchaseOnly,
                              )
                            : null,
                      ),
                      SizedBox(height: 6.h),
                      for (final bill in limitedPurchaseDues) ...[
                        _purchaseItem(
                          bill.purchaseNumber,
                          currencyFmt.format(bill.dueAmount),
                          width,
                          formatDate(bill.dueDate),
                          bill.purchaseId
                        ),
                        SizedBox(height: width * 0.01),
                      ],
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

enum AllDuesType { expenseOnly, purchaseOnly }
