import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/laundry_service/laundry_service_product/update_laundry_service_product.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/permission_helper.dart';
import '../../../models/laundry_service/laundry_service_product/list_laundry_service_product_model.dart';
import '../../../providers/laundry_service/laundry_service_product/list_laundry_service_product_provider.dart';
import '../../vendor/lib/theme/apptheme.dart';
import 'create_laundry_service_product.dart';

class ListLaundryServiceProduct extends StatefulWidget {
  const ListLaundryServiceProduct({super.key});

  @override
  State<ListLaundryServiceProduct> createState() =>
      _ListLaundryServiceProductState();
}

class _ListLaundryServiceProductState extends State<ListLaundryServiceProduct> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;
  bool _isSearching = false;
  bool _canCreate = false;
  String? _selectedStatusFilter = "By Status";

  String? _selectedOrderBy;
  String? _selectedOrder;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LaundryProductPaginationProvider>();
      provider.reset();
      provider.setFilters(getAll: false);
      provider.fetchLaundryServiceProducts();
    });
    _loadPermissions();
    _scrollController.addListener(() {
      final provider = context.read<LaundryProductPaginationProvider>();
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          provider.hasMore &&
          !provider.isLoading &&
          provider.pagination != null &&
          provider.pagination!.totalPages > 1) {
        provider.fetchLaundryServiceProducts(loadMore: true);
      }
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("laundryitems");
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

  String _getSortDisplayText(String? orderBy, String? order) {
    if (orderBy == null) return "None";

    switch (orderBy) {
      case 'name':
        return 'Laundry Product ${order == 'asc' ? 'A to Z' : 'Z to A'}';
      case 'createdDate':
        return 'Created Date ${order == 'asc' ? 'Old to New' : 'New to Old'}';
      default:
        return 'None';
    }
  }

  bool? _getCurrentStatusValue() {
    switch (_selectedStatusFilter) {
      case "Active":
        return true;
      case "Inactive":
        return false;
      default:
        return null;
    }
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (!_isSearching) return;

      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        final provider = context.read<LaundryProductPaginationProvider>();

        // IMPORTANT: Get the current status filter value
        final currentStatus = _getCurrentStatusValue();
        final searchText = _searchController.text.trim();

        print('🔍 Search with status: $currentStatus, search: $searchText');

        // Only reset and fetch if there's actual search text or if we're clearing search
        // But since we're already in search mode, we always want to apply the filter
        provider.reset();

        provider.setFilters(
          searchTerm: searchText.isEmpty ? null : searchText,
          status: currentStatus, // Always include the status
          getAll: searchText
              .isNotEmpty, // Only set getAll true when there's search text
          orderBy: _selectedOrderBy,
          order: _selectedOrder,
        );

        provider.fetchLaundryServiceProducts();
      });
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;

      if (_isSearching) {
        // Entering search mode - preserve current filters
        _searchFocusNode.requestFocus();

        // IMPORTANT: Make an initial API call with current filters
        // This ensures the status filter is applied immediately when entering search mode
        final provider = context.read<LaundryProductPaginationProvider>();
        final currentStatus = _getCurrentStatusValue();

        // Reset and fetch with current status filter (no search term yet)
        provider.reset();
        provider.setFilters(
          searchTerm: null, // No search term yet
          status: currentStatus, // Preserve the status filter
          getAll: false, // Don't set getAll true until there's search text
          orderBy: _selectedOrderBy,
          order: _selectedOrder,
        );
        provider.fetchLaundryServiceProducts();
      } else {
        // Exiting search mode - clear search but preserve status filter
        _searchFocusNode.unfocus();
        _searchController.clear();

        final provider = context.read<LaundryProductPaginationProvider>();
        final currentStatus = _getCurrentStatusValue();

        provider.reset();
        provider.setFilters(
          searchTerm: null,
          status: currentStatus, // Preserve the status filter
          orderBy: _selectedOrderBy,
          order: _selectedOrder,
          getAll: false,
        );
        provider.fetchLaundryServiceProducts();
      }
    });
  }

  void _handleStatusFilterChange(String? value) {
    setState(() {
      _selectedStatusFilter = value;
    });

    final provider = context.read<LaundryProductPaginationProvider>();

    bool? statusFilterValue;
    switch (value) {
      case "Active":
        statusFilterValue = true;
        break;
      case "Inactive":
        statusFilterValue = false;
        break;
      default:
        statusFilterValue = null;
        break;
    }

    print(
      '📊 Status filter changed to: $statusFilterValue, isSearching: $_isSearching',
    ); // Debug log

    provider.reset();
    provider.setFilters(
      status: statusFilterValue,
      // If in search mode, preserve the search term
      searchTerm: _isSearching ? _searchController.text.trim() : null,
      getAll: _isSearching ? _searchController.text.trim().isNotEmpty : false,
      orderBy: _selectedOrderBy,
      order: _selectedOrder,
    );

    provider.fetchLaundryServiceProducts();
  }

  Widget _buildDefaultAppBar() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      key: const ValueKey('defaultAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => handleBackAction(context, BackAction.goToMenu),
            child: Image.asset(
              'assets/images/green_back.png',
              width: isTablet ? 20.w : 29.w,
              height: isTablet ? 20.h : 30.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Text(
              "Laundry Product",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: Image.asset(
              'assets/images/search_image.png',
              width: isTablet ? 20.w : 29.w,
              height: isTablet ? 20.h : 30.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAppBar() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      key: const ValueKey('searchAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => handleBackAction(context, BackAction.goToMenu),
            child: Image.asset(
              'assets/images/green_back.png',
              width: isTablet ? 20.w : 29.w,
              height: isTablet ? 20.h : 30.h,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Container(
              height: isTablet ? 26.h : 30.h,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
                cursorColor: Colors.white,
                onChanged: (_) {},
                decoration: InputDecoration(
                  fillColor: Colors.white.withOpacity(0.2),
                  filled: true,
                  hintText: "Search Laundry Product...",
                  hintStyle: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 5.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 5.w),
          GestureDetector(
            onTap: _toggleSearch,
            child: Image.asset(
              'assets/images/search_image.png',
              width: isTablet ? 20.w : 29.w,
              height: isTablet ? 20.h : 30.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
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
    final isTablet = MediaQuery.of(context).size.width > 600;
    final isSelected = selectedOrderBy == field;

    final nextOrder = isSelected
        ? (selectedOrder == 'asc' ? 'desc' : 'asc')
        : 'desc';

    return GestureDetector(
      onTap: () => onChange(field, nextOrder),
      child: Container(
        width: isTablet ? 350.w : 370.w,
        height: isTablet ? 30.h : 35.h,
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
                  isSelected
                      ? (selectedOrder == 'desc' ? descText : ascText)
                      : "",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: const Color(0xFF90929E),
                  ),
                ),
                SizedBox(width: 4.w),
                if (isSelected)
                  Icon(
                    selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: isTablet ? 11.sp : 14.sp,
                    color: const Color(0xFF90929E),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<LaundryProductItem>> _groupProductsByDate(
    List<LaundryProductItem> products,
  ) {
    final Map<String, List<LaundryProductItem>> grouped = {};

    for (final product in products) {
      final dateKey = DateFormat('dd MMM yyyy').format(product.createdDate);

      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(product);
    }

    return grouped;
  }

  void _showSortBottomSheet(BuildContext buildContext) {
    final provider = context.read<LaundryProductPaginationProvider>();
    final isTablet = MediaQuery.of(context).size.width > 600;

    String initialOrderBy = provider.orderBy ?? "createdDate";
    String initialOrder = provider.order ?? "desc";

    String? modalOrderBy = initialOrderBy;
    String? modalOrder = initialOrder;

    showModalBottomSheet(
      context: buildContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              top: false,
              child: Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: -50.h,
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
                          size: isTablet ? 12.sp : 16.sp,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 15.h,
                    ),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/sort1.png',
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
                              ],
                            ),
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
                        _sortOption(
                          title: "Laundry Product",
                          field: "productName",
                          ascText: "A to Z",
                          descText: "Z to A",
                          selectedOrderBy: modalOrderBy,
                          selectedOrder: modalOrder,
                          onChange: (by, ord) {
                            setModalState(() {
                              modalOrderBy = by;
                              modalOrder = ord;
                            });
                          },
                        ),
                        SizedBox(height: 10.h),
                        _sortOption(
                          title: "Created Date",
                          field: "createdDate",
                          ascText: "Old to New",
                          descText: "New to Old",
                          selectedOrderBy: modalOrderBy,
                          selectedOrder: modalOrder,
                          onChange: (by, ord) {
                            setModalState(() {
                              modalOrderBy = by;
                              modalOrder = ord;
                            });
                          },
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
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                  ),
                                  Text(
                                    _getSortDisplayText(
                                      modalOrderBy,
                                      modalOrder,
                                    ),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedOrderBy = modalOrderBy;
                                      _selectedOrder = modalOrder;
                                    });

                                    bool? statusFilterValue;

                                    switch (_selectedStatusFilter) {
                                      case "Active":
                                        statusFilterValue = true;
                                        break;
                                      case "Inactive":
                                        statusFilterValue = false;
                                        break;
                                      default:
                                        statusFilterValue = null;
                                    }

                                    provider.reset();
                                    provider.setFilters(
                                      status: statusFilterValue,
                                      orderBy: modalOrderBy,
                                      order: modalOrder,
                                      searchTerm: _isSearching
                                          ? _searchController.text.trim()
                                          : null,
                                    );

                                    provider.fetchLaundryServiceProducts();

                                    Navigator.pop(modalContext);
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
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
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
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await handleBackAction(context, BackAction.goToMenu);
        }
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF4F5F4),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
          child: Container(
            decoration: isTablet
                ? const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  )
                : const BoxDecoration(color: Color(0xFF75985E)),
            padding: isTablet
                ? EdgeInsets.only(
                    top: 45.h,
                    left: 12.w,
                    right: 12.w,
                    bottom: 5.h,
                  )
                : EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 10.h,
                    left: 12.w,
                    right: 12.w,
                    bottom: 5.h,
                  ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _isSearching
                  ? _buildSearchAppBar()
                  : _buildDefaultAppBar(),
            ),
          ),
        ),

        body: Consumer<LaundryProductPaginationProvider>(
          builder: (context, provider, child) {
            final groupedProducts = _groupProductsByDate(
              provider.laundryProducts,
            );

            final dateKeys = groupedProducts.keys.toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(isTablet ? 10.w : 10.w),
                  decoration: BoxDecoration(color: Colors.white),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "Create a new laundry item and set individual service rates for each item.",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Colors.black,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              _showSortBottomSheet(context);
                            },
                            child: Container(
                              height: isTablet ? 25.h : 28.h,
                              width: isTablet ? 25.h : 28.h,
                              decoration: BoxDecoration(
                                color: const Color(0xffF9F9F9),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color:
                                      (_selectedOrderBy != null &&
                                              _selectedOrderBy !=
                                                  "createdDate") ||
                                          (_selectedOrder != null &&
                                              _selectedOrder != "desc")
                                      ? const Color(0xFF75985E)
                                      : const Color(0xffF4F4F6),
                                  width: 1.2,
                                ),
                              ),
                              child: Center(
                                child: Image.asset(
                                  "assets/images/sort1.png",
                                  height: isTablet ? 10.h : 17.h,
                                  width: isTablet ? 10.h : 17.w,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 5.w),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          SizedBox(
                            width: isTablet ? 110.w : 90.w,
                            child: _buildFilterDropdown(
                              items: ["By Status", "Active", "Inactive"],
                              currentValue: _selectedStatusFilter!,
                              onChanged: _handleStatusFilterChange,
                              isTablet: isTablet,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 5.h),

                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 16.w : 13.w,
                    ),
                    child: Column(
                      children: [
                        if (provider.isLoading &&
                            provider.laundryProducts.isEmpty)
                          Expanded(
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF75985E),
                              ),
                            ),
                          )
                        else if (provider.errorMessage != null &&
                            provider.laundryProducts.isEmpty)
                          Expanded(
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Error loading laundry products",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.red,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  ElevatedButton(
                                    onPressed: () =>
                                        provider.fetchLaundryServiceProducts(),
                                    child: Text("Retry"),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (provider.laundryProducts.isEmpty)
                          Expanded(
                            child: SingleChildScrollView(
                              child: _emptyStateWidget(
                                context,
                                "No laundry products yet",
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: ListView.builder(
                              controller: _scrollController,
                              itemCount: dateKeys.length,
                              itemBuilder: (context, index) {
                                final dateKey = dateKeys[index];
                                final products = groupedProducts[dateKey]!;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // _buildDateHeader(dateKey, isTablet),
                                    ...products
                                        .map(
                                          (product) => _buildLaundryItem(
                                            context,
                                            product,
                                            isTablet,
                                            canEditAndDelete: _canCreate,
                                          ),
                                        )
                                        .toList(),
                                  ],
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _canCreate
            ? Padding(
                padding: EdgeInsets.only(bottom: 20.h),
                child: SizedBox(
                  height: isTablet ? 30.h : 40.h,
                  width: isTablet ? 110.w : 171.w,
                  child: FloatingActionButton.extended(
                    onPressed: () async {
                      final result = await pushFast(
                        context,
                        AddLaundryServiceProductScreen(),
                        ms: 100,
                      );
                      if (result == true) {
                        final provider = context
                            .read<LaundryProductPaginationProvider>();
                        setState(() {
                          _selectedStatusFilter = "By Status";
                        });
                        provider.reset();
                        provider.setFilters(
                          getAll: false,
                          status: null,
                          orderBy: _selectedOrderBy,
                          order: _selectedOrder,
                        );
                        provider.fetchLaundryServiceProducts();
                      }
                    },
                    backgroundColor: Apptheme.appbarbackgroundcolor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: isTablet ? 8.r : 10.r,
                          child: Icon(
                            Icons.add,
                            size: isTablet ? 8.sp : 15.sp,
                            color: Apptheme.appbarbackgroundcolor,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Add Laundry Product",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildDateHeader(String date, bool isTablet) {
    return Container(
      margin: EdgeInsets.only(top: 5.h, bottom: 8.h),
      child: Row(
        children: [
          Image.asset(
            'assets/images/calender.png',
            height: isTablet ? 10.h : 14.h,
            width: isTablet ? 10.h : 14.h,
          ),
          SizedBox(width: isTablet ? 5.w : 5.w),
          Text(
            date,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: isTablet ? const Color(0xFF6B6E7B) : Colors.black87,
              fontWeight: isTablet ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLaundryItem(
    BuildContext context,
    LaundryProductItem product,
    bool isTablet, {
    required bool canEditAndDelete,
  }) {
    return GestureDetector(
      onTap: canEditAndDelete
          ? () async {
              final result = await pushFast(
                context,
                UpdateLaundryServiceProductScreen(product: product),
                ms: 100,
              );
              if (result == true) {
                final provider = context
                    .read<LaundryProductPaginationProvider>();
                setState(() {
                  _selectedStatusFilter = "By Status"; // ✅ reset dropdown UI
                });

                provider.reset();
                provider.setFilters(
                  getAll: false,
                  status: null, // ✅ clear status filter in provider
                  orderBy: _selectedOrderBy,
                  order: _selectedOrder,
                );
                provider.fetchLaundryServiceProducts();
              }
            }
          : null,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(isTablet ? 8.w : 10.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isTablet ? 5.r : 8.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product.productName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: product.status
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(
                            color: product.status
                                ? Color(0xFFD7F2CD)
                                : Colors.red.shade300,
                          ),
                        ),
                        child: Text(
                          product.status ? "Active" : "Inactive",
                          style: TextStyle(
                            color: product.status
                                ? Color(0xFF1FA155)
                                : Colors.red,
                            fontSize: isTablet ? 7.sp : 10.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "₹ ${product.laundryPrice.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF6B6E7B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (product.description.isNotEmpty) ...[
                    SizedBox(height: 3.h),
                    Text(
                      product.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        color: const Color(0xFF8A8D93),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildFilterDropdown({
  required List<String> items,
  required String currentValue,
  required Function(String?) onChanged,
  required bool isTablet,
}) {
  return Container(
    height: 25.h,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5.r),
      border: Border.all(color: const Color(0xFFD0D5DD)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        value: currentValue,
        isExpanded: true,
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            color: Colors.white,
            border: Border.all(color: const Color(0xFFD0D5DD)),
          ),
          elevation: 2,
          offset: const Offset(0, -2),
        ),
        buttonStyleData: ButtonStyleData(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          height: 25.h,
          width: double.infinity,
        ),
        iconStyleData: IconStyleData(
          icon: Icon(
            Icons.keyboard_arrow_down_outlined,
            size: isTablet ? 13.sp : 20.sp,
            color: const Color(0xFF667085),
          ),
        ),
        items: items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 10.sp,
                color: Colors.black,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    ),
  );
}

Widget _emptyStateWidget(BuildContext context, String message) {
  final size = MediaQuery.of(context).size;
  final isTablet = size.width > 600;

  return Padding(
    padding: EdgeInsets.only(top: 50.h, bottom: 100.h),
    child: Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/empty_laundary.png',
            width: isTablet ? 100.w : 150.w,
            height: isTablet ? 100.h : 150.h,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 15.h),
          SizedBox(
            width: isTablet ? 400.w : 320.w,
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
                SizedBox(height: 8.h),
                Text(
                  'No laundry products yet. Add items to start building your laundry services.',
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
  );
}
