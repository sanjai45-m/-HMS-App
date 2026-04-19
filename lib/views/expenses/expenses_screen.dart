import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/expense/expense_amount_by_date_model.dart';
import '../../models/expense/expense_list_model.dart';
import '../../providers/expense/expense_amount_bydate_provider.dart';
import '../../providers/expense/expense_list_provider.dart';
import '../../providers/expense_category/expense_category_provider.dart';
import '../../widgets/new_label_fields.dart';
import 'addexpense_screen.dart';
import 'expenses_details_screen.dart';

class ExpensesScreen extends StatefulWidget {
  final DateTime? fromdate;
  final DateTime? todate;
  final bool fromDashboard;

  const ExpensesScreen({
    super.key,
    this.fromdate,
    this.todate,
    this.fromDashboard = false,
  });

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  String _selectedSorting = 'Name: A-Z';
  bool _canCreate = false;
  bool _isImporting = false;
  Set<int> _selectedCategoryIds = {};
  Set<String> _selectedCategoryNames = {};
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  String _localSearchQuery = '';
  bool _getPending = false;
  bool _getPaid = false;
  bool _getPartial = false;


  @override
  void initState() {
    super.initState();
    _loadInitialExpenses();
    _scrollController.addListener(_scrollListener);
    _loadPermissions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseCategoryProvider>().fetchAllExpenseCategories();
      context.read<ExpenseAmountByDateProvider>().fetchExpenseAmountByDate();
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("expenses");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    final expenseProvider = context.read<ExpenseProvider>();
    final amountProvider = context.read<ExpenseAmountByDateProvider>();

    // await expenseProvider.refreshWithCurrentFilters();
    await expenseProvider.clearAllFilters();
    if (mounted) {
      setState(() {
        _selectedCategoryIds.clear();
        _selectedCategoryNames.clear();
        _localSearchQuery = '';
        _searchController.clear();
        _getPending = false;
        _getPaid = false;
        _getPartial = false;
      });
    }

    final filter = expenseProvider.currentFilter;
    await amountProvider.fetchExpenseAmountByDate(
      fromDate: filter.fromDate,
      toDate: filter.toDate,
      expenseCategoryIds: filter.expenseCategoryIds,
      getPending: filter.getPending,
      getPaid: filter.getPaid,
      getPartial: filter.getPartial,
    );
  }

  void _loadInitialExpenses() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final expenseProvider = context.read<ExpenseProvider>();
      final amountProvider = context.read<ExpenseAmountByDateProvider>();

      expenseProvider.clearData();

      final hasDateFilter = widget.fromdate != null || widget.todate != null;

      final appliedFilter = hasDateFilter
          ? ExpenseFilter(
              fromDate: widget.fromdate,
              toDate: widget.todate,
              orderBy: expenseProvider.currentFilter.orderBy,
              order: expenseProvider.currentFilter.order,
              search: expenseProvider.currentFilter.search,
              getAll: expenseProvider.currentFilter.getAll,
              expenseCategoryIds:
                  expenseProvider.currentFilter.expenseCategoryIds,
              getPending: expenseProvider.currentFilter.getPending,
              getPaid: expenseProvider.currentFilter.getPaid,
              getPartial: expenseProvider.currentFilter.getPartial,
            )
          : expenseProvider.currentFilter;

      expenseProvider.fetchExpenses(
        filter: appliedFilter,
        pagination: PaginationRequest(
          page: 1,
          limit: expenseProvider.currentPagination.limit,
        ),
      );

