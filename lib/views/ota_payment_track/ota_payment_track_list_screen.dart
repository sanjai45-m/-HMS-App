import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/ota_payment_track/ota_payment_track_list_model.dart';
import '../../providers/ota_payment_track/ota_payment_track_list_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../menu/menu_screen.dart';
import 'new_ota_payment_track_screen.dart';
import 'ota_payment_track_details_page.dart';

class OtaPaymentsListScreen extends StatefulWidget {
  const OtaPaymentsListScreen({super.key});

  @override
  State<OtaPaymentsListScreen> createState() => _OtaPaymentsListScreenState();
}

class _OtaPaymentsListScreenState extends State<OtaPaymentsListScreen> {
  String? _selectedStatus;
  bool _isImporting = false;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedOrderBy;
  String? _selectedOrder;
  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _canCreate = false;
  bool _isDateSelected = false;
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _selectedOrder = 'none';
    _searchController.clear();
    _scrollController.addListener(_scrollListener);
    _loadPermissions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("otapayment");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  void _initializeData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<OtaPaymentsListProvider>(
        context,
        listen: false,
      );
      provider.updateSearchQuery(null);
      provider.updateDateRange(from: null, to: null);
      provider.updateSorting(null, null);
      provider.fetchOtaPayments();
    });
  }

  void _scrollListener() {
    final provider = context.read<OtaPaymentsListProvider>();

    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchOtaPayments(loadMore: true);
      }
    }
  }

  void _handleSearch(String query) {
    final provider = Provider.of<OtaPaymentsListProvider>(
      context,
      listen: false,
    );
    provider.updateSearchQuery(query);
    provider.fetchOtaPayments();
  }

  void _handleStatusFilter(String? status) {
    setState(() {
      _selectedStatus = status;
    });

    final provider = Provider.of<OtaPaymentsListProvider>(
      context,
      listen: false,
    );
    provider.updateStatusFilter(status ?? "All Status");
    provider.fetchOtaPayments();
  }

  void _retryFetch() {
    final provider = Provider.of<OtaPaymentsListProvider>(
      context,
      listen: false,
    );
    provider.fetchOtaPayments();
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
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(14.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, -2),
                    ),
                  ],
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
                          field: "Source",
                          value: "source",
                        ),
                        // _buildSortOption(
                        //   setModalState,
                        //   field: "Account Name",
                        //   value: "bankname",
                        // ),
                        // _buildSortOption(
                        //   setModalState,
                        //   field: "Account No",
                        //   value: "accountno",
                        // ),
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
      case 'source':
        return _selectedOrder == 'asc' ? 'Source (A to Z)' : 'Source (Z to A)';
      case 'balance':
        return _selectedOrder == 'asc'
            ? 'balance (Low to High)'
            : 'balance (High to Low)';
      case 'createdDate':
        return _selectedOrder == 'asc'
            ? 'Created Date (Old to New)'
            : 'Created Date (New to Old)';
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

    if (value == "source") {
      displayOrder = _selectedOrder == 'desc' ? "Z to A" : "A to Z";
    } else if (value == "balance") {
      displayOrder = _selectedOrder == 'desc' ? "High to Low" : "Low to High";
    } else if (value == "createdDate") {
      displayOrder = _selectedOrder == 'desc' ? "New to Old" : "Old to New";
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
    final provider = Provider.of<OtaPaymentsListProvider>(
      context,
      listen: false,
    );

    if (_selectedOrderBy != null && _selectedOrder != null) {
      provider.updateSorting(_selectedOrderBy!, _selectedOrder!);
      provider.fetchOtaPayments();
    } else {
      provider.updateSorting('', '');
      provider.fetchOtaPayments();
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

  Map<String, List<OtaPaymentModel>> _groupAccountsByDate(
    List<OtaPaymentModel> accounts,
  ) {
    final Map<String, List<OtaPaymentModel>> grouped = {};

    for (final account in accounts) {
      final normalizedDate = _dateOnly(account.createdDate);
      final dateKey = _formatDate(normalizedDate);
      grouped.putIfAbsent(dateKey, () => []).add(account);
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

  String _getDateRangeLabel() {
    if (_selectedDateRange == null) {
      return "Date";
    }

    final start = _selectedDateRange!.start;
    final end = _selectedDateRange!.end;

    if (start.month == end.month && start.year == end.year) {
      return "${_getMonthAbbreviation(start.month)} ${start.day} - ${end.day}";
    }

    if (start.year == end.year) {
      return "${_getMonthAbbreviation(start.month)} ${start.day} - ${_getMonthAbbreviation(end.month)} ${end.day}";
    }

    return "${_getMonthAbbreviation(start.month)} ${start.day}, ${start.year} - ${_getMonthAbbreviation(end.month)} ${end.day}, ${end.year}";
  }

  String _getMonthAbbreviation(int month) {
    const months = [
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
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          pushFast(context, MenuScreen(), ms: 100);
        }
      },
      child: Consumer<OtaPaymentsListProvider>(
        builder: (context, provider, child) {
          final bool isGroupedByDate =
              _selectedOrderBy == 'createdDate' || _selectedOrderBy == null;
          final payments = provider.payments;
          final groupedAccounts = isGroupedByDate
              ? _groupAccountsByDate(payments)
              : {"All": payments};

          return ResponsiveBuilder(
            builder: (context, _) {
              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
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
                            } else if (Navigator.canPop(context)) {
                              handleBackAction(context, BackAction.goToMenu);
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
                                        hintText: "Search OTA Payments",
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
                                    "OTA Payment Management",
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
                body: Column(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "Manage OTA payment records, including credits, debits, and statuses.",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF303030),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  final provider =
                                      Provider.of<OtaPaymentsListProvider>(
                                        context,
                                        listen: false,
                                      );
                                  provider.exportToExcel(context);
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

                                  child: Center(
                                    child: _isImporting
                                        ? SizedBox(
                                            width: 12.w,
                                            height: 12.h,
                                            child:
                                                const CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                          )
                                        : Icon(
                                            Icons.file_upload_outlined,
                                            size: isTablet ? 10.sp : 25.sp,
                                            color: const Color(0xff75985E),
                                          ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showSortBottomSheet(context),
                                child: Container(
                                  height: isTablet ? 20.h : 25.h,
                                  width: isTablet ? 20.w : 30.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.r),
                                    border: Border.all(
                                      color: const Color(0xFFEDEDED),
                                    ),
                                  ),
                                  padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                                  child: Image.asset('assets/images/sort.png'),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              _buildFilterChip(
                                label: _getDateRangeLabel(),
                                isSelected: _isDateSelected,
                                isTablet: isTablet,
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
                                        .read<OtaPaymentsListProvider>();
                                    provider.updateDateRange(
                                      from: picked.start,
                                      to: picked.end,
                                    );
                                    provider.fetchOtaPayments();
                                  }
                                },
                                onClear: () {
                                  setState(() {
                                    _isDateSelected = false;
                                    _selectedDateRange = null;
                                  });

                                  final provider = context
                                      .read<OtaPaymentsListProvider>();
                                  provider.updateDateRange(
                                    from: null,
                                    to: null,
                                  );
                                  provider.fetchOtaPayments();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: provider.isLoading && payments.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : provider.errorMessage != null && payments.isEmpty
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
                                    _selectedStatus == null ||
                                            _selectedStatus == "All Status"
                                        ? "No OTA payments found"
                                        : "No $_selectedStatus OTA payments found",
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
                                    10.h,
                                    15.w,
                                    90.h,
                                  ),
                                  itemCount: isGroupedByDate
                                      ? groupedAccounts.entries.length
                                      : payments.length,
                                  itemBuilder: (context, index) {
                                    if (isGroupedByDate) {
                                      final entry = groupedAccounts.entries
                                          .elementAt(index);

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(
                                              bottom: 6.h,
                                              top: 10.h,
                                            ),
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                  'assets/images/calender.png',
                                                  width: isTablet ? 12.w : 16.w,
                                                  height: isTablet
                                                      ? 12.h
                                                      : 16.h,
                                                ),
                                                SizedBox(width: 6.w),
                                                Text(
                                                  entry.key,
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                      0xFF444444,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          ...entry.value.map(
                                            (payment) => otaPaymentCard(
                                              context,
                                              payment,
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      final payment = payments[index];
                                      final currentDate = _formatDate(
                                        payment.createdDate,
                                      );
                                      final showDate =
                                          index == 0 ||
                                          currentDate !=
                                              _formatDate(
                                                payments[index - 1].createdDate,
                                              );

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (showDate)
                                            Padding(
                                              padding: EdgeInsets.only(
                                                top: 10.h,
                                                bottom: 6.h,
                                              ),
                                              child: Text(
                                                currentDate,
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                    0xFF444444,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          otaPaymentCard(context, payment),
                                        ],
                                      );
                                    }
                                  },
                                ),
                                if (provider.isLoading && payments.isNotEmpty)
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
                floatingActionButtonLocation:
                    FloatingActionButtonLocation.centerFloat,
                floatingActionButton: _canCreate
                    ? GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NewOtaPaymentTrackScreen(),
                            ),
                          );
                        },
                        child: Container(
                          width: isTablet ? 100.w : 160.w,
                          height: isTablet ? 25.h : 35.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF75985E),
                            borderRadius: BorderRadius.circular(5.r),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x5975985E),
                                blurRadius: 30,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/add_round.png',
                                width: isTablet ? 8.w : 20.w,
                                height: isTablet ? 10.h : 20.h,
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                "Add OTA payment",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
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
        constraints: BoxConstraints(minWidth: isTablet ? 40.w : 60.w),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 6.w : 10.w,
          vertical: isTablet ? 4.h : 6.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Color(0xFFF4F4F6),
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
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFF75985E) : Colors.black,
              ),
            ),
            SizedBox(width: 4.w),

            if (isSelected && onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.close,
                  size: isTablet ? 10.sp : 14.sp,
                  color: const Color(0xFF75985E),
                ),
              )
            else
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: isTablet ? 10.sp : 18.sp,
                color: isSelected ? const Color(0xFF75985E) : Colors.black,
              ),
          ],
        ),
      ),
    );
  }

  Widget otaPaymentCard(BuildContext context, OtaPaymentModel payment) {
    final isTablet = ScreenUtil().screenWidth > 600;

    final amountColor = payment.paymentType == "Credit"
        ? Colors.green
        : payment.paymentType == "Debit"
        ? Colors.red
        : Colors.black;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtaPaymentDetailsScreen(
              payment: payment,
              canEditAndDelete: _canCreate,
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    payment.source,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  // SizedBox(height: 4.h),
                  // Text(
                  //   _formatDate(payment.paymentDate),
                  //   style: TextStyle(
                  //     fontSize: isTablet ? 7.sp : 11.sp,
                  //     color: const Color(0xFF64748B),
                  //   ),
                  // ),
                ],
              ),
            ),
            Text(
              "₹ ${payment.amount.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: isTablet ? 9.sp : 13.sp,
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterDropdownsService extends StatelessWidget {
  final String hint;
  final String? selectedValue;
  final Function(String?) onChanged;
  final double width;
  final List<String> options;

  const FilterDropdownsService({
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
        constraints: BoxConstraints(
          minWidth: width,
          maxWidth: width,
          maxHeight: 220.h,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
        color: Colors.white,
        elevation: 4,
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.r),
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
