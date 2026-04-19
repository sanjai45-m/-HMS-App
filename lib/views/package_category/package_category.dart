import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/package_category/package_category_model.dart';
import 'package:hms_backoffice/providers/package_category/package_category_provider.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:hms_backoffice/views/package_category/package_category_details.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../widgets/navigation_helper/navigation_helper.dart';
import 'create_package_category.dart';

class PackageCategoryManagement extends StatefulWidget {
  const PackageCategoryManagement({super.key});

  @override
  State<PackageCategoryManagement> createState() =>
      _PackageCategoryManagementState();
}

class _PackageCategoryManagementState extends State<PackageCategoryManagement> {
  String _selectedStatusFilter = "All Status";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  ScrollController _scrollController = ScrollController();
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _loadPackageCategories();
    _setupScrollListener();
    _resetSearchAndRefresh();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("packagecategory");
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
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreData();
      }
    });
  }

  void _handleApplySort(String orderBy, String order) {
    final provider = Provider.of<PackageCategoryProvider>(
      context,
      listen: false,
    );
    provider.applySorting(orderBy, order);

    setState(() {
      _selectedStatusFilter = "All Status";
    });
  }

  void _loadMoreData() {
    final provider = Provider.of<PackageCategoryProvider>(
      context,
      listen: false,
    );
    if (!provider.isLoading && provider.pagination != null) {
      if (provider.currentPage < provider.pagination!.totalPages) {
        provider.loadNextPage();
      }
    }
  }

  void _loadPackageCategories() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PackageCategoryProvider>(
        context,
        listen: false,
      );
      provider.fetchPackageCategories(context: context);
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

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      final provider = Provider.of<PackageCategoryProvider>(
        context,
        listen: false,
      );
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchFocusNode.unfocus();
        _resetSearchAndRefresh();
      } else {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _resetSearchAndRefresh() {
    final provider = Provider.of<PackageCategoryProvider>(
      context,
      listen: false,
    );
    provider.refreshPackageCategories();
    if (_isSearching) {
      setState(() {});
    }
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      _debounceTimer?.cancel();

      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        final provider = Provider.of<PackageCategoryProvider>(
          context,
          listen: false,
        );

        provider.searchPackageCategories(_searchController.text.trim());

        if (mounted) {
          setState(() {
            _isSearching = _searchController.text.isNotEmpty;
          });
        }
      });
    });
  }

  void _createPackageCategory() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => const CreatePackageCategory(),
      ),
    )
        .then((_) {
      final provider = Provider.of<PackageCategoryProvider>(
        context,
        listen: false,
      );
      provider.refreshPackageCategories();
    });
  }

  List<PackageCategoryModel> _getFilteredPackageCategories(
      List<PackageCategoryModel> allCategories,
      ) {
    List<PackageCategoryModel> filtered = List.from(allCategories);

    if (_selectedStatusFilter == "Active") {
      filtered = filtered
          .where((packageCategory) => packageCategory.status == true)
          .toList();
    } else if (_selectedStatusFilter == "Inactive") {
      filtered = filtered
          .where((packageCategory) => packageCategory.status == false)
          .toList();
    }

    return filtered;
  }

  // Group package categories by date and sort newest to oldest
  Map<String, List<PackageCategoryModel>> _groupByDate(
      List<PackageCategoryModel> categories,
      ) {
    final Map<String, List<PackageCategoryModel>> grouped = {};

    for (final category in categories) {
      final dateKey = _formatDisplayDate(category.createdDate);
      grouped.putIfAbsent(dateKey, () => []).add(category);
    }

    // Sort dates in descending order (newest first)
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final dateA = _parseFormattedDate(a.key);
        final dateB = _parseFormattedDate(b.key);
        return dateB.compareTo(dateA); // Descending order (newest first)
      });

    // Sort items within each date group by createdDate (newest first)
    final sortedGrouped = <String, List<PackageCategoryModel>>{};
    for (final entry in sortedEntries) {
      final sortedItems = List<PackageCategoryModel>.from(entry.value)
        ..sort((a, b) => b.createdDate.compareTo(a.createdDate)); // Newest first
      sortedGrouped[entry.key] = sortedItems;
    }

    return sortedGrouped;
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
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]) ?? 1;
      final month = months[parts[1]] ?? 1;
      final year = int.tryParse(parts[2]) ?? DateTime.now().year;
      return DateTime(year, month, day);
    }

    // Try parsing as ISO string if the above fails
    try {
      return DateTime.parse(formattedDate);
    } catch (e) {
      return DateTime.now();
    }
  }

  void _applySorting(String? orderBy, String? order) {
    print('Applying sorting: orderBy=$orderBy, order=$order');
    if (orderBy != null && order != null) {
      final provider = Provider.of<PackageCategoryProvider>(
        context,
        listen: false,
      );

      // Debug: print first item before sorting
      if (provider.packageCategoryModels.isNotEmpty) {
        print('Before sorting - first item date: ${provider.packageCategoryModels.first.createdDate}');
      }

      provider.applySorting(orderBy, order);

      // Debug: print first item after sorting
      if (provider.packageCategoryModels.isNotEmpty) {
        print('After sorting - first item date: ${provider.packageCategoryModels.first.createdDate}');
      }

      // Reset the local status filter
      setState(() {
        _selectedStatusFilter = "All Status";
      });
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
            child: Container(
              height: isTablet ? 20.h : 26.h,
              width: isTablet ? 20.w : 26.w,
              child: Image.asset('assets/images/white_back_button.png'),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _isSearching
                  ? Container(
                key: const ValueKey('search'),
                height: isTablet ? 28.h : 30.h,
                margin: EdgeInsets.symmetric(horizontal: 10.w),
                padding: EdgeInsets.symmetric(horizontal: 10.w),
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
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: "Search Package Category",
                    hintStyle: TextStyle(
                      color: Colors.white70,
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: isTablet ? 10.sp : 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                  ),
                ),
              )
                  : Text(
                "Package Category Management",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _isSearching = !_isSearching),
            child: Container(
              height: isTablet ? 20.h : 26.h,
              width: isTablet ? 20.w : 26.w,
              child: Image.asset('assets/images/header_search.png'),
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
            onTap: () {
              _searchController.clear();
              _toggleSearch(); // This will properly exit search mode
            },
            child: Container(
              height: 30.h,
              width: 29.w,
              padding: const EdgeInsets.all(4.0),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          Expanded(
            child: Container(
              height: 40.h,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: isTablet ? 8.sp : 14.sp,
                ),
                cursorColor: Colors.black,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  hintText: "Search package categories...",
                  hintStyle: TextStyle(
                    color: Colors.black.withOpacity(0.6),
                    fontSize: isTablet ? 8.sp : 14.sp,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 10.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(
                      color: Colors.white,
                      width: 2.0,
                    ),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.black,
                      size: 20,
                    ),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetails(PackageCategoryModel packageCategory) {
    final provider = Provider.of<PackageCategoryProvider>(
      context,
      listen: false,
    );
    String formatDate(DateTime? dt) {
      if (dt == null) return '-';
      final months = [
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
      final d = dt.day.toString().padLeft(2, '0');
      final m = months[dt.month - 1];
      final y = dt.year.toString();
      return '$d $m $y';
    }

    final code = 'PC${packageCategory.id}';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PackageCategoryDetailsScreen(
          title: packageCategory.name,
          code: code,
          description: packageCategory.description,
          isActive: packageCategory.status,
          createdOn: formatDate(packageCategory.createdDate),
          lastUpdatedOn: formatDate(packageCategory.updatedDate),
          onEdit: () {
            provider.refreshPackageCategories();
          },
          onDelete: () {
            provider.refreshPackageCategories();
          },
          canEditAndDelete: _canCreate,
        ),

      ),
    );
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
      child: Consumer<PackageCategoryProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              final filteredPackageCategories = _getFilteredPackageCategories(
                provider.packageCategoryModels,
              );

              return Scaffold(
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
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
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: _buildDefaultAppBar(isTablet),
                    ),
                  ),
                ),
                backgroundColor: Color(0xFFF4F5F4),
                body: Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        await provider.refreshPackageCategories();
                      },
                      child: GestureDetector(
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(color: Colors.white),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "Grouping similar services for easy navigation and customer access.",
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 10.5.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: _showSortBottomSheet,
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
                                        width: 110.w,
                                        child: _buildFilterDropdown(
                                          items: const [
                                            "All Status",
                                            "Active",
                                            "Inactive",
                                          ],
                                          currentValue: _selectedStatusFilter,
                                          onChanged: (val) {
                                            setState(
                                                  () => _selectedStatusFilter = val,
                                            );
                                            final provider = Provider.of<PackageCategoryProvider>(
                                              context,
                                              listen: false,
                                            );
                                            provider.refreshPackageCategories();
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
                                child: Builder(
                                  builder: (context) {
                                    if (provider.isLoading &&
                                        provider.packageCategories.isEmpty) {
                                      return _buildShimmerLoading(isTablet);
                                    }

                                    if (provider.errorMessage != null &&
                                        provider.packageCategories.isEmpty) {
                                      return _errorStateWidget(
                                        provider.errorMessage!,
                                      );
                                    }

                                    if (filteredPackageCategories.isEmpty &&
                                        _isSearching) {
                                      return _emptyStateWidget(
                                        "No package categories found for '${_searchController.text}'",
                                      );
                                    }

                                    if (filteredPackageCategories.isEmpty) {
                                      return _emptyStateWidget(
                                        "No Package Categories Have Been Created",
                                      );
                                    }


                                    final hasCustomSorting = provider.orderBy != null &&
                                        provider.order != null;


                                    if (!hasCustomSorting) {
                                      final groupedByDate = _groupByDate(filteredPackageCategories);
                                      final sortedDates = groupedByDate.keys.toList();


                                      final List<Widget> items = [];
                                      for (final date in sortedDates) {
                                        final categories = groupedByDate[date]!;
                                        for (int i = 0; i < categories.length; i++) {
                                          items.add(
                                            buildGestureDetector(
                                              i == 0,
                                              categories[i],
                                              isTablet,
                                            ),
                                          );
                                          if (i < categories.length - 1) {
                                            items.add(SizedBox(height: isTablet ? 5.h : 5.h));
                                          }
                                        }
                                        if (date != sortedDates.last) {
                                          items.add(SizedBox(height: isTablet ? 5.h : 10.h));
                                        }
                                      }


                                      if (provider.isLoading) {
                                        items.add(_buildLoadMoreIndicator());
                                      }

                                      return ListView(
                                        controller: _scrollController,
                                        padding: EdgeInsets.only(
                                          top: 2.h,
                                          bottom: 80.h,
                                        ),
                                        children: items,
                                      );
                                    }


                                    List<PackageCategoryModel> sortedList = List.from(filteredPackageCategories);
                                    if (provider.orderBy != null && provider.order != null) {
                                      sortedList.sort((a, b) {
                                        int comparison = 0;

                                        switch (provider.orderBy) {
                                          case 'packageCategoryName':
                                          case 'name':
                                          case 'packagecategoryname':
                                            comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
                                            break;
                                          case 'createdDate':
                                            comparison = a.createdDate.compareTo(b.createdDate);
                                            break;
                                          default:
                                            comparison = 0;
                                        }

                                        return provider.order == 'desc' ? -comparison : comparison;
                                      });
                                    }

                                    return ListView.separated(
                                      controller: _scrollController,
                                      padding: EdgeInsets.only(
                                        top: 2.h,
                                        bottom: 80.h,
                                      ),
                                      itemCount: sortedList.length +
                                          (provider.isLoading ? 1 : 0),
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: isTablet ? 5.h : 5.h),
                                      itemBuilder: (context, index) {
                                        if (index ==
                                            sortedList.length) {
                                          return _buildLoadMoreIndicator();
                                        }

                                        final packageCategory =
                                        sortedList[index];

                                        bool showDate = true;
                                        final currentDate =
                                            packageCategory.createdDate;
                                        if (index > 0) {
                                          final prevDate =
                                              sortedList[index - 1]
                                                  .createdDate;
                                          if (prevDate != null &&
                                              currentDate.year == prevDate.year &&
                                              currentDate.month ==
                                                  prevDate.month &&
                                              currentDate.day == prevDate.day) {
                                            showDate = false;
                                          }
                                        }
                                        return buildGestureDetector(
                                          showDate,
                                          packageCategory,
                                          isTablet,
                                        );
                                      },
                                    );
                                  },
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
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x5975985E),
                                blurRadius: 30.0,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _createPackageCategory,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: isTablet ? 7.h : 10.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: isTablet ? 8.r : 8.r,
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.add,
                                    color: Color(0xFF75985E),
                                    size: isTablet ? 8.sp : 12.sp,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Add New Package Category",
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

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
        ),
      ),
    );
  }

  GestureDetector buildGestureDetector(
      bool showDate,
      PackageCategoryModel packageCategory,
      bool isTablet,
      ) {
    return GestureDetector(
      onTap: () => _navigateToDetails(packageCategory),
      child: Column(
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
                    color: Color(0xFF6B6E7B),
                    width: isTablet ? 10.w : 15.w,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    _formatDisplayDate(packageCategory.createdDate),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B6E7B),
                      fontSize: isTablet ? 7.sp : 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          Container(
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
                        packageCategory.name,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        packageCategory.description,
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
                    horizontal: 7.w,
                    vertical: isTablet ? 2.h : 2.h,
                  ),
                  decoration: BoxDecoration(
                    color: packageCategory.status
                        ? const Color(0xFFE6F5E3)
                        : const Color(0xFFFDE9E9),
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(
                      color: packageCategory.status
                          ? const Color(0xFFB4DDB8)
                          : const Color(0xFFF4C5C5),
                    ),
                  ),
                  child: Text(
                    packageCategory.status ? "Active" : "Inactive",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 9.sp,
                      color: packageCategory.status
                          ? const Color(0xFF1E8D44)
                          : const Color(0xFFD92D20),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDisplayDate(DateTime date) {
    final months = [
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _buildFilterDropdown({
    required List<String> items,
    required String currentValue,
    required Function(String) onChanged,
    required bool isTablet,
  }) {
    return Container(
      height: isTablet ? 20.h : 30.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(color: const Color(0xFFD0D5DD)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: DropdownButton<String>(
        value: currentValue,
        isExpanded: true,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, size: isTablet ? 13.sp : 20.sp),
        items: items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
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

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (_) {
        final isTablet = ScreenUtil().screenWidth > 600;
        final provider = Provider.of<PackageCategoryProvider>(
          context,
          listen: false,
        );

        // Initialize with current sorting values from provider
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
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: isTablet ? 30.w : 45.w,
                      height: isTablet ? 30.h : 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: isTablet ? 12.sp : 16.sp,
                          weight: 700,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Container(
                    width: double.infinity,
                    height: isTablet ? 220.h : 230.h,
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
                                    height: isTablet ? 17.h : 18.h,
                                    width: isTablet ? 17.w : 18.w,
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
                                onTap: () => Navigator.pop(context),
                                child: Icon(Icons.close),
                              ),
                            ],
                          ),
                          SizedBox(height: 26.h),

                          // Category Name Sorting Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectedOrderBy == 'packageCategoryName') {

                                  selectedOrder = selectedOrder == 'asc' ? 'desc' : 'asc';
                                } else {

                                  selectedOrderBy = 'packageCategoryName';
                                  selectedOrder = 'asc';
                                }
                              });
                            },
                            child: Container(
                              width: 370.w,
                              height: 35.h,
                              padding: EdgeInsets.only(left: 0.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'packageCategoryName'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                        selectedOrderBy == 'packageCategoryName'
                                            ? (selectedOrder == 'asc'
                                            ? "A to Z"
                                            : "Z to A")
                                            : "",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      if (selectedOrderBy == 'packageCategoryName')
                                        Icon(
                                          selectedOrder == 'asc'
                                              ? Icons.arrow_upward_rounded
                                              : Icons.arrow_downward_rounded,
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

                          // Created Date Sorting Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectedOrderBy == 'createdDate') {

                                  selectedOrder = selectedOrder == 'asc' ? 'desc' : 'asc';
                                } else {

                                  selectedOrderBy = 'createdDate';
                                  selectedOrder = 'desc';
                                }
                              });
                            },
                            child: Container(
                              width: 370.w,
                              height: 35.h,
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(left: 10.w),
                                    child: Text(
                                      "Created Date",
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
                                        selectedOrderBy == 'createdDate'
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
                                      if (selectedOrderBy == 'createdDate')
                                        Icon(
                                          selectedOrder == 'asc'
                                              ? Icons.arrow_upward_rounded
                                              : Icons.arrow_downward_rounded,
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
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    selectedOrderBy == null
                                        ? "None"
                                        : selectedOrderBy == 'packageCategoryName'
                                        ? "Category Name (${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'})"
                                        : "Created Date (${selectedOrder == 'desc' ? 'Newest to Oldest' : 'Oldest to Newest'})",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (selectedOrderBy != null && selectedOrder != null) {

                                    _applySorting(selectedOrderBy, selectedOrder);
                                    Navigator.pop(context);
                                  } else {

                                    provider.clearSort();
                                    provider.refreshPackageCategories();

                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      if (mounted) {
                                        setState(() {
                                          _selectedStatusFilter = "All Status";
                                        });
                                      }
                                    });

                                    Navigator.pop(context);
                                  }
                                },
                                child: Container(
                                  width: isTablet ? 80.w : 105.w,
                                  height: isTablet ? 26.h : 30.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF75985E),
                                    borderRadius: BorderRadius.circular(5.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF75985E).withOpacity(0.35),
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
              'assets/images/package_category.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 100.h : 150.h,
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
              'You havent created any package categories yet. Add categories to organize your packages effectively',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xff606A77),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorStateWidget(String error) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 50, color: Colors.red),
          SizedBox(height: 12.h),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
          SizedBox(height: 12.h),
          ElevatedButton(
            onPressed: _loadPackageCategories,
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF75985E)),
            child: Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}