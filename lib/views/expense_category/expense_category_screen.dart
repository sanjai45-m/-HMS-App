import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/expense_category/expense_category_model.dart';
import '../../providers/expense_category/expense_category_provider.dart';
import '../menu/allcontrols_master_page.dart';
import '../menu/master_control.dart';
import '../menu/menu_screen.dart';
import 'add_expense_category.dart';
import 'expense_category_detail.dart';

class ExpenseCategoryScreen extends StatefulWidget {
  const ExpenseCategoryScreen({super.key});

  @override
  State<ExpenseCategoryScreen> createState() => _ExpenseCategoryScreenState();
}

class _ExpenseCategoryScreenState extends State<ExpenseCategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  String? _selectedStatus = 'By Status';
  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ExpenseCategoryProvider>(
        context,
        listen: false,
      );
      provider.searchExpenseCategories('');
      provider.setStatusFilter(null);
      provider.setSort('createdDate', 'desc');

      provider.clearData();
      _loadInitialData();
    });
    _loadPermissions();
  }

  Future<void> _loadInitialData() async {
    if (mounted) {
      final provider = Provider.of<ExpenseCategoryProvider>(
        context,
        listen: false,
      );
      await provider.fetchExpenseCategories(
        status: _getStatusBoolValue(_selectedStatus),
        context: context,
      );
    }
  }

  Future<void> _refreshData() async {
    if (mounted) {
      final provider = Provider.of<ExpenseCategoryProvider>(
        context,
        listen: false,
      );
      await provider.fetchExpenseCategories(
        status: _getStatusBoolValue(_selectedStatus),
        // FIX: Pass the text directly.
        search: _searchController.text,
        context: context,
      );
    }
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("expensescategory");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  Future<void> _searchCategories(String query) async {
    final provider = Provider.of<ExpenseCategoryProvider>(
      context,
      listen: false,
    );

    await provider.fetchExpenseCategories(
      search: query,
      status: _getStatusBoolValue(_selectedStatus),
      context: context,
      page: 1,
    );
  }

  Future<void> _loadMoreData() async {
    final provider = Provider.of<ExpenseCategoryProvider>(
      context,
      listen: false,
    );
    await provider.loadNextPage();
  }

  Future<void> _onStatusChanged(String? newValue) async {
    print(newValue);
    setState(() {
      _selectedStatus = newValue;
    });

    final provider = Provider.of<ExpenseCategoryProvider>(
      context,
      listen: false,
    );

    await provider.fetchExpenseCategories(
      status: _getStatusBoolValue(newValue),

      search: _searchController.text,
      page: 1,
      context: context,
    );
  }

  bool? _getStatusBoolValue(String? status) {
    switch (status) {
      case 'Active':
        return true;
      case 'Inactive':
        return false;
      case 'By Status':
        return null;

      default:
        return null;
    }
  }

  String _getStatusDisplayText(bool status) {
    return status ? 'Active' : 'Inactive';
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Color _getStatusColor(bool status) {
    return status ? const Color(0xFF27AE60) : const Color(0xFFEB5757);
  }

  Color _getStatusBackgroundColor(bool status) {
    return status ? const Color(0xFFEAF7EA) : const Color(0xFFFDEAEA);
  }

  Color _getStatusBorderColor(bool status) {
    return status ? const Color(0xFFD7F2CD) : const Color(0xFFF2CDCD);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseCategoryProvider>(
      builder: (context, provider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;
            return PopScope(
              canPop: false,
              onPopInvoked: (didPop) async {
                if (!didPop) {
                  await NavigationHelper.navigateToMasterControl(context);
                }
              },
              child: Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(80.h),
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
                          onTap: () => NavigationHelper.navigateToMasterControl(context),
                          child: Image.asset(
                            'assets/images/white_back_button.png',
                            width: isTablet ? 20.w : 26.w,
                            height: isTablet ? 20.h : 26.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Expanded(
                          child: _showSearch
                              ? _buildSearchBar()
                              : Text(
                                  "Expenses Category",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showSearch = !_showSearch;
                              if (!_showSearch) {
                                _searchController.clear();
                                _searchCategories('');
                              }
                            });
                          },
                          child: Image.asset(
                            'assets/images/header_search.png',
                            width: isTablet ? 20.w : 26.w,
                            height: isTablet ? 20.h : 26.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                body: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: isTablet ? 70.h : 87.h,
                      padding: EdgeInsets.only(
                        left: 15.w,
                        right: 15.w,
                        bottom: 10.h,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFEEEEEE),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 15.h),
                                Text(
                                  "Define and manage all hotel expense categories",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF080808),
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                // Status Dropdown
                                Container(
                                  width: isTablet ? 100.w : 120.w,
                                  height: isTablet ? 20.h : 30.h,
                                  padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 0),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(5.r),
                                    border: Border.all(
                                      color: const Color(0xFFF4F4F6),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedStatus,
                                      isExpanded: true,
                                      icon: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: Color(0xFF45474C),
                                        size: 18,
                                      ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        color: const Color(0xFF45474C),
                                      ),
                                      hint: _selectedStatus == null
                                          ? Text(
                                              "All Status",
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                                color: const Color(0xFF45474C),
                                              ),
                                            )
                                          : Text(
                                              "By Status",
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                              ),
                                            ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 'By Status',
                                          child: Text(
                                            "By Status",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              color: const Color(0xFF45474C),
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Active',
                                          child: Text(
                                            "Active",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              color: const Color(0xFF45474C),
                                            ),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Inactive',
                                          child: Text(
                                            "Inactive",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              color: const Color(0xFF45474C),
                                            ),
                                          ),
                                        ),
                                      ],
                                      onChanged: _onStatusChanged,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10.h),
                            child: GestureDetector(
                              onTap: () => _showSortBottomSheet(context),
                              child: Image.asset(
                                "assets/images/filter_item.png",
                                height: 23.h,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(child: _buildContent(provider, isTablet)),
                  ],
                ),

                floatingActionButton: _canCreate
                    ? FloatingActionButton.extended(
                  onPressed: () {
                    pushFast(context,AddExpenseCategoryScreen(), ms: 100,);
                  },
                  backgroundColor: const Color(0xFF75985E),
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  icon: Image.asset(
                    'assets/images/add.png',
                    width: 18.w,
                    height: 18.h,
                    fit: BoxFit.contain,
                  ),
                  label: Text(
                    "Add Expense Category",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: Colors.white,
                    ),
                  ),
                )
                    : null,

                floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
              ),
            );
          },
        );
      },
    );
  }


  Widget _buildSearchBar() {
    return Container(
      height: isTablet ? 26.h : 28.h,
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: TextField(
        controller: _searchController,
        cursorColor: Colors.white,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 12.sp,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: "Search expense categories by name...",
          hintStyle: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            color: Colors.white70,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 8.h),
        ),
        onChanged: (value) {
          // Debounce search to avoid too many API calls
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_searchController.text == value) {
              _searchCategories(value);
            }
          });
        },
      ),
    );
  }

  Widget _buildContent(ExpenseCategoryProvider provider, bool isTablet) {
    if (provider.isLoading && provider.expenseCategories.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF75985E)),
      );
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              provider.errorMessage!,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _refreshData,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
              ),
              child: Text(
                "Retry",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_searchController.text.isEmpty &&
        (_selectedStatus == 'Active' || _selectedStatus == null) &&
        provider.expenseCategories.isEmpty) {
      return _buildEmptyState();
    }

    if (provider.expenseCategories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/category_empty.png',
              width: 200.w,
              height: 150.h,
            ),
            SizedBox(height: 12.h),
            Text(
              'No Expense Categories Yet',
              style: AppTextStyles.baseTextStyle().copyWith(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Create your first expense category to organize and manage your hotel expenses easily.',
              textAlign: TextAlign.center,
              style: AppTextStyles.baseTextStyle().copyWith(
                fontSize: isTablet ? 8.sp : 11.sp,
                color: const Color(0xff606A77),
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }
    // Group categories by creation date
    final Map<String, List<ExpenseCategory>> groupedCategories = {};
    for (final category in provider.expenseCategories) {
      final dateKey = _formatDate(category.createdDate);
      if (!groupedCategories.containsKey(dateKey)) {
        groupedCategories[dateKey] = [];
      }
      groupedCategories[dateKey]!.add(category);
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: const Color(0xFF75985E),
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollNotification) {
          if (scrollNotification is ScrollEndNotification) {
            final metrics = scrollNotification.metrics;
            if (metrics.pixels >= metrics.maxScrollExtent - 100 &&
                !provider.isLoading &&
                provider.pagination != null &&
                provider.currentPage < provider.pagination!.totalPages) {
              _loadMoreData();
            }
          }
          return false;
        },
        child: ListView(
          padding: EdgeInsets.only(bottom: 80.h),
          children: [
            ...groupedCategories.entries.map((entry) {
              final date = entry.key;
              final categories = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 6.h),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/calender.png',
                          width: isTablet ? 12.w : 16.w,
                          height: isTablet ? 12.w : 16.w,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          date,
                          style: TextStyle(
                            color: const Color(0xFF6B6E7B),
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 7.sp : 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...categories.map((category) => _buildCategoryCard(category)),
                ],
              );
            }).toList(),

            if (provider.isLoading && provider.expenseCategories.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFF75985E)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ────────── EMPTY STATE ──────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/category_empty.png',
            width: 200.w,
            height: 150.h,
          ),
          SizedBox(height: 12.h),
          Text(
            'No Expenses Logged Yet',
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 13.sp,
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'This is where youll see a list of all your business expenses. Get started by adding your first one.',
            textAlign: TextAlign.center,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xff606A77),
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ────────── CATEGORY CARD ──────────
  Widget _buildCategoryCard(ExpenseCategory category) {
    final bool isActive = category.status;

    return GestureDetector(
      onTap: () {
        _navigateToCategoryDetails(category);
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            bottom: BorderSide(color: Color(0xFFEDEDED), width: 1),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 25,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: isTablet ? 14.r : 20.r,
              backgroundColor: _getCategoryColor(category.expenseCategoryName),
              child: Image.asset(
                "assets/images/expense_icon.png",
                width: 18.w,
                height: 18.h,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.expenseCategoryName,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    category.description,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF6B6E7B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: _getStatusBackgroundColor(isActive),
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(
                  color: _getStatusBorderColor(isActive),
                  width: 1,
                ),
              ),
              child: Text(
                _getStatusDisplayText(isActive),
                style: TextStyle(
                  color: _getStatusColor(isActive),
                  fontSize: isTablet ? 7.sp : 10.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCategoryDetails(ExpenseCategory category,) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExpenseCategoryDetailScreen(category: category,canEditAndDelete: _canCreate,),
      ),
    );
  }

  // Helper method to generate consistent colors based on category code
  Color _getCategoryColor(String categoryCode) {
    final colors = [
      const Color(0xFF9B7BEE),
      const Color(0xFFF2C94C),
      const Color(0xFF6FCF97),
      const Color(0xFF56CCF2),
      const Color(0xFFEB5757),
      const Color(0xFFBB6BD9),
    ];

    // Generate a consistent index based on the category code
    final index = categoryCode.hashCode.abs() % colors.length;
    return colors[index];
  }
}

void _showSortBottomSheet(BuildContext buildContext) {
  final provider = Provider.of<ExpenseCategoryProvider>(
    buildContext,
    listen: false,
  );

  showModalBottomSheet(
    context: buildContext,
    constraints: BoxConstraints(
      maxWidth: MediaQuery.of(buildContext).size.width,
    ),
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (modalContext) {
      final bool isTablet = ScreenUtil().screenWidth > 600;
      // Initialize with current sort values from provider
      String? selectedOrderBy = provider.orderBy;
      String? selectedOrder = provider.order;

      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                top: -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(modalContext),
                  child: Container(
                    width: isTablet ? 32.w : 45.w,
                    height: isTablet ? 32.h : 45.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFF484640),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: isTablet ? 10.sp : 16.sp,
                        weight: 700,
                      ),
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: Container(
                  width: double.infinity,
                  height: isTablet ? 180.h : 200.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 12.w : 18.w,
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
                                width: isTablet ? 12.w : 18.w,
                                height: isTablet ? 12.h : 18.h,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                "Sort By",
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
                              size: isTablet ? 14.w : 20.w,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: isTablet ? 12.h : 10.h),

                      GestureDetector(
                        onTap: () {
                          setState(() {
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
                          height: 35.h,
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
                                  if (selectedOrderBy == 'expenseCategoryName')
                                    Icon(
                                      selectedOrder == 'desc'
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      size: isTablet ? 10.sp : 14.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: isTablet ? 8.h : 12.h),

                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selectedOrderBy == 'date') {
                              // Toggle order if same field is selected
                              selectedOrder = selectedOrder == 'asc'
                                  ? 'desc'
                                  : 'asc';
                            } else {
                              // New field selected, default to ascending
                              selectedOrderBy = 'date';
                              selectedOrder = 'asc';
                            }
                          });
                        },
                        child: Container(
                          width: 370.w,
                          height: 35.h,
                          padding: EdgeInsets.only(left: 10.w, right: 8.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: selectedOrderBy == 'date'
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
                                "Created Date",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: const Color(0xFF121319),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    selectedOrderBy == 'date'
                                        ? (selectedOrder == 'desc'
                                              ? "New to Old"
                                              : "Old to New")
                                        : "",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF90929E),
                                      height: 1.1,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  if (selectedOrderBy == 'date')
                                    Icon(
                                      selectedOrder == 'desc'
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      size: isTablet ? 10.sp : 14.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 12.h),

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
                      SizedBox(height: 12.h),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Selected Sorting",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: const Color(0xFF90929E),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Text(
                                selectedOrderBy == 'expenseCategoryName'
                                    ? "Name ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                    : selectedOrderBy == 'date'
                                    ? "Date ${selectedOrder == 'asc' ? 'Old-New' : 'New-Old'}"
                                    : "None",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              SizedBox(width: 8.w),
                              GestureDetector(
                                onTap: () {
                                  if (selectedOrderBy != null &&
                                      selectedOrder != null) {
                                    print(
                                      'Applying sort: $selectedOrderBy, $selectedOrder',
                                    );
                                    provider
                                        .applySorting(
                                          selectedOrderBy!,
                                          selectedOrder!,
                                        )
                                        .then((_) {
                                          Navigator.pop(modalContext);
                                        });
                                  } else {
                                    provider.clearSort();
                                    provider
                                        .fetchExpenseCategories(
                                          page: 1,
                                          context: context,
                                        )
                                        .then((_) {
                                          Navigator.pop(modalContext);
                                        });
                                  }
                                },
                                child: Container(
                                  width: isTablet ? 60.w : 70.w,
                                  height: isTablet ? 24.h : 30.h,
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