      amountProvider.fetchExpenseAmountByDate(
        fromDate: appliedFilter.fromDate,
        toDate: appliedFilter.toDate,
        expenseCategoryIds: appliedFilter.expenseCategoryIds,
        getPending: appliedFilter.getPending,
        getPaid: appliedFilter.getPaid,
        getPartial: appliedFilter.getPartial,
      );
    });
  }

  String formatIndianCompact(double value) {
    final abs = value.abs();

    if (abs >= 10000000) {
      final crores = value / 10000000;
      final truncated = (crores * 100).truncateToDouble() / 100;
      return '₹${truncated.toStringAsFixed(2)} Cr';
    }
    if (abs >= 100000) {
      final lakhs = value / 100000;
      final truncated = (lakhs * 100).truncateToDouble() / 100;
      return '₹${truncated.toStringAsFixed(2)} L';
    }
    if (abs >= 1000) {
      final thousands = value / 1000;
      final truncated = (thousands * 10).truncateToDouble() / 10;
      return '₹${truncated.toStringAsFixed(1)} K';
    }
    final truncated = (value * 100).truncateToDouble() / 100;
    return '₹${truncated.toStringAsFixed(2)}';
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      _loadMoreExpenses();
    }
  }

  void _loadMoreExpenses() async {
    if (_isLoadingMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    await provider.loadMoreExpenses();

    setState(() {
      _isLoadingMore = false;
    });
  }

  Widget _buildDateHeader(
    String date,
    double totalAmount,
    double pendingamount,
    bool isTablet,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 2.h),
      child: Row(
        children: [
          Image.asset(
            'assets/images/calender.png',
            height: isTablet ? 10.h : 17.h,
            width: isTablet ? 10.h : 17.h,
          ),
          SizedBox(width: 4.w),
          Text(
            date,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 7.sp : 12.sp,
              color: const Color(0xff6B6E7B),
            ),
          ),

          SizedBox(width: 8.w),

          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _moneyBlock(
                  label: "Total:",
                  labelColor: const Color(0xFF75985E),
                  value: totalAmount,
                  valueColor: const Color(0xFF383A41),
                  isTablet: isTablet,
                ),
                SizedBox(width: 10.w),
                _moneyBlock(
                  label: "Pending:",
                  labelColor: const Color(0xFFFF6B6B),
                  value: pendingamount,
                  valueColor: const Color(0xff6B6E7B),
                  isTablet: isTablet,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _moneyBlock({
    required String label,
    required Color labelColor,
    required double value,
    required Color valueColor,
    required bool isTablet,
  }) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                "₹${value.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moneyWithTooltip(double value, Color color, bool isTablet) {
    final formatted = formatIndianCompact(value);
    final full = '₹${value.toStringAsFixed(2)}';
    final bool isCompacted = formatted != full;

    final text = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        formatted,
        style: TextStyle(
          fontSize: isTablet ? 9.sp : 14.sp,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );

    if (!isCompacted) {
      return KeyedSubtree(key: const ValueKey('plain'), child: text);
    }

    return KeyedSubtree(
      key: const ValueKey('tooltip'),
      child: Tooltip(
        message: full,
        triggerMode: TooltipTriggerMode.tap,
        preferBelow: false,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(6.r),
        ),
        textStyle: TextStyle(
          color: Colors.white,
          fontSize: isTablet ? 7.sp : 11.sp,
          fontWeight: FontWeight.w600,
        ),
        child: text,
      ),
    );
  }

  Widget _buildExpenseItem(Expense expense, bool isTablet) {
    final categoryColors = {
      'Taxes & Fees': const Color(0xFFFF6B6B),
      'Utilities': const Color(0xFF9B7BEE),
      'Supplies': const Color(0xFFF2C94C),
      'Groceries': const Color(0xFF61B2FF),
      'Vegitables': const Color(0xFF6FCF97),
    };
    final successColor = Color(0xFF6FCF97);
    final bgColor = const Color(0xFFFF6B6B);

    return GestureDetector(
      onTap: () async {
        final result = await pushFast(
          context,
          ExpenseDetailsScreen(expense: expense, canEditAndDelete: _canCreate),
          ms: 100,
        );
        if (result != null) {
          final provider = Provider.of<ExpenseProvider>(context, listen: false);
          final totalProvider = Provider.of<ExpenseAmountByDateProvider>(
            context,
            listen: false,
          );
          provider.clearData();
          provider.fetchExpenses(
            pagination: PaginationRequest(
              page: 1,
              limit: provider.currentPagination.limit,
            ),
          );
          totalProvider.clearData();
          final filter = provider.currentFilter;

          totalProvider.fetchExpenseAmountByDate(
            fromDate: filter.fromDate,
            toDate: filter.toDate,
            expenseCategoryIds: filter.expenseCategoryIds,
            getPending: filter.getPending,
            getPaid: filter.getPaid,
            getPartial: filter.getPartial,
          );
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 3.h),
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 8.h : 8.h,
          horizontal: 12.w,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0x1A000000),
              offset: const Offset(0, 4),
              blurRadius: 25,
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: isTablet ? 15.r : 20.r,
              backgroundColor: expense.pendingAmount == 0
                  ? successColor
                  : bgColor,
              child: Image.asset(
                'assets/images/expense_icon.png',
                width: isTablet ? 10.h : 17.h,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          expense.expenseCategoryName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      if ((expense.notes ?? '').isNotEmpty)
                        Flexible(
                          child: Text(
                            "(${expense.notes})",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xff6B6E7B),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  RichText(
                    text: TextSpan(
                      text: "Payment via : ",
                      style: TextStyle(
                        color: const Color(0xff6B6E7B),
                        fontSize: isTablet ? 8.sp : 12.sp,
                      ),
                      children: [
                        TextSpan(
                          text: expense.paymentMethod,
                          style: TextStyle(
                            color: const Color(0xff626F8A),
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              "₹ ${expense.amount.toStringAsFixed(2)}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isTablet ? 8.sp : 13.sp,
              ),
            ),
            SizedBox(width: 6.w),
            Image.asset(
              expense.pendingAmount == 0
                  ? 'assets/images/img_1.png'
                  : 'assets/images/out.png',
              height: isTablet ? 13.h : 17.h,
              width: isTablet ? 13.h : 17.h,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error, bool isTablet, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isTablet ? 40.h : 60.h,
              color: Colors.red,
            ),
            SizedBox(height: 16.h),
            Text(
              error,
              style: TextStyle(
                fontSize: isTablet ? 10.sp : 14.sp,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff75985E),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 10.sp : 14.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStatusCheckbox(
    String label,
    bool value,
    Function(bool?) onChanged,
    bool isTablet,
  ) {
    return Row(
      children: [
        Container(
          width: isTablet ? 14.w : 18.w,
          height: isTablet ? 14.h : 18.h,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(4.r)),
          child: Theme(
            data: Theme.of(
              context,
            ).copyWith(unselectedWidgetColor: Colors.transparent),
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF75985E),
              side: const BorderSide(color: Color(0xFFD9D9D9,),
                width: 1.5,),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4,),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingWidget(bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: isTablet ? 30.h : 40.h,
              height: isTablet ? 30.h : 40.h,
              child: CircularProgressIndicator(color: const Color(0xff75985E)),
            ),
            SizedBox(height: 16.h),
            Text(
              'Loading expenses...',
              style: TextStyle(
                fontSize: isTablet ? 10.sp : 14.sp,
                color: const Color(0xff6B6E7B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;
            return PopScope(
              canPop: false,
              onPopInvoked: (didPop) async {
                if (!didPop) {
                  if (widget.fromDashboard) {
                    await handleBackAction(context, BackAction.pop);
                  } else {
                    await handleBackAction(context, BackAction.goToMenu);
                  }
                }
              },
              child: Scaffold(
                backgroundColor: const Color(0xffF9F9F9),
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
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
                          onTap: () async {
                            if (widget.fromDashboard) {
                              await handleBackAction(context, BackAction.pop);
                            } else {
                              await handleBackAction(
                                context,
                                BackAction.goToMenu,
                              );
                            }
                          },
                          child: Image.asset(
                            'assets/images/white_back_button.png',
                            width: isTablet ? 20.w : 26.w,
                            height: isTablet ? 20.h : 26.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "Expenses",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: isTablet ? 20.w : 26.w,
                          height: isTablet ? 20.h : 26.h,
                        ),
                      ],
                    ),
                  ),
                ),
                body: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        16.w,
                        isTablet ? 5.h : 12.h,
                        16.w,
                        10.h,
                      ),
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: _showSearch
                                    ? Container(
                                        height: isTablet ? 28.h : 36.h,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF4F5F4),
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                        ),
                                        child: TextField(
                                          controller: _searchController,
                                          onChanged: (v) {
                                            setState(() {
                                              _localSearchQuery = v
                                                  .toLowerCase()
                                                  .trim();
                                            });
                                          },
                                          autofocus: true,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            hintText: "Search expenses...",
                                          ),
                                        ),
                                      )
                                    : Text(
                                        "List of all your business expenses.",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                        ),
                                      ),
                              ),

                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (_showSearch) {
                                      _searchController.clear();
                                      _localSearchQuery = '';
                                    }
                                    _showSearch = !_showSearch;
                                  });
                                },
                                child: Container(
                                  height: isTablet ? 20.h : 29.h,
                                  width: isTablet ? 20.w : 33.w,
                                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4.r),
                                    border: Border.all(
                                      color: const Color(0xFFF4F4F6),
                                    ),
                                  ),
                                  child: Icon(
                                    _showSearch ? Icons.close : Icons.search,
                                    size: isTablet ? 12.sp : 20.sp,
                                    color: const Color(0xff75985E),
                                  ),
                                ),
                              ),

                              if (_canCreate)
                                GestureDetector(
                                  onTap: () {
                                    final provider = context
                                        .read<ExpenseProvider>();
                                    provider.exportToExcel(context);
                                  },
                                  child: Container(
                                    height: isTablet ? 20.h : 29.h,
                                    width: isTablet ? 20.w : 33.w,
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 4.w,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4.r),
                                      border: Border.all(
                                        color: const Color(0xFFF4F4F6),
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.file_upload_outlined,
                                        size: isTablet ? 10.sp : 25.sp,
                                        color: const Color(0xff75985E),
                                      ),
                                    ),
                                  ),
                                ),

                              GestureDetector(
                                onTap: _showSortBottomSheet,
                                child: Container(
                                  height: isTablet ? 20.h : 29.h,
                                  width: isTablet ? 20.w : 33.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4.r),
                                    border: Border.all(
                                      color: const Color(0xFFF4F4F6),
                                    ),
                                  ),
                                  padding: EdgeInsets.all(isTablet ? 4.h : 5.h),
                                  child: Image.asset(
                                    'assets/images/sorts.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          _buildExpenseSummaryCard(expenseProvider, isTablet),
                          Expanded(
                            child: _buildExpenseList(expenseProvider, isTablet),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                floatingActionButton: _canCreate
                    ? isTablet
                          ? Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 25.h),
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    final result = await pushFast(
                                      context,
                                      AddExpenseScreen(),
                                      ms: 100,
                                    );
                                    if (result != null) {
                                      final provider =
                                          Provider.of<ExpenseProvider>(
                                            context,
                                            listen: false,
                                          );
                                      final totalProvider =
                                          Provider.of<
                                            ExpenseAmountByDateProvider
                                          >(context, listen: false);
                                      provider.clearData();
                                      provider.fetchExpenses(
                                        pagination: PaginationRequest(
                                          page: 1,
                                          limit:
                                              provider.currentPagination.limit,
                                        ),
                                      );
                                      totalProvider.clearData();
                                      final filter = provider.currentFilter;

                                      totalProvider.fetchExpenseAmountByDate(
                                        fromDate: filter.fromDate,
                                        toDate: filter.toDate,
                                        expenseCategoryIds:
                                            filter.expenseCategoryIds,
                                        getPending: filter.getPending,
                                        getPaid: filter.getPaid,
                                        getPartial: filter.getPartial,
                                      );
                                    }
                                  },
                                  icon: Image.asset(
                                    "assets/images/addexpense.png",
                                    height: 10.h,
                                    width: 10.h,
                                  ),
                                  label: Text(
                                    "Add Expense",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xff75985E),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8.h,
                                      horizontal: 12.w,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    elevation: 7,
                                    shadowColor: const Color(0x5975985E),
                                  ),
                                ),
                              ),
                            )
                          : Padding(
                              padding: EdgeInsets.fromLTRB(0, 0, 92.w, 25.h),
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final result = await pushFast(
                                    context,
                                    AddExpenseScreen(),
                                    ms: 100,
                                  );
                                  if (result == true) {
                                    final provider = context
                                        .read<ExpenseProvider>();
                                    final totalProvider = context
                                        .read<ExpenseAmountByDateProvider>();

                                    provider.clearData();
                                    provider.fetchExpenses(
                                      pagination: PaginationRequest(
                                        page: 1,
                                        limit: provider.currentPagination.limit,
                                      ),
                                    );

                                    totalProvider.clearData();
                                    final filter = provider.currentFilter;

                                    totalProvider.fetchExpenseAmountByDate(
                                      fromDate: filter.fromDate,
                                      toDate: filter.toDate,
                                      expenseCategoryIds:
                                          filter.expenseCategoryIds,
                                    );
                                  }
                                },
                                icon: Image.asset(
                                  "assets/images/addexpense.png",
                                  height: 17.h,
                                  width: 17.h,
                                ),
                                label: Text(
                                  "Add Expense",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xff75985E),
                                  padding: EdgeInsets.symmetric(
                                    vertical: 10.h,
                                    horizontal: 16.w,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  elevation: 7,
                                  shadowColor: const Color(0x5975985E),
                                ),
                              ),
                            )
                    : null,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExpenseSummaryCard(ExpenseProvider provider, bool isTablet) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0x1A000000),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _summaryItem(
            "Total Expense",
            provider.totalExpenseAmount,
            const Color(0xFF383A41),
            isTablet,
          ),
          _summaryItem(
            "Paid",
            provider.totalPaidAmount,
            const Color(0xFF6FCF97),
            isTablet,
          ),
          _summaryItem(
            "Pending",
            provider.totalPendingAmount,
            const Color(0xFFFF6B6B),
            isTablet,
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(
    String title,
    double value,
    Color valueColor,
    bool isTablet,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xff6B6E7B),
            ),
          ),
          SizedBox(height: 2.h),
          _moneyWithTooltip(value, valueColor, isTablet),
        ],
      ),
    );
  }

  Widget _noSearchResultWidget(bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: isTablet ? 40.h : 60.h,
            color: const Color(0xFF90929E),
          ),
          SizedBox(height: 12.h),
          Text(
            "No results found",
            style: TextStyle(
              fontSize: isTablet ? 10.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF121319),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            "Try a different keyword or clear search",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xFF90929E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseList(ExpenseProvider provider, bool isTablet) {
    if ((provider.isLoading && provider.expenses.isEmpty) ||
        (provider.isLoadingMore && provider.expenses.isEmpty)) {
      return _buildLoadingWidget(isTablet);
    }
    if (provider.errorMessage != null && provider.expenses.isEmpty) {
      return _buildErrorWidget(provider.errorMessage!, isTablet, () {
        provider.clearError();
        provider.clearData();
        provider.fetchExpenses(
          pagination: PaginationRequest(
            page: 1,
            limit: provider.currentPagination.limit,
          ),
        );
      });
    }
    if (provider.expenses.isEmpty) {
      return RefreshIndicator(
        color: const Color(0xFF75985E),
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 120.h),
            _emptyStateWidget("No Expenses Logged Yet"),
          ],
        ),
      );
    }

    final groupedExpenses = provider.groupedExpenses.map((date, list) {
      final filtered = _localSearchQuery.isEmpty
          ? list
          : list.where((e) {
              return e.expenseCategoryName.toLowerCase().contains(
                    _localSearchQuery,
                  ) ||
                  (e.notes ?? '').toLowerCase().contains(_localSearchQuery) ||
                  e.paymentMethod!.toLowerCase().contains(_localSearchQuery) ||
                  e.amount.toString().contains(_localSearchQuery);
            }).toList();

      return MapEntry(date, filtered);
    });

    final dates =
        groupedExpenses.entries
            .where((e) => e.value.isNotEmpty)
            .map((e) => e.key)
            .toList()
          ..sort((a, b) {
            final da = DateFormat('dd MMM yyyy').parse(a);
            final db = DateFormat('dd MMM yyyy').parse(b);
            return db.compareTo(da);
          });
    final bool isSearching = _localSearchQuery.isNotEmpty;
    final bool hasSearchResults = dates.isNotEmpty;

    final dateSummaryProvider = context.watch<ExpenseAmountByDateProvider>();

    final Map<String, ExpenseAmountByDate> summaryMap = {
      for (final item in dateSummaryProvider.items)
        DateFormat('dd MMM yyyy').format(DateTime.parse(item.date)): item,
    };

    if (isSearching && !hasSearchResults) {
      return _noSearchResultWidget(isTablet);
    }

    return RefreshIndicator(
      color: const Color(0xFF75985E),
      onRefresh: _onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollNotification) {
          if (scrollNotification is ScrollEndNotification) {
            if (_isLoadingMore) {
              setState(() {
                _isLoadingMore = false;
              });
            }
          }
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          controller: _scrollController,
          padding: EdgeInsets.only(bottom: 80.h),
          children: [
            for (var date in dates) ...[
              Builder(
                builder: (context) {
                  final expensesForDate = groupedExpenses[date]!;
                  final summary = summaryMap[date];

                  final totalAmount = summary?.totalAmount ?? 0.0;
                  final pendingAmount = summary?.pendingAmount ?? 0.0;

                  return _buildDateHeader(
                    date,
                    totalAmount,
                    pendingAmount,
                    isTablet,
                  );
                },
              ),
              for (var expense in groupedExpenses[date]!)
                _buildExpenseItem(expense, isTablet),
            ],
            if (provider.isLoadingMore || _isLoadingMore) ...[
              _buildLoadingMoreWidget(isTablet),
            ],
            if (provider.pagination != null &&
                provider.pagination!.page >= provider.pagination!.totalPages &&
                !provider.isLoadingMore)
              ...[],
          ],
        ),
      ),
    );
  }

  Widget _emptyStateWidget(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/nopurchase.png',
            width: 200.w,
            height: 150.h,
          ),
          SizedBox(height: 12.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'This is where you’ll see a list of all your business expenses. Get started by adding your first one.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: const Color(0xff606A77),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingMoreWidget(bool isTablet) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Center(
        child: SizedBox(
          width: isTablet ? 20.h : 30.h,
          height: isTablet ? 20.h : 30.h,
          child: CircularProgressIndicator(color: const Color(0xff75985E)),
        ),
      ),
    );
  }

  void _showSortBottomSheet() {
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    final currentSort = provider.currentSort;
    final currentFilter = provider.currentFilter;
    DateTimeRange? tempDateRange;
    String? selectedOrderBy = currentFilter.orderBy;
    String? selectedOrder = currentFilter.order;
    String? selectedTimeRange;
    DateTime? selectedFromDate = currentFilter.fromDate;
    DateTime? selectedToDate = currentFilter.toDate;
    if (currentFilter.fromDate != null && currentFilter.toDate != null) {
      tempDateRange = DateTimeRange(
        start: currentFilter.fromDate!,
        end: currentFilter.toDate!,
      );
    }

    String _formatDateRangeDisplay(DateTime start, DateTime end) {
      return "${DateFormat('dd MMM').format(start)} - ${DateFormat('dd MMM').format(end)}";
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            final bool isTablet =
                MediaQuery.of(modalContext).size.shortestSide >= 600;

            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: -55.h,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(modalContext),
                    child: Container(
                      width: isTablet ? 38.w : 45.w,
                      height: isTablet ? 38.h : 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: isTablet ? 11.sp : 16.sp,
                          weight: 700,
                        ),
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  child: Container(
                    width: 402.w,
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.5,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 15.w : 18.w,
                      vertical: isTablet ? 8.h : 15.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(13.r),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/filtericon.png',
                                  width: isTablet ? 16.w : 18.w,
                                  height: isTablet ? 16.h : 18.h,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  "Sort & Filter",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                    height: 1.0,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(modalContext),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 15.w : 20.w,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 10.h),

                        buildFilterChipsExpand(
                          label: "Select Date Range",
                          isSelected: tempDateRange != null,
                          isTablet: isTablet,
                          customLabelText: tempDateRange != null
                              ? _formatDateRangeDisplay(
                                  tempDateRange!.start,
                                  tempDateRange!.end,
                                )
                              : "Select Date Range",
                          onTap: () async {
                            final picked = await showCustomDatePicker(
                              context,
                              tempDateRange,
                              allowFutureDates: true,
                            );
                            setState(() {
                              tempDateRange = picked;
                              selectedFromDate = picked!.start;
                              selectedToDate = picked!.end;
                            });
                          },
                          onClear: () {
                            setState(() {
                              tempDateRange = null;
                              selectedFromDate = null;
                              selectedToDate = null;
                            });
                          },
                        ),
                        SizedBox(height: isTablet ? 4.h : 12.h),
                        Consumer<ExpenseCategoryProvider>(
                          builder: (context, catProvider, child) {
                            final categories = catProvider.expenseCategories
                                .where((c) => c.status == true)
                                .toList();

                            final tempCategoryIds = <int>{
                              ..._selectedCategoryIds,
                            };
                            final tempCategoryNames = <String>{
                              ..._selectedCategoryNames,
                            };

                            final allIds = categories
                                .map((e) => e.expenseCategoryId)
                                .toSet();

                            final displayText = tempCategoryIds.isEmpty
                                ? "Select Category"
                                : tempCategoryIds.length == allIds.length
                                ? "All Categories"
                                : tempCategoryNames.join(", ");

                            return GestureDetector(
                              onTap: () {
                                showModalBottomSheet(
                                  context: modalContext,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(
                                      modalContext,
                                    ).size.width,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(16.r),
                                    ),
                                  ),
                                  builder: (_) {
                                    return StatefulBuilder(
                                      builder: (context, setSheetState) {
                                        final allIds = categories
                                            .map((e) => e.expenseCategoryId)
                                            .toSet();
                                        final allSelected =
                                            tempCategoryIds.length ==
                                            allIds.length;

                                        return Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(16.r),
                                            ),
                                          ),
                                          padding: EdgeInsets.fromLTRB(
                                            16.w,
                                            16.h,
                                            16.w,
                                            MediaQuery.of(
                                                  context,
                                                ).viewInsets.bottom +
                                                16.h,
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Select Categories",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 15.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      setState(() {
                                                        _selectedCategoryIds
                                                            .clear();
                                                        _selectedCategoryNames
                                                            .clear();
                                                      });
                                                      Navigator.pop(context);
                                                    },
                                                    child: Container(
                                                      width: isTablet
                                                          ? 60.w
                                                          : 70.w,
                                                      height: isTablet
                                                          ? 22.h
                                                          : 30.h,
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFFF7F7F7,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              5.r,
                                                            ),
                                                        border: Border.all(
                                                          color: const Color(
                                                            0xFF75985E,
                                                          ),
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "Clear",
                                                          style: TextStyle(
                                                            color: const Color(
                                                              0xFF75985E,
                                                            ),
                                                            fontSize: isTablet
                                                                ? 8.sp
                                                                : 12.sp,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              SizedBox(height: 8.h),

                                              CheckboxListTile(
                                                value: allSelected,
                                                onChanged: (v) {
                                                  setSheetState(() {
                                                    if (v == true) {
                                                      tempCategoryIds
                                                        ..clear()
                                                        ..addAll(allIds);
                                                      tempCategoryNames
                                                        ..clear()
                                                        ..addAll(
                                                          categories.map(
                                                            (e) => e
                                                                .expenseCategoryName,
                                                          ),
                                                        );
                                                    } else {
                                                      tempCategoryIds.clear();
                                                      tempCategoryNames.clear();
                                                    }
                                                  });
                                                },
                                                title: Text(
                                                  "All Categories",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 13.sp,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                activeColor: const Color(
                                                  0xFF75985E,
                                                ),
                                                controlAffinity:
                                                    ListTileControlAffinity
                                                        .leading,
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                      horizontal: 4.w,
                                                    ),
                                                visualDensity:
                                                    const VisualDensity(
                                                      vertical: -3,
                                                    ),
                                              ),

                                              // Theme(
                                              //   data: Theme.of(context).copyWith(
                                              //     checkboxTheme: CheckboxThemeData(
                                              //       side: const BorderSide(
                                              //         color: Color(0xFFD9D9D9),
                                              //         width: 1.5,
                                              //       ),
                                              //       shape: RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.circular(4),
                                              //       ),
                                              //     ),
                                              //   ),
                                              //   child: CheckboxListTile(
                                              //     value: allSelected,
                                              //     onChanged: (v) {
                                              //       setSheetState(() {
                                              //         if (v == true) {
                                              //           tempCategoryIds..clear()..addAll(allIds);
                                              //           tempCategoryNames
                                              //             ..clear()
                                              //             ..addAll(categories.map((e) => e.expenseCategoryName));
                                              //         } else {
                                              //           tempCategoryIds.clear();
                                              //           tempCategoryNames.clear();
                                              //         }
                                              //       });
                                              //     },
                                              //     title: Text(
                                              //       "All Categories",
                                              //       style: TextStyle(
                                              //         fontSize: 13.sp,
                                              //         fontWeight: FontWeight.w600,
                                              //       ),
                                              //     ),
                                              //     activeColor: const Color(0xFF75985E),
                                              //     controlAffinity: ListTileControlAffinity.leading,
                                              //     contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                                              //     visualDensity: const VisualDensity(vertical: -3),
                                              //   ),
                                              // ),
                                              SizedBox(height: 4.h),

                                              SizedBox(
                                                height: 260.h,
                                                child: ListView.builder(
                                                  itemCount: categories.length,
                                                  itemBuilder: (_, i) {
                                                    final c = categories[i];
                                                    final selected =
                                                        tempCategoryIds.contains(
                                                          c.expenseCategoryId,
                                                        );

                                                    return Theme(
                                                      data: Theme.of(context).copyWith(
                                                        checkboxTheme: CheckboxThemeData(
                                                          side: const BorderSide(color: Color(0xFFD9D9D9,),
                                                            width: 1.5,),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(4,),
                                                          ),
                                                        ),
                                                      ),
                                                      child: CheckboxListTile(
                                                        value: selected,
                                                        onChanged: (v) {
                                                          setSheetState(() {
                                                            if (v == true) {
                                                              tempCategoryIds.add(
                                                                c.expenseCategoryId,
                                                              );
                                                              tempCategoryNames.add(
                                                                c.expenseCategoryName,
                                                              );
                                                            } else {
                                                              tempCategoryIds
                                                                  .remove(
                                                                    c.expenseCategoryId,
                                                                  );
                                                              tempCategoryNames
                                                                  .remove(
                                                                    c.expenseCategoryName,
                                                                  );
                                                            }
                                                          });
                                                        },
                                                        title: Text(
                                                          c.expenseCategoryName,
                                                          style: TextStyle(
                                                            fontSize: isTablet
                                                                ? 8.sp
                                                                : 13.sp,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        activeColor:
                                                            const Color(
                                                              0xFF75985E,
                                                            ),
                                                        controlAffinity:
                                                            ListTileControlAffinity
                                                                .leading,
                                                        contentPadding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 4.w,
                                                            ),
                                                        visualDensity:
                                                            const VisualDensity(
                                                              vertical: -3,
                                                            ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),

                                              SizedBox(height: 16.h),

                                              SizedBox(
                                                width: double.infinity,
                                                height: isTablet ? 26.h : 40.h,
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    setState(() {
                                                      _selectedCategoryIds
                                                        ..clear()
                                                        ..addAll(
                                                          tempCategoryIds,
                                                        );
                                                      _selectedCategoryNames
                                                        ..clear()
                                                        ..addAll(
                                                          tempCategoryNames,
                                                        );
                                                    });
                                                    Navigator.pop(context);
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(0xFF75985E),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8.r,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    "Done",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 13.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                              child: Container(
                                width: double.infinity,
                                height: isTablet ? 30.h : 35.h,
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: _selectedCategoryIds.isEmpty
                                        ? const Color(0xFFE0E0E0)
                                        : const Color(0xFF75985E),
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        displayText,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: _selectedCategoryIds.isEmpty
                                              ? const Color(0xFF90929E)
                                              : const Color(0xFF121319),
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: isTablet ? 14.sp : 18.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: isTablet ? 4.h : 8.h),

                        Text(
                          "Payment Status",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: isTablet ? 4.h : 8.h),
                        Row(
                          children: [
                            _buildPaymentStatusCheckbox(
                              "Paid",
                              _getPaid,
                              (value) => setState(() {
                                _getPaid = value ?? false;
                                if (value == true) {
                                  _getPending = false;
                                  _getPartial = false;
                                }
                              }),
                              isTablet,
                            ),
                            SizedBox(width: 8.w),
                            _buildPaymentStatusCheckbox(
                              "Not Paid",
                              _getPending,
                              (value) => setState(() {
                                _getPending = value ?? false;
                                if (value == true) {
                                  _getPaid = false;
                                  _getPartial = false;
                                }
                              }),
                              isTablet,
                            ),
                            SizedBox(width: 8.w),
                            _buildPaymentStatusCheckbox(
                              "Partial",
                              _getPartial,
                              (value) => setState(() {
                                _getPartial = value ?? false;
                                if (value == true) {
                                  _getPending = false;
                                  _getPaid = false;
                                }
                              }),
                              isTablet,
                            ),
                          ],
                        ),

                        SizedBox(height: isTablet ? 4.h : 8.h),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              // selectedTimeRange = null;
                              // selectedFromDate = null;
                              // selectedToDate = null;
                              if (selectedOrderBy == 'expenseCategoryName') {
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              } else {
                                selectedOrderBy = 'expenseCategoryName';
                                selectedOrder = 'asc';
                              }
                            });
                          },
                          child: Container(
                            width: 370.w,
                            height: isTablet ? 30.h : 35.h,
                            padding: EdgeInsets.only(left: 10.w, right: 8.w),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: selectedOrderBy == 'expenseCategoryName'
                                    ? const Color(0xFF75985E)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Category Name",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF121319),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'expenseCategoryName'
                                          ? (selectedOrder == 'desc'
                                                ? "Z to A"
                                                : "A to Z")
                                          : "",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF90929E),
                                        height: 1.1,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    if (selectedOrderBy ==
                                        'expenseCategoryName')
                                      Icon(
                                        selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: isTablet ? 12.sp : 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: isTablet ? 5.h : 8.h),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              // selectedTimeRange = null;
                              // selectedFromDate = null;
                              // selectedToDate = null;
                              if (selectedOrderBy == 'amount') {
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              } else {
                                selectedOrderBy = 'amount';
                                selectedOrder = 'asc';
                              }
                            });
                          },
                          child: Container(
                            width: 370.w,
                            height: isTablet ? 30.h : 35.h,
                            padding: EdgeInsets.only(left: 10.w, right: 8.w),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: selectedOrderBy == 'amount'
                                    ? const Color(0xFF75985E)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Amount",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF121319),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'amount'
                                          ? (selectedOrder == 'desc'
                                                ? "High to Low"
                                                : "Low to High")
                                          : "",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF90929E),
                                        height: 1.1,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    if (selectedOrderBy == 'amount')
                                      Icon(
                                        selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: isTablet ? 12.sp : 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: isTablet ? 8.h : 6.h),
                        Container(
                          width: double.infinity,
                          height: 1.5.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12.withOpacity(0.15),
                                blurRadius: 5,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isTablet ? 6.h : 6.h),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedTimeRange != null ||
                                        selectedFromDate != null ||
                                        selectedToDate != null
                                        ? "Selected Filter"
                                        : "Selected Sorting",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    _getSelectedFilterDisplayText(
                                      selectedTimeRange,
                                      selectedFromDate,
                                      selectedToDate,
                                      selectedOrderBy,
                                      selectedOrder,
                                    ),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    softWrap: true,
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                if (selectedOrderBy != null ||
                                    selectedTimeRange != null ||
                                    selectedFromDate != null ||
                                    selectedToDate != null ||
                                    _selectedCategoryIds.isNotEmpty ||
                                    _getPending ||
                                    _getPaid ||
                                    _getPartial)
                                  GestureDetector(
                                    onTap: () {
                                      final amountProvider = context
                                          .read<ExpenseAmountByDateProvider>();
                                      provider.clearAllFilters().then((_) {
                                        amountProvider.fetchExpenseAmountByDate(
                                          getPending: false,
                                          getPaid: false,
                                          getPartial: false,
                                        );
                                        if (mounted) {
                                          setState(() {
                                            _selectedCategoryIds.clear();
                                            _selectedCategoryNames.clear();
                                            _getPending = false;
                                            _getPaid = false;
                                            _getPartial = false;
                                          });
                                        }
                                        Navigator.pop(modalContext);
                                      });
                                    },

                                    child: Container(
                                      width: isTablet ? 60.w : 70.w,
                                      height: isTablet ? 22.h : 30.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF7F7F7),
                                        borderRadius: BorderRadius.circular(
                                          5.r,
                                        ),
                                        border: Border.all(
                                          color: const Color(0xFF75985E),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "Clear",
                                          style: TextStyle(
                                            color: const Color(0xFF75985E),
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                SizedBox(width: 8.w),
                                GestureDetector(
                                  onTap: () {
                                    Map<String, DateTime?> dateRange = {
                                      'fromDate': null,
                                      'toDate': null,
                                    };

                                    if (selectedTimeRange != null) {
                                      final now = DateTime.now();
                                      switch (selectedTimeRange) {
                                        case 'daily':
                                          dateRange['fromDate'] = DateTime(
                                            now.year,
                                            now.month,
                                            now.day,
                                          );
                                          dateRange['toDate'] = now;
                                          break;
                                        case 'weekly':
                                          final weekday = now.weekday;
                                          dateRange['fromDate'] = now.subtract(
                                            Duration(days: weekday - 1),
                                          );
                                          dateRange['fromDate'] = DateTime(
                                            dateRange['fromDate']!.year,
                                            dateRange['fromDate']!.month,
                                            dateRange['fromDate']!.day,
                                          );
                                          dateRange['toDate'] = now;
                                          break;
                                        case 'monthly':
                                          dateRange['fromDate'] = DateTime(
                                            now.year,
                                            now.month,
                                            1,
                                          );
                                          dateRange['toDate'] = now;
                                          break;
                                      }
                                    } else if (selectedFromDate != null ||
                                        selectedToDate != null) {
                                      // Apply custom date range
                                      dateRange['fromDate'] = selectedFromDate;
                                      dateRange['toDate'] = selectedToDate;
                                    }

                                    final amountProvider = context
                                        .read<ExpenseAmountByDateProvider>();

                                    provider.clearExpensesOnly();
                                    provider
                                        .fetchExpenses(
                                          filter: ExpenseFilter(
                                            orderBy: selectedOrderBy,
                                            order: selectedOrder,
                                            fromDate: dateRange['fromDate'],
                                            toDate: dateRange['toDate'],
                                            search:
                                                provider.currentFilter.search,
                                            getAll:
                                                provider.currentFilter.getAll,
                                            expenseCategoryIds:
                                                _selectedCategoryIds.isEmpty
                                                ? null
                                                : _selectedCategoryIds.toList(),
                                            getPending: _getPending,
                                            getPaid: _getPaid,
                                            getPartial: _getPartial,
                                          ),
                                          pagination: PaginationRequest(
                                            page: 1,
                                            limit: provider
                                                .currentPagination
                                                .limit,
                                          ),
                                        )
                                        .then((_) {
                                          amountProvider
                                              .fetchExpenseAmountByDate(
                                                fromDate: dateRange['fromDate'],
                                                toDate: dateRange['toDate'],
                                                expenseCategoryIds:
                                                    _selectedCategoryIds.isEmpty
                                                    ? null
                                                    : _selectedCategoryIds
                                                          .toList(),
                                                getPending: _getPending,
                                                getPaid: _getPaid,
                                                getPartial: _getPartial,
                                              );

                                          Navigator.pop(modalContext);
                                        });
                                  },
                                  child: Container(
                                    width: isTablet ? 60.w : 70.w,
                                    height: isTablet ? 22.h : 30.h,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF75985E),
                                      borderRadius: BorderRadius.circular(5.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF75985E,
                                          ).withOpacity(0.35),
                                          blurRadius: 30,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Apply",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getSelectedFilterDisplayText(
    String? timeRange,
    DateTime? fromDate,
    DateTime? toDate,
    String? orderBy,
    String? order,
  ) {
    final statuses = <String>[];
    if (_getPending) statuses.add("Pending");
    if (_getPaid) statuses.add("Paid");
    if (_getPartial) statuses.add("Partial");

    final statusText = statuses.isNotEmpty ? statuses.join(", ") : null;

    if (timeRange != null) {
      final baseText = _getTimeRangeText(timeRange);
      return statusText != null ? "$baseText ($statusText)" : baseText;
    }

    if (fromDate != null || toDate != null) {
      final fromStr = fromDate != null
          ? DateFormat('dd MMM yyyy').format(fromDate)
          : 'Any';
      final toStr = toDate != null
          ? DateFormat('dd MMM yyyy').format(toDate)
          : 'Any';
      final dateText = "$fromStr - $toStr";
      return statusText != null ? "$dateText ($statusText)" : dateText;
    }

    final sortText = _getSortingDisplayText(orderBy, order);
    return statusText != null ? "$sortText ($statusText)" : sortText;
  }

  String _getTimeRangeText(String timeRange) {
    switch (timeRange) {
      case 'daily':
        return "Today";
      case 'weekly':
        return "This Week";
      case 'monthly':
        return "This Month";
      default:
        return timeRange;
    }
  }

  String _getSortingDisplayText(String? orderBy, String? order) {
    if (orderBy == null || order == null) return "None";

    switch (orderBy) {
      case 'expenseCategoryName':
        return "Name ${order == 'asc' ? 'A-Z' : 'Z-A'}";

      case 'amount':
        return "Amount ${order == 'asc' ? 'Low-High' : 'High-Low'}";
      default:
        return "None";
    }
  }
}
