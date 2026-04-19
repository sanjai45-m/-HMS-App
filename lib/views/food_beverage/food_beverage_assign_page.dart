import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/food_beverage/Get_food_beverage_mode/get_food_item_model.dart';
import 'package:hms_backoffice/models/food_category/food_category_model.dart';
import 'package:hms_backoffice/providers/food_beverage/get_food_item_provider.dart';
import 'package:hms_backoffice/providers/food_category/food_category_provider.dart';
import 'package:hms_backoffice/views/food_beverage/food_beverage_management.dart';
import 'package:hms_backoffice/widgets/food_beverage/food_beverage_assign_page/build_button.dart';
import 'package:hms_backoffice/widgets/food_beverage/food_beverage_assign_page/buildbottombutton.dart';
import 'package:hms_backoffice/widgets/food_beverage/food_beverage_assign_page/sort_row.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/food_beverage/food_beverage_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import 'restaurant_api_service.dart';

class FoodBeverageAssignPage extends StatefulWidget {
  final String title;
  final List<FoodBeverageModel> items;

  const FoodBeverageAssignPage({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  State<FoodBeverageAssignPage> createState() => _FoodBeverageAssignPageState();
}

class _FoodBeverageAssignPageState extends State<FoodBeverageAssignPage> {
  String _selectedStatus = "By Status";
  String _selectedRestaurant = "By Restaurant";
  List<String> _restaurantlist = [];
  List<String> items = [];
  bool _isDynamic = false;
  bool _selectAll = false;
  double _globalValue = 10;
  final TextEditingController _globalCtrl = TextEditingController();
  late List<FoodBeverageModel> _filtered;
  final Map<int, TextEditingController> _controllers = {};
  String? _selectedOrderBy;
  String? _selectedOrder;
  List<int> _selectedFoodBeverageIds = [];
  int? _selectedRestaurantid;

  bool get isQuantityMode => widget.title.toLowerCase().contains("quantit");
  FoodCategoryModel? _selectedCategory;
  List<String> activeCategories = ["By Categories"];

  @override
  void initState() {
    super.initState();
    _filtered = List.from(widget.items);
    _globalCtrl.text = "0";
    _globalValue = 0;
    _isDynamic = false;

    for (var item in widget.items) {
      item.selected = false;
      if (isQuantityMode) {
        item.updateQty(0);
      } else {
        item.updateDiscount(0.0);
      }
    }

    for (int i = 0; i < widget.items.length; i++) {
      _controllers[i] = TextEditingController(text: "0");
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getRestaurantIdName();
      _initialfoodcategories();
    });
  }

  void _updateAllSelectedItems(int value) {
    setState(() {
      for (int i = 0; i < widget.items.length; i++) {
        if (widget.items[i].selected) {
          _controllers[i]!.text = value.toString();
          isQuantityMode
              ? widget.items[i].updateQty(value)
              : widget.items[i].updateDiscount(value.toDouble());
        }
      }
    });
  }

  void _initialfoodcategories() async {
    final foodCategoryProvider = Provider.of<FoodCategoryProvider>(
      context,
      listen: false,
    );  try {
      final restaurantList = await RestaurantApiService.getRestaurantIdNameList();
      if (restaurantList.isNotEmpty) {
        final List<int> ids = restaurantList
            .map((e) => int.tryParse(e['restaurantId']?.toString() ?? '') ?? 0)
            .where((id) => id != 0)
            .toList();

        if (ids.isNotEmpty) {
          foodCategoryProvider.setRestaurantIds(ids);
          await foodCategoryProvider.fetchAllFoodCategories();
        }
      }
    } catch (e) {
      print("Error initializing categories: $e");
    }

    final allCategories = foodCategoryProvider.allFoodCategories
        .where((cat) => cat.restaurantId == _selectedRestaurantid)
        .toList();

    setState(() {
      activeCategories = ['By Categories'];

      final Set<String> uniqueNames = {};

      final activeCats = allCategories.where((cat) => cat.status == true);

      for (var category in activeCats) {
        String name = category.foodCategoryName;
        if (name.isNotEmpty && !uniqueNames.contains(name)) {
          uniqueNames.add(name);
          activeCategories.add(name);
        }
      }

      if (_selectedCategory != null &&
          !activeCategories.contains(_selectedCategory!.foodCategoryName)) {
        _selectedCategory = null;
      }
    });
  }
  Future<void> getRestaurantIdName() async {
    try {
      final restaurantList =
      await Provider.of<GetFoodItemProvider>(context,listen: false);

      setState(() {
        _restaurantlist = restaurantList.getrestaurantname();
        items = ["By Restaurant",..._restaurantlist];
        print('The restaurant list is $_restaurantlist');
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> _sortfooditem({
    int? restaurantId,
    int? selectedcategoryid,
  }) async {
    try {
      bool? statusValue;
      if (_selectedStatus == 'Active') {
        statusValue = true;
      } else if (_selectedStatus == 'Inactive') {
        statusValue = false;
      }

      final foodfilter = Autogenerated(
        foodFillter: FoodFillter(
          foodCategoryId: selectedcategoryid,
          restaurantId: restaurantId,
          status: statusValue,
          getAll: true,
        ),
        paginationRequest: PaginationRequest(limit: 50, page: 1),
      );

      final getFoodProvider = Provider.of<GetFoodItemProvider>(
        context,
        listen: false,
      );

      final success = await getFoodProvider.GetFoodItem(foodfilter);

      if (success && getFoodProvider.foodItems != null) {
        setState(() {
          _filtered = getFoodProvider.foodItems!.map((foodItem) {
            return FoodBeverageModel(
              imageAsset:
                  (foodItem.imageUrl != null && foodItem.imageUrl!.isNotEmpty)
                  ? "${BaseUrl.imageUrl}${foodItem.imageUrl}"
                  : '',
              name: foodItem.foodName ?? '',
              category: foodItem.category?.foodCategoryName ?? '',
              price: foodItem.price ?? 0,
              hotelName: foodItem.restaurant?.restaurantName ?? '',
              status: foodItem.restaurant?.status == true
                  ? 'Active'
                  : 'InActive',
              description: foodItem.description ?? '',
              createddt: '',
              lastupdt: '',
              foodbeverageid: foodItem.foodBeverageId ?? 0,
              quantity: isQuantityMode ? _globalValue.toInt() : 0,
              discountPercent: !isQuantityMode ? _globalValue : 0.0,
              taxmapping: foodItem.taxMappings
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
              calories: foodItem.kcal.toString(),
              priceAfterTax: foodItem.priceAfterTax ?? 0,
            );
          }).toList();

          widget.items.clear();
          widget.items.addAll(_filtered);

          for (int i = 0; i < _filtered.length; i++) {
            if (_controllers[i] == null) {
              _controllers[i] = TextEditingController();
            }
            _controllers[i]!.text = isQuantityMode
                ? _filtered[i].quantity.toString()
                : _filtered[i].discountPercent.toStringAsFixed(0);
          }
        });
      }
    } catch (e) {
      print("Error sorting items: $e");
    }
  }

  @override
  void dispose() {
    _globalCtrl.dispose();
    for (var c in _controllers.values) c.dispose();
    super.dispose();
  }

  Widget _buildImage(FoodBeverageModel item) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final imagePath = item.imageAsset;
    if (imagePath.startsWith('http')) {
      return Image.network(
        '$imagePath',
        width: isTablet ? 70.w : 80.w,
        height: isTablet ? 62.h : 70.h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: isTablet ? 70.w : 80.w,
            height: isTablet ? 62.h : 70.h,
            color: Colors.grey[300],
            child: Icon(Icons.fastfood, color: Colors.grey[500]),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: isTablet ? 70.w : 80.w,
            height: isTablet ? 62.h : 70.h,
            color: Colors.grey[300],
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
      );
    } else {
      return Image.asset(
        imagePath,
        width: isTablet ? 70.w : 80.w,
        height: isTablet ? 62.h : 70.h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: isTablet ? 70.w : 80.w,
            height: isTablet ? 62.h : 70.h,
            color: Colors.grey[300],
            child: Icon(Icons.fastfood, color: Colors.grey[500]),
          );
        },
      );
    }
  }

  void _applyFilters() {
    setState(() {
      _filtered = widget.items.where((item) {
        final statusMatch =
            _selectedStatus == "By Status" ||
            item.status.toLowerCase() == _selectedStatus.toLowerCase();

        final categoryMatch =
            _selectedCategory == null ||
            item.category.toLowerCase() ==
                _selectedCategory!.foodCategoryName.toLowerCase();

        final restaurantMatch =
            _selectedRestaurant == "By Restaurant" ||
            item.hotelName.toLowerCase() == _selectedRestaurant.toLowerCase();

        return statusMatch && categoryMatch && restaurantMatch;
      }).toList();
      _applySort();
    });
  }

  void _applySort() {
    if (_selectedOrderBy == null) return;
    setState(() {
      final sorted = List<FoodBeverageModel>.from(_filtered);
      sorted.sort((a, b) {
        if (_selectedOrderBy == 'name') {
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        } else {
          return a.discountedPrice.compareTo(b.discountedPrice);
        }
      });
      _filtered = _selectedOrder == 'desc' ? sorted.reversed.toList() : sorted;
    });
  }

  void _showSortBottomSheet() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String? selectedOrderBy = _selectedOrderBy;
        String? selectedOrder = _selectedOrder;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: isTablet ? -40.h : -55.h,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        isTablet ? 16.r : 22.5.r,
                      ),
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
                            size: isTablet ? 13.sp : 16.sp,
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
                          horizontal: isTablet ? 14.w : 18.w,
                          vertical: isTablet ? 10.h : 15.h,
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
                                        width: isTablet ? 11.w : 18.w,
                                        height: isTablet ? 11.h : 18.h,
                                      ),
                                      SizedBox(width: isTablet ? 4.w : 6.w),
                                      Text(
                                        "Sort By",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(6.r),
                                    onTap: () => Navigator.pop(context),
                                    child: Padding(
                                      padding: EdgeInsets.all(
                                        isTablet ? 4.w : 6.w,
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        size: isTablet ? 14.w : 20.w,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isTablet ? 16.h : 26.h),
                              sortRow(
                                title: "Food Name",
                                field: "name",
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
                              SizedBox(height: isTablet ? 12.h : 20.h),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          isTablet ? 14.w : 18.w,
                          isTablet ? 8.h : 10.h,
                          isTablet ? 14.w : 18.w,
                          isTablet ? 8.h : 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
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
                                    fontSize: isTablet ? 7.sp : 10.sp,
                                    color: const Color(0xFF90929E),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                SizedBox(height: isTablet ? 2.h : 3.h),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'name'
                                          ? "Food Name"
                                          : selectedOrderBy == 'price'
                                          ? "Price"
                                          : "None",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: isTablet ? 4.w : 6.w),
                                    if (selectedOrderBy != null)
                                      Text(
                                        selectedOrder == 'asc'
                                            ? (selectedOrderBy == 'name'
                                                  ? "A–Z"
                                                  : "Low–High")
                                            : (selectedOrderBy == 'name'
                                                  ? "Z–A"
                                                  : "High–Low"),
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.black.withValues(
                                            alpha: 0.6,
                                          ),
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
                                });
                                _applySort();
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 26.h : 34.h,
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
                                    fontSize: isTablet ? 8.sp : 11.sp,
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

  void _debugJsonStructure() {
    final testQuantityRequest = FoodBeverageQuantityRequest.fromIds(
      _selectedFoodBeverageIds,
      _globalValue.toDouble(),
    );
    final quantityJson = testQuantityRequest.toJson();

    final testDiscountRequest = FoodBeverageDiscountRequest.fromIds(
      _selectedFoodBeverageIds,
      _globalValue.toDouble(),
    );
    final discountJson = testDiscountRequest.toJson();
  }

  void _applyUpdate() async {
    final createFoodProvider = Provider.of<GetFoodItemProvider>(
      context,
      listen: false,
    );

    try {
      bool allOperationsSuccessful = true;
      List<String> errorMessages = [];

      List<Map<String, dynamic>> quantityUpdates = [];
      List<Map<String, dynamic>> discountUpdates = [];

      if (_isDynamic) {
        for (final item in widget.items) {
          if (item.selected) {
            final value = isQuantityMode ? item.quantity : item.discountPercent;

            if (isQuantityMode) {
              quantityUpdates.add({
                'foodBeverageId': item.foodbeverageid,
                'quantity': value,
              });
            } else {
              discountUpdates.add({
                'foodBeverageId': item.foodbeverageid,
                'discountPercentage': value,
              });
            }
          }
        }
      } else {
        for (int i = 0; i < widget.items.length; i++) {
          final item = widget.items[i];
          final controllerValue = int.tryParse(_controllers[i]!.text) ?? 0;
          final value = isQuantityMode ? item.quantity : item.discountPercent;

          if (isQuantityMode) {
            quantityUpdates.add({
              'foodBeverageId': item.foodbeverageid,
              'quantity': value,
            });
          } else {
            discountUpdates.add({
              'foodBeverageId': item.foodbeverageid,
              'discountPercentage': value,
            });
          }
        }
      }

      if (quantityUpdates.isEmpty && discountUpdates.isEmpty) {
        if (mounted) {
          ToastService.showError(
            context,
            "Please set values for at least one item",
          );
        }
        return;
      }

      if (isQuantityMode && quantityUpdates.isNotEmpty) {
        final assignQuantityRequest = FoodBeverageQuantityRequest(
          assignFoodQuantity: quantityUpdates,
        );

        final success = await createFoodProvider.AssignQuantity(
          assignQuantityRequest,
        );

        if (!success) {
          allOperationsSuccessful = false;
          errorMessages.add(
            createFoodProvider.errorMessage ?? "Failed to assign quantity",
          );
        }
      } else if (!isQuantityMode && discountUpdates.isNotEmpty) {
        final assignDiscountRequest = FoodBeverageDiscountRequest(
          assignFoodDiscount: discountUpdates,
        );

        final success = await createFoodProvider.AssignDiscount(
          assignDiscountRequest,
        );

        if (!success) {
          allOperationsSuccessful = false;
          errorMessages.add(
            createFoodProvider.errorMessage ?? "Failed to assign discount",
          );
        }
      }

      if (mounted) {
        if (allOperationsSuccessful) {
          ToastService.showSuccess(context, "Update completed successfully!");

          _resetAll();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FoodBeverageManagementScreen(),
            ),
          );
        } else {
          final errorMessage = errorMessages.isNotEmpty
              ? errorMessages.join('\n')
              : "Some operations failed. Please try again.";
          ToastService.showError(context, errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(context, "Update failed: ${e.toString()}");
      }
    }
  }

  void _resetAll() {
    setState(() {
      for (int i = 0; i < widget.items.length; i++) {
        widget.items[i].reset();
        _controllers[i]!.text = "0";
      }
      _selectAll = false;
      _globalValue = 0;
      _isDynamic = false;
      _globalCtrl.text = '';
    });
  }

  void _toggleSelectAll() {
    setState(() {
      _selectAll = !_selectAll;
      _selectedFoodBeverageIds.clear();

      for (int i = 0; i < widget.items.length; i++) {
        widget.items[i].selected = _selectAll;

        if (_selectAll) {
          _selectedFoodBeverageIds.add(widget.items[i].foodbeverageid);

          if (_isDynamic) {
            final value = _globalValue.toInt();
            if (isQuantityMode) {
              widget.items[i].updateQty(value);
            } else {
              widget.items[i].updateDiscount(_globalValue);
            }
            _controllers[i]!.text = value.toString();
          }
        } else {
          if (isQuantityMode) {
            widget.items[i].updateQty(0);
          } else {
            widget.items[i].updateDiscount(0.0);
          }
          _controllers[i]!.text = "0";
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FoodBeverageManagementScreen(),
            ),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final bool isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: Scaffold(
              backgroundColor: const Color(0xFFF4F5F4),
              appBar: _buildAppBar(isTablet),
              body: Column(
                children: [
                  _buildTopFilterSection(isTablet),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDynamicCard(isTablet),
                          SizedBox(height: _filtered.length==0? 88.h:8.h),
                          if(_filtered.isEmpty)

                            Center(
                            child: Text(
                              "No items found",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF121319),
                              ),
                          )
                          )
                          else
                          ...List.generate(
                            _filtered.length,
                            (i) => _buildItem(_filtered[i], i, isTablet),
                          ),
                          SizedBox(height: 80.h),
                        ],
                      ),
                    ),
                  ),

                  buildBottomButtons(isTablet, _applyUpdate, context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isTablet) {
    return GradientAppBar(
      title: "Food & Beverages Management",
      onBack: () => Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const FoodBeverageManagementScreen(),
        ),
      ),
    );
  }

