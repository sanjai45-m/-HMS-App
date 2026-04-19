import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/permission_helper.dart';
import '../../models/item/item_response_model.dart';
import '../../models/item/stock_adjustment_model.dart';
import '../../providers/item/item_list_provider.dart';
import '../menu/menu_screen.dart';
import 'create_item_screen.dart';
import 'item_details.dart';

class ItemsScreen extends StatefulWidget {
  final bool fromRestaurantDashboard;

  const ItemsScreen({super.key, this.fromRestaurantDashboard = false});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  String? _selectedPricingRateType;
  final List<String> _pricingRateTypes = ["With Tax", "Without Tax"];
  DateTime? _selectedDate;
  String _stockAdjustmentType = 'add';
  final ItemListProvider _itemProvider = ItemListProvider();
  final ScrollController _scrollController = ScrollController();

  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  List<Item> _searchResults = [];
  bool _canCreate = false;

  bool get _isTablet => ScreenUtil().screenWidth > 600;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ItemListProvider>();
      provider.fetchItems(context: context);
    });
    _scrollController.addListener(_onScroll);
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("items");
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final provider = context.read<ItemListProvider>();

    // Check if user has scrolled near the bottom
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      // 50 pixels from bottom
      if (provider.hasMore && !provider.isLoadingMore && !provider.isLoading) {
        provider.loadMoreItems();
      }
    }
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults.clear();
      });
      return;
    }

    setState(() {
      _isSearching = true;
      final provider = context.read<ItemListProvider>();
      _searchResults = provider.items.where((item) {
        return item.itemName.toLowerCase().contains(query.toLowerCase()) ||
            item.description.toLowerCase().contains(query.toLowerCase()) ||
            item.hsnCode.toLowerCase().contains(query.toLowerCase()) ||
            item.measurementName.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  void _clearSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
      _searchResults.clear();
    });
  }

  List<Item> get _currentItems {
    return _isSearching
        ? _searchResults
        : context.read<ItemListProvider>().items;
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: Color(0xFFF4F5F4),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120.h),
        child: Container(
          decoration: const BoxDecoration(color: Color(0xFF75985E)),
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
                onTap: () {
                  if (widget.fromRestaurantDashboard) {
                    pushFast(
                      context,
                      MenuScreen(),
                      ms: 100,
                      useRootNavigator: true,
                    );
                  } else {

                    pushFast(
                      context,
                      MenuScreen(),
                      ms: 100,
                    );
                  }
                },
                child: widget.fromRestaurantDashboard
                    ? Container(
                        height: isTablet ? 20.h : 26.h,
                        width: isTablet ? 20.w : 26.w,
                        child: Image.asset(
                          'assets/images/menu.png',
                          fit: BoxFit.contain,
                        ),
                      )
                    : Container(
                        height: isTablet ? 20.h : 26.h,
                        width: isTablet ? 20.w : 26.w,
                        child: Image.asset(
                          'assets/images/green_back.png',
                          fit: BoxFit.contain,
                        ),
                      ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _isSearching == true
                    ? _buildSearchContainer(context)
                    : Text(
                        "Items",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: _isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              SizedBox(width: 10.w),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isSearching = !_isSearching;
                  });
                },
                child: Container(
                  height: isTablet ? 20.h : 26.h,
                  width: isTablet ? 20.w : 26.w,
                  child: Image.asset('assets/images/search_image.png'),
                ),
              ),
            ],
          ),
        ),
      ),

      body: Consumer<ItemListProvider>(
        builder: (context, provider, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.only(left: 10.w, top: 10.h, right: 10.w),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(color: Colors.white),
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "List of all your Items",
                          style: TextStyle(
                            fontSize: _isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: _showSortBottomSheet,
                          child: Image.asset(
                            "assets/images/filter_item.png",
                            height: isTablet ? 24.h : 29.h,
                            width: isTablet ? 24.w : 33.w,
                          ),
                        ),
                      ],
                    ),
                    // SizedBox(height: height * 0.01),
                    // Row(
                    //   children: [
                    //     Container(
                    //       padding: EdgeInsets.symmetric(
                    //         vertical: _isTablet
                    //             ? (height * 0.006)
                    //             : (height * 0.008),
                    //         horizontal: _isTablet
                    //             ? (width * 0.03)
                    //             : (width * 0.04),
                    //       ),
                    //       decoration: BoxDecoration(
                    //         color: Colors.grey.shade200,
                    //         borderRadius: BorderRadius.circular(20),
                    //       ),
                    //       child: Text(
                    //         "Low Stock",
                    //         style: TextStyle(
                    //           color: Colors.black87,
                    //           fontSize: _isTablet ? 7.sp : 10.sp,
                    //           fontWeight: FontWeight.w500,
                    //         ),
                    //       ),
                    //     ),
                    //     SizedBox(width: width * 0.01),
                    //     Container(
                    //       padding: EdgeInsets.symmetric(
                    //         vertical: _isTablet
                    //             ? (height * 0.006)
                    //             : (height * 0.008),
                    //         horizontal: _isTablet
                    //             ? (width * 0.03)
                    //             : (width * 0.04),
                    //       ),
                    //       decoration: BoxDecoration(
                    //         color: Colors.grey.shade200,
                    //         borderRadius: BorderRadius.circular(20),
                    //       ),
                    //       child: Text(
                    //         "In Stock",
                    //         style: TextStyle(
                    //           color: Colors.black87,
                    //           fontSize: _isTablet ? 7.sp : 10.sp,
                    //           fontWeight: FontWeight.w500,
                    //         ),
                    //       ),
                    //     ),
                    //     SizedBox(width: width * 0.01),
                    //     Container(
                    //       padding: EdgeInsets.symmetric(
                    //         vertical: _isTablet
                    //             ? (height * 0.006)
                    //             : (height * 0.008),
                    //         horizontal: _isTablet
                    //             ? (width * 0.03)
                    //             : (width * 0.04),
                    //       ),
                    //       decoration: BoxDecoration(
                    //         color: Colors.grey.shade200,
                    //         borderRadius: BorderRadius.circular(20),
                    //       ),
                    //       child: Text(
                    //         "No Stock",
                    //         style: TextStyle(
                    //           color: Colors.black87,
                    //           fontSize: _isTablet ? 7.sp : 10.sp,
                    //           fontWeight: FontWeight.w500,
                    //         ),
                    //       ),
                    //     ),
                    //     SizedBox(width: width * 0.01),
                    //   ],
                    // ),
                    SizedBox(height: height * 0.01),
                  ],
                ),
              ),
              SizedBox(height: height * 0.005),
              Expanded(
                child: Stack(
                  children: [
                    _buildItemsList(provider),
                    if (_canCreate)
                      Positioned(
                        bottom: 30.h,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              pushFast(
                                context,
                                const CreateItemScreen(),
                                ms: 100,
                                useRootNavigator: true,
                              );
                            },
                            icon: Image.asset(
                              'assets/images/add_item.png',
                              height: _isTablet ? 14.h : 16.h,
                              color: Colors.white,
                            ),
                            label: Text(
                              "Create Items",
                              style: TextStyle(
                                fontSize: _isTablet ? 7.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.05,
                                vertical: height * 0.012,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchContainer(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: _isTablet ? 26.h : 30.h,
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              cursorColor: Colors.white,
              onChanged: _performSearch,
              decoration: InputDecoration(
                fillColor: Colors.white.withOpacity(0.2),
                filled: true,
                hintText: "Search Laundry Product...",
                hintStyle: const TextStyle(color: Colors.white),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 15.w,
                  vertical: 9.h,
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
      ],
    );
  }

  Widget _buildItemsList(ItemListProvider provider) {
    final height = MediaQuery.of(context).size.height;

    // FIX: Only use search results if searching AND user has typed text
    final bool showSearchResults =
        _isSearching && _searchController.text.isNotEmpty;

    if (showSearchResults && _searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/no_purchase.png',
              height: 100.h,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 20.h),
            Text(
              "No items found",
              style: TextStyle(
                fontSize: _isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Try searching with different keywords",
              style: TextStyle(
                fontSize: _isTablet ? 7.sp : 10.sp,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    if (provider.isLoading && provider.items.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    if (provider.items.isEmpty && !showSearchResults) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/no_purchase.png',
              height: 100.h,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 20.h),
            Text("No Items Found"),
          ],
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      itemCount:
          (showSearchResults ? _searchResults.length : provider.items.length) +
          (provider.hasMore && !showSearchResults ? 1 : 0),
      separatorBuilder: (_, __) => SizedBox(height: 5.h),
      itemBuilder: (context, index) {
        if (!showSearchResults && index >= provider.items.length) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            child: Center(
              child: provider.isLoadingMore
                  ? CircularProgressIndicator()
                  : SizedBox.shrink(),
            ),
          );
        }

        final item = showSearchResults
            ? _searchResults[index]
            : provider.items[index];
        return GestureDetector(
          onTap: () => pushFast(
            context,
            CreateItemsScreen(item: item, canEditAndDelete: _canCreate),
            ms: 100,
            useRootNavigator: true,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: _isTablet ? 10.w : 12.w,
              vertical: _isTablet ? 8.h : 5.w,
            ),
            margin: EdgeInsets.symmetric(horizontal: 10.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: item.itemImage.isNotEmpty
                      ? Image.network(
                          "${BaseUrl.imageUrl}/${item.itemImage}?t=${DateTime.now().millisecondsSinceEpoch}",
                          height: _isTablet ? 24.h : 42.h,
                          width: _isTablet ? 24.w : 47.w,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/images/sample_item.png',
                              height: _isTablet ? 24.h : 42.h,
                              width: _isTablet ? 24.w : 47.w,
                              fit: BoxFit.cover,
                            );
                          },
                        )
                      : Image.asset(
                          'assets/images/sample_item.png',
                          height: _isTablet ? 24.h : 42.h,
                          width: _isTablet ? 24.w : 47.w,
                          fit: BoxFit.cover,
                        ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemName,
                        style: TextStyle(
                          fontSize: _isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: _isTablet ? 7.sp : 10.sp,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "Purchase Price : ₹ ${item.purchaseRate.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: _isTablet ? 7.sp : 10.7.sp,
                          color: Color(0xFF475CB2),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.openingStock.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: _isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      item.measurementName,
                      style: TextStyle(
                        fontSize: _isTablet ? 7.sp : 10.sp,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    GestureDetector(
                      onTap: () => _showAdjustStockBottomSheet(context, item),
                      child: Image.asset(
                        "assets/images/filter_blue.png",
                        height: _isTablet ? 16.h : 20.h,
                        width: _isTablet ? 16.w : 20.w,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSortBottomSheet() {
    final provider = Provider.of<ItemListProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) {
        // CORRECTION 1: Initialize using the Provider's current state
        // If provider.orderBy is null, these stay null (default state)
        String? selectedOrderBy = provider.orderBy;
        String? selectedOrder = provider.order;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: <Widget>[
                // ... (Close Button Code remains same) ...
                Positioned(
                  top: -55.h,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: _isTablet ? 38.w : 45.w,
                      height: _isTablet ? 38.h : 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: _isTablet ? 13.sp : 16.sp,
                          weight: 700,
                        ),
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  child: Container(
                    width: 402.w,
                    height: _isTablet ? 200.h : 220.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: _isTablet ? 15.w : 18.w,
                      vertical: _isTablet ? 12.h : 15.h,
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
                        // ... (Header Row remains same) ...
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/filtericon.png',
                                  width: _isTablet ? 15.w : 18.w,
                                  height: _isTablet ? 15.h : 18.h,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  "Sort By",
                                  style: TextStyle(
                                    fontSize: _isTablet ? 8.sp : 14.sp,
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

                        // ---------------- ITEM NAME SORT ----------------
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              // CORRECTION 2: Improved toggle logic
                              if (selectedOrderBy == 'itemName') {
                                // If already on Name, toggle Asc/Desc
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              } else {
                                // If switching to Name, default to Asc
                                selectedOrderBy = 'itemName';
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
                                color: selectedOrderBy == 'itemName'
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
                                    "Name",
                                    style: TextStyle(
                                      fontSize: _isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF121319),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      // Logic checks current local variable state
                                      selectedOrderBy == 'itemName' &&
                                              selectedOrder == 'desc'
                                          ? "Z to A"
                                          : "A to Z",
                                      style: TextStyle(
                                        fontSize: _isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF90929E),
                                        height: 1.1,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(
                                      selectedOrderBy == 'itemName' &&
                                              selectedOrder == 'desc'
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
                        ),

                        SizedBox(height: 1.h),

                        // ---------------- QUANTITY SORT ----------------
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              // CORRECTION 3: Improved toggle logic for Quantity
                              if (selectedOrderBy == 'openingStock') {
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              } else {
                                selectedOrderBy = 'openingStock';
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
                                color: selectedOrderBy == 'openingStock'
                                    ? const Color(0xFF75985E)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Quantity",
                                  style: TextStyle(
                                    fontSize: _isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF121319),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'openingStock' &&
                                              selectedOrder == 'desc'
                                          ? "High to Low"
                                          : "Low to High",
                                      style: TextStyle(
                                        fontSize: _isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF90929E),
                                        height: 1.1,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(
                                      selectedOrderBy == 'openingStock' &&
                                              selectedOrder == 'desc'
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      size: _isTablet ? 10.sp : 14.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 18.h),
                        // ... Separator ...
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

                        // ---------------- FOOTER & APPLY ----------------
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Selected Sorting",
                                  style: TextStyle(
                                    fontSize: _isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF90929E),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Text(
                                  selectedOrderBy == 'itemName'
                                      ? "Name ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                      : selectedOrderBy == 'openingStock'
                                      ? "Quantity ${selectedOrder == 'asc' ? 'Low-High' : 'High-Low'}"
                                      : "None",
                                  style: TextStyle(
                                    fontSize: _isTablet ? 8.sp : 12.sp,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                if (selectedOrderBy != null &&
                                    selectedOrder != null) {
                                  // This updates the provider state permanently
                                  provider.setSort(
                                    selectedOrderBy!,
                                    selectedOrder!,
                                  );
                                  provider.fetchItems(context: context).then((
                                    _,
                                  ) {
                                    Navigator.pop(context);
                                  });
                                } else {
                                  Navigator.pop(context);
                                }
                              },
                              child: Container(
                                width: _isTablet ? 60.w : 105.w,
                                height: _isTablet ? 24.h : 30.h,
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
                                      fontSize: _isTablet ? 8.sp : 12.sp,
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

  Future<void> _selectDate(BuildContext context, StateSetter setState) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      useRootNavigator: false,

    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
}

extension on _ItemsScreenState {
  void _showAdjustStockBottomSheet(BuildContext context, Item item) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    String _stockAdjustmentType = 'add';
    DateTime? _selectedDate = DateTime.now();
    final TextEditingController _quantityController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: SingleChildScrollView(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.05,
                        vertical: height * 0.02,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Adjust Stock",
                            style: TextStyle(
                              fontSize: _isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: height * 0.02),

                          Container(
                            padding: EdgeInsets.all(width * 0.03),
                            decoration: BoxDecoration(
                              color: Color(0xFFF6F6F6),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    width * 0.02,
                                  ),
                                  child: item.itemImage.isNotEmpty
                                      ? Image.network(
                                          "${BaseUrl.imageUrl}${item.itemImage}",
                                          height: _isTablet
                                              ? 28.w
                                              : width * 0.12,
                                          width: _isTablet
                                              ? 28.w
                                              : width * 0.12,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Image.asset(
                                                  'assets/images/sample_item.png',
                                                  height: _isTablet
                                                      ? 28.w
                                                      : width * 0.12,
                                                  width: _isTablet
                                                      ? 28.w
                                                      : width * 0.12,
                                                  fit: BoxFit.cover,
                                                );
                                              },
                                        )
                                      : Image.asset(
                                          'assets/images/sample_item.png',
                                          height: _isTablet
                                              ? 28.w
                                              : width * 0.12,
                                          width: _isTablet
                                              ? 28.w
                                              : width * 0.12,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                SizedBox(width: width * 0.04),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.itemName,
                                        style: TextStyle(
                                          fontSize: _isTablet ? 7.sp : 10.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        item.description,
                                        style: TextStyle(
                                          fontSize: _isTablet ? 7.sp : 10.sp,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      Text(
                                        "Purchase Price : ₹ ${item.purchaseRate.toStringAsFixed(2)}",
                                        style: TextStyle(
                                          fontSize: _isTablet ? 7.sp : 10.sp,
                                          color: const Color(0xFF475CB2),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      item.openingStock.toStringAsFixed(1),
                                      style: TextStyle(
                                        fontSize: _isTablet ? 7.sp : 10.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      item.measurementName,
                                      style: TextStyle(
                                        fontSize: _isTablet ? 7.sp : 10.sp,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: height * 0.02),

                          // Add/Reduce Stock Toggle
                          Container(
                            padding: const EdgeInsets.all(0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      setState(
                                        () => _stockAdjustmentType = 'add',
                                      );
                                    },
                                    icon: Icon(
                                      _stockAdjustmentType == 'add'
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      size: _isTablet ? 14.sp : 18.sp,
                                      color: _stockAdjustmentType == 'add'
                                          ? Color(0xFF1FA155)
                                          : Color(0xFFF6F6F6),
                                    ),
                                    label: Text(
                                      "Add Stock",
                                      style: TextStyle(
                                        fontSize: _isTablet ? 7.sp : 12.sp,
                                        color: _stockAdjustmentType == 'add'
                                            ? const Color(0xFF1FA155)
                                            : Colors.black54,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      foregroundColor:
                                          _stockAdjustmentType == 'add'
                                          ? const Color(0xFF1FA155)
                                          : Colors.black54,
                                      backgroundColor: Colors.white,
                                      side: BorderSide(
                                        color: _stockAdjustmentType == 'add'
                                            ? Color(0xFF1FA155)
                                            : Colors.grey,
                                        width: _stockAdjustmentType == 'add'
                                            ? 1
                                            : 0.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: width * 0.03),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      setState(
                                        () => _stockAdjustmentType = 'reduce',
                                      );
                                    },
                                    icon: Icon(
                                      _stockAdjustmentType == 'reduce'
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      size: _isTablet ? 14.sp : 18.sp,
                                      color: _stockAdjustmentType == 'reduce'
                                          ? Color(0xFFCB3A31)
                                          : Colors.grey,
                                    ),
                                    label: Text(
                                      "Reduce Stock",
                                      style: TextStyle(
                                        fontSize: _isTablet ? 7.sp : 12.sp,
                                        color: _stockAdjustmentType == 'reduce'
                                            ? Color(0xFFCB3A31)
                                            : Colors.black54,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: BorderSide(
                                        color: _stockAdjustmentType == 'reduce'
                                            ? Color(0xFFCB3A31)
                                            : Colors.grey,
                                        width: _stockAdjustmentType == 'reduce'
                                            ? 1
                                            : 0.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: height * 0.02),

                          // Date Field
                          Text(
                            "Date",
                            style: TextStyle(
                              fontSize: _isTablet ? 7.sp : 12.sp,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                          SizedBox(height: 5.h),
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: Container(
                              height: height * 0.05,
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.04,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6F6F6),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat(
                                      'dd MMM yyyy',
                                    ).format(_selectedDate ?? DateTime.now()),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                      fontSize: _isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                  Image.asset(
                                    "assets/images/date_picker.png",
                                    height: _isTablet ? 14.h : 18.h,
                                    width: _isTablet ? 14.w : 18.w,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: height * 0.02),

                          // Quantity Field
                          Text(
                            "Quantity",
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                          SizedBox(height: 5.h),
                          SizedBox(
                            height: 30.h,
                            child: TextField(
                              controller: _quantityController,
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                hintText: "Eg: 100",
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade400,
                                ),
                                filled: true,
                                fillColor: Color(0xFFF6F6F6),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: width * 0.04,
                                  vertical: 10.h,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide.none,
                                ),
                                suffixIcon: Padding(
                                  padding: EdgeInsets.only(
                                    right: 10.w,
                                    top: 0,
                                    bottom: 0,
                                  ),
                                  child: Center(
                                    widthFactor: 0,
                                    child: Text(
                                      "/PCS",
                                      style: TextStyle(
                                        color: Color(0xFF6F6F6F),
                                        fontSize: _isTablet ? 7.5.sp : 12.sp,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                              style: TextStyle(
                                fontSize: _isTablet ? 8.sp : 12.sp,
                              ),
                            ),
                          ),

                          SizedBox(height: height * 0.015),

                          // Current Stock
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Current Stock",
                                style: TextStyle(
                                  color: Color(0xFF4B5563),
                                  fontSize: _isTablet ? 7.5.sp : 13.sp,
                                ),
                              ),
                              Text(
                                "${item.openingStock.toStringAsFixed(1)} ${item.measurementName}",
                                style: TextStyle(
                                  color: Color(0xFF475CB2),
                                  fontWeight: FontWeight.w700,
                                  fontSize: _isTablet ? 7.5.sp : 12.sp,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: height * 0.03),

                          Consumer<ItemListProvider>(
                            builder: (context, provider, child) {
                              return SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: provider.isLoading
                                      ? null
                                      : () async {
                                          if (_selectedDate == null) {
                                            ToastService.showError(
                                              context,
                                              "Please select a date",
                                            );

                                            return;
                                          }

                                          if (_quantityController
                                              .text
                                              .isEmpty) {
                                            ToastService.showError(
                                              context,
                                              "Please enter quantity",
                                            );
                                            return;
                                          }

                                          final quantity = double.tryParse(
                                            _quantityController.text,
                                          );
                                          if (quantity == null ||
                                              quantity <= 0) {
                                            ToastService.showError(
                                              context,
                                              "Please enter a valid quantity",
                                            );
                                            return;
                                          }

                                          if (_stockAdjustmentType ==
                                                  'reduce' &&
                                              quantity > item.openingStock) {
                                            ToastService.showError(
                                              context,
                                              "Cannot reduce more than current stock",
                                            );

                                            return;
                                          }
                                          final request =
                                              StockAdjustmentRequest(
                                                reduceStock:
                                                    _stockAdjustmentType ==
                                                    'reduce',
                                                itemId: item.itemId,
                                                quantity: quantity,
                                                measurementId:
                                                    item.measurementId,
                                                date: _selectedDate!,
                                              );

                                          final success = await provider
                                              .adjustStock(request);
                                          if (!context.mounted) return;

                                          if (success) {
                                            Navigator.pop(context);

                                            ToastService.showSuccess(
                                              context,
                                              "Stock adjusted successfully!",
                                            );
                                            provider.fetchItems(
                                              context: context,
                                            );
                                          } else {
                                            if (context.mounted) {
                                              ToastService.showError(
                                                context,
                                                "Failed to adjust stock",
                                              );
                                            }
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF75985E),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: _isTablet
                                          ? (height * 0.010)
                                          : (height * 0.013),
                                    ),
                                  ),
                                  child: provider.isLoading
                                      ? SizedBox(
                                          height: 20.h,
                                          width: 20.h,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : Text(
                                          "Save Item",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: _isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: height * 0.01),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -height * 0.07,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: _isTablet ? 32.w : width * 0.12,
                        width: _isTablet ? 32.w : width * 0.12,
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: _isTablet ? 11.sp : 22,
                        ),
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF75985E),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textTheme: Theme.of(context).textTheme.copyWith(
              headlineMedium: TextStyle(fontSize: 16.sp),
              titleLarge: TextStyle(fontSize: 13.sp),
              bodyLarge: TextStyle(fontSize: 12.sp),
              bodyMedium: TextStyle(fontSize: 11.sp),
            ),
            datePickerTheme: DatePickerThemeData(
              headerBackgroundColor: Color(0xFF75985E),
              headerForegroundColor: Colors.white,
              dayStyle: TextStyle(fontSize: _isTablet ? 8.sp : 11.sp),
              weekdayStyle: TextStyle(fontSize: 10.sp),
              yearStyle: TextStyle(fontSize: _isTablet ? 8.sp : 11.sp),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                textStyle: TextStyle(fontSize: _isTablet ? 8.sp : 11.sp),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
}
