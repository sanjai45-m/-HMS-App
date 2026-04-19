import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/account_payment_tracker/account_payment_tracker_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/account_payment_tracker/account_payment_tracker_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../dashboard/dashboard_screen.dart';
import '../menu/menu_screen.dart';
import 'money_screen.dart';
import 'new_payment_tracker_screen.dart';

class AccountPaymentTrackerScreen extends StatefulWidget {
  final int? accountId;
  final bool? isNavbar;

  const AccountPaymentTrackerScreen({super.key, this.accountId, this.isNavbar});

  @override
  State<AccountPaymentTrackerScreen> createState() =>
      _AccountPaymentTrackerScreenState();
}

class _AccountPaymentTrackerScreenState
    extends State<AccountPaymentTrackerScreen> {
  String? _selectedPaymentType;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedOrderBy;
  String? _selectedOrder;
  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _canView = true;
  bool _canCreate = false;
  bool _isDateSelected = false;
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  int? _selectedAccountId;
  String _selectedTransactionType = 'All';
  String _dateRangeDisplay = "Date";

  @override
  void initState() {
    super.initState();
    _selectedPaymentType = "All Types";

    _initializeData();
    _selectedOrder = 'none';
    _scrollController.addListener(_scrollListener);
    _loadPermissions();
  }

  void _handleTransactionTypeFilter(String type) {
    setState(() {
      _selectedTransactionType = type;
    });

    final provider = Provider.of<AccountPaymentTrackerProvider>(
      context,
      listen: false,
    );

    if (type == 'All') {
      provider.updatePaymentTypeFilter("All Types");
    } else {
      provider.updatePaymentTypeFilter(type);
    }

    provider.fetchAccountPayments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("accountbook");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  String _formatDateRangeDisplay(DateTime start, DateTime end) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    final startMonth = months[start.month - 1];
    final endMonth = months[end.month - 1];

    if (start.month == end.month && start.year == end.year) {
      return "$startMonth ${start.day} - ${end.day}";
    }

    if (start.year == end.year) {
      return "$startMonth ${start.day} - $endMonth ${end.day}";
    }

    return "${startMonth} ${start.day}, ${start.year} - ${endMonth} ${end.day}, ${end.year}";
  }

  void _initializeData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AccountPaymentTrackerProvider>(
        context,
        listen: false,
      );
      provider.clearData();

      if (widget.accountId != null) {
        provider.updateAccountId(widget.accountId);
      }

      provider.updateStatusFilter("All Status");
      provider.fetchAccountPayments();

      final accountsProvider = Provider.of<AccountsListProvider>(
        context,
        listen: false,
      );
      accountsProvider.resetForGetAll();
      accountsProvider.fetchAccounts();
    });
  }

  void _scrollListener() {
    final provider = context.read<AccountPaymentTrackerProvider>();

    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchAccountPayments(loadMore: true);
      }
    }
  }

  void _handleSearch(String query) {
    final provider = context.read<AccountPaymentTrackerProvider>();

    if (query.isEmpty && !_isDateSelected) {
      provider.clearDateRange();
    }

    provider.updateSearchQuery(query);
    provider.fetchAccountPayments();
  }

  void _handlePaymentTypeFilter(String? type) {
    setState(() {
      _selectedPaymentType = type;
    });

    final provider = Provider.of<AccountPaymentTrackerProvider>(
      context,
      listen: false,
    );
    provider.updatePaymentTypeFilter(type ?? "All Types");
    provider.fetchAccountPayments();
  }

  void _retryFetch() {
    final provider = Provider.of<AccountPaymentTrackerProvider>(
      context,
      listen: false,
    );
    provider.fetchAccountPayments();
  }

  void _showSortBottomSheet(BuildContext buildContext) {
    showModalBottomSheet(
      context: buildContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (modalContext) {
        return SafeArea(
          top: false,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(modalContext),
                  child: Container(
                    width: isTablet ? 30.w : 45.w,
                    height: isTablet ? 30.h : 45.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFF484640),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 12.sp : 16.sp,
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width,
                ),
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 15.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: StatefulBuilder(
                  builder: (context, setModalState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/sort.png',
                              width: isTablet ? 10.w : 18.w,
                              height: isTablet ? 10.h : 18.h,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "Sort By",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pop(modalContext),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 14.w : 20.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        _buildSortOption(
                          setModalState,
                          field: "Payment Date",
                          value: "paymentDate",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Amount",
                          value: "amount",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Bank Name",
                          value: "bankName",
                        ),
                        SizedBox(height: 12.h),
                        Divider(height: 1.h, color: Colors.grey.shade300),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Selected Sorting",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                  ),
                                  Text(
                                    _getSelectedSortText(),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                _applySorting();
                                Navigator.pop(modalContext);
                              },
                              child: Container(
                                width: 70.w,
                                height: 30.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(5.r),
                                ),
                                alignment: Alignment.center,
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
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getSelectedSortText() {
    if (_selectedOrderBy == null) return "None";
    switch (_selectedOrderBy) {
      case 'paymentDate':
        return _selectedOrder == 'asc'
            ? 'Payment Date (Old to New)'
            : 'Payment Date (New to Old)';
      case 'amount':
        return _selectedOrder == 'asc'
            ? 'Amount (Low to High)'
            : 'Amount (High to Low)';
      case 'bankName':
        return _selectedOrder == 'asc'
            ? 'Bank Name (A to Z)'
            : 'Bank Name (Z to A)';
      default:
        return "None";
    }
  }

  Widget _buildSortOption(
    StateSetter setModalState, {
    required String field,
    required String value,
  }) {
    final isSelected = _selectedOrderBy == value;
    String? displayOrder;

    if (value == "paymentDate") {
      displayOrder = _selectedOrder == 'desc' ? "New to Old" : "Old to New";
    } else if (value == "amount") {
      displayOrder = _selectedOrder == 'desc' ? "High to Low" : "Low to High";
    } else if (value == "bankName") {
      displayOrder = _selectedOrder == 'desc' ? "Z to A" : "A to Z";
    }

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            _selectedOrder = _selectedOrder == 'asc' ? 'desc' : 'asc';
          } else {
            _selectedOrderBy = value;
            _selectedOrder = 'asc';
          }
        });
      },
      child: Container(
        height: 34.h,
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: 1.3,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              field,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: isSelected ? Colors.black : const Color(0xFF6B6B6B),
              ),
            ),
            if (isSelected)
              Row(
                children: [
                  Text(
                    displayOrder ?? "",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xFF90929E),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    _selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: 14.sp,
                    color: const Color(0xFF90929E),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _applySorting() {
    final provider = Provider.of<AccountPaymentTrackerProvider>(
      context,
      listen: false,
    );

    if (_selectedOrderBy != null && _selectedOrder != null) {
      provider.updateSorting(_selectedOrderBy!, _selectedOrder!);
      provider.fetchAccountPayments();
    } else {
      provider.updateSorting('', '');
      provider.fetchAccountPayments();
    }
  }

  DateTime _dateOnly(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  String _formatDate(DateTime date) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  Map<String, List<AccountPaymentTrackModel>> _groupPaymentsByDate(
    List<AccountPaymentTrackModel> payments,
  ) {
    final Map<String, List<AccountPaymentTrackModel>> grouped = {};

    for (final payment in payments) {
      final normalizedDate = _dateOnly(payment.paymentDate);
      final dateKey = _formatDate(normalizedDate);
      grouped.putIfAbsent(dateKey, () => []).add(payment);
    }

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final dateA = _parseFormattedDate(a.key);
        final dateB = _parseFormattedDate(b.key);
        return dateB.compareTo(dateA);
      });

    return Map.fromEntries(sortedEntries);
  }

  DateTime _parseFormattedDate(String formattedDate) {
    final months = {
      "Jan": 1,
      "Feb": 2,
      "Mar": 3,
      "Apr": 4,
      "May": 5,
      "Jun": 6,
      "Jul": 7,
      "Aug": 8,
      "Sep": 9,
      "Oct": 10,
      "Nov": 11,
      "Dec": 12,
    };

    final parts = formattedDate.split(' ');
    final day = int.parse(parts[0]);
    final month = months[parts[1]]!;
    final year = int.parse(parts[2]);

    return DateTime(year, month, day);
  }

  Widget _buildErrorWidget(String errorMessage) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 50.w, color: Colors.red),
            SizedBox(height: 16.h),
            Text(
              'Error',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _retryFetch,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.r),
                ),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 12.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          widget.isNavbar == true
              ? pushFast(context, DashboardScreen(), ms: 100)
              : pushFast(context, MenuScreen(), ms: 100);
        }
      },
      child: Consumer<AccountPaymentTrackerProvider>(
        builder: (context, provider, child) {
          final bool isGroupedByDate =
              _selectedOrderBy == 'paymentDate' || _selectedOrderBy == null;
          final payments = provider.payments;
          final groupedPayments = isGroupedByDate
              ? _groupPaymentsByDate(payments)
              : {"All": payments};

          return ResponsiveBuilder(
            builder: (context, _) {
              return Scaffold(
                backgroundColor: const Color(0xFFFFFFFF),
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
                            // if (_showSearch) {
                            //   setState(() {
                            //     _showSearch = false;
                            //     _searchController.clear();
                            //     _handleSearch('');
                            //   });
                            // } else if (Navigator.canPop(context)) {
                            widget.isNavbar == true
                                ? pushFast(context, DashboardScreen(), ms: 100)
                                : pushFast(context, MenuScreen(), ms: 100);
                            // }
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
                                FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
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
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Search Payment Records",
                                        hintStyle: TextStyle(
                                          color: Colors.white70,
                                          fontSize: isTablet ? 8.sp : 13.sp,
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
                                    "Account Transactions",
                                    key: const ValueKey('title'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 14.sp,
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
                body: Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          color: Colors.white,
                          padding: EdgeInsets.fromLTRB(
                            15.w,
                            isTablet ? 6.h : 12.h,
                            15.w,
                            isTablet ? 5.h : 10.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Consumer<AccountsListProvider>(
                                    builder: (context, accountProvider, child) {
                                      final activeAccounts = accountProvider
                                          .accounts
                                          .where((a) => a.status == true)
                                          .toList();

                                      final accountNames = activeAccounts
                                          .map((a) => a.bankName)
                                          .toList();

                                      return FilterDropdownsPaymentTracker(
                                        hint: "By Account",
                                        selectedValue:
                                            _selectedAccountId == null
                                            ? null
                                            : activeAccounts
                                                  .firstWhere(
                                                    (a) =>
                                                        a.accountId ==
                                                        _selectedAccountId!,
                                                  )
                                                  .bankName,
                                        width: 120.w,
                                        options: [
                                          "All Accounts",
                                          ...accountNames,
                                        ],
                                        onChanged: (value) {
                                          setState(() {
                                            if (value == "All Accounts") {
                                              _selectedAccountId = null;
                                            } else {
                                              _selectedAccountId =
                                                  activeAccounts
                                                      .firstWhere(
                                                        (a) =>
                                                            a.bankName == value,
                                                      )
                                                      .accountId;
                                            }
                                          });

                                          final paymentProvider = context
                                              .read<
                                                AccountPaymentTrackerProvider
                                              >();
                                          paymentProvider.updateAccountId(
                                            _selectedAccountId,
                                          );
                                          paymentProvider
                                              .fetchAccountPayments();
                                        },
                                      );
                                    },
                                  ),
                                  SizedBox(width: 10.w),
                                  buildFilterChip(
                                    label: "Date",
                                    isSelected: _isDateSelected,
                                    isTablet: isTablet,
                                    customLabelText:
                                        _isDateSelected &&
                                            _selectedDateRange != null
                                        ? _formatDateRangeDisplay(
                                            _selectedDateRange!.start,
                                            _selectedDateRange!.end,
                                          )
                                        : "Date",
                                    onTap: () async {
                                      final picked = await showCustomDatePicker(
                                        context,
                                        _selectedDateRange,
                                        allowFutureDates: true,
                                      );
                                      if (picked != null) {
                                        setState(() {
                                          _selectedDateRange = picked;
                                          _fromDate = _formatDate(picked.start);
                                          _toDate = _formatDate(picked.end);
                                          _isDateSelected = true;
                                        });

                                        final provider = context
                                            .read<
                                              AccountPaymentTrackerProvider
                                            >();
                                        provider.updateDateRange(
                                          _selectedDateRange!.start,
                                          _selectedDateRange!.end,
                                        );
                                        provider.fetchAccountPayments();
                                      }
                                    },
                                    onClear: () {
                                      setState(() {
                                        _isDateSelected = false;
                                        _selectedDateRange = null;
                                      });

                                      final provider = context
                                          .read<
                                            AccountPaymentTrackerProvider
                                          >();
                                      provider.updateDateRange(null, null);
                                      provider.fetchAccountPayments();
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          color: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 15.w,
                            vertical: 5.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Account Transactions",
                                style: TextStyle(
                                  fontSize: isTablet ? 10.sp : 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF444444),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              _buildTransactionTypeFilters(context),
                            ],
                          ),
                        ),

                        Expanded(
                          child: provider.isLoading && payments.isEmpty
                              ? const Center(child: CircularProgressIndicator())
                              : provider.errorMessage != null &&
                                    payments.isEmpty
                              ? _buildErrorWidget(provider.errorMessage!)
                              : payments.isEmpty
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
                                        "No Transaction Records Found",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Stack(
                                  children: [
                                    ListView.builder(
                                      controller: _scrollController,
                                      padding: EdgeInsets.fromLTRB(
                                        15.w,
                                        0.h,
                                        15.w,
                                        90.h,
                                      ),
                                      itemCount: isGroupedByDate
                                          ? groupedPayments.entries.length
                                          : payments.length,
                                      itemBuilder: (context, index) {
                                        if (isGroupedByDate) {
                                          final entry = groupedPayments.entries
                                              .elementAt(index);

                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Padding(
                                              //   padding: EdgeInsets.only(
                                              //     top: 6.h,
                                              //     bottom: 4.h,
                                              //   ),
                                              //   child: Row(
                                              //     children: [
                                              //       Image.asset(
                                              //         'assets/images/calender.png',
                                              //         width: isTablet
                                              //             ? 12.w
                                              //             : 16.w,
                                              //         height: isTablet
                                              //             ? 12.h
                                              //             : 16.h,
                                              //       ),
                                              //       SizedBox(width: 6.w),
                                              //       Text(
                                              //         entry.key,
                                              //         style: TextStyle(
                                              //           fontSize: isTablet
                                              //               ? 9.sp
                                              //               : 13.sp,
                                              //           fontWeight:
                                              //               FontWeight.w600,
                                              //           color: const Color(
                                              //             0xFF444444,
                                              //           ),
                                              //         ),
                                              //       ),
                                              //     ],
                                              //   ),
                                              // ),
                                              ...entry.value.map(
                                                (payment) => _buildPaymentCard(
                                                  context,
                                                  payment,
                                                ),
                                              ),
                                            ],
                                          );
                                        } else {
                                          final payment = payments[index];
                                          final currentDate = _formatDate(
                                            payment.paymentDate,
                                          );
                                          final showDate =
                                              index == 0 ||
                                              currentDate !=
                                                  _formatDate(
                                                    payments[index - 1]
                                                        .paymentDate,
                                                  );
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (showDate)
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 6.h,
                                                    bottom: 8.h,
                                                  ),
                                                  child: Text(
                                                    currentDate,
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 9.sp
                                                          : 13.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF444444,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              _buildPaymentCard(
                                                context,
                                                payment,
                                              ),
                                            ],
                                          );
                                        }
                                      },
                                    ),
                                    if (provider.isLoading &&
                                        payments.isNotEmpty)
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        right: 0,
                                        child: Container(
                                          height: 60.h,
                                          color: Colors.white.withOpacity(0.8),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    const Color(0xFF75985E),
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                    if (_canCreate)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 30.h),
                          child: ElevatedButton(
                            onPressed: () {
                              pushFast(
                                context,
                                NewPaymentTrackerScreen(),
                                ms: 100,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: isTablet ? 8.h : 10.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: isTablet ? 12.w : 16.w,
                                  height: isTablet ? 12.h : 16.h,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(
                                      isTablet ? 6.r : 8.r,
                                    ),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.add,
                                      size: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF75985E),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Add Payment",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
      ),
    );
  }

  Widget _buildTransactionTypeFilters(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildTransactionTypeBubble(
          context: context,
          label: 'All',
          isSelected: _selectedTransactionType == 'All',
          onTap: () => _handleTransactionTypeFilter('All'),
        ),
        SizedBox(width: 8.w),
        _buildTransactionTypeBubble(
          context: context,
          label: 'Credit',
          isSelected: _selectedTransactionType == 'Credit',
          onTap: () => _handleTransactionTypeFilter('Credit'),
        ),
        SizedBox(width: 8.w),
        _buildTransactionTypeBubble(
          context: context,
          label: 'Debit',
          isSelected: _selectedTransactionType == 'Debit',
          onTap: () => _handleTransactionTypeFilter('Debit'),
        ),
      ],
    );
  }

  Widget _buildTransactionTypeBubble({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 12.w : 16.w,
          vertical: isTablet ? 4.h : 6.h,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF75985E)
              : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(
    BuildContext context,
    AccountPaymentTrackModel payment,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final bool isCredit = payment.paymentType == "Credit";

    return GestureDetector(
      onTap: () {
        final provider = Provider.of<AccountPaymentTrackerProvider>(
          context,
          listen: false,
        );

        AccountSummaryModel? matchingSummary;
        for (var summary in provider.accountSummary) {
          if (summary.accountId == payment.accountId) {
            matchingSummary = summary;
            break;
          }
        }
        pushFast(
          context,
          MoneySentScreen(
            payment: payment,
            accountSummary: matchingSummary,
            canEditAndDelete: _canCreate,
          ),
          ms: 100,
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 3.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Color(0xffEDEDED)),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isTablet ? 28.w : 38.w,
                  height: isTablet ? 28.w : 38.w,
                  decoration: BoxDecoration(
                    color: isCredit
                        ? const Color(0xFFEDF7ED)
                        : const Color(0xFFFDECEA),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      isCredit ? Icons.south_west : Icons.north_east,
                      size: isTablet ? 12.sp : 18.sp,
                      color: isCredit
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFEF5350),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 2.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCredit ? payment.from : payment.to,
                          style: TextStyle(
                            fontSize: isTablet ? 9.sp : 13.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF101828),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        SizedBox(height: 2.h),

                        Text(
                          DateFormat(
                            'dd-MM-yyyy | hh:mm a',
                          ).format(payment.paymentDate),
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF667085),
                          ),
                        ),

                        // SizedBox(height: 6.h),
                        //
                        // Row(
                        //   children: [
                        //     Container(
                        //       padding: EdgeInsets.all(2.r),
                        //       decoration: BoxDecoration(
                        //         color: Colors.orange.withOpacity(0.1),
                        //         borderRadius: BorderRadius.circular(4.r),
                        //       ),
                        //       child: Icon(
                        //         Icons.account_balance,
                        //         size: 12.sp,
                        //         color: Colors.orange,
                        //       ),
                        //     ),
                        //
                        //     SizedBox(width: 6.w),
                        //
                        //     Expanded(
                        //       child: Text(
                        //         payment.bankName,
                        //         style: TextStyle(
                        //           fontSize: isTablet ? 7.sp : 12.sp,
                        //           color: const Color(0xFF475467),
                        //           fontWeight: FontWeight.w500,
                        //         ),
                        //         maxLines: 1,
                        //         overflow: TextOverflow.ellipsis,
                        //       ),
                        //     ),
                        //     GestureDetector(
                        //       onTap: () {
                        //         Navigator.push(
                        //           context,
                        //           MaterialPageRoute(
                        //             builder: (_) => EditPaymentTrackerScreen(
                        //               payment: payment,
                        //             ),
                        //           ),
                        //         );
                        //       },
                        //       child: Image.asset(
                        //         'assets/images/edit.png',
                        //         width: isTablet ? 12.w : 16.w,
                        //         height: isTablet ? 12.h : 16.h,
                        //       ),
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Positioned(
              right: 0,
              top: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${isCredit ? '+' : '-'}₹ ${payment.amount.toStringAsFixed(0)}",
                    style: TextStyle(
                      fontSize: isTablet ? 10.sp : 15.sp,
                      fontWeight: FontWeight.w700,
                      color: isCredit ? const Color(0xFF4CAF50) : Colors.red,
                    ),
                  ),
                  // Text(
                  //   payment.paymentType.toUpperCase(),
                  //   style: TextStyle(
                  //     fontSize: isTablet ? 6.sp : 9.5.sp,
                  //     fontWeight: FontWeight.w600,
                  //     color: const Color(0xFF98A2B3),
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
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
          height: 30.h,
          padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
          decoration: BoxDecoration(
            color: Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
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