  Widget _buildTopFilterSection(bool isTablet) => Container(
    child: Column(
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),

          decoration: BoxDecoration(color: Colors.white),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isQuantityMode
                      ? "Set the quantity for your selected food and beverage items"
                      : "Set the discount for your selected food and beverage items",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF303030),
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: _showSortBottomSheet,
                child: Container(
                  width: isTablet ? 20.w : 36.w,
                  height: isTablet ? 20.h : 36.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: const Color(0xFFDCDCDC)),
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    'assets/images/sort.png',
                    width: isTablet ? 10.w : 18.w,
                    height: isTablet ? 10.h : 18.h,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.h),
          child: Row(
            children: [
              _buildDropdown(
                _selectedStatus,
                ["By Status", "Active", "Inactive"],
                (v) {
                  setState(() {
                    _selectedStatus = v!;
                  });
                  if (_selectedRestaurantid != null ||
                      _selectedCategory != null) {
                    _sortfooditem(
                      restaurantId: _selectedRestaurantid,
                      selectedcategoryid: _selectedCategory?.foodCategoryId,
                    );
                  } else {
                    _applyFilters();
                  }
                },
                width: isTablet ? 160.w : 80.w,
              ),
              SizedBox(width: 6.w),

              _buildDropdown(_selectedRestaurant, items, (v) async {
                if (v == "By Restaurant") {
                  setState(() {
                    _selectedRestaurant = v!;
                    _selectedRestaurantid = null;
                  });
                  _applyFilters();
                } else {
                  final selectedRestaurant = _restaurantlist.firstWhere(
                    (restaurant) => restaurant == v,
                  );
                  final restaurantList = await Provider.of<GetFoodItemProvider>(
                    context,
                    listen: false,
                  );

                  setState(() {
                    _selectedRestaurant = v!;
                    _selectedRestaurantid = restaurantList
                        .getRestaurantIdByName(selectedRestaurant);
                  });
                  _initialfoodcategories();
                  _sortfooditem(
                    restaurantId: _selectedRestaurantid,
                    selectedcategoryid: _selectedCategory?.foodCategoryId,
                  );
                }
              }, width: isTablet ? 220.w : 120.w),
              SizedBox(width: 6.w),

              _buildDropdown(
                _selectedCategory != null
                    ? _selectedCategory!.foodCategoryName
                    : "By Categories",
                activeCategories,
                (v) {
                  if (v == "By Categories") {
                    setState(() {
                      _selectedCategory = null;
                    });
                    _sortfooditem(
                      restaurantId: _selectedRestaurantid,
                      selectedcategoryid: null,
                    );
                  } else {
                    final foodCategoryProvider =
                        Provider.of<FoodCategoryProvider>(
                          context,
                          listen: false,
                        );
                    final selectedCat = foodCategoryProvider.foodCategories
                        .firstWhere(
                          (category) => category.foodCategoryName == v,
                        );
                    setState(() {
                      _selectedCategory = selectedCat;
                    });

                    _sortfooditem(
                      restaurantId: _selectedRestaurantid,
                      selectedcategoryid: _selectedCategory?.foodCategoryId,
                    );
                  }
                },
                width: isTablet ? 180.w : 100.w,
              ),
              SizedBox(width: 6.w),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildDropdown(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged, {
    required double width,
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: isTablet ? 80.w : width,
      height: 25.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFDCDCDC)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          style: TextStyle(overflow: TextOverflow.ellipsis),
          isExpanded: true,
          value: value,
          onChanged: onChanged,
          iconStyleData: IconStyleData(
            icon: Padding(
              padding: EdgeInsets.only(left: 2.w),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: isTablet ? 8.sp : 16,
                color: Color(0xFF45474C),
              ),
            ),
          ),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    e,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 11.sp,
                      color: const Color(0xFF303030),
                    ),
                  ),
                ),
              )
              .toList(),
          dropdownStyleData: DropdownStyleData(
            width: isTablet ? 80.w : width,
            maxHeight: 200.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicCard(bool isTablet) => Container(
    margin: EdgeInsets.only(top: 4.h),
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 5,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isQuantityMode ? "Dynamic Quantity" : "Dynamic Discount",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF121319),
              ),
            ),
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: _isDynamic,
                onChanged: (v) => setState(() {
                  _isDynamic = v;
                  _selectAll = false;
                }),
                activeColor: const Color(0xFF75985E),
                activeTrackColor: const Color(0xFFB8D6A2),
                inactiveThumbColor: const Color(0xFFE0E0E0),
                inactiveTrackColor: const Color(0xFFF2F2F2),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            _buildGlobalPercentBox(isTablet),
            SizedBox(width: 8.w),
            buildActionButton("Select All", _toggleSelectAll, isTablet),
            SizedBox(width: 8.w),
            buildActionButton("Reset", _resetAll, isTablet),
          ],
        ),
        SizedBox(height: 6.h),
        Text(
          isQuantityMode
              ? "Apply this quantity to all selected items."
              : "Apply this discount to all selected items.",
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            color: const Color(0xFF74777F),
          ),
        ),
      ],
    ),
  );

  Widget _buildGlobalPercentBox(bool isTablet) => Container(
    width: isTablet ? 80.w : 70.w,
    height: 25.h,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(6.r),
      border: Border.all(color: const Color(0xFFDCDCDC)),
    ),
    child: Row(
      children: [
        SizedBox(
          width: isTablet ? 30.w : 42.w,
          child: TextField(
            controller: _globalCtrl,
            keyboardType: TextInputType.numberWithOptions(signed: true),
            textAlign: TextAlign.center,
            enabled: _isDynamic && _selectAll,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?[0-9]*')),
              TextInputFormatter.withFunction((oldValue, newValue) {
                if (newValue.text.isEmpty) return newValue;

                if (newValue.text.startsWith('-')) {
                  final withoutFirstMinus = newValue.text.substring(1);
                  if (withoutFirstMinus.contains('-')) {
                    return oldValue;
                  }
                  if (withoutFirstMinus.isNotEmpty &&
                      !RegExp(r'^[0-9]*$').hasMatch(withoutFirstMinus)) {
                    return oldValue;
                  }
                  return newValue;
                }
                if (!RegExp(r'^[0-9]*$').hasMatch(newValue.text)) {
                  return oldValue;
                }
                return newValue;
              }),
            ],
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 11.sp,
              fontWeight: FontWeight.w600,
              color: _isDynamic && _selectAll ? Colors.black : Colors.grey,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: "0",
            ),
            onChanged: (val) {
              int parsed = 0;
              try {
                parsed = int.parse(val);
              } catch (e) {
                if (val == "-" || val.isEmpty) {
                  _globalCtrl.text = val;
                  _globalCtrl.selection = TextSelection.fromPosition(
                    TextPosition(offset: val.length),
                  );
                  _globalValue = 0;
                  return;
                }
                parsed = 0;
              }

              int clamped = parsed;
              if (!isQuantityMode && clamped > 100) clamped = 100;
              if (!isQuantityMode && clamped < -100) clamped = -100;

              if (val != clamped.toString()) {
                _globalCtrl.text = clamped.toString();
                _globalCtrl.selection = TextSelection.fromPosition(
                  TextPosition(offset: clamped.toString().length),
                );
              }

              setState(() {
                _globalValue = clamped.toDouble();

                if (_isDynamic && _selectAll) {
                  for (int i = 0; i < widget.items.length; i++) {
                    if (widget.items[i].selected) {
                      if (isQuantityMode) {
                        widget.items[i].updateQty(clamped);
                      } else {
                        widget.items[i].updateDiscount(clamped.toDouble());
                      }

                      _controllers[i]!.text = clamped.toString();

                      _controllers[i]!.selection = TextSelection.fromPosition(
                        TextPosition(offset: clamped.toString().length),
                      );
                    }
                  }
                }
              });
            },
          ),
        ),
        Container(
          width: isTablet ? 22.w : 24.w,
          alignment: Alignment.center,
          child: Text(
            isQuantityMode ? "Qty" : "%",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildItem(FoodBeverageModel item, int index, bool isTablet) {
    final hasDiscount = !isQuantityMode && item.discountPercent > 0;
    final iconPath = isQuantityMode
        ? 'assets/images/quantity.png'
        : 'assets/images/discount.png';
    double discountedPrice =
        item.price - (item.price * (item.discountPercent / 100));
    double totalTaxPercentage = 0.0;
    if (item.taxmapping != null && item.taxmapping!.isNotEmpty) {
      totalTaxPercentage = item.taxmapping!.fold(
        0.0,
        (sum, e) => sum + e.percentage,
      );
    }

    double taxAmount = discountedPrice * totalTaxPercentage / 100;
    double discountedPricewithTax = discountedPrice + taxAmount;
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
           Checkbox(
                  value: item.selected,
                  activeColor: const Color(0xFF75985E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  side: BorderSide(
                    color: _isDynamic == true ? Color(0xFF75985E) : Colors.grey,
                    width: 1.5,
                  ),
                  onChanged: (val) {
                          setState(() {
                            item.selected = val ?? false;

                            if (val == true) {
                              if (!_selectedFoodBeverageIds.contains(
                                item.foodbeverageid,
                              )) {
                                _selectedFoodBeverageIds.add(
                                  item.foodbeverageid,
                                );
                              }

                              if (_isDynamic) {
                                final value = _globalValue.toInt();
                                if (isQuantityMode) {
                                  item.updateQty(value);
                                } else {
                                  item.updateDiscount(_globalValue);
                                }
                                _controllers[index]!.text = value.toString();
                              }
                            } else {
                              _selectedFoodBeverageIds.remove(
                                item.foodbeverageid,
                              );

                              if (isQuantityMode) {
                                item.updateQty(0);
                              } else {
                                item.updateDiscount(0.0);
                              }
                              _controllers[index]!.text = "0";
                            }

                            _selectAll =
                                _selectedFoodBeverageIds.length ==
                                widget.items.length;
                          });
                        }
                     ,
                )
             ,
          SizedBox(width: 8.w),
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: _buildImage(item),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF121319),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 3.h),
                Text(
                  item.category,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: const Color(0xFF74777F),
                  ),
                ),
                SizedBox(height: 5.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E8),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      color: const Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "₹ ${discountedPrice}",
                style: TextStyle(
                  color: const Color(0xFF3B7A57),
                  fontWeight: FontWeight.w700,
                  fontSize: isTablet ? 8.sp : 12.sp,
                ),
              ),
              if (hasDiscount)
                Text(
                  "₹ ${item.price.toStringAsFixed(0)}",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    color: const Color(0xFF9E9E9E),
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              SizedBox(height: 6.h),
              Container(
                width: isTablet ? 70.w : 70.w,
                height: isTablet ? 20.h : 25.h,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF2196F3)),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: isTablet ? 40.w : 44.w,
                      child: TextField(
                        controller: _controllers[index],

                        enabled: _filtered[index].selected,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.numberWithOptions(
                          signed: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^-?[0-9]*'),
                          ),
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            if (newValue.text.isEmpty) return newValue;

                            if (newValue.text.startsWith('-')) {
                              final withoutFirstMinus = newValue.text.substring(
                                1,
                              );
                              if (withoutFirstMinus.contains('-')) {
                                return oldValue;
                              }
                              if (withoutFirstMinus.isNotEmpty &&
                                  !RegExp(
                                    r'^[0-9]*$',
                                  ).hasMatch(withoutFirstMinus)) {
                                return oldValue;
                              }
                              return newValue;
                            }
                            if (!RegExp(r'^[0-9]*$').hasMatch(newValue.text)) {
                              return oldValue;
                            }
                            return newValue;
                          }),
                        ],
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: _filtered[index].selected
                              ? Colors.black
                              : Colors.grey,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          int parsed = 0;
                          try {
                            parsed = int.parse(val);
                          } catch (e) {
                            if (val == "-" || val.isEmpty) {
                              _controllers[index]!.text = val;
                              _controllers[index]!.selection =
                                  TextSelection.fromPosition(
                                    TextPosition(offset: val.length),
                                  );

                              if (isQuantityMode) {
                                item.updateQty(0);
                              } else {
                                item.updateDiscount(0.0);
                              }
                              return;
                            }
                            parsed = 0;
                          }

                          int clamped = parsed;
                          if (!isQuantityMode && clamped > 100) clamped = 100;
                          if (!isQuantityMode && clamped < -100) clamped = -100;

                          if (val != clamped.toString()) {
                            _controllers[index]!.text = clamped.toString();
                            _controllers[index]!
                                .selection = TextSelection.fromPosition(
                              TextPosition(offset: clamped.toString().length),
                            );
                          }

                          if (_isDynamic && _selectAll && item.selected) {
                            _globalCtrl.text = clamped.toString();
                            _globalValue = clamped.toDouble();
                          }

                          if (isQuantityMode) {
                            item.updateQty(clamped);
                          } else {
                            item.updateDiscount(clamped.toDouble());
                          }

                          if (_isDynamic && _selectAll) {
                            for (int i = 0; i < widget.items.length; i++) {
                              if (widget.items[i].selected) {
                                isQuantityMode
                                    ? widget.items[i].updateQty(clamped)
                                    : widget.items[i].updateDiscount(
                                        clamped.toDouble(),
                                      );
                                _controllers[i]!.text = clamped.toString();
                              }
                            }
                          }
                        },
                      ),
                    ),
                    Container(
                      width: isTablet ? 20.w : 22.w,
                      alignment: Alignment.center,
                      child: Image.asset(
                        iconPath,
                        width: isTablet ? 10.w : 14.w,
                        height: isTablet ? 10.h : 14.h,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
