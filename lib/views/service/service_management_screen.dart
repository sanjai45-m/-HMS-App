import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/service/get_service_model.dart';
import '../../providers/service/service_listing_provider.dart';
import '../../widgets/service/service_card.dart';
import 'new_service_screen.dart';

class ServiceManagementScreen extends StatefulWidget {
  const ServiceManagementScreen({super.key});

  @override
  State<ServiceManagementScreen> createState() =>
      _ServiceManagementScreenState();
}

class _ServiceManagementScreenState extends State<ServiceManagementScreen> {
  String? _selectedCategory;
  String? _selectedStatus;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedOrderBy;
  String? _selectedOrder;
  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _canCreate = false;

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
      final canWrite = await PermissionHelper.canWrite("services");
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
      final provider = Provider.of<ServiceListingProvider>(
        context,
        listen: false,
      );
      provider.updateSearchQuery('');
      provider.updateSorting('', '');
      provider.updateStatusFilter('');
      provider.updateCategoryFilter('All Categories');
      provider.fetchServices(context: context);
    });
  }

  void _scrollListener() {
    final provider = Provider.of<ServiceListingProvider>(
      context,
      listen: false,
    );
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (!provider.isLoading &&
          provider.currentPage < provider.totalPagesCount) {
        provider.fetchServices(loadMore: true,context: context);
      }
    }
  }

  void _handleSearch(String query) {
    final provider = Provider.of<ServiceListingProvider>(
      context,
      listen: false,
    );
    provider.updateSearchQuery(query);
    provider.fetchServices(context: context);
  }

  void _handleStatusFilter(String? status) {
    setState(() {
      _selectedStatus = status;
    });

    final provider = Provider.of<ServiceListingProvider>(
      context,
      listen: false,
    );
    provider.updateStatusFilter(status ?? "All Status");
    provider.fetchServices(context: context);
  }

  void _handleCategoryFilter(String? category) {

    setState(() {
      _selectedCategory = category;
    });

    final provider = Provider.of<ServiceListingProvider>(
      context,
      listen: false,
    );
    provider.updateCategoryFilter(category ?? "All Categories");
    provider.fetchServices(context: context);
  }

  void _retryFetch() {
    final provider = Provider.of<ServiceListingProvider>(
      context,
      listen: false,
    );
    provider.fetchServices(context: context);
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
                              width: isTablet ? 10.w :18.w,
                              height: isTablet ? 10.h :18.h,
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
                          field: "Service Name",
                          value: "serviceName",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Category",
                          value: "serviceCategoryName",
                        ),
                        _buildSortOption(
                          setModalState,
                          field: "Rate",
                          value: "serviceCost",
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
      case 'serviceName':
        return _selectedOrder == 'asc'
            ? 'Service Name (A to Z)'
            : 'Service Name (Z to A)';
      case 'serviceCategoryName':
        return _selectedOrder == 'asc'
            ? 'Category (A to Z)'
            : 'Category (Z to A)';
      case 'serviceCost':
        return _selectedOrder == 'asc'
            ? 'Rate (Low to High)'
            : 'Rate (High to Low)';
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

    if (value == "serviceName" || value == "serviceCategoryName") {
      displayOrder = _selectedOrder == 'desc' ? "Z to A" : "A to Z";
    } else if (value == "serviceCost") {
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
    final provider = Provider.of<ServiceListingProvider>(
      context,
      listen: false,
    );

    if (_selectedOrderBy != null && _selectedOrder != null) {
      provider.updateSorting(_selectedOrderBy!, _selectedOrder!);
      provider.fetchServices(context: context);
    }
    else{
      provider.updateSorting('', '');
      provider.fetchServices(context: context);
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

  Map<String, List<ServiceModel>> _groupServicesByDate(
    List<ServiceModel> services,
  ) {
    final Map<String, List<ServiceModel>> grouped = {};

    for (final service in services) {
      final normalizedDate = _dateOnly(service.createdDate);
      final dateKey = _formatDate(normalizedDate);
      grouped.putIfAbsent(dateKey, () => []).add(service);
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
              style: TextStyle(  fontSize: isTablet ? 8.sp : 12.sp, color: Colors.grey[600]),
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
                style: TextStyle(color: Colors.white,  fontSize: isTablet ? 8.sp : 12.sp,),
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
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: Consumer<ServiceListingProvider>(
        builder: (context, provider, child) {
          final bool isGroupedByDate =
              _selectedOrderBy == 'createdDate' || _selectedOrderBy == null;
          final services = provider.services;
          // final groupedServices = isGroupedByDate
          //     ? _groupServicesByDate(services)
          //     : {"All": services};
          final Map<String, List<dynamic>> groupedByDate = {};

          for (final service in provider.services) {
            final dateKey = _formatDate(service.createdDate!);
            if (!groupedByDate.containsKey(dateKey)) {
              groupedByDate[dateKey] = [];
            }
            groupedByDate[dateKey]!.add(service);
          }

          final groupedServices = groupedByDate.entries.toList();
      
          return ResponsiveBuilder(
            builder: (context, _) {
              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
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
                              NavigationHelper.navigateToMasterControl(context);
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
                                      textAlignVertical: TextAlignVertical.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Search Service",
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
                                                  _handleSearch('');
                                                },
                                              )
                                            : null,
                                      ),
                                      onChanged: _handleSearch,
                                    ),
                                  )
                                : Text(
                                    "Service Management",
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
                                  "Manage services, upsells, and other chargeable items.",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF303030),
                                    fontWeight: FontWeight.w800,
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
                              Consumer<ServiceListingProvider>(
                                builder: (context, provider, child) {
      
                                  return Listener(
                                    onPointerDown: (_){
                                      FocusScopeNode currentFocus = FocusScope.of(context);
                                      if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
                                        currentFocus.focusedChild?.unfocus();
                                      }
                                    },
      
                                    child: FilterDropdownsService(
                                      hint: "By Category",
                                      selectedValue: _selectedCategory,
                                      onChanged: _handleCategoryFilter,
                                      width: isTablet ? 100.w : 130.w,
                                      options: provider.availableCategories,
                                    ),
                                  );
                                },
                              ),
                              SizedBox(width: 8.w),
                              Consumer<ServiceListingProvider>(
                                builder: (context, provider, child) {
                                  return Listener(
                                    onPointerDown: (_){
                                      FocusScopeNode currentFocus = FocusScope.of(context);
                                      if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
                                        currentFocus.focusedChild?.unfocus();
                                      }
                                    },
                                    child: FilterDropdownsService(
                                      hint: "By Status",
                                      selectedValue: _selectedStatus,
                                      onChanged: _handleStatusFilter,
                                      width: 100.w,
                                      options: provider.availableStatuses,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: provider.isLoading && services.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : provider.errorMessage != null && services.isEmpty
                          ? _buildErrorWidget(provider.errorMessage!)
                          : services.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  top: isTablet ? 0.h : 100.h,
                                ),
                                child: Image.asset(
                                  'assets/images/empty_servicescreen.png',
                                  width: 250.w,
                                  fit: BoxFit.contain,
                                ),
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
                                      ? groupedServices.length
                                      : services.length,
                                  itemBuilder: (context, index) {
                                    if (isGroupedByDate) {
                                      final entry = groupedServices[index];
                                      final date = entry.key;
                                      final serviceCard = entry.value;
      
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
                                                  width: isTablet ? 12.w :16.w,
                                                  height: isTablet ? 12.h :16.h,
                                                ),
                                                SizedBox(width: 6.w),
                                                Text(
                                                  date,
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
                                                Column(
                                                  children: serviceCard.map<Widget>((service) {
                                                    return Padding(
                                                      padding: EdgeInsets.only(
                                                          bottom: serviceCard.indexOf(service) ==
                                                              serviceCard.length - 1 ? 6.h : 8.h),
                                                      child: ServiceCard(service: service,canEditAndDelete: _canCreate,),
                                                    );
                                                  }).toList(),
                                                )

                                        ],
                                      );
                                    } else {
                                      final service = services[index];
                                      final currentDate = _formatDate(
                                        service.createdDate,
                                      );
                                      final showDate =
                                          index == 0 ||
                                          currentDate !=
                                              _formatDate(
                                                services[index - 1].createdDate,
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
                                                  color: const Color(0xFF444444),
                                                ),
                                              ),
                                            ),
                                          ServiceCard(service: service,canEditAndDelete: _canCreate,),
                                        ],
                                      );
                                    }
                                  },
                                ),
                                if (provider.isLoading && services.isNotEmpty)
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
                floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
                floatingActionButton: _canCreate
                    ? GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NewServiceScreen()),
                    );
                  },
                  child: Container(
                    width: isTablet ? 100.w : 130.w,
                    height: isTablet ? 25.h : 35.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF567A3F),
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
                          width: isTablet ? 8.w :20.w,
                          height:isTablet ? 10.h : 20.h,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          "Add Service",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ) : null ,
              );
            },
          );
        },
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
