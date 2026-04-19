import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/views/restaurent/create_restaurent_order_screen.dart';
import 'package:provider/provider.dart';

import '../../../../models/food/food_item_model.dart';
import '../../../../providers/cart/cart_provider.dart';
import '../../../../providers/food/food_items_provider.dart';
import '../../../../widgets/restaurant/bottom_order_summary.dart';
import '../../../../widgets/restaurant/dish_card.dart';
import '../../../../widgets/restaurant/search_bar.dart';
import '../../../widgets/restaurant/veg_filter_button.dart';
import 'bill_summary/bill_summary_screen.dart';

class CategoryDetails extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final bool isfromnavbar;

  const CategoryDetails({
    super.key,
    required this.categoryId,
    required this.categoryName, required this.isfromnavbar,
  });

  @override
  State<CategoryDetails> createState() => _CategoryDetailsState();
}

class _CategoryDetailsState extends State<CategoryDetails> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedVegFilter;
  String? _selectedSortOption;
  List<int> _selectedFoodTypeIds = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final foodItemsProvider = Provider.of<FoodItemsProvider>(
        context,
        listen: false,
      );
      foodItemsProvider.fetchFoodItemsByCategory(widget.categoryId);
      _searchController.addListener(_onSearchChanged);
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  void _applyFoodTypeFilters(List<int> foodTypeIds) {
    setState(() {
      _selectedFoodTypeIds = foodTypeIds;
    });

    final foodItemsProvider = Provider.of<FoodItemsProvider>(
      context,
      listen: false,
    );

    foodItemsProvider.fetchFoodItemsByCategory(
      widget.categoryId,
      foodTypeIds: foodTypeIds,
    );
  }

  void _applyFilters(String? vegFilter) {
    setState(() {
      _selectedVegFilter = vegFilter;
    });

    final foodItemsProvider = Provider.of<FoodItemsProvider>(
      context,
      listen: false,
    );

    bool? isVeg;
    if (vegFilter == "Veg") {
      isVeg = true;
    } else if (vegFilter == "Non Veg") {
      isVeg = false;
    }

    foodItemsProvider.fetchFoodItemsByCategory(widget.categoryId, isVeg: isVeg,);
  }
  void _applypricefilter(String? sortoption) {
    setState(() {
      _selectedSortOption = sortoption;
    });

    final foodItemsProvider = Provider.of<FoodItemsProvider>(
      context,
      listen: false,
    );

    String? pricefilter;
    if (sortoption ==  'Price - high to low') {
      pricefilter = 'desc';
    } else if (sortoption ==  'Price - low to high') {
      pricefilter = 'asc';
    }

    foodItemsProvider.fetchFoodItemsByCategory(widget.categoryId, Order: pricefilter,);
  }


  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CreateRestaurantOrderScreen(isfromnavbar: widget.isfromnavbar,),
            ),
          );
        }
      },
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(120.h),
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFF567A3F)),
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
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => CreateRestaurantOrderScreen(
isfromnavbar: widget.isfromnavbar,
                        ),
                      ),
                    ),
                    child: Container(
                      height: isTablet ? 20.h : 30.h,
                      width: isTablet ? 20.w : 29.w,
                      child: Image.asset('assets/images/back_button_white.png'),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.categoryName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 29.w, height: 30.h),
                ],
              ),
            ),
          ),
          body: Consumer<FoodItemsProvider>(
            builder: (context, foodItemsProvider, child) {
              return _buildBody(foodItemsProvider);
            },
          ),
          bottomNavigationBar: BottomOrderSummary(
            onViewSummaryPressed: () {
              final cartProvider = Provider.of<CartProvider>(
                context,
                listen: false,
              );
              if (cartProvider.totalItems == 0) {
                ToastService.show(
                  context: context,
                  message: "Please add items to cart first",
                  imagePath: "assets/images/warning.png",
                );

                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => BillSummaryScreen(
                    categoryid: widget.categoryId,
                    categoryname: widget.categoryName,
                    isfromnavbar: widget.isfromnavbar,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(FoodItemsProvider provider) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Error: ${provider.errorMessage}',
              style: TextStyle(fontSize: 14.sp, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () =>
                  provider.fetchFoodItemsByCategory(widget.categoryId),
              child: Text('Retry', style: TextStyle(fontSize: 12.sp)),
            ),
          ],
        ),
      );
    }

    final String query = _searchController.text.toLowerCase();
    final List<FoodItem> displayedFoodItems = provider.foodItems.where((item) {
      return item.foodName.toLowerCase().contains(query);
    }).toList();

    if (displayedFoodItems.isEmpty) {
      return Column(
        children: [
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: SearchBarWidget(controller: _searchController),
          ),
          SizedBox(height: 9.h),
          VegFilterButtons(
            selectedSortOption: _selectedSortOption,
            selectedVegFilter: _selectedVegFilter,
            selectedFoodTypeIds:
                _selectedFoodTypeIds,
            onVegFilterChanged: _applyFilters,
            onFoodTypeFilterChanged:
                _applyFoodTypeFilters,
            onSortOptionChanged: (option) {
              setState(() {
                _selectedSortOption = option;
              });
            },
          ),
          SizedBox(height: 10.h),
          Container(height: 1.h, color: const Color(0xFFEFEFEF)),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.no_food_rounded, size: isTablet ? 40 : 60, color: Colors.grey),
                  SizedBox(height: 16.h),
                  Text(
                    provider.foodItems.isEmpty
                        ? (provider.currentIsVegFilter != null
                              ? 'No ${provider.currentVegFilterDisplay?.toLowerCase()} items available'
                              : 'No food items available in this category')
                        : 'No food found for this search',
                    style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  if (provider.foodItems.isEmpty &&
                      provider.currentIsVegFilter != null)
                    ElevatedButton(
                      onPressed: () => _applyFilters(null),
                      child: Text(
                        'Show All Items',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (displayedFoodItems.isEmpty) {
      return Column(
        children: [
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: SearchBarWidget(controller: _searchController),
          ),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.no_food_rounded, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No food found for this search',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10.h),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: SearchBarWidget(controller: _searchController),
          ),
          SizedBox(height: 9.h),

          VegFilterButtons(
            selectedSortOption: _selectedSortOption,
            selectedVegFilter: _selectedVegFilter,
            selectedFoodTypeIds: _selectedFoodTypeIds,
            onVegFilterChanged: _applyFilters,
            onFoodTypeFilterChanged: _applyFoodTypeFilters,
            onSortOptionChanged: _applypricefilter,
          ),
          SizedBox(height: 10.h),

          Container(height: 1.h, color: const Color(0xFFEFEFEF)),
          SizedBox(height: 6.h),

          Column(
            children: displayedFoodItems.map((foodItem) {
              String imagePath = "${BaseUrl.imageUrl}${foodItem.imageUrl}";

              return DishCard(
                dishName: foodItem.foodName,
                description: foodItem.description ?? "No description available",
                price: "₹ ${foodItem.priceAfterTax.toStringAsFixed(2)}",
                imagePath: imagePath,
                showDiscount: foodItem.discountPercentage > 0,
                originalPrice: foodItem.discountPercentage > 0
                    ? "₹ ${foodItem.price.toStringAsFixed(2)}"
                    : null,
                discountPercentage: foodItem.discountPercentage > 0
                    ? "${foodItem.discountPercentage.toStringAsFixed(0)}% OFF"
                    : null,
                isVeg: foodItem.isVeg,
                calories: foodItem.kcal > 0
                    ? "${foodItem.kcal.toInt()} kcal"
                    : null,
                foodItem: foodItem,
                isNetworkImage: false,
              );
            }).toList(),
          ),
          SizedBox(height: 80.h),
        ],
      ),
    );
  }

  void _showBillSummary(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BillSummaryBottomSheet(),
    );
  }

  bool _determineIfVeg(FoodItem foodItem) {

    return true;
  }
}

class BillSummaryBottomSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          return Column(
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bill Summary',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, size: 24.sp),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: cartProvider.items.isEmpty
                    ? Center(
                        child: Text(
                          'No items in cart',
                          style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(16.w),
                        itemCount: cartProvider.items.length,
                        itemBuilder: (context, index) {
                          final item = cartProvider.items[index];
                          return Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.grey[200],
                                  radius: 20.r,
                                  child: Icon(Icons.fastfood, size: 20.sp),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.foodItem.foodName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        '₹ ${item.foodItem.priceAfterTax.toStringAsFixed(2)} each',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Text(
                                  '${item.quantity} x ₹ ${item.totalPrice.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    color: Color(0xFF00A651),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total:',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '₹ ${cartProvider.totalPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF36D27),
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
}
