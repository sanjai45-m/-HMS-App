import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/utils/permission_helper.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/food_category/food_category_provider.dart';
import '../../widgets/food_category/food_category_card.dart';
import 'new_food_category.dart';

class FoodCategoryManagementScreen extends StatefulWidget {
  const FoodCategoryManagementScreen({super.key});

  @override
  State<FoodCategoryManagementScreen> createState() =>
      _FoodCategoryManagementScreenState();
}

class _FoodCategoryManagementScreenState
    extends State<FoodCategoryManagementScreen> {
  static const String kHotel = 'assets/images/hotel.png';

  late FoodCategoryProvider _provider;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _restaurantlist = [];
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _loadPermissions();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _provider = context.read<FoodCategoryProvider>();
      final branchProvider = context.read<SelectedBranchProvider>();
      final branchId = branchProvider.selectedBranchId;

      if (branchId == null) {
        debugPrint("Branch not selected. Cannot fetch categories.");
        return;
      }

      // Set all filters at once
      _provider.setInitialFilters(
        branchId: branchId,
        orderBy: 'createdDate',
        order: 'desc',
        restaurant: "By Restaurant",
      );

      // Single API call
      _provider
          .fetchAllFoodCategories()
          .then((success) {
            if (mounted && success) {
              getRestaurantIdName();
            }
          })
          .catchError((error) {
            debugPrint("Error fetching categories: $error");
          });
    });
  }

  Future<void> getRestaurantIdName() async {
    final restaurantList = _provider.getUniqueRestaurants();

    if (mounted) {
      setState(() {
        _restaurantlist = restaurantList;
      });
    }
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_searchController.text.isNotEmpty) {
        _debounceSearch();
      } else {
        _debounceTimer?.cancel();
        _provider.searchController.clear();
      }
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 450), () {
      _provider.searchController.text = _searchController.text;
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("foodcategory");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _provider.searchController.clear();
        _searchFocusNode.unfocus();
      } else {
        _searchFocusNode.requestFocus();
      }
    });
  }

  Widget _buildShimmerLoading(bool isTablet) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: isTablet ? 12.h : 10.h),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: isTablet ? 450.w : 382.w,
              height: isTablet ? 82.h : 76.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 25,
                    offset: const Offset(0, 4),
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
    bool isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String? selectedOrderBy = _provider.selectedOrderBy;
        String? selectedOrder = _provider.selectedOrder;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -55.h,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22.5.r),
                      onTap: () => Navigator.pop(context),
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
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(13.r),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 18.w,
                          vertical: isTablet ? 8.h : 15.h,
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/sort.png',
                                        width: isTablet ? 12.w : 18.w,
                                        height: isTablet ? 12.h : 18.h,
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
                                    borderRadius: BorderRadius.circular(6.r),
                                    onTap: () => Navigator.pop(context),
                                    child: Padding(
                                      padding: EdgeInsets.all(6.w),
                                      child: Icon(
                                        Icons.close,
                                        size: isTablet ? 14.w : 20.w,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isTablet ? 12.h : 26.h),
                              _sortRow(
                                title: "Category Name",
                                field: "categoryName",
                                ascText: "A to Z",
                                descText: "Z to A",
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
                              _sortRow(
                                title: "Created Date",
                                field: "createdDate",
                                ascText: "Old to New",
                                descText: "New to Old",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                onChange: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),
                              SizedBox(height: isTablet ? 10.h : 20.h),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          isTablet ? 12.w : 18.w,
                          isTablet ? 6.h : 10.h,
                          isTablet ? 12.w : 18.w,
                          isTablet ? 8.h : 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.zero,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              offset: Offset(0, -3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Row(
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
                                SizedBox(height: isTablet ? 1.h : 3.h),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'categoryName'
                                          ? "Category Name"
                                          : selectedOrderBy == 'createdDate'
                                          ? "Created Date"
                                          : "None",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    if (selectedOrderBy != null)
                                      Text(
                                        selectedOrder == 'asc'
                                            ? (selectedOrderBy == 'categoryName'
                                                  ? "A–Z"
                                                  : "Old–New")
                                            : (selectedOrderBy == 'categoryName'
                                                  ? "Z–A"
                                                  : "New–Old"),
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.black.withOpacity(0.6),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                _provider.setSorting(
                                  selectedOrderBy,
                                  selectedOrder,
                                );
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 24.h : 34.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 16.w : 20.w,
                                ),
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

  Widget _sortRow({
    required String title,
    required String field,
    required String ascText,
    required String descText,
    required String? selectedOrderBy,
    required String? selectedOrder,
    required void Function(String by, String ord) onChange,
  }) {
    final isSelected = selectedOrderBy == field;
    final nextOrder = isSelected
        ? (selectedOrder == 'asc' ? 'desc' : 'asc')
        : 'asc';
    final isTablet = ScreenUtil().screenWidth > 600;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: () => onChange(field, nextOrder),
        child: Ink(
          width: 370.w,
          height: isTablet ? 26.h : 35.h,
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
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF90929E),
                      height: 1.1,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  if (isSelected)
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
      child: Consumer<FoodCategoryProvider>(
        builder: (context, provider, child) {
          final foodCategoriesByDate = provider
              .getFoodCategoriesGroupedByDate();

          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final bool isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              final TextStyle ddHint = TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                color: const Color(0xFF121319),
                height: isTablet ? 18 / 11 : 20 / 13,
                fontWeight: FontWeight.w400,
              );
              final TextStyle ddItem = TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                color: const Color(0xFF121319),
                fontWeight: FontWeight.w400,
                height: isTablet ? 18 / 11 : 20 / 13,
              );

              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                resizeToAvoidBottomInset: false,
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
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
                          onTap: () =>
                              NavigationHelper.navigateToMasterControl(context),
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
                                FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                            child: _isSearching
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
                                    child: TextField(
                                      controller: _searchController,
                                      focusNode: _searchFocusNode,
                                      autofocus: true,
                                      cursorColor: Colors.white,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Search Food Category",
                                        hintStyle: TextStyle(
                                          color: Colors.white70,
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 8.h,
                                        ),
                                        suffixIcon:
                                            _searchController.text.isNotEmpty
                                            ? GestureDetector(
                                                onTap: () {
                                                  _searchController.clear();
                                                  provider.searchController
                                                      .clear();
                                                },
                                                child: Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: isTablet ? 10 : 18,
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                  )
                                : Text(
                                    "Food Category Management",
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
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                body: GestureDetector(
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
                        onRefresh: () => provider.refreshData(),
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
                                          "Manage all food categories for your menu from one place.",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: const Color(0xFF303030),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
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
                                          padding: EdgeInsets.all(
                                            isTablet ? 4.w : 6.w,
                                          ),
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
                                        height: isTablet ? 28.h : 30.h,
                                        width: isTablet ? 90.w : 98.w,
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton2<String>(
                                            isExpanded: true,
                                            value: provider.selectedStatus,
                                            hint: Text(
                                              "By Status",
                                              style: ddHint,
                                            ),
                                            selectedItemBuilder: (context) {
                                              return [
                                                    "By Status",
                                                    "Active",
                                                    "Inactive",
                                                  ]
                                                  .map(
                                                    (item) => Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: Text(
                                                        item,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: ddItem,
                                                      ),
                                                    ),
                                                  )
                                                  .toList();
                                            },
                                            items: [
                                              DropdownMenuItem(
                                                value: "By Status",
                                                child: Text(
                                                  "By Status",
                                                  style: ddItem,
                                                ),
                                              ),
                                              DropdownMenuItem(
                                                value: "Active",
                                                child: Text(
                                                  "Active",
                                                  style: ddItem,
                                                ),
                                              ),
                                              DropdownMenuItem(
                                                value: "Inactive",
                                                child: Text(
                                                  "Inactive",
                                                  style: ddItem,
                                                ),
                                              ),
                                            ],
                                            onChanged: (v) {
                                              provider.setStatusFilter(v);
                                            },
                                            buttonStyleData: ButtonStyleData(
                                              height: isTablet ? 28.h : 30.h,
                                              width: isTablet ? 90.w : 98.w,
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10.w,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF9F9F9),
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFE3E3E3,
                                                  ),
                                                  width: 1,
                                                ),
                                              ),
                                            ),
                                            iconStyleData: IconStyleData(
                                              icon: Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: isTablet ? 10.sp : 18.sp,
                                                color: const Color(0xFF707070),
                                              ),
                                            ),
                                            dropdownStyleData:
                                                DropdownStyleData(
                                                  maxHeight: 180.h,
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.r,
                                                        ),
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFFE3E3E3,
                                                      ),
                                                      width: 1,
                                                    ),
                                                  ),
                                                ),
                                            menuItemStyleData:
                                                MenuItemStyleData(
                                                  height: 36.h,
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 10.w,
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),

                                      SizedBox(width: 8.w),

                                      SizedBox(
                                        height: isTablet ? 28.h : 30.h,
                                        width: isTablet ? 110.w : 126.w,
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton2<String>(
                                            isExpanded: true,
                                            value: provider.selectedRestaurant,
                                            hint: Text(
                                              "By Restaurant",
                                              style: ddHint,
                                            ),
                                            selectedItemBuilder: (context) {
                                              List<String> items = [
                                                "By Restaurant",
                                              ];
                                              if (_restaurantlist.isNotEmpty) {
                                                items.addAll(
                                                  _restaurantlist.map(
                                                    (r) =>
                                                        r['restaurantName']
                                                            as String,
                                                  ),
                                                );
                                              }

                                              return items
                                                  .map(
                                                    (item) => Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: Text(
                                                        item,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: ddItem,
                                                      ),
                                                    ),
                                                  )
                                                  .toList();
                                            },
                                            items: [
                                              DropdownMenuItem(
                                                value: "By Restaurant",
                                                child: Text(
                                                  "By Restaurant",
                                                  style: ddItem,
                                                ),
                                              ),
                                              ..._restaurantlist.map((
                                                restaurant,
                                              ) {
                                                final restaurantName =
                                                    restaurant['restaurantName']
                                                        as String;
                                                return DropdownMenuItem(
                                                  value: restaurantName,
                                                  child: Text(
                                                    restaurantName,
                                                    style: ddItem,
                                                  ),
                                                );
                                              }),
                                            ],
                                            onChanged: (v) {
                                              int? restaurantId;
                                              if (v != null &&
                                                  v != "By Restaurant") {
                                                final restaurant =
                                                    _restaurantlist.firstWhere(
                                                      (r) =>
                                                          r['restaurantName'] ==
                                                          v,
                                                      orElse: () => {},
                                                    );
                                                restaurantId =
                                                    restaurant['restaurantId']
                                                        as int?;
                                              } else {
                                                restaurantId = null;
                                              }
                                              provider.setRestaurantFilter(
                                                v,
                                                restaurantId: restaurantId,
                                              );
                                            },
                                            buttonStyleData: ButtonStyleData(
                                              height: isTablet ? 28.h : 30.h,
                                              width: isTablet ? 110.w : 126.w,
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10.w,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF9F9F9),
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFE3E3E3,
                                                  ),
                                                  width: 1,
                                                ),
                                              ),
                                            ),
                                            iconStyleData: IconStyleData(
                                              icon: Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: isTablet ? 16.sp : 18.sp,
                                                color: const Color(0xFF707070),
                                              ),
                                            ),
                                            dropdownStyleData:
                                                DropdownStyleData(
                                                  maxHeight: 180.h,
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.r,
                                                        ),
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFFE3E3E3,
                                                      ),
                                                      width: 1,
                                                    ),
                                                  ),
                                                ),
                                            menuItemStyleData:
                                                MenuItemStyleData(
                                                  height: 36.h,
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 10.w,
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
                            Expanded(
                              child:
                                  provider.isLoading &&
                                      provider.foodCategories.isEmpty
                                  ? _buildShimmerLoading(isTablet)
                                  : foodCategoriesByDate.isEmpty
                                  ? _emptyStateWidget(
                                      "No Food Categories Have Been Created",
                                      isTablet,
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
                                          foodCategoriesByDate.entries.length,
                                      itemBuilder: (context, index) {
                                        final entry = foodCategoriesByDate
                                            .entries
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
                                                    width: isTablet
                                                        ? 14.w
                                                        : 15.w,
                                                    height: isTablet
                                                        ? 14.h
                                                        : 15.h,
                                                  ),
                                                  SizedBox(width: 6.w),
                                                  Text(
                                                    entry.key,
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF444444,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ...entry.value.map(
                                              (foodCategory) =>
                                                  FoodCategoryCard(
                                                    foodCategory: foodCategory,
                                                    hotelAsset: kHotel,
                                                    canEditAndDelete:
                                                        _canCreate,
                                                  ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                      if (_canCreate)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: SafeArea(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: 20.h),
                              child: Center(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(5.r),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const NewFoodCategoryScreen(),
                                        ),
                                      );
                                    },
                                    child: Ink(
                                      width: isTablet ? 110.w : 170.w,
                                      height: isTablet ? 25.h : 30.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF75985E),
                                        borderRadius: BorderRadius.circular(
                                          5.r,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0x5975985E),
                                            blurRadius: 30,
                                            offset: const Offset(0, 4),
                                            spreadRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          CircleAvatar(
                                            radius: isTablet ? 6.r : 8.r,
                                            backgroundColor: Colors.white,
                                            child: Icon(
                                              Icons.add,
                                              size: isTablet ? 7.sp : 12.sp,
                                              color: Color(0xFF75985E),
                                            ),
                                          ),
                                          SizedBox(width: 6.w),
                                          Text(
                                            "Add Food Category",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                              height: 1.0,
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
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyStateWidget(String message, bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(top: 60.h, bottom: 180.h),
      child: Align(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/empty_foodcategory.png',
              width: isTablet ? 180.w : 200.w,
              height: isTablet ? 180.h : 200.h,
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
                    'No food categories yet. Create categories to organize your menu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 11.sp,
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

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
