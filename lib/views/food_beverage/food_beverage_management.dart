import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/food/food_item_model.dart';
import 'package:hms_backoffice/models/food_beverage/Get_food_beverage_mode/get_food_item_model.dart';
import 'package:hms_backoffice/models/food_beverage/Get_food_beverage_mode/get_food_item_response_model.dart'
    as api_models;
import 'package:hms_backoffice/models/food_beverage/food_beverage_model.dart';
import 'package:hms_backoffice/providers/food_beverage/get_food_item_provider.dart';
import 'package:hms_backoffice/views/food_beverage/restaurant_api_service.dart';
import 'package:hms_backoffice/widgets/food_beverage/empty_state.dart';
import 'package:hms_backoffice/widgets/food_beverage/food_beverage_card.dart'
    show FoodBeverageCard;
import 'package:hms_backoffice/widgets/food_beverage/load_more_indicator.dart';
import 'package:hms_backoffice/widgets/food_beverage/shimmer_loading.dart';
import 'package:hms_backoffice/widgets/food_beverage/sortrow.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/permission_helper.dart';
import '../../widgets/navigation_helper/navigation_helper.dart';
import 'food_beverage_assign_page.dart';
import 'new_food_beverage.dart';

class _DatedFoodItem {
  final String date;
  final FoodBeverageModel item;

  _DatedFoodItem({required this.date, required this.item});
}

class FoodBeverageManagementScreen extends StatefulWidget {
  const FoodBeverageManagementScreen({super.key});

  @override
  State<FoodBeverageManagementScreen> createState() =>
      _FoodBeverageManagementScreenState();
}

