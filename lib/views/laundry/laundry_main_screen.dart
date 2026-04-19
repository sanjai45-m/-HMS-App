import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/laundary_product/laundary_product_model.dart';
import '../../providers/laundary_product/get_laundry_product_provider.dart';
import '../vendor/lib/theme/apptheme.dart';
import 'add_laundry_screen.dart';
import 'laundry_details_page.dart';

class LaundryMainScreen extends StatefulWidget {
  const LaundryMainScreen({super.key});

  @override
  State<LaundryMainScreen> createState() => _LaundryMainScreenState();
}

class _LaundryMainScreenState extends State<LaundryMainScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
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
      final provider = context.read<GetLaundryProductProvider>();

      _selectedOrderBy = provider.orderBy ?? "createdDate";
      _selectedOrder = provider.order ?? "desc";
      provider.clearFilters();

      provider.fetchLaundryProducts(
        page: 1,
        orderBy: _selectedOrderBy,
        order: _selectedOrder,
      );
    });
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("laundryproduct");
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

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(const Duration(milliseconds: 500), () {
          if (_searchController.text.isNotEmpty) {
            context.read<GetLaundryProductProvider>().fetchLaundryProducts(
              searchTerm: _searchController.text,
            );
          } else {
            context.read<GetLaundryProductProvider>().fetchLaundryProducts(
              page: 1,
            );
          }
        });
      }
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

        context.read<GetLaundryProductProvider>().fetchLaundryProducts(page: 1);
        // context.read<GetLaundryProductProvider>().clearFilters();
      }
    });
  }

  void _handleStatusFilterChange(String? value) {
    setState(() {
      _selectedStatusFilter = value;
    });

    final provider = context.read<GetLaundryProductProvider>();

    if (value == "By Status") {
      provider.clearFilters();
      return;
    }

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

    provider.filterByStatus(statusFilterValue);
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
            onTap: () => NavigationHelper.navigateToMasterControl(context),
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
            onTap: () => NavigationHelper.navigateToMasterControl(context),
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
                  fontSize: isTablet ? 8.sp : 14.sp,
                ),
                cursorColor: Colors.white,
                onChanged: (value) {
                  setState(() {
                    if (value.isNotEmpty) {
                      context
                          .read<GetLaundryProductProvider>()
                          .fetchLaundryProducts(
                            searchTerm: value,
                            order: null,
                            orderBy: null,
                          );
                    } else {
                      context.read<GetLaundryProductProvider>().clearFilters();
                      _selectedStatusFilter = "By Status";
                    }
                  });
                },
                decoration: InputDecoration(
                  fillColor: Colors.white.withOpacity(0.2),
                  filled: true,
                  hintText: "Search Laundry Product...",
                  hintStyle: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 8.sp : 14.sp,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 10.h,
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

  Map<String, List<LaundryProduct>> _groupProductsByDate(
    List<LaundryProduct> products,
  ) {
    final Map<String, List<LaundryProduct>> grouped = {};

    for (final product in products) {
      final dateKey = product.formattedCreatedDate;
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(product);
    }

    return grouped;
  }

  void _showSortBottomSheet(BuildContext buildContext) {
    final provider = context.read<GetLaundryProductProvider>();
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
                          field: "name",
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

                                    provider.fetchLaundryProducts(
                                      page: 1,
                                      limit: 10,
                                      orderBy: modalOrderBy,
                                      order: modalOrder,
                                      getAll: false,
                                    );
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
          await NavigationHelper.navigateToMasterControl(context);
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

        body: Consumer<GetLaundryProductProvider>(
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
                              "Create a new laundry item and set individual service rates such as wash, iron, and dry clean.",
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
                                  height: isTablet ? 10.h : 13.h,
                                  width: isTablet ? 10.h : 13.w,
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
                                        provider.fetchLaundryProducts(),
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
                              itemCount: dateKeys.length,
                              itemBuilder: (context, index) {
                                final dateKey = dateKeys[index];
                                final products = groupedProducts[dateKey]!;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildDateHeader(dateKey, isTablet),
                                    ...products
                                        .map(
                                          (product) => _buildLaundryItem(
                                            context,
                                            product,
                                            isTablet,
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
                // if (_canCreate)
                //   Container(
                //     width: double.infinity,
                //     padding: isTablet
                //         ? EdgeInsets.only(top: 5.h, bottom: 15.h)
                //         : EdgeInsets.only(top: 10.h, bottom: 20.h),
                //     alignment: Alignment.center,
                //     child: SizedBox(
                //       width: isTablet ? 0.3.sw : 0.5.sw,
                //       child: ElevatedButton.icon(
                //         icon: Image.asset(
                //           "assets/images/add.png",
                //           color: Colors.white,
                //           height: isTablet ? 10.r : 16.r,
                //         ),
                //         onPressed: () => pushFast(
                //           context,
                //           AddLaundryProductScreen(),
                //           ms: 100,
                //         ),
                //         style: ElevatedButton.styleFrom(
                //           backgroundColor: const Color(0xFF7EA56C),
                //           padding: EdgeInsets.symmetric(
                //             vertical: isTablet ? 10.h : 10.h,
                //           ),
                //           shape: RoundedRectangleBorder(
                //             borderRadius: BorderRadius.circular(8.r),
                //           ),
                //           elevation: 4.r,
                //         ),
                //         label: Text(
                //           "Add Laundry Product",
                //           style: TextStyle(
                //             fontSize: isTablet ? 8.sp : 12.sp,
                //             color: Colors.white,
                //           ),
                //         ),
                //       ),
                //     ),
                //   ),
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
                    onPressed: () {
                      pushFast(context, AddLaundryProductScreen(), ms: 100);
                    },
                    backgroundColor: Apptheme.appbarbackgroundcolor,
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
      margin: EdgeInsets.only(top: 16.h, bottom: 8.h),
      child: Row(
        children: [
          isTablet
              ? Image.asset(
                  "assets/images/date.png",
                  height: 10.h,
                  width: 10.w,
                  color: const Color(0xFF6B6E7B),
                )
              : Icon(Icons.calendar_today, size: 12.r, color: Colors.grey),
          SizedBox(width: isTablet ? 5.w : 8.w),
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
    LaundryProduct product,
    bool isTablet,
  ) {
    return GestureDetector(
      onTap: () => pushFast(
        context,
        LaundryDetailPage(
          laundryProduct: product,
          canEditAndDelete: _canCreate,
        ),
        ms: 100,
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(isTablet ? 8.w : 10.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isTablet ? 5.r : 8.r),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: product.imageUrl != null
                  ? Image.network(
                      "${BaseUrl.imageUrl}${product.imageUrl}",
                      height: isTablet ? 40.h : 35.h,
                      width: isTablet ? 40.w : 40.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          "assets/images/empty_laundary.png",
                          height: isTablet ? 40.h : 35.h,
                          width: isTablet ? 40.w : 40.w,
                          fit: BoxFit.cover,
                        );
                      },
                    )
                  : Image.asset(
                      "assets/images/empty_laundary.png",
                      height: isTablet ? 40.h : 35.h,
                      width: isTablet ? 40.w : 40.w,
                      fit: BoxFit.cover,
                    ),
            ),
            SizedBox(width: 12.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product.name,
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
                  SizedBox(height: 6.h),

                  Wrap(
                    spacing: 8.w,
                    runSpacing: 4.h,
                    children: [
                      ...product.serviceNames
                          .take(2)
                          .map(
                            (s) => Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFFBBBDC4),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              child: Text(
                                s,
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 10.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      if (product.serviceNames.length > 2)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 1.w,
                            vertical: 3.h,
                          ),
                          child: Text(
                            "+ ${product.serviceNames.length - 2} More",
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: isTablet ? 7.sp : 10.sp,
                            ),
                          ),
                        ),
                    ],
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
