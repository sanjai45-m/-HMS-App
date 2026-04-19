import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/account/account_list_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../menu/menu_screen.dart';
import 'account_payment_detail_screen.dart';
import 'new_account_screen.dart';

class AccountListScreen extends StatefulWidget {
  const AccountListScreen({super.key});

  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen> {
  String? _selectedStatus;
  String? _selectedAccName;

  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedOrderBy;
  String? _selectedOrder;
  DateTime? _selectedDate;
  bool _isDateSelected = false;
  DateTimeRange? _selectedDateRange;
  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedDateRange = null;
    _selectedStatus = "All Status";
    _selectedAccName = "All Accounts";

    _isDateSelected = true;

    _initializeData();
    _selectedOrder = 'none';
    _scrollController.addListener(_scrollListener);
    _loadPermissions();
  }

  void _initializeData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AccountsListProvider>(
        context,
        listen: false,
      );
      provider.updateSearchQuery(null);
      provider.filterByAccountName(null);

      String formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

      provider.updateStatusFilter("All Status", forceGetAll: false);
      provider.updateDate(formattedDate);

      provider.fetchAccounts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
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

  bool get _isTodaySelected {
    if (_selectedDate == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
    );

    return selected == today;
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

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("bankaccount");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  void _scrollListener() {
    final provider = context.read<AccountsListProvider>();

    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchAccounts(loadMore: true);
      }
    }
  }

  void _handleSearch(String query) {
    final provider = Provider.of<AccountsListProvider>(context, listen: false);
    provider.updateSearchQuery(query);
    provider.fetchAccounts();
  }

  void _handleStatusFilter(String? status) {
    setState(() {
      _selectedStatus = status;
    });

    final provider = Provider.of<AccountsListProvider>(context, listen: false);
    provider.updateStatusFilter(status ?? "All Status");
    provider.fetchAccounts();
  }

  // void _handleDateFilter(DateTime? date) {
  //   setState(() {
  //     String? formattedDate = date != null
  //         ? DateFormat('yyyy-MM-dd').format(date)
  //         : null;
  //
  //     final provider = Provider.of<AccountsListProvider>(
  //       context,
  //       listen: false,
  //     );
  //     provider.updateDateFilter(formattedDate ?? "Date", forceGetAll: false);
  //     provider.fetchAccounts();
  //   });
  // }

  void _retryFetch() {
    final provider = Provider.of<AccountsListProvider>(context, listen: false);
    provider.fetchAccounts();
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
                          field: "Bank Name",
                          value: "bankName",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Balance",
                          value: "balance",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Created Date",
                          value: "createdDate",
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
      case 'bankName':
        return _selectedOrder == 'asc'
            ? 'Bank Name (A to Z)'
            : 'Bank Name (Z to A)';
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

    if (value == "bankName") {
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
    final provider = Provider.of<AccountsListProvider>(context, listen: false);

    if (_selectedOrderBy != null && _selectedOrder != null) {
      provider.updateSorting(_selectedOrderBy!, _selectedOrder!);
      provider.fetchAccounts();
    } else {
      provider.updateSorting('', '');
      provider.fetchAccounts();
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
          borderRadius: BorderRadius.circular(100.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Color(0xFFF4F4F6),
            width: 1.5,
          ),
          color: isSelected
              ? const Color(0xFF75985E).withOpacity(0.12)
              : Color(0xFFF5F5F5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFF75985E) : Color(0xFF45474C),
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
                color: isSelected ? const Color(0xFF75985E) : Color(0xFF45474C),
              ),
          ],
        ),
      ),
    );
  }

  Map<String, List<AccountModel>> _groupAccountsByDate(
    List<AccountModel> accounts,
  ) {
    final Map<String, List<AccountModel>> grouped = {};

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
      child: Consumer<AccountsListProvider>(
        builder: (context, provider, child) {
          final bool isGroupedByDate =
              _selectedOrderBy == 'createdDate' || _selectedOrderBy == null;
          final accounts = provider.accounts;
          final groupedAccounts = isGroupedByDate
              ? _groupAccountsByDate(accounts)
              : {"All": accounts};

          return ResponsiveBuilder(
            builder: (context, _) {
              return Scaffold(
                backgroundColor: Colors.white,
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
                            handleBackAction(context, BackAction.goToMenu);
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
                                        hintText: "Search Bank Accounts",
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
                                    "Bank Account Overview",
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
                      padding: EdgeInsets.fromLTRB(15.w, isTablet ? 6.h : 12.h, 15.w, isTablet ? 5.h : 10.h,),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "Track balances and transactions across all hotel bank accounts",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF303030),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),

                              // GestureDetector(
                              //   onTap: () => _showSortBottomSheet(context),
                              //   child: Container(
                              //     height: isTablet ? 20.h : 25.h,
                              //     width: isTablet ? 20.w : 30.w,
                              //     decoration: BoxDecoration(
                              //       borderRadius: BorderRadius.circular(5.r),
                              //       border: Border.all(
                              //         color: const Color(0xFFEDEDED),
                              //       ),
                              //     ),
                              //     padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                              //     child: Image.asset('assets/images/sort.png'),
                              //   ),
                              // ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildFilterChip(
                                  label: _selectedDate == null
                                      ? "Date"
                                      : DateFormat(
                                          'dd MMM yyyy',
                                        ).format(_selectedDate!),
                                  isSelected: _selectedDate != null,
                                  isTablet: isTablet,
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          _selectedDate ?? DateTime.now(),
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime(2100),
                                      initialEntryMode:
                                          DatePickerEntryMode.calendarOnly,
                                      useRootNavigator: false,
                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Color(0xFF75985E),
                                                  onPrimary: Colors.white,
                                                  onSurface: Color(0xFF121319),
                                                ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );

                                    if (picked != null) {
                                      final dateStr = DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(picked);

                                      setState(() {
                                        _selectedDate = picked;
                                        _isDateSelected = true;
                                      });

                                      final provider = context
                                          .read<AccountsListProvider>();
                                      provider.updateDate(dateStr);
                                      provider.fetchAccounts();
                                    }
                                  },
                                  onClear: _selectedDate == null
                                      ? null
                                      : () {
                                          setState(() {
                                            _selectedDate = null;
                                            _isDateSelected = false;
                                          });

                                          final provider = context
                                              .read<AccountsListProvider>();
                                          provider.updateDate(null);
                                          provider.fetchAccounts();
                                        },
                                ),
                                SizedBox(width: 5.w),

                                Consumer<AccountsListProvider>(
                                  builder: (context, provider, child) {
                                    return FilterDropdownsService(
                                      hint: "All Accounts",
                                      selectedValue: _selectedAccName,
                                      onChanged: (String? newvalue) {
                                        setState(() {
                                          _selectedAccName = newvalue!;
                                        });

                                        final provider =
                                            Provider.of<AccountsListProvider>(
                                              context,
                                              listen: false,
                                            );
                                        provider.filterByAccountName(
                                          _selectedAccName,
                                        );
                                      },
                                      width: 120.w,
                                      options: provider
                                          .uniqueAccountNamesFromAllData,
                                    );
                                  },
                                ),

                                SizedBox(width: 5.w),

                                Consumer<AccountsListProvider>(
                                  builder: (context, provider, child) {
                                    return FilterDropdownsService(
                                      hint: "By Status",
                                      selectedValue: _selectedStatus,
                                      onChanged: _handleStatusFilter,
                                      width: 100.w,
                                      options: provider.availableStatuses,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: provider.isLoading && accounts.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : provider.errorMessage != null && accounts.isEmpty
                          ? _buildErrorWidget(provider.errorMessage!)
                          : accounts.isEmpty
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
                                        ? "No bank accounts found"
                                        : "No $_selectedStatus bank accounts found",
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
                                      : accounts.length,
                                  itemBuilder: (context, index) {
                                    if (isGroupedByDate) {
                                      final entry = groupedAccounts.entries
                                          .elementAt(index);

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ...entry.value.map(
                                            (account) => bankDetailsCard(
                                              context,
                                              account,
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      final account = accounts[index];
                                      final currentDate = _formatDate(
                                        account.createdDate,
                                      );
                                      final showDate =
                                          index == 0 ||
                                          currentDate !=
                                              _formatDate(
                                                accounts[index - 1].createdDate,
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
                                          bankDetailsCard(context, account),
                                        ],
                                      );
                                    }
                                  },
                                ),
                                if (provider.isLoading && accounts.isNotEmpty)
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
                          pushFast(context, NewAccountScreen(), ms: 100);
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
                                'assets/images/bank_logo.png',
                                width: isTablet ? 8.w : 20.w,
                                height: isTablet ? 10.h : 20.h,
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                "Add Account",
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

  Widget bankDetailsCard(BuildContext context, AccountModel bank) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final balancetext = _selectedDate == null
        ? 'CURRENT BALANCE'
        : 'CLOSING BALANCE';

    return GestureDetector(
      onTap: () {
        pushFast(
          context,
          AccountPaymentDetailScreen(
            bank: bank,
            balancetext: balancetext,
            selectedDate: _selectedDate,
            canEditAndDelete: _canCreate,
          ),
          ms: 100,
        );
      },
      child: Container(
        // height: 117.h,
        width: 373.w,
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: Color(0xFFF0F0F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 12.w, right: 12.w, top: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: isTablet ? 28.h : 36.h,
                    width: isTablet ? 28.w : 40.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5.r),
                      color: Colors.white,
                      border: Border.all(
                        color: Color(0xFFE0E4F2)
                      ),
                    ),
                    child: Center(
                      child:
                          (bank.bankImagePath != null &&
                              bank.bankImagePath.isNotEmpty)
                          ? Image.network(
                              '${BaseUrl.imageUrl}${bank.bankImagePath}',
                              width: isTablet ? 8.w : 30.w,
                              height: isTablet ? 10.h : 30.h,
                              fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                Image.asset(
                              'assets/images/bank_logo.png',
                              width: isTablet ? 8.w : 20.w,
                              height: isTablet ? 10.h : 20.h,
                                  color:Colors.grey.withOpacity(0.6),
                            ),
                            )
                          : SizedBox(
                            child: Image.asset(
                                'assets/images/bank_logo.png',
                                width: isTablet ? 8.w : 20.w,
                                height: isTablet ? 10.h : 20.h,
                              color:Colors.grey.withOpacity(0.6),
                              ),
                          ),
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              bank.bankName,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: bank.status
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(100.r),
                              ),
                              child: Text(
                                bank.status ? "Active" : "Inactive",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 10.sp,
                                  fontWeight: FontWeight.w600,
                                  color: bank.status
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        IntrinsicWidth(
                          child: Container(
                            height: 21.h,
                            decoration: BoxDecoration(
                              color: Color(0xFFF8FAFC),
                              border: Border.all(color: Color(0xFFE2E8F0)),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(3.0),
                              child: RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Acc No: ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        color: Color(0xff6473A3),
                                      ),
                                    ),
                                    TextSpan(
                                      text: bank.bankAccountNo,
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xff6473A3),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )

                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              height: 47.h,
              width: 350.w,
              color: const Color(0xFFF8FAFC),
              child: Row(
                children: [
                  SizedBox(width: 10.w),
                  Container(
                    height: 34.h,
                    width: 134.w,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'OPENING BALANCE',
                          style: TextStyle(
                            color: const Color(0xFF43568E),
                            fontWeight: FontWeight.w400,
                            fontSize: isTablet ? 7.sp : 10.sp,
                          ),
                        ),
                        Text(
                          '₹ ${bank.openingBalance.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: isTablet ? 7.sp : 13.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 34.h,
                    width: 134.w,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isTodaySelected
                              ? 'CURRENT BALANCE'
                              : 'CLOSING BALANCE',
                          style: TextStyle(
                            color: const Color(0xFF43568E),
                            fontWeight: FontWeight.w400,
                            fontSize: isTablet ? 7.sp : 10.sp,
                          ),
                        ),
                        Text(
                          '₹ ${bank.closingBalance.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: isTablet ? 7.sp : 13.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: isTablet ? 20.h : 28.h,
                    width: isTablet ? 25.w : 35.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5.r),
                      border: Border.all(color: const Color(0xFFE4E7EF)),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: isTablet ? 10.r : 15.r,
                      ),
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
        constraints: BoxConstraints(minWidth: width, maxWidth: width),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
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
            color: Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(100.r),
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