class _FoodBeverageManagementScreenState
    extends State<FoodBeverageManagementScreen> {
  List<String> _restaurantlist = [];
  String? _selectedStatus = 'By Status';
  String? _selectedRestaurant;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  String? _selectedOrderBy;
  String? _selectedOrder;
  int? _selectedRestaurantId;
  bool _canCreate = false;

  bool _isAddMenuOpen = false;

  bool _isInitialLoading = true;
  bool _isLoadMore = false;
  bool _hasMore = true;

  final ScrollController _scrollController = ScrollController();

  List<FoodBeverageModel> _allItemsByDate = [];

  Map<String, List<FoodBeverageModel>> _displayItemsByDate = {};

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _setupScrollListener();
    _loadFoodItems();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 5));
      if (mounted) {
        setState(() => _isInitialLoading = false);
        _applyAllFilters();

      }
    });
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("foodbeverages");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  Future<void> _loadFoodItems() async {
    setState(() => _isInitialLoading = true);

    await _sortfooditem(restaurantId: _selectedRestaurantId);

    if (mounted) {
      await getRestaurantIdName();
      setState(() {
        _isInitialLoading = false;
        _applyAllFilters();
      });
    }
  }

  Future<void> getRestaurantIdName() async {
    try {
      final restaurantList =
          await Provider.of<GetFoodItemProvider>(context,listen: false);

      setState(() {
        _restaurantlist = restaurantList.getrestaurantname();
        print('The restaurant list is $_restaurantlist');
      });
    } catch (e) {
      print('Error: $e');
    }
  }



  List<TaxMapping> convertTax(List<TaxMapping>? list) {
    if (list == null) return [];

    return list
        .map(
          (e) => TaxMapping(
            taxId: e.taxId,
            foodBeverageRestaurantTaxMappingId:
                e.foodBeverageRestaurantTaxMappingId,
            foodBeverageId: e.foodBeverageId,
            taxName: e.taxName,
            percentage: e.percentage,
            isActive: e.isActive,
            createdDate: e.createdDate,
          ),
        )
        .toList();
  }

  FoodBeverageModel _convertApiToUiModel(api_models.FoodItem apiItem) {
    String imageUrl = '';

    if (apiItem.imageUrl != null && apiItem.imageUrl!.isNotEmpty) {
      if (apiItem.imageUrl!.startsWith('http')) {
        imageUrl = apiItem.imageUrl!;
      } else {
        imageUrl = '${BaseUrl.imageUrl}${apiItem.imageUrl}';
      }
    }

    List<FoodType> convertedFoodTypes = [];
    if (apiItem.foodTypes != null && apiItem.foodTypes!.isNotEmpty) {
      convertedFoodTypes = apiItem.foodTypes!.map((apiFoodType) {
        return FoodType(
          foodTypeId: apiFoodType.foodTypeId ?? 0,
          foodTypeName: apiFoodType.foodTypeName ?? '',
          foodBeverageTypeMappingId: apiFoodType.foodBeverageTypeMappingId ?? 0,
          description: apiFoodType.description ?? '',
        );
      }).toList();
    }
    return FoodBeverageModel(
      imageAsset: imageUrl,
      name: apiItem.foodName ?? "Unknown",
      priceAfterTax: apiItem.priceAfterTax ?? 0,

      category: apiItem.category?.foodCategoryName ?? "Uncategorized",
      price: apiItem.price?.toDouble() ?? 0.0,
      hotelName: apiItem.restaurant?.restaurantName ?? "Unknown Restaurant",
      status: apiItem.isActive == true ? "Active" : "Inactive",
      discountPercent: apiItem.discountPercentage?.toDouble() ?? 0.0,
      quantity: apiItem.quantity ?? 0,
      createddt: apiItem.createdDate ?? " ",
      description: apiItem.description ?? " ",
      lastupdt: apiItem.updatedDate ?? '',
      foodtype: convertedFoodTypes,
      foodbeverageid: apiItem.foodBeverageId ?? 0,
      taxmapping: apiItem.taxMappings
          ?.map(
            (e) => ResponseTaxMapping(
              foodBeverageRestaurantTaxMappingId:
                  e.foodBeverageRestaurantTaxMappingId ?? 0,
              foodBeverageId: e.foodBeverageId ?? 0,
              taxId: e.taxId ?? 0,
              taxName: e.taxName ?? '',
              percentage: e.percentage ?? 0,
              isActive: e.isActive ?? true,
              createdDate: e.createdDate ?? '',
            ),
          )
          .toList(),
      calories: apiItem.kcal.toString(),
      isVeg: apiItem.isVeg ?? false,
    );
  }

  // Update the _sortfooditem method

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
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
              _scrollController.position.maxScrollExtent &&
          !_isLoadMore &&
          _hasMore) {
        _loadMoreData();
      }
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 450), _applyAllFilters);
  }

  void _resetSearch() => _applyAllFilters();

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
    setState(() => _isLoadMore = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) {
      final moreItems = <FoodBeverageModel>[];
      _allItemsByDate.addAll(moreItems);
      _applyAllFilters();
      setState(() {
        _isLoadMore = false;
        _hasMore = false;
      });
    }
  }

  void _applyAllFilters() {
    // Date formatting helper
    String _formatDate(String date) {
      if (date.isEmpty) return "Unknown Date";
      try {
        final DateTime rawdate = DateTime.parse(date);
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
        return "${rawdate.day} ${months[rawdate.month - 1]} ${rawdate.year}";
      } catch (e) {
        return "Invalid Date";
      }
    }

    DateTime _parseDate(String date) {
      if (date == "Unknown Date" || date == "Invalid Date") {
        return DateTime(1970);
      }
      try {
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
      } catch (e) {
        return DateTime(1970);
      }
    }

    List<_DatedFoodItem> allItems = _allItemsByDate.map((item) {
      return _DatedFoodItem(date: _formatDate(item.createddt), item: item);
    }).toList();

    // 2. Status filter
    if (_selectedStatus != null &&
        _selectedStatus!.isNotEmpty &&
        _selectedStatus != "By Status") {
      allItems = allItems
          .where(
            (e) =>
                e.item.status.toLowerCase() == _selectedStatus!.toLowerCase(),
          )
          .toList();
    }

    if (_selectedRestaurant != null &&
        _selectedRestaurant!.isNotEmpty &&
        _selectedRestaurant != "By Restaurant") {
      allItems = allItems
          .where(
            (e) =>
                e.item.hotelName.toLowerCase() ==
                _selectedRestaurant!.toLowerCase(),
          )
          .toList();
    }

    if (_searchController.text.isNotEmpty) {
      final q = _searchController.text.toLowerCase();
      allItems = allItems
          .where(
            (e) =>
                e.item.name.toLowerCase().contains(q) ||
                e.item.hotelName.toLowerCase().contains(q),
          )
          .toList();
    }

    final Map<String, List<FoodBeverageModel>> grouped = {};
    for (final di in allItems) {
      grouped.putIfAbsent(di.date, () => []).add(di.item);
    }

    if (_selectedOrderBy == null) {
      final sortedDates = grouped.keys.toList()
        ..sort(
          (a, b) => _parseDate(b).compareTo(_parseDate(a)),
        );

      final Map<String, List<FoodBeverageModel>> sortedByDate = {};
      for (final date in sortedDates) {
        sortedByDate[date] = grouped[date]!;
      }

      setState(() => _displayItemsByDate = sortedByDate);
      return;
    }

    if (_selectedOrderBy == 'foodName' ||
        _selectedOrderBy == 'categoryName' ||
        _selectedOrderBy == 'price') {
      final Map<String, List<FoodBeverageModel>> byDateSorted = {};

      grouped.forEach((date, items) {
        var sortedItems = [...items];
        sortedItems.sort((a, b) {
          int comparison = 0;
          switch (_selectedOrderBy) {
            case 'foodName':
              comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
              break;
            case 'categoryName':
              comparison = a.category.toLowerCase().compareTo(b.category.toLowerCase());
              break;
            case 'price':
              comparison = a.price.compareTo(b.price);
              break;
          }

          return _selectedOrder == 'desc' ? -comparison : comparison;
        });

        byDateSorted[date] = sortedItems;
      });

      final sortedDates = byDateSorted.keys.toList()
        ..sort((a, b) => _parseDate(b).compareTo(_parseDate(a)));

      final Map<String, List<FoodBeverageModel>> preserve = {};
      for (final date in sortedDates) {
        preserve[date] = byDateSorted[date]!;
      }

      setState(() => _displayItemsByDate = preserve);
      return;
    }

    final sortedDates = grouped.keys.toList()
      ..sort(
        (a, b) => _parseDate(b).compareTo(_parseDate(a)),
      );
    final Map<String, List<FoodBeverageModel>> sortedGrouped = {};
    for (final date in sortedDates) {
      sortedGrouped[date] = grouped[date]!;
    }

    setState(() => _displayItemsByDate = sortedGrouped);
  }


  List<FoodBeverageModel> _getAllItemsForAssign() {
    final source = _displayItemsByDate.isNotEmpty
        ? _displayItemsByDate.values.expand((list) => list).toList()
        : _allItemsByDate;
    return source;
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String? selectedOrderBy = _selectedOrderBy;
        String? selectedOrder = _selectedOrder;
        bool isTablet = ScreenUtil().screenWidth > 600;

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
                      // TOP WHITE AREA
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
                              // Header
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
                              sortRow(
                                title: "Food Name",
                                field: "foodName",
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
                              SizedBox(height: isTablet ? 10.h : 12.h),
                              sortRow(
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
                              SizedBox(height: isTablet ? 10.h : 12.h),
                              sortRow(
                                title: "Price",
                                field: "price",
                                ascText: "Low to High",
                                descText: "High to Low",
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
                      // FIXED BOTTOM BAR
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
                            // Selected Sorting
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
                                      selectedOrderBy == 'foodName'
                                          ? "Food Name"
                                          : selectedOrderBy == 'categoryName'
                                          ? "Category Name"
                                          : selectedOrderBy == 'price'
                                          ? "Price"
                                          : "None",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    if (selectedOrderBy != null &&
                                        selectedOrder != null)
                                      Text(
                                        () {
                                          if (selectedOrderBy == 'foodName' ||
                                              selectedOrderBy ==
                                                  'categoryName') {
                                            return selectedOrder == 'asc'
                                                ? "A–Z"
                                                : "Z–A";
                                          } else if (selectedOrderBy ==
                                              'price') {
                                            return selectedOrder == 'asc'
                                                ? "Low–High"
                                                : "High–Low";
                                          }
                                          return "";
                                        }(),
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
                                setState(() {
                                  _selectedOrderBy = selectedOrderBy;
                                  _selectedOrder = selectedOrder;
                                  print('${_selectedOrder} ${_selectedOrderBy}');
                                });
                                _applyAllFilters();
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 24.h : 34.h,
                                width: isTablet ? 55.w : 70.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Apply",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 7.sp : 13.sp,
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
  @override
  Widget build(BuildContext context) {
    print('_restaurantlist is $_restaurantlist');
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: Consumer<GetFoodItemProvider>(
        builder: (context, getFoodProvider, child) => ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final bool isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            final TextStyle ddHint = TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF121319),
              fontWeight: FontWeight.w400,
            );
            final TextStyle ddItem = TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF121319),
              fontWeight: FontWeight.w400,
            );

            return Scaffold(
              backgroundColor: const Color(0xFFF4F5F4),
              resizeToAvoidBottomInset: false,
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(120.h),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: 45.h,
                    left: 12.w,
                    right: 12.w,
                    bottom: 5.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap:()=> NavigationHelper.navigateToMasterControl(context),
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          width: isTablet ? 20.w : 27.w,
                          height: isTablet ? 20.h : 27.h,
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
                                  height: isTablet ? 26.h : 30.h,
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
                                  alignment: Alignment.centerLeft,
                                  child: TextField(
                                    controller: _searchController,
                                    focusNode: _searchFocusNode,
                                    autofocus: true,
                                    cursorColor: Colors.white,
                                    textAlignVertical: TextAlignVertical.center,
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Search Food & Beverage",
                                      hintStyle: TextStyle(
                                        color: Colors.white70,
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                _searchController.clear();
                                                _resetSearch();
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                color: Colors.white,
                                                size: 18,
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                )
                              : Text(
                                  "Food & Beverage Management",
                                  key: const ValueKey('title'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                  ),
                                ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _toggleSearch,
                        child: Image.asset(
                          'assets/images/header_search.png',
                          width: isTablet ? 20.w : 27.w,
                          height: isTablet ? 20.h : 27.h,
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
                      onRefresh: () async {
                        setState(() {
                          _loadFoodItems();
                          _isInitialLoading = true;
                          _hasMore = true;
                        });
                        await Future.delayed(const Duration(milliseconds: 600));
                        if (mounted) {
                          setState(() {
                            _isInitialLoading = false;
                            _applyAllFilters();
                          });
                        }
                      },
                      child: Column(
                        children: [
                          // Filters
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
                                        "Add, edit, and organize your restaurant’s food and beverages for a seamless dining experience.",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: const Color(0xFF303030),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _showSortBottomSheet,
                                      child: Container(
                                        height: isTablet ? 20.h : 25.h,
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
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),

                                // Dropdowns
                                Row(
                                  children: [
                                    // By Status
                                    SizedBox(
                                      height: 25.h,
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton2<String>(
                                          isExpanded: true,
                                          value: _selectedStatus,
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
                                                      overflow:
                                                          TextOverflow.ellipsis,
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
                                            setState(() => _selectedStatus = v);
                                            _applyAllFilters();
                                          },
                                          buttonStyleData: ButtonStyleData(
                                            height: 30.h,
                                            width: 98.w,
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
                                              size: isTablet ? 15.sp : 18.sp,
                                              color: const Color(0xFF707070),
                                            ),
                                          ),
                                          dropdownStyleData: DropdownStyleData(
                                            maxHeight: 180.h,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              border: Border.all(
                                                color: const Color(0xFFE3E3E3),
                                                width: 1,
                                              ),
                                            ),
                                          ),
                                          menuItemStyleData: MenuItemStyleData(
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
                                      height: 25.h,
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton2<String>(
                                          isExpanded: true,
                                          value: _selectedRestaurant,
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
                                                _restaurantlist,
                                              );
                                            }

                                            return items
                                                .map(
                                                  (item) => Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      item,
                                                      overflow:
                                                          TextOverflow.ellipsis,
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
                                                  restaurant
                                                  ;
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
                                            print('Selected restaurant: $v');

                                            setState(() {
                                              _selectedRestaurant = v;
                                            });

                                            _applyAllFilters();
                                          },
                                          buttonStyleData: ButtonStyleData(
                                            height: 30.h,
                                            width: isTablet ? 100.w : 126.w,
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
                                              size: isTablet ? 15.sp : 18.sp,
                                              color: const Color(0xFF707070),
                                            ),
                                          ),
                                          dropdownStyleData: DropdownStyleData(
                                            maxHeight: 180.h,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              border: Border.all(
                                                color: const Color(0xFFE3E3E3),
                                                width: 1,
                                              ),
                                            ),
                                          ),
                                          menuItemStyleData: MenuItemStyleData(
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

                          // ─────── LIST / SHIMMER / EMPTY ───────
                          Expanded(
                            child: _isInitialLoading
                                ? buildShimmerLoading()
                                : _displayItemsByDate.isEmpty
                                ? emptyStateWidget(
                                    "No Food / Beverage Items Have Been Created",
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
                                        _displayItemsByDate.entries.length +
                                        (_isLoadMore ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      if (_isLoadMore &&
                                          index ==
                                              _displayItemsByDate
                                                  .entries
                                                  .length) {
                                        return buildLoadMoreIndicator();
                                      }

                                      final entry = _displayItemsByDate.entries
                                          .elementAt(index);

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Date header
                                          Padding(
                                            padding: EdgeInsets.only(
                                              bottom: 6.h,
                                              top: 10.h,
                                            ),
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                  'assets/images/calender.png',
                                                  width: isTablet ? 12.w : 16.w,
                                                  height: isTablet
                                                      ? 12.h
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
                                          // Cards
                                          ...entry.value.map(
                                            (item) =>
                                                FoodBeverageCard(item: item,canEditAndDelete: _canCreate,),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),

                    // ─────── BOTTOM ACTION BUTTON + MENU ───────
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: SafeArea(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 20.h),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_isAddMenuOpen)
                                  Container(
                                    margin: EdgeInsets.only(bottom: 10.h),
                                    width: isTablet ? 220.w : 260.w,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12.r),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x9575985E),
                                          blurRadius: 30,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            setState(
                                              () => _isAddMenuOpen = false,
                                            );
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    FoodBeverageAssignPage(
                                                      title:
                                                          'Assign F&B Quantities',
                                                      items:
                                                          _getAllItemsForAssign(),
                                                    ),
                                              ),
                                            );
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                              vertical: 5.h,
                                            ),
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                  'assets/images/quantity.png',
                                                  width: isTablet ? 10.w : 22.w,
                                                  height: isTablet
                                                      ? 10.h
                                                      : 22.h,
                                                ),
                                                SizedBox(width: 10.w),
                                                Expanded(
                                                  child: Text(
                                                    'Assign F&B Quantities',
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: const Color(
                                                        0xFF222222,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            setState(
                                              () => _isAddMenuOpen = false,
                                            );
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    FoodBeverageAssignPage(
                                                      title: 'Assign Discount',
                                                      items:
                                                          _getAllItemsForAssign(),
                                                    ),
                                              ),
                                            );
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                              vertical: 5.h,
                                            ),
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                  'assets/images/discount.png',
                                                  width: isTablet ? 10.w : 22.w,
                                                  height: isTablet
                                                      ? 10.h
                                                      : 22.h,
                                                ),
                                                SizedBox(width: 10.w),
                                                Expanded(
                                                  child: Text(
                                                    'Assign Discount',
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: const Color(
                                                        0xFF222222,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (_canCreate)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(
                                          5.r,
                                        ),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const NewFoodBeverageScreen(),
                                            ),
                                          );
                                        },
                                        child: Ink(
                                          width: isTablet ? 180.w : 200.w,
                                          height: isTablet ? 30.h : 30.h,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF75985E),
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Color(0x9575985E),
                                                blurRadius: 30,
                                                offset: Offset(0, 4),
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
                                                radius: isTablet ? 5.r : 8.r,
                                                backgroundColor: Colors.white,
                                                child: Icon(
                                                  Icons.add,
                                                  size: isTablet ? 8.sp : 12.sp,
                                                  color: const Color(
                                                    0xFF75985E,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 6.w),
                                              Text(
                                                "Add Food & Beverages",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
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
                                    SizedBox(width: 8.w),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _isAddMenuOpen = !_isAddMenuOpen;
                                        });
                                      },
                                      child: Container(
                                        width: isTablet ? 35.w : 40.w,
                                        height: isTablet ? 30.h : 30.h,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x9575985E),
                                              blurRadius: 30,
                                              offset: Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Image.asset(
                                            _isAddMenuOpen
                                                ? 'assets/images/down.png'
                                                : 'assets/images/up.png',
                                            width: isTablet ? 10.w : 12.w,
                                            height: isTablet ? 10.h : 12.h,
                                            fit: BoxFit.contain,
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
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _sortfooditem({int? restaurantId}) async {
    try {
      print('Loading food items for restaurant: $restaurantId');

      final foodfilter = Autogenerated(
        foodFillter: FoodFillter(
          orderBy: _selectedOrderBy ?? null,
          order: _selectedOrder ?? null,
          searchTerm: _searchController.text,
          restaurantId: restaurantId ?? null,
          status: _selectedStatus == 'Active'
              ? true
              : (_selectedStatus == 'Inactive' ? false : null),
          getAll: true,
        ),
        paginationRequest: PaginationRequest(limit: 50, page: 1),
      );
print('THe food filter is ${foodfilter.toJson()}');
      final getFoodProvider = Provider.of<GetFoodItemProvider>(
        context,
        listen: false,
      );

      final success = await getFoodProvider.GetFoodItem(foodfilter);

      if (success && getFoodProvider.foodItems != null) {
        _allItemsByDate = getFoodProvider.foodItems!
            .map((apiItem) => _convertApiToUiModel(apiItem))
            .toList();

        print('Successfully loaded ${_allItemsByDate.length} items');
      } else {
        print('Failed to load food items: ${getFoodProvider.errorMessage}');

      }
    } catch (e) {
      print('Error in _sortfooditem: $e');
    }
  }
}
