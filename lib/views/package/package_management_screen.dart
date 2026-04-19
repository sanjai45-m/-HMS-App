import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:hms_backoffice/views/package/package_discount_screen.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../providers/packages/tourist_package_provider.dart';
import '../../widgets/package/package_card.dart';
import 'new_package_screen.dart';

class PackageManagementScreen extends StatefulWidget {
  const PackageManagementScreen({super.key});

  @override
  State<PackageManagementScreen> createState() =>
      _PackageManagementScreenState();
}

class _PackageManagementScreenState extends State<PackageManagementScreen> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TouristPackageProviderWithPagination>(
        context,
        listen: false,
      );
      provider.setSearchQuery('');
      final hadSorting = provider.orderBy != null;
      if (hadSorting) {
        provider.setSorting(orderBy: null, order: null);
      }
      if (provider.packages.isEmpty || hadSorting) {
        provider.fetchPackages(context);
      }
    });
    _loadPermissions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("packages");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  DateTime? _parseDateString(String dateString) {
    try {
      // Date format is "15 Jan 2024"
      final parts = dateString.split(' ');
      if (parts.length != 3) return null;
      
      final day = int.tryParse(parts[0]);
      final year = int.tryParse(parts[2]);
      if (day == null || year == null) return null;
      
      const monthNames = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final monthIndex = monthNames.indexOf(parts[1]);
      if (monthIndex == -1) return null;
      
      return DateTime(year, monthIndex + 1, day);
    } catch (e) {
      return null;
    }
  }

  void _applyStatusFilter(
    String status,
    TouristPackageProviderWithPagination provider,
  ) {
    provider.setStatusFilter(status);
    provider.fetchPackages(context);
  }

  void _applySearch(
    String query,
    TouristPackageProviderWithPagination provider,
  ) {
    provider.setSearchQuery(query.isNotEmpty ? query : null);
    provider.fetchPackages(context);
  }

  void _showSortBottomSheet(
    BuildContext context,
    TouristPackageProviderWithPagination provider,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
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
                    width: isTablet ? 35.w : 45.w,
                    height: isTablet ? 35.h : 45.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFF484640),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 14.sp : 18.sp,
                    ),
                  ),
                ),
              ),
              Container(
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
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/sort.png',
                              width: isTablet ? 14.w : 18.w,
                              height: isTablet ? 14.h : 18.h,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "Sort By",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pop(modalContext),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 16.w : 20.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        _buildSortOption(
                          setModalState,
                          provider: provider,
                          field: "Package Name",
                          value: "packageName",
                        ),
                        _buildSortOption(
                          setModalState,
                          provider: provider,
                          field: "Price",
                          value: "packagePricePerPerson",
                        ),
                        SizedBox(height: 12.h),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _getSelectedSortText(provider),
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () async{
                                await provider.fetchPackages(context);
                                if (modalContext.mounted) {
                                  Navigator.pop(modalContext);
                                }
                              },
                              child: Container(
                                width: isTablet ? 60.w : 70.w,
                                height: isTablet ? 25.h : 30.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(5.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Apply",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 7.sp : 12.sp,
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

  String _getSelectedSortText(TouristPackageProviderWithPagination provider) {
    final orderBy = provider.orderBy;
    final order = provider.order;

    if (orderBy == null) return "None";
    if (orderBy == 'packageName') {
      return order == 'desc' ? 'Package Name (Z→A)' : 'Package Name (A→Z)';
    } else if (orderBy == 'packagePricePerPerson') {
      return order == 'desc' ? 'Price (High→Low)' : 'Price (Low→High)';
    }
    return "None";
  }

  Widget _buildSortOption(
    StateSetter setModalState, {
    required TouristPackageProviderWithPagination provider,
    required String field,
    required String value,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final isSelected = provider.orderBy == value;
    String orderText = '';
    if (value == 'packageName') {
      orderText = provider.order == 'desc' ? 'Z→A' : 'A→Z';
    } else if (value == 'packagePricePerPerson') {
      orderText = provider.order == 'desc' ? 'High→Low' : 'Low→High';
    }

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            final newOrder = provider.order == 'asc' ? 'desc' : 'asc';
            provider.setSorting(orderBy: value, order: newOrder);
          } else {
            provider.setSorting(
              orderBy: value,
              order: value == null ? null : 'asc',
            );
          }
        });
      },
      child: Container(
        height: isTablet ? 28.h : 34.h,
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
                fontSize: isTablet ? 7.sp : 12.sp,
                color: isSelected ? Colors.black : const Color(0xFF6B6B6B),
              ),
            ),
            if (isSelected)
              Row(
                children: [
                  Text(
                    orderText,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF90929E),
                    ),
                  ),
                  Icon(
                    provider.order == 'desc'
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
    );
  }

  // ─────────────── UI BUILD ───────────────
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TouristPackageProviderWithPagination>(context);
    return ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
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
                child: _buildAppBar(context, provider),
              ),
              body: Stack(
                children: [
                  Column(
                    children: [
                      _buildTopFilterSection(provider),
                      _buildPackageList(provider),
                    ],
                  ),
                  if (_canCreate)
                  Positioned(
                    bottom: 30.h,
                    left: 0,
                    right: 0,
                    child: Center(child: _buildAddButton()),
                  ),
                ],
              ),
            ),
          );
        }
    );
  }

  Widget _buildTopFilterSection(TouristPackageProviderWithPagination provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 1.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Create and manage travel packages with dynamic itineraries",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: const Color(0xFF303030),
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _showSortBottomSheet(context, provider),
                child: Container(
                  height: isTablet ? 20.h : 25.h,
                  width: isTablet ? 20.w : 30.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  padding: EdgeInsets.all(isTablet ? 5.w : 6.w),
                  child: Image.asset('assets/images/sort.png'),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (!_showSearch)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDropdown(provider.selectedStatus, [
                  "All Status",
                  "Active",
                  "Inactive",
                ], (v) => _applyStatusFilter(v!, provider)),
                GestureDetector(
                  onTap: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PackageDiscountScreen(packages: provider.packages),
                      ),
                    );
                    if (updated != null) {
                      // Handle discount updates if needed
                      provider.refreshPackages(context);
                    }
                  },
                  child: Container(
                    height: isTablet ? 20.h : 25.h,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE47E56),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/dis.png',
                          width: isTablet ? 12.w : 15.w,
                          height: isTablet ? 12.h : 15.h,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          "Assign Discount",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 7.sp : 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSearchField(TouristPackageProviderWithPagination provider) =>
      Container(
        height: 25.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: const Color(0xFFDCDCDC)),
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "Search packages...",
            hintStyle: TextStyle(fontSize: 10.sp),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
            suffixIcon: IconButton(
              icon: Icon(Icons.close, size: 14.sp),
              onPressed: () {
                setState(() => _showSearch = false);
                _searchController.clear();
                _applySearch('', provider);
              },
            ),
          ),
          style: TextStyle(fontSize: 10.sp),
          onChanged: (value) => _applySearch(value, provider),
        ),
      );

  Widget _buildDropdown(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        isExpanded: true,
        value: value,
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(
                  e,
                  style: TextStyle(
                    color: const Color(0xFF303030),
                    fontSize: isTablet ? 7.sp : 10.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
        buttonStyleData: ButtonStyleData(
          height: isTablet ? 20.h : 25.h,
          width: isTablet ? 90.w : 100.w,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFDCDCDC)),
            color: Colors.white,
          ),
        ),
        iconStyleData: const IconStyleData(
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF45474C),
          ),
        ),
      ),
    );
  }

  // ─────────────── PACKAGE LIST ───────────────
  Widget _buildPackageList(TouristPackageProviderWithPagination provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (provider.isLoading && provider.packages.isEmpty) {
      return Expanded(
        child: Center(
          child: CircularProgressIndicator(color: const Color(0xFF75985E)),
        ),
      );
    }

    // Check if error message is present OR if packages list is empty and no error (genuine empty state)
    if (provider.packages.isEmpty && provider.errorMessage == null) {
      return Expanded(
        child: Center(
          child: Text(
            "No packages available",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    if (provider.errorMessage != null) {
      return Expanded(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Text(
              "Error loading packages: ${provider.errorMessage}",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                color: Colors.red,
              ),
            ),
          ),
        ),
      );
    }

    final groupedPackages = provider.getPackagesGroupedByDate();
    final dates = groupedPackages.keys.toList();
    
    // Sort dates from newest to oldest
    dates.sort((a, b) {
      final dateA = _parseDateString(a);
      final dateB = _parseDateString(b);
      if (dateA == null || dateB == null) return 0;
      return dateB.compareTo(dateA); // Descending order (newest first)
    });


    return Expanded(
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
              !provider.isLoading &&
              provider.hasMore) {
            provider.fetchPackages(loadMore: true,context);
          }
          return false;
        },
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
          itemCount: dates.length ,
          itemBuilder: (context, index) {
            if (index == dates.length) {
              return provider.isLoading
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.h),
                        child: CircularProgressIndicator(
                          color: const Color(0xFF75985E),
                        ),
                      ),
                    )
                  : SizedBox.shrink();
            }

            final date = dates[index];
            final packages = groupedPackages[date]!;


            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: 4.h, top: 8.h),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/calender.png',
                        width: isTablet ? 11.w : 14.w,
                        height: isTablet ? 11.h : 14.h,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        date,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xFF444444),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                ...packages.map((pkg) => PackageCard(package: pkg,  canEditAndDelete: _canCreate,)).toList(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NewPackageScreen()),
        );
        if (result == true && context.mounted) {
          await Future.delayed(const Duration(milliseconds: 500));
          if (context.mounted) {
            final provider = Provider.of<TouristPackageProviderWithPagination>(
              context,
              listen: false,
            );
            await provider.refreshPackages(context);
          }
        }
      },
      child: Container(
        width: isTablet ? 130.w : 150.w,
        height: isTablet ? 25.h : 30.h,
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
              width: isTablet ? 16.w : 20.w,
              height: isTablet ? 16.h : 20.h,
            ),
            SizedBox(width: 6.w),
            Text(
              "Add New Package",
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 7.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    TouristPackageProviderWithPagination provider,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _showSearch
                  ? Container(
                      key: const ValueKey('search'),
                      height: isTablet ? 25.h : 30.h,
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        cursorColor: Colors.white,
                        textAlign: TextAlign.start,
                        onChanged: (value) => _applySearch(value, provider),

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: "Search Package",
                          hintStyle: TextStyle(
                            color: Colors.white70,
                            fontSize: isTablet ? 7.sp : 13.sp,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 8.h,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                  },
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: isTablet ? 14 : 18,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    )
                  : Text(
                      "Package Management",
                      key: const ValueKey('title'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: isTablet ? 8.sp : 13.sp,
                      ),
                    ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _showSearch = !_showSearch),
            child: Image.asset(
              'assets/images/header_search.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
