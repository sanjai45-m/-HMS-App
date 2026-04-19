import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:provider/provider.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../../widgets/add_no/add_on_card.dart';
import '../../widgets/navigation_helper/navigation_helper.dart';
import 'new_addon_screen.dart';
import '../../providers/addon/addon_with_pagination_provider.dart';

class AddOnManagementScreen extends StatefulWidget {
  const AddOnManagementScreen({super.key});

  @override
  State<AddOnManagementScreen> createState() => _AddOnManagementScreenState();
}

class _AddOnManagementScreenState extends State<AddOnManagementScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  bool _canCreate = false;
  bool _isInitialLoading = true;
  final ScrollController _scrollController = ScrollController();


  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _setupScrollListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AddonWithPaginationProvider>();
      provider.resetFilters();
      provider.setSearchTerm('');
      provider.setSorting('createdDate', 'desc');
      _loadInitialData();
      _loadPermissions();

    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("addons");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }


  void _loadInitialData() async {
    final provider = context.read<AddonWithPaginationProvider>();
    await provider.fetchAddOns(context: context);
    if (mounted) {
      setState(() {
        _isInitialLoading = false;
      });
    }
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_searchController.text.isNotEmpty) {
        _debounceSearch();
      } else {
        _debounceTimer?.cancel();
        _resetSearch();
      }
    });
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreData();
      }
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 450), () {
      _applySearch();
    });
  }

  void _resetSearch() {
    final provider = context.read<AddonWithPaginationProvider>();
    provider.setSearchTerm('');
    provider.fetchAddOns(context: context);
  }

  void _applySearch() {
    final provider = context.read<AddonWithPaginationProvider>();
    provider.setSearchTerm(_searchController.text);
    provider.fetchAddOns(context: context);
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchFocusNode.unfocus();
        _resetSearch();
      } else {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _loadMoreData() async {
    final provider = context.read<AddonWithPaginationProvider>();
    if (!provider.isLoading && provider.page < provider.totalPages) {
      await provider.loadMoreAddOns();
    }
  }

  void _applyStatusFilter(String? status) {
    final provider = context.read<AddonWithPaginationProvider>();
    provider.setStatusFilter(status ?? "All Status");
    provider.fetchAddOns(context: context);
  }

  void _applySorting(String orderBy, String order) {
    print('selectedOrderBy: $orderBy, selectedOrder: $order');
    final provider = context.read<AddonWithPaginationProvider>();
    provider.setSorting(orderBy, order);
    provider.fetchAddOns(context: context);
  }

  void _clearAllFilters() {
    final provider = context.read<AddonWithPaginationProvider>();
    provider.resetFilters();
    _searchController.clear();
    provider.fetchAddOns(context: context);
  }

  Widget _buildShimmerLoading(bool isTablet) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: 382.w,
              height: 82.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 25,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.all(10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        height: 12.h,
                        width: 140.w,
                        color: Colors.grey.shade300,
                      ),
                      Container(
                        height: 18.h,
                        width: 60.w,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  // price placeholder
                  Container(
                    height: 10.h,
                    width: 80.w,
                    color: Colors.grey.shade300,
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    height: 10.h,
                    width: double.infinity,
                    color: Colors.grey.shade300,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSortBottomSheet() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final provider = context.read<AddonWithPaginationProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (_) {
        String? selectedOrderBy = provider.selectedOrderBy;
        String? selectedOrder = provider.selectedOrder;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                // CLOSE BUTTON
                Positioned(
                  top: -55.h,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: isTablet ? 40.w : 45.w,
                      height: isTablet ? 40.h : 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: isTablet ? 13.sp : 16.sp,
                        ),
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // WHITE TOP CONTAINER
                      Container(
                        width: 402.w,
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 18.w,
                          vertical: isTablet ? 10.h : 15.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(13.r),
                          ),
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // HEADER
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/sort.png',
                                        width: isTablet ? 15.w : 18.w,
                                        height: isTablet ? 15.h : 18.h,
                                      ),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Sort By",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                    child: Icon(
                                      Icons.close,
                                      size: isTablet ? 15.w : 20.w,
                                    ),
                                    onTap: () => Navigator.pop(context),
                                  ),
                                ],
                              ),

                              SizedBox(height: isTablet ? 15.h : 26.h),
                              _sortOption(
                                title: "Add-On Name",
                                field: "addOnName",
                                ascText: "Z to A",
                                descText: "A to Z",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                onChange: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),

                              SizedBox(height: isTablet ? 8.h : 12.h),

                              _sortOption(
                                title: "Price",
                                field: "price",
                                ascText: "High to Low",
                                descText: "Low to High",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                onChange: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),

                              SizedBox(height: isTablet ? 8.h : 12.h),

                              _sortOption(
                                title: "Created Date",
                                field: "updatedDate",
                                ascText: "New to Old",
                                descText: "Old to New",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                onChange: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),

                              SizedBox(height: isTablet ? 12.h : 20.h),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 402.w,
                        padding: isTablet 
                            ? EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 10.h)
                            : EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 12.h),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 6,
                              offset: Offset(0, -3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // SELECTED SORT SHOW
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Selected Sorting",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF90929E),
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Row(
                                  children: [
                                    Text(
                                     _getSortFieldDisplayName(selectedOrderBy!),
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    if (selectedOrderBy != null)
                                      Text(
                                       _getSortOrderDisplayText(selectedOrderBy!, selectedOrder!),
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.black54,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),

                            GestureDetector(
                              onTap: () {
                                _applySorting(
                                  selectedOrderBy!,
                                  selectedOrder!,
                                );
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 29.h : 34.h,
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Apply",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _sortOption({
    required String title,
    required String field,
    required String ascText,
    required String descText,
    required String? selectedOrderBy,
    required String? selectedOrder,
    required void Function(String field, String order) onChange,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final isSelected = selectedOrderBy == field;
    final nextOrder = isSelected
        ? (selectedOrder == 'asc' ? 'desc' : 'asc')
        : 'asc';

    return GestureDetector(
      onTap: () => onChange(field, nextOrder),
      child: Container(
        width: 370.w,
        height: isTablet ? 25.h : 35.h,
        padding: EdgeInsets.only(left: 10.w, right: 8.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF121319),
                fontWeight: FontWeight.w400,
              ),
            ),
            Row(
              children: [
                Text(
                  isSelected ? (nextOrder == 'desc' ? descText : ascText) : "",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF90929E),
                  ),
                ),
                SizedBox(width: 4.w),
                if (isSelected)
                  Icon(
                    nextOrder == 'desc'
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
    );
  }
  String _getSortFieldDisplayName(String field) {
    switch (field) {
      case 'addOnName':
        return "Add-On Name";
      case 'price':
        return "Price";
      case 'updatedDate':
        return "Created Date";
      default:
        return "None";
    }
  }

  String _getSortOrderDisplayText(String field, String order) {
    if (field == 'addOnName') {
      return order == 'asc' ? "A–Z" : "Z–A";
    } else if (field == 'price') {
      return order == 'asc' ? "Low–High" : "High–Low";
    } else if (field == 'updatedDate') {
      return order == 'asc' ? "Old–New" : "New–Old";
    }
    return "";
  }

  Widget _emptyStateWidget(String message) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Expanded(
      child: IgnorePointer(
        ignoring: true,
        child: Padding(
          padding: EdgeInsets.only(top: 60.h, bottom: 180.h),
          child: Align(
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/empty_addon.png',
                  height: 100.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 5.h),
                SizedBox(
                  width: 320.w,
                  child: Column(
                    children: [
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                          height: 1.5,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        'Manage additional services or items that enhance the room experience',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                          height: 1.4,
                          color: const Color(0xff606A77),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String errorMessage) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isTablet ? 45.w : 50.w,
              color: Colors.red,
            ),
            SizedBox(height: 16.h),
            Text(
              errorMessage,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {
                context.read<AddonWithPaginationProvider>().clearData();
                _loadInitialData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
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

  Map<String, List<AddOnModel>> _groupAddOnsByDate(List<AddOnModel> addOns) {
    final Map<String, List<AddOnModel>> grouped = {};

    for (final addOn in addOns) {
      final date = _formatDate((addOn.updatedDate?.isNotEmpty ?? false) ? addOn.updatedDate! : (addOn.createdDate ?? ''));
      grouped.putIfAbsent(date, () => []).add(addOn);
    }

    final sortedEntries = grouped.entries.toList()
      ;

    return Map.fromEntries(sortedEntries);
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return "Unknown Date";
    }
  }

  String _getMonthName(int month) {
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

  DateTime _parseDate(String date) {
    final parts = date.split(" ");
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
    final day = int.parse(parts[0]);
    final month = months.indexOf(parts[1]) + 1;
    final year = int.parse(parts[2]);
    return DateTime(year, month, day);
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
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
      
          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            resizeToAvoidBottomInset: false,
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: _isSearching
                            ? Container(
                                key: const ValueKey('search'),
                                height: isTablet ? 26.h : 28.h,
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
                                child: TextField(
                                  controller: _searchController,
                                  focusNode: _searchFocusNode,
                                  autofocus: true,
                                  cursorColor: Colors.white,
                                  textAlign: TextAlign.start,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "Search Add-On",
                                    hintStyle: TextStyle(
                                      color: Colors.white70,
                                      fontSize: isTablet ? 7.sp : 11.sp,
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
                                              _resetSearch();
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.only(bottom: 2.h),
                                              child: Icon(
                                                Icons.close,
                                                color: Colors.white,
                                                size: isTablet ? 10 : 18,
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              )
                            : Text(
                                "Add-On Management",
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
                      onTap: _toggleSearch,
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
            body: Consumer<AddonWithPaginationProvider>(
              builder: (context, provider, child) {
                final groupedAddOns = _groupAddOnsByDate(provider.addOns);
                final isLoading = provider.isLoading;
                final errorMessage = provider.errorMessage;
                final hasMore = provider.page < provider.totalPages;
                final activeFilters =
                    provider.searchTerm.isNotEmpty ||
                        provider.selectedStatusFilter != "All Status" ||
                        provider.selectedOrderBy != 'addOnName' ||
                        provider.selectedOrder != 'asc';
      
                return GestureDetector(
                  onTap: () {
                    if (_isSearching) {
                      _toggleSearch();
                      FocusScope.of(context).unfocus();
                    }
                  },
                  behavior: HitTestBehavior.translucent,
                  child: Stack(
                    children: [
                      RefreshIndicator(
                        onRefresh: () async {
                          await provider.refreshAddOns();
                        },
                        child: Column(
                          children: [
                            Container(
                              color: Colors.white,
                              padding: EdgeInsets.fromLTRB(
                                15.w,
                                12.h,
                                15.w,
                                10.h,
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
                                          provider.addOns.isEmpty
                                              ? "Manage all extra services, items, and upgrades from a single dashboard."
                                              : "Grouping similar services for easy navigation and customer access..",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp :12.sp,
                                            color: const Color(0xFF080808),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
      
                                      SizedBox(width: 8.w),
      
                                      GestureDetector(
                                        onTap: _showSortBottomSheet,
                                        child: Container(
                                          height: isTablet ? 20.h : 30.h,
                                          width: isTablet ? 20.w : 30.w,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFEDEDED),
                                            ),
                                          ),
                                          padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                                          child: Image.asset(
                                            'assets/images/sort.png',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      SizedBox(
                                        height: isTablet ? 25.h : 30.h,
                                        width: isTablet ? 93.w : 98.w,
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton2<String>(
                                            isExpanded: true,
                                            value: provider.selectedStatusFilter,
                                            hint: Text(
                                              "By Status",
                                              style: TextStyle(
                                                fontSize:isTablet ? 8.sp : 12.sp,
                                                color: const Color(0xFF121319),
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            selectedItemBuilder: (context) {
                                              return [
                                                "All Status",
                                                "Active",
                                                "Inactive",
                                              ].map((item) {
                                                return Align(
                                                  alignment: Alignment.centerLeft,
                                                  child: Text(
                                                    item,
                                                    overflow:
                                                    TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: isTablet ? 8.sp :11.sp,
                                                      fontWeight: FontWeight.w400,
                                                      color: const Color(
                                                        0xFF121319,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }).toList();
                                            },
                                            items: [
                                              DropdownMenuItem(
                                                value: "All Status",
                                                child: Text(
                                                  "All Status",
                                                  style: TextStyle(
                                                    fontSize: isTablet ? 8.sp : 11.sp,
                                                    color: Color(0xFF121319),
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ),
                                              DropdownMenuItem(
                                                value: "Active",
                                                child: Text(
                                                  "Active",
                                                  style: TextStyle(
                                                    fontSize: isTablet ? 8.sp : 11.sp,
                                                    color: Color(0xFF121319),
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ),
                                              DropdownMenuItem(
                                                value: "Inactive",
                                                child: Text(
                                                  "Inactive",
                                                  style: TextStyle(
                                                    fontSize: isTablet ? 8.sp : 11.sp,
                                                    color: Color(0xFF121319),
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            onChanged: (value) {
                                              print(
                                                'Status filter changed to: $value',
                                              );
                                              _applyStatusFilter(value);
                                            },
                                            buttonStyleData: ButtonStyleData(
                                              height: 36.h,
                                              width: 130.w,
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10.w,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF9F9F9),
                                                borderRadius:
                                                BorderRadius.circular(8.r),
                                                border: Border.all(
                                                  color: const Color(0xFFE3E3E3),
                                                  width: 1,
                                                ),
                                              ),
                                            ),
                                            iconStyleData: IconStyleData(
                                              icon: Icon(
                                                Icons.keyboard_arrow_down_rounded,
                                                color: const Color(0xFF707070),
                                                size: isTablet ? 10.sp :18.sp,
                                              ),
                                            ),
                                            dropdownStyleData: DropdownStyleData(
                                              maxHeight: 150.h,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                BorderRadius.circular(8.r),
                                                color: Colors.white,
                                                border: Border.all(
                                                  color: const Color(0xFFE3E3E3),
                                                  width: 1,
                                                ),
                                              ),
                                            ),
                                            menuItemStyleData: MenuItemStyleData(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10.w,
                                              ),
                                              height: 36.h,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
      
                            // List
                            Expanded(
                              child: _isInitialLoading
                                  ? _buildShimmerLoading(isTablet)
                                  : errorMessage != null
                                  ? _buildErrorWidget(errorMessage)
                                  : provider.addOns.isEmpty
                                  ? _emptyStateWidget(
                                "No Add-Ons Have Been Created",
                              )
                                  : ListView.builder(
                                controller: _scrollController,
                                padding: EdgeInsets.fromLTRB(
                                  15.w,
                                  10.h,
                                  15.w,
                                  90.h,
                                ),
                                itemCount:
                                groupedAddOns.entries.length +
                                    (hasMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (hasMore &&
                                      index ==
                                          groupedAddOns.entries.length) {
                                    return _buildLoadMoreIndicator();
                                  }
      
                                  final entry = groupedAddOns.entries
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
                                              width: isTablet ? 10.w : 16.w,
                                              height: isTablet
                                                  ? 13.h
                                                  : 16.h,
                                            ),
                                            SizedBox(width: 6.w),
                                            Text(
                                              entry.key,
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 7.sp
                                                    : 13.sp,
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
                                            (addOn) => AddOnCard(addOn: addOn,canEditAndDelete: _canCreate,),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
      
                      // Loading overlay for subsequent loads
                      if (isLoading && !_isInitialLoading)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black.withOpacity(0.1),
                            child: Center(
                              child: Container(
                                width: isTablet ? 45.w : 50.w,
                                height: isTablet ? 45.h : 50.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: const CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFF75985E),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
      
                      if(_canCreate)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: SafeArea(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 20.h),
                            child: Center(
                              child: Container(
                                height: isTablet ? 28.h : 33.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(5.r),
                                  boxShadow: [
                                    const BoxShadow(
                                      color: Color(0x3375985E),
                                      blurRadius: 30,
                                      offset: Offset(0, 10),
                                      spreadRadius: 0,
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const NewAddOnScreen(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8.h,
                                      horizontal: 10.w,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 8.r,
                                        backgroundColor: Colors.white,
                                        child: Icon(
                                          Icons.add,
                                          color: const Color(0xFF75985E),
                                          size: isTablet ? 9.sp : 11.sp,
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(
                                        "Add Add-Ons",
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
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _getRoomTypesText(List<MappedAddon> mappedAddons) {
    if (mappedAddons.isEmpty) return 'No room types';

    final allNames = mappedAddons.expand((addon) => addon.names).toList();
    if (allNames.isEmpty) return 'No room types';

    if (allNames.length <= 2) {
      return allNames.join(', ');
    }

    return '${allNames.take(2).join(', ')} +${allNames.length - 2} more';
  }
}

class _SortTitle extends StatelessWidget {
  final String title;
  const _SortTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12.sp,
        color: const Color(0xFF121319),
        fontWeight: FontWeight.w400,
      ),
    );
  }
}
