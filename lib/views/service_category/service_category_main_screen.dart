import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:hms_backoffice/views/service_category/service_category_details.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/service_category/service_category_model_response.dart';
import '../../providers/service_category/service_category_provider.dart';
import 'create_service_category.dart';

class ServiceCategoryMainScreen extends StatefulWidget {
  const ServiceCategoryMainScreen({super.key});

  @override
  State<ServiceCategoryMainScreen> createState() =>
      _ServiceCategoryMainScreenState();
}

class _ServiceCategoryMainScreenState extends State<ServiceCategoryMainScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  bool _isSearching = false;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _loadInitialData();
    _loadPermissions();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("servicecategory");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }


  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ServiceCategoryProvider>(
        context,
        listen: false,
      );
     provider.resetFilters();

      provider.fetchServiceCategories(context: context);
    });
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        _debounceSearch();
      }
      setState(() {});
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      final provider = Provider.of<ServiceCategoryProvider>(
        context,
        listen: false,
      );
      provider.setSearchTerm(_searchController.text);
      provider.fetchServiceCategories(context: context);
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchFocusNode.requestFocus();
      } else {
        _searchFocusNode.unfocus();
        _searchController.clear();
        final provider = Provider.of<ServiceCategoryProvider>(
          context,
          listen: false,
        );
        provider.setSearchTerm('');
        provider.fetchServiceCategories(context: context);
      }
    });
  }

  Widget _buildShimmerLoading(bool isTablet) {
    return ListView.separated(
      padding: EdgeInsets.only(top: 8.h, bottom: 80.h),
      itemCount: 6,
      separatorBuilder: (_, __) => SizedBox(height: isTablet ? 5.h : 10.h),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFF4F4F6)),
            ),
            child: Row(
              children: [
                Container(
                  height: isTablet ? 30.r : 36.r,
                  width: isTablet ? 30.r : 36.r,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: isTablet ? 8.h : 12.h,
                        width: double.infinity,
                        color: Colors.white,
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        height: isTablet ? 8.h : 10.h,
                        width: 150.w,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  height: isTablet ? 16.h : 20.h,
                  width: isTablet ? 40.w : 60.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _navigateToCreateServiceCategory() async {
    if (_isSearching) {
      _searchFocusNode.unfocus();
    }
    final newServiceCategory = await pushFast(
      context,
      const CreateServiceCategory(),
      ms: 100,
    );
    if (newServiceCategory != null) {
      final provider = Provider.of<ServiceCategoryProvider>(
        context,
        listen: false,
      );
      provider.fetchServiceCategories(context: context);
    }
  }

  Widget _buildDefaultAppBar(bool isTablet) {
    return Container(
      key: const ValueKey('defaultAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => NavigationHelper.navigateToMasterControl(context),
            child: Image.asset(
              'assets/images/green_back.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Text(
              "Service Categories",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: Image.asset(
              'assets/images/search_image.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAppBar(bool isTablet) {
    return Container(
      key: const ValueKey('searchAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => NavigationHelper.navigateToMasterControl(context),
            child: Image.asset(
              'assets/images/green_back.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Container(
              height: isTablet ? 28.h : 25.h,
              margin: EdgeInsets.symmetric(horizontal: 10.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8.r),
              ),
              alignment: Alignment.center,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                cursorColor: Colors.white,
                textAlign: TextAlign.start,
                textAlignVertical: TextAlignVertical.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: "Search service categories...",
                  hintStyle: TextStyle(
                    color: Colors.white70,
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,

                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: Image.asset(
              'assets/images/search_image.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
            ),
          ),
        ],
      ),
    );
  }


  DateTime? _parseDate(DateTime dateTime) {
    try {
      return dateTime;
    } catch (_) {
      return null;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "N/A";
    return '${date.day} ${_getMonthName(date.month)} ${date.year}';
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

  bool _isSameDay(DateTime? date1, DateTime? date2) {
    if (date1 == null || date2 == null) return false;
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: Consumer<ServiceCategoryProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              return Scaffold(
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(
                    isTablet ? 120.h : 80.h,
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF75985E), Color(0xFF567A3F)],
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
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: _isSearching
                          ? _buildSearchAppBar(isTablet)
                          : _buildDefaultAppBar(isTablet),
                    ),
                  ),
                ),
                backgroundColor: const Color(0xFFF4F5F4),
                body: Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () => provider.refreshServiceCategories(),
                      child: GestureDetector(
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "Manage service categories to organize your services effectively",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            _showSortBottomSheet(context),
                                        child: Image.asset(
                                          "assets/images/filter_img.png",
                                          height: isTablet ? 20.h : 30.h,
                                          width: isTablet ? 20.w : 30.w,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: isTablet ? 90.w : 110.w,
                                        child: _buildFilterDropdown(
                                          items: const [
                                            "All Status",
                                            "Active",
                                            "Inactive",
                                          ],
                                          currentValue:
                                              provider.selectedStatusFilter,
                                          onChanged: (val) {
                                            provider.setStatusFilter(val);
                                            provider.fetchServiceCategories(context: context);
                                          },
                                          isTablet: isTablet,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: _buildServiceCategoriesList(
                                  provider,
                                  isTablet,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_canCreate)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 30.h),
                        child: ElevatedButton(
                          onPressed: _navigateToCreateServiceCategory,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF75985E),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: isTablet ? 6.h : 8.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: isTablet ? 8.r : 10.r,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.add,
                                  color: const Color(0xFF75985E),
                                  size: isTablet ? 8.sp : 12.sp,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "Add Service Category",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (provider.isLoading && provider.serviceCategories.isEmpty)
                      _buildLoadingOverlay(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildServiceCategoriesList(
    ServiceCategoryProvider provider,
    bool isTablet,
  ) {
    if (provider.isLoading && provider.serviceCategories.isEmpty) {
      return _buildShimmerLoading(isTablet);
    }

    if (provider.serviceCategories.isEmpty) {
      return _emptyStateWidget(
        _isSearching && _searchController.text.isNotEmpty
            ? "No service categories found for '${_searchController.text}'"
            : provider.errorMessage ??
                  "No Service Categories Have Been Created",
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        if (scrollNotification is ScrollEndNotification) {
          final metrics = scrollNotification.metrics;
          if (metrics.pixels >= metrics.maxScrollExtent - 100 &&
              !provider.isLoading &&
              !provider.isLoadingMore &&
              provider.page < provider.totalPages) {
            provider.loadMoreServiceCategories();
          }
        }
        return false;
      },
      child: ListView.separated(
        padding: EdgeInsets.only(top: 2.h, bottom: 80.h),
        itemCount:
            provider.serviceCategories.length +
            (provider.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) => SizedBox(height: isTablet ? 5.h : 5.h),
        itemBuilder: (context, index) {
          if (index == provider.serviceCategories.length) {
            return _buildLoadMoreIndicator();
          }

          final serviceCategory = provider.serviceCategories[index];


          bool showDate = true;
          if (index > 0) {
            final prevCategory = provider.serviceCategories[index - 1];
            final prevDate = _parseDate(prevCategory.createdDate);
            final currentDate = _parseDate(serviceCategory.createdDate);

            if (_isSameDay(prevDate, currentDate)) {
              showDate = false;
            }
          }

          return _buildServiceCategoryCard(serviceCategory, isTablet, showDate);
        },
      ),
    );
  }

  Widget _buildServiceCategoryCard(
    ServiceCategory serviceCategory,
    bool isTablet,
    bool showDate,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDate)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 5.h),
            child: Row(
              children: [
                Image.asset(
                  "assets/images/date.png",
                  height: isTablet ? 10.h : 15.h,
                  color: const Color(0xFF6B6E7B),
                  width: isTablet ? 10.w : 15.w,
                ),
                SizedBox(width: 5.w),
                Text(
                  _formatDate(serviceCategory.createdDate),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF6B6E7B),
                    fontSize: isTablet ? 7.sp : 12.sp,
                  ),
                ),
              ],
            ),
          ),
        GestureDetector(
          onTap: () => pushFast(
            context,
            ServiceCategoryDetails(serviceCategory: serviceCategory, canEditAndDelete: _canCreate,),
            ms: 100,
          ),
          child: Container(
            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFF4F4F6)),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceCategory.serviceCategoryName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        serviceCategory.description,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: const Color(0xFF6B6E7B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 5.w : 7.w,
                    vertical: isTablet ? 1.h : 2.h,
                  ),
                  decoration: BoxDecoration(
                    color: serviceCategory.status
                        ? const Color(0xFFE6F5E3)
                        : const Color(0xFFFDE9E9),
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(
                      color: serviceCategory.status
                          ? const Color(0xFFB4DDB8)
                          : const Color(0xFFF4C5C5),
                    ),
                  ),
                  child: Text(
                    serviceCategory.status ? "Active" : "Inactive",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 9.sp,
                      color: serviceCategory.status
                          ? const Color(0xFF1E8D44)
                          : const Color(0xFFD92D20),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF75985E)),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF75985E)),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required List<String> items,
    required String currentValue,
    required Function(String) onChanged,
    required bool isTablet,
  }) {
    return Container(
      height: isTablet ? 22.h : 25.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFD0D5DD)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: DropdownButton<String>(
        value: currentValue,
        isExpanded: true,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, size: isTablet ? 16.sp : 20.sp),
        items: items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF667085),
              ),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context) {
    final provider = Provider.of<ServiceCategoryProvider>(
      context,
      listen: false,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (bottomSheetContext) {
        String? selectedOrderBy = provider.selectedOrderBy;
        String? selectedOrder = provider.selectedOrder;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: -55.h,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: isTablet ? 35.w : 45.w,
                      height: isTablet ? 35.h : 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: isTablet ? 10.sp : 16.sp,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Container(
                    width: double.infinity,
                    height: isTablet ? 200.h : 220.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 15.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(13.r),
                      ),
                    ),
                    child: SingleChildScrollView(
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
                                    width: isTablet ? 14.w : 18.w,
                                    height: isTablet ? 14.h : 18.h,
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
                                onTap: () => Navigator.pop(bottomSheetContext),
                                child: Icon(
                                  Icons.close,
                                  size: isTablet ? 18 : 24,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 26.h),
                          // Name Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'serviceCategoryName';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(
                              width: isTablet ? 320.w : 370.w,
                              height: isTablet ? 30.h : 35.h,
                              padding: EdgeInsets.only(left: 0.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color:
                                      selectedOrderBy == 'serviceCategoryName'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(left: 10.w),
                                    child: Text(
                                      "Category Name",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy ==
                                                    'serviceCategoryName' &&
                                                selectedOrder == 'desc'
                                            ? "Z to A"
                                            : "A to Z",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy ==
                                                    'serviceCategoryName' &&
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
                          SizedBox(height: 10.h),
                          // Date Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'createdDate';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(
                              width: isTablet ? 320.w : 370.w,
                              height: isTablet ? 30.h : 35.h,
                              padding: EdgeInsets.only(left: 0.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'createdDate'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(left: 10.w),
                                    child: Text(
                                      "Category Date",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'createdDate' &&
                                                selectedOrder == 'desc'
                                            ? "New to Old"
                                            : "Old to New",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'createdDate' &&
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
                          SizedBox(height: 18.h),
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
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    selectedOrderBy == null
                                        ? "None"
                                        : selectedOrderBy ==
                                              'serviceCategoryName'
                                        ? "Name ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                        : "Date ${selectedOrder == 'asc' ? 'Oldest to Newest' : 'Newest to Oldest'}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  provider.setSorting(
                                    selectedOrderBy ?? 'serviceCategoryName',
                                    selectedOrder ?? 'asc',
                                  );
                                  provider.fetchServiceCategories(context: context);
                                  Navigator.pop(bottomSheetContext);
                                },
                                child: Container(
                                  width: isTablet ? 80.w : 105.w,
                                  height: isTablet ? 26.h : 30.h,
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

  Widget _emptyStateWidget(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/images/service_category.png",
              height: 200.h,
              width: 200.w,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Add a new category to organize your hotel services more efficiently.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                color: const Color(0xff606A77),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
