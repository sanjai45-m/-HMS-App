import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/providers/food_beverage/create_food_item_provider.dart'
    show CreateFoodItemProvider;
import 'package:hms_backoffice/views/food_beverage/food_beverage_detail_screen.dart';
import 'package:hms_backoffice/views/food_beverage/food_beverage_management.dart';
import 'package:hms_backoffice/views/food_beverage/restaurant_api_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../../models/food/food_item_model.dart' as food_item;
import '../../models/food/food_type_model.dart';
import '../../models/food_beverage/food_beverage_model.dart';
import '../../models/food_beverage/update_food_item_model.dart';
import '../../models/food_category/food_category_model.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/food/food_type_provider.dart';
import '../../providers/food_category/food_category_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class UpdateFoodBeverageScreen extends StatefulWidget {
  final String initialName;
  final String initialPrice;
  final String initialcalories;
  final String initialFoodType;
  final List<food_item.FoodType> foodtype;
  final String initialFoodCategory;
  final String initialDescription;
  final String initialImage;
  final int foodbeverageid;
  final String foodstatus;
  final String restaurant;
  final double price;
  final double taxwithdiscountprice;
  final int quantity;
  final double discountPercent;
  final String createdon;
  final String lastupdatedon;
  final int? restaurantid;
  final List<ResponseTaxMapping>? initialTaxMappings;
  final bool isVegg;
  final bool canEditAndDelete;

  const UpdateFoodBeverageScreen({
    super.key,
    required this.initialName,
    required this.initialPrice,
    required this.initialFoodType,
    required this.initialFoodCategory,
    required this.initialDescription,
    required this.initialImage,
    required this.foodbeverageid,
    required this.initialcalories,
    required this.foodstatus,
    required this.price,
    required this.quantity,
    required this.discountPercent,
    required this.createdon,
    required this.lastupdatedon,
    required this.foodtype,
    required this.restaurant,
    required this.taxwithdiscountprice,
    this.restaurantid,
    this.initialTaxMappings,
    required this.isVegg,
    required this.canEditAndDelete,
  });

  @override
  State<UpdateFoodBeverageScreen> createState() =>
      _UpdateFoodBeverageScreenState();
}

class _UpdateFoodBeverageScreenState extends State<UpdateFoodBeverageScreen> {
  final TextEditingController _foodNameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _kcalController = TextEditingController();

  FoodType? _selectedFoodType;
  FoodCategoryModel? _selectedFoodCategory;
  XFile? _selectedImage;
  File? _selectedImageFile;
  bool _openFoodType = false;
  bool _openFoodCategory = false;
  bool foodbeveragestatus = true;
  List<AddOnTax> _selectedTaxes = [];
  List<int> _selectedTaxIds = [];
  bool _isVeg = false;

  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImages;
  bool _removeLogo = false;

  @override
  void initState() {
    super.initState();
    _isVeg = widget.isVegg;
    _foodNameController.text = widget.initialName;
    _priceController.text = widget.initialPrice;
    _descController.text = widget.initialDescription;
    _kcalController.text = widget.initialcalories;
    foodbeveragestatus = widget.foodstatus == 'Active' ? true : false;

    if (widget.initialTaxMappings != null) {
      _selectedTaxes = widget.initialTaxMappings!
          .map(
            (t) => AddOnTax(
              taxId: t.taxId,
              taxName: t.taxName,
              taxPercentage: t.percentage,
            ),
          )
          .toList();
      _selectedTaxIds = _selectedTaxes.map((t) => t.taxId).toList();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchFoodCategories();
      _fetchFoodTypes();
    });
  }

  // Add this method to validate and set initial food type after data loads
  void _validateAndSetInitialFoodType(List<FoodType> foodTypes) {
    if (_selectedFoodType != null && foodTypes.isNotEmpty) {
      final exists = foodTypes.any(
        (type) => type.foodTypeId == _selectedFoodType!.foodTypeId,
      );

      if (!exists && mounted) {
        setState(() {
          _selectedFoodType = null;
        });
      }
    }
  }

  Future<void> _fetchFoodCategories() async {
    final foodCategoryProvider = Provider.of<FoodCategoryProvider>(
      context,
      listen: false,
    );

    if (widget.restaurantid != null) {
      foodCategoryProvider.setRestaurantIds([widget.restaurantid!]);
    } else {
      if (foodCategoryProvider.restaurantIds.isNotEmpty) {
        await foodCategoryProvider.fetchAllFoodCategories();
      } else {
        try {
          final restaurantList =
              await RestaurantApiService.getRestaurantIdNameList();

          if (restaurantList.isNotEmpty) {
            final List<int> ids = restaurantList
                .map(
                  (e) => int.tryParse(e['restaurantId']?.toString() ?? '') ?? 0,
                )
                .where((id) => id != 0)
                .toList();

            if (ids.isNotEmpty) {
              foodCategoryProvider.setRestaurantIds(ids);
            }
          }
        } catch (e) {
          print("Error fetching restaurant IDs in Update Screen: $e");
        }
      }
    }
  }

  Future<void> _fetchFoodTypes() async {
    final foodTypeProvider = Provider.of<FoodTypeProvider>(
      context,
      listen: false,
    );
    await foodTypeProvider.fetchAllFoodTypes();
  }

  Future<void> _pickImage() async {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = image;
        _selectedImageFile = File(image.path);
        _removeLogo = false;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageFile = null;

      if (widget.initialImage != 'null' && widget.initialImage.isNotEmpty) {
        _removeLogo = true;
      }
    });
  }

  void _setInitialFoodCategory(List<FoodCategoryModel> categories) {
    if (_selectedFoodCategory == null &&
        widget.initialFoodCategory.isNotEmpty) {
      FoodCategoryModel? foundCategory;

      try {
        foundCategory = categories.firstWhere(
          (category) =>
              category.foodCategoryName.toLowerCase() ==
              widget.initialFoodCategory.toLowerCase(),
        );
      } catch (e) {
        try {
          foundCategory = categories.firstWhere(
            (category) => category.foodCategoryName.toLowerCase().contains(
              widget.initialFoodCategory.toLowerCase(),
            ),
          );
        } catch (e) {
          try {
            final initialId = int.tryParse(widget.initialFoodCategory);
            if (initialId != null) {
              foundCategory = categories.firstWhere(
                (category) => category.foodCategoryId == initialId,
              );
            }
          } catch (e) {
            foundCategory = categories.isNotEmpty ? categories.first : null;
          }
        }
      }

      if (foundCategory != null && foundCategory.foodCategoryId != 'null') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedFoodCategory = foundCategory;
            });
          }
        });
      }
    }
  }

  void _setInitialFoodType(List<FoodType> foodTypes) {
    if (_selectedFoodType == null &&
        widget.initialFoodType.isNotEmpty &&
        foodTypes.isNotEmpty) {
      FoodType? foundFoodType;

      try {
        foundFoodType = foodTypes.firstWhere(
          (type) =>
              type.foodTypeName.toLowerCase() ==
              widget.initialFoodType.toLowerCase(),
        );
      } catch (e) {
        try {
          final initialId = int.tryParse(widget.initialFoodType);
          if (initialId != null) {
            foundFoodType = foodTypes.firstWhere(
              (type) => type.foodTypeId == initialId,
            );
          }
        } catch (e) {
          foundFoodType = foodTypes.isNotEmpty ? foodTypes.first : null;
        }
      }

      if (foundFoodType != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedFoodType = foundFoodType;
            });
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('Food Beverage restaurant name: ${widget.restaurant}');
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FoodBeverageDetailScreen(
                imageAsset: widget.initialImage,
                name: widget.initialName,
                restaurant: widget.restaurant,
                status: widget.foodstatus,
                price: widget.price,
                discountPercent: widget.discountPercent,
                quantity: widget.quantity,
                category: widget.initialFoodCategory,
                description: widget.initialDescription,
                createdon: widget.createdon,
                lastupdatedon: widget.lastupdatedon,
                foodtype: widget.foodtype,
                foodbeverageid: widget.foodbeverageid,
                taxwithdiscountprice: widget.taxwithdiscountprice,
                calories: widget.initialcalories,
                isVegg: widget.isVegg,
                canEditAndDelete: widget.canEditAndDelete,
              ),
            ),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final bool isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: _buildAppBar(isTablet),
            body: _buildBody(isTablet),
            bottomNavigationBar: _buildSaveButton(isTablet),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isTablet) {
    return GradientAppBar(
      title: "Update Food & Beverages",
      onBack: () => Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => FoodBeverageDetailScreen(
            imageAsset: widget.initialImage,
            name: widget.initialName,
            restaurant: widget.restaurant,
            status: widget.foodstatus,
            price: widget.price,
            discountPercent: widget.discountPercent,
            quantity: widget.quantity,
            category: widget.initialFoodCategory,
            description: widget.initialDescription,
            createdon: widget.createdon,
            lastupdatedon: widget.lastupdatedon,
            foodtype: widget.foodtype,
            foodbeverageid: widget.foodbeverageid,
            taxwithdiscountprice: widget.taxwithdiscountprice,
            calories: widget.initialcalories,
            isVegg: widget.isVegg,
            canEditAndDelete: widget.canEditAndDelete,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(bool isTablet) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 24.w : 18.w,
        vertical: isTablet ? 24.h : 18.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Update this food or beverage item to keep menu data accurate.",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: const Color(0xFF4A4A4A),
              height: 1.35,
            ),
          ),
          SizedBox(height: isTablet ? 22.h : 16.h),
          _buildMainCard(isTablet),
          SizedBox(height: isTablet ? 22.h : 16.h),

          _buildApplicableTaxesCard(isTablet),

          SizedBox(height: isTablet ? 140.h : 100.h),
        ],
      ),
    );
  }

  Widget _buildApplicableTaxesCard(bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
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
                "Applicable Taxes",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
              GestureDetector(
                onTap: _openTaxSheet,
                child: Container(
                  width: isTablet ? 17.w : 26.w,
                  height: isTablet ? 17.h : 26.h,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD43C3C),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add,
                    size: isTablet ? 12 : 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          _selectedTaxes.isEmpty
              ? Text(
                  "No taxes have been applied",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF6B6B6B),
                  ),
                )
              : Wrap(
                  spacing: 10.w,
                  runSpacing: 8.h,
                  children: _selectedTaxes.map((tax) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 8.w : 10.w,
                        vertical: isTablet ? 4.h : 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF8FA),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tax.taxName,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xFF2D2D2D),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: isTablet ? 4.w : 6.w),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTaxIds.remove(tax.taxId);
                                _selectedTaxes.remove(tax);
                              });
                            },
                            child: CircleAvatar(
                              radius: isTablet ? 7.r : 10.r,
                              backgroundColor: Color(0xFF4B8C96),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 9 : 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }

  void _openTaxSheet() {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }
    bool isTablet = ScreenUtil().screenWidth > 600;
    final Set<int> tempSelectedIds = _selectedTaxIds.toSet();
    final Set<AddOnTax> tempSelectedTaxes = _selectedTaxes.toSet();
    final _searchController = TextEditingController();

    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Consumer<TaxProvider>(
              builder: (context, taxProvider, child) {
                final taxes = taxProvider.activeTaxes;
                List<TaxModel> filteredTaxes = List.from(taxes);
                final isLoading = taxProvider.isLoading;
                if (taxes.isEmpty && !isLoading) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    taxProvider.fetchTaxes(context: context);
                  });
                }

                return StatefulBuilder(
                  builder: (context, setSheetState) {
                    void filterTaxes(String query) {
                      setSheetState(() {
                        if (query.isEmpty) {
                          filteredTaxes = List.from(taxes);
                        } else {
                          filteredTaxes = taxes
                              .where(
                                (tax) => tax.taxName.toLowerCase().contains(
                                  query.toLowerCase(),
                                ),
                              )
                              .toList();
                        }
                      });
                    }

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            margin: EdgeInsets.symmetric(
                              vertical: isTablet ? 6.h : 10.h,
                            ),
                            width: isTablet ? 30.w : 45.w,
                            height: isTablet ? 4.h : 5.h,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 12.w : 16.w,
                              vertical: isTablet ? 4.h : 6.h,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Select Applicable Taxes",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF2D2D2D),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Icon(
                                    Icons.close,
                                    size: isTablet ? 17 : 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1.h, color: Colors.grey.shade200),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              isTablet ? 12.w : 16.w,
                              isTablet ? 6.h : 10.h,
                              isTablet ? 12.w : 16.w,
                              isTablet ? 4.h : 6.h,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: isTablet ? 28.h : 34.h,
                                    child: TextField(
                                      controller: _searchController,
                                      onChanged: filterTaxes,
                                      decoration: InputDecoration(
                                        hintText: 'Search for taxes...',
                                        hintStyle: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.grey.shade500,
                                        ),
                                        prefixIcon: Icon(
                                          Icons.search,
                                          size: isTablet ? 12.w : 18.w,
                                          color: Colors.grey.shade600,
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 8.h,
                                          horizontal: 12.w,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF75985E),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                GestureDetector(
                                  onTap: () => setSheetState(() {
                                    bool allSelected =
                                        tempSelectedIds.length == taxes.length;
                                    if (allSelected) {
                                      tempSelectedIds.clear();
                                      tempSelectedTaxes.clear();
                                    } else {
                                      tempSelectedIds.addAll(
                                        taxes.map((tax) => tax.taxId),
                                      );
                                      tempSelectedTaxes.addAll(
                                        taxes.map(
                                          (tax) => AddOnTax(
                                            taxId: tax.taxId,
                                            taxName: tax.taxName,
                                            taxPercentage: tax.percentage,
                                          ),
                                        ),
                                      );
                                    }
                                  }),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 8.w : 12.w,
                                      vertical: isTablet ? 5.h : 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          tempSelectedIds.length == taxes.length
                                          ? const Color(0xFF75985E)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(5.r),
                                      border: Border.all(
                                        color:
                                            tempSelectedIds.length ==
                                                taxes.length
                                            ? const Color(0xFF75985E)
                                            : Colors.black,
                                      ),
                                    ),
                                    child: Text(
                                      "Select All",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            tempSelectedIds.length ==
                                                taxes.length
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isLoading)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: CircularProgressIndicator(
                                color: const Color(0xFF75985E),
                                strokeWidth: 2.w,
                              ),
                            )
                          else if (filteredTaxes.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: isTablet ? 24.w : 40.w,
                                    color: Colors.grey.shade400,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'No taxes available',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Add taxes in tax management first',
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: 300.h),
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: const ClampingScrollPhysics(),
                                itemCount: filteredTaxes.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  color: Colors.grey.shade200,
                                ),
                                itemBuilder: (context, index) {
                                  final tax = filteredTaxes[index];
                                  final isSelected = tempSelectedIds.contains(
                                    tax.taxId,
                                  );

                                  return InkWell(
                                    onTap: () {
                                      setSheetState(() {
                                        if (isSelected) {
                                          tempSelectedIds.remove(tax.taxId);
                                          tempSelectedTaxes.removeWhere(
                                            (t) => t.taxId == tax.taxId,
                                          );
                                        } else {
                                          tempSelectedIds.add(tax.taxId);
                                          tempSelectedTaxes.add(
                                            AddOnTax(
                                              taxId: tax.taxId,
                                              taxName: tax.taxName,
                                              taxPercentage: tax.percentage,
                                            ),
                                          );
                                        }
                                      });
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isTablet ? 12.w : 16.w,
                                        vertical: isTablet ? 6.h : 10.h,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: isTablet ? 14.w : 20.w,
                                            height: isTablet ? 14.h : 20.h,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                              border: Border.all(
                                                color: isSelected
                                                    ? const Color(0xFF75985E)
                                                    : const Color(0xFFCBD5E1),
                                                width: 1.4,
                                              ),
                                              color: isSelected
                                                  ? const Color(0xFF75985E)
                                                  : Colors.white,
                                            ),
                                            child: isSelected
                                                ? Icon(
                                                    Icons.check,
                                                    size: isTablet ? 12 : 14,
                                                    color: Colors.white,
                                                  )
                                                : null,
                                          ),
                                          SizedBox(
                                            width: isTablet ? 8.w : 12.w,
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tax.taxName,
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.sp,
                                                    color: const Color(
                                                      0xFF2D2D2D,
                                                    ),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  "${tax.percentage.toStringAsFixed(1)}%",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 7.sp
                                                        : 11.sp,
                                                    color: const Color(
                                                      0xFF667085,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          Divider(height: 1.h, color: Colors.grey.shade200),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 12.w : 16.w,
                              vertical: isTablet ? 8.h : 12.h,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedTaxIds = tempSelectedIds.toList();
                                  _selectedTaxes = tempSelectedTaxes.toList();
                                });
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 30.h : 40.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Done",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  String _convertTaxesToJson() {
    // final taxIdsList = _selectedTaxIds.map((id) => {'taxId': id}).toList();
    return json.encode(_selectedTaxIds);
  }

  Widget _buildMainCard(bool isTablet) {
    return Consumer2<FoodCategoryProvider, FoodTypeProvider>(
      builder: (context, foodCategoryProvider, foodTypeProvider, child) {
        final activeCategories = foodCategoryProvider.foodCategories
            .where((foodcat) => foodcat.restaurantName == widget.restaurant)
            .toList();
        if (activeCategories != null &&
            !activeCategories.contains(_selectedFoodCategory)) {
          _selectedFoodCategory = null;
        }
        final isLoadingCategories = foodCategoryProvider.isLoading;

        final foodTypes = foodTypeProvider.foodTypes;
        final isLoadingFoodTypes = foodTypeProvider.isLoading;
        final foodTypeError = foodTypeProvider.errorMessage;

        if (!isLoadingCategories &&
            activeCategories.isNotEmpty &&
            _selectedFoodCategory == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _setInitialFoodCategory(activeCategories);
          });
        }

        if (!isLoadingFoodTypes &&
            foodTypes.isNotEmpty &&
            _selectedFoodType == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _setInitialFoodType(foodTypes);
          });
        }

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 20.w : 16.w,
            vertical: isTablet ? 22.h : 18.h,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: isTablet ? 6 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildLabelFieldWithIcon(
                label: "Food Name",
                hint: "--Enter Food Name--",
                controller: _foodNameController,
                iconPath: "assets/images/foodname.png",
                isRequired: true,
              ),
              SizedBox(height: isTablet ? 18.h : 5.h),

              _buildFoodTypeDropdown(
                isTablet,
                foodTypeProvider,
                foodTypes,
                isLoadingFoodTypes,
                foodTypeError,
              ),
              SizedBox(height: isTablet ? 18.h : 5.h),
              isLoadingCategories
                  ? _buildLoadingFoodCategory(isTablet, "Food Category")
                  : activeCategories.isEmpty
                  ? _buildNoCategoriesAvailable(isTablet, "Food Category")
                  : buildDropdownWithIcon<FoodCategoryModel>(
                      label: "Food Category",
                      iconPath: "assets/images/foodcategory.png",
                      hint: "Select",
                      value: _selectedFoodCategory,
                      items: _removeDuplicateFoodCategories(activeCategories),
                      isRequired: true,
                      showField: _openFoodCategory,
                      width: isTablet ? 180.w : 160.w,
                      onTapToggle: () {
                        setState(() {
                          _openFoodCategory = !_openFoodCategory;
                          _openFoodType = false;
                        });
                      },
                      onChanged: (v) {
                        setState(() {
                          _selectedFoodCategory = v;
                          _openFoodCategory = false;
                        });
                      },
                      getItemLabel: (v) => v.foodCategoryName ?? '',
                    ),

              buildLabelFieldWithIcon(
                label: "Price",
                hint: "--Enter--",
                controller: _priceController,
                iconPath: "assets/images/price.png",
                keyboardType: TextInputType.number,
                isRequired: true,
              ),
              buildLabelFieldWithIcon(
                label: "Calories (Kcal)",
                hint: "--Enter Calories--",
                controller: _kcalController,
                iconPath: "assets/images/veg_icon.png",
                keyboardType: TextInputType.number,
                isRequired: false,
              ),
              SizedBox(height: isTablet ? 18.h : 12.h),
              _buildToggleField(
                isTablet: isTablet,
                label: "Vegetarian",
                value: _isVeg,
                onChanged: (value) {
                  setState(() {
                    _isVeg = value;
                  });
                },
                isrequired: true,
                iconPath: "assets/images/veg_icon.png",
                trueText: "Vegetarian",
                falseText: "Non-Vegetarian",
              ),

              SizedBox(height: isTablet ? 18.h : 12.h),
              Row(
                children: [
                  Image.asset(
                    "assets/images/status.png",
                    width: isTablet ? 14.w : 22.w,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      "Status",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: 0.9,
                    child: Switch(
                      value: foodbeveragestatus,
                      activeColor: Colors.white,
                      activeTrackColor: const Color.fromARGB(255, 14, 105, 240),
                      inactiveThumbColor: const Color.fromARGB(
                        255,
                        173,
                        163,
                        163,
                      ),
                      inactiveTrackColor: const Color(0xFFE0E0E0),
                      trackOutlineColor: WidgetStateProperty.all(
                        Colors.transparent,
                      ),
                      splashRadius: 0,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (v) => setState(() => foodbeveragestatus = v),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              _buildImageSection(isTablet),
              if (_pickedImages != null || widget.initialImage.isNotEmpty)
                SizedBox(height: isTablet ? 18.h : 12.h),

              buildCommonDescriptionField(
                controller: _descController,
                label: "Description",
                hint: "Eg: High-speed Wi-Fi available in all rooms.",
                isRequired: false,
              ),
            ],
          ),
        );
      },
    );
  }

  List<FoodCategoryModel> _removeDuplicateFoodCategories(
    List<FoodCategoryModel> categories,
  ) {
    final seen = <int>{};
    return categories.where((category) {
      if (category.foodCategoryId == 'null') return false;
      return seen.add(category.foodCategoryId);
    }).toList();
  }

  List<FoodType> _removeDuplicateFoodTypes(List<FoodType> foodTypes) {
    final ids = <int>{};
    return foodTypes.where((type) {
      // Check for null or invalid IDs
      if (type.foodTypeId == null) return false;
      return ids.add(
        type.foodTypeId,
      ); // Returns false if ID already exists in the set
    }).toList();
  }

  Widget _buildToggleField({
    required bool isTablet,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    required String iconPath,
    required String trueText,
    required String falseText,
    required bool isrequired,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF303030),
              ),
            ),
            SizedBox(width: 5.w),
            isrequired == true
                ? Text(
                    "*",
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: Color(0xffEF4444),
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                  )
                : Container(),
          ],
        ),
        SizedBox(height: isTablet ? 6.h : 6.h),
        Container(
          height: isTablet ? 35.h : 44.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Row(
            children: [
              Image.asset(
                iconPath,
                width: isTablet ? 14.w : 18.w,
                height: isTablet ? 14.h : 18.h,
                color: Colors.grey.shade400,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  value ? trueText : falseText,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: const Color(0xFF303030),
                  ),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: const Color(0xFF75985E),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFoodTypeDropdown(
    bool isTablet,
    FoodTypeProvider foodTypeProvider,
    List<FoodType> foodTypes,
    bool isLoading,
    String? error,
  ) {
    if (error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Food Type",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF303030),
            ),
          ),
          SizedBox(height: isTablet ? 8.h : 6.h),
          Container(
            height: isTablet ? 52.h : 44.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: Colors.red.shade300),
            ),
            child: Row(
              children: [
                Image.asset(
                  "assets/images/foodcategory.png",
                  width: isTablet ? 14.w : 18.w,
                  height: isTablet ? 14.h : 18.h,
                  color: Colors.grey.shade400,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    "Error loading food types: $error",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: Colors.red.shade600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (isLoading) {
      return _buildLoadingFoodCategory(isTablet, "Food Type");
    }

    if (foodTypes.isEmpty) {
      return _buildNoCategoriesAvailable(isTablet, "Food Type");
    }

    final uniqueFoodTypes = _removeDuplicateFoodTypes(foodTypes);

    if (_selectedFoodType != null) {
      final exists = uniqueFoodTypes.any(
        (type) => type.foodTypeId == _selectedFoodType!.foodTypeId,
      );
      if (!exists) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedFoodType = null;
            });
          }
        });
      }
    }

    return buildDropdownWithIcon<FoodType>(
      label: "Food Type",
      iconPath: "assets/images/foodcategory.png",
      hint: "Select",
      value: _selectedFoodType,
      items: uniqueFoodTypes,
      isRequired: true,
      showField: _openFoodType,
      onTapToggle: () {
        setState(() {
          _openFoodType = !_openFoodType;
          _openFoodCategory = false;
        });
      },
      onChanged: (v) {
        setState(() {
          _selectedFoodType = v;
          _openFoodType = false;
        });
      },
      getItemLabel: (v) => v?.foodTypeName ?? '',
    );
  }

  Widget _buildLoadingFoodCategory(bool isTablet, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF303030),
          ),
        ),
        SizedBox(height: isTablet ? 8.h : 6.h),
        Container(
          height: isTablet ? 35.h : 44.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Row(
            children: [
              Image.asset(
                "assets/images/foodcategory.png",
                width: isTablet ? 22.w : 18.w,
                height: isTablet ? 22.h : 18.h,
                color: Colors.grey.shade400,
              ),
              SizedBox(width: 12.w),
              SizedBox(
                width: 18.w,
                height: 18.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoCategoriesAvailable(bool isTablet, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF303030),
          ),
        ),
        SizedBox(height: isTablet ? 8.h : 6.h),
        Container(
          height: isTablet ? 35.h : 44.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Row(
            children: [
              Image.asset(
                "assets/images/foodcategory.png",
                width: isTablet ? 22.w : 18.w,
                height: isTablet ? 22.h : 18.h,
                color: Colors.grey.shade400,
              ),
              SizedBox(width: 12.w),
              Text(
                "No $label available",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageSection(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              "Upload Image",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF303030),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),

        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: isTablet ? 35.h : 45.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: const Color(0xFFE0E0E0)),
              color: Colors.white,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  "assets/images/organize_addattachment.png",
                  width: isTablet ? 14.w : 18.w,
                  height: isTablet ? 14.h : 18.h,
                  color: const Color(0xFF75985E),
                ),
                SizedBox(width: 8.w),
                Text(
                  "Add Attachment",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 10.h),
        if (_selectedImage != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.file(
                  File(_selectedImage!.path),
                  width: isTablet ? 50.w : 80.w,
                  height: isTablet ? 50.h : 80.h,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: _removeImage,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: isTablet ? 8.sp : 12.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          )
        else if (!_removeLogo &&
            widget.initialImage != 'null' &&
            widget.initialImage.isNotEmpty)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: _buildExistingImage(widget.initialImage, isTablet),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: _removeImage,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: isTablet ? 8.sp : 12.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildExistingImage(String path, bool isTablet) {
    print('');
    ImageProvider provider;
    if (path.contains("assets/")) {
      provider = AssetImage(path);
    } else {
      provider = NetworkImage('${path}'.trim());
    }

    return Image(
      image: provider,
      width: isTablet ? 50.w : 80.w,
      height: isTablet ? 50.h : 80.h,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: isTablet ? 50.w : 80.w,
          height: isTablet ? 50.h : 80.h,
          color: Colors.grey[200],
          child: const Icon(Icons.business, color: Colors.grey),
        );
      },
    );
  }

  void _saveFoodItem() async {
    if (!_validateForm()) return;

    final price = double.tryParse(_priceController.text.trim());
    if (price == null) {
      ToastService.showError(context, "Please enter a valid price");
      return;
    }
    print('Selected Image File: $_selectedImageFile');
    print('Remove Logo: $_removeLogo');

    final foodItem = UpdateFoodItemModel(
      foodCategoryId: _selectedFoodCategory!.foodCategoryId,
      foodName: _foodNameController.text.trim(),
      kcal: double.tryParse(_kcalController.text.trim()) ?? 0,
      price: price,
      description: _descController.text.trim(),
      isVeg: _isVeg,
      isActive: foodbeveragestatus,
      foodTypeIds: [_selectedFoodType!.foodTypeId],
      restaurantTaxJson: _convertTaxesToJson(),
      roomServiceTaxes: "[]",
      Image: _selectedImageFile,
      DeleteImage: _removeLogo,
    );

    foodItem.printDebugInfo();

    final createFoodProvider = Provider.of<CreateFoodItemProvider>(
      context,
      listen: false,
    );

    final success = await createFoodProvider.updateFooditem(
      foodItem,
      widget.foodbeverageid,
      context,
    );
    if (success) {
      ToastService.showSuccess(
        context,
        createFoodProvider.successMessage ??
            "Food / Beverage Updated Successfully",
      );

      Future.delayed(const Duration(milliseconds: 1), () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodBeverageManagementScreen(),
          ),
        );
      });
    } else {
      ToastService.showError(
        context,
        createFoodProvider.errorMessage ?? "Failed to update food item",
      );
    }
  }

  bool _validateForm() {
    if (_foodNameController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter food name");
      return false;
    }

    if (_selectedFoodType == null) {
      ToastService.showError(context, "Please select food type");
      return false;
    }

    if (_selectedFoodCategory == null) {
      ToastService.showError(context, "Please select food category");
      return false;
    }

    if (_priceController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter price");
      return false;
    }

    return true;
  }

  Widget _buildSaveButton(bool isTablet) {
    return Consumer<CreateFoodItemProvider>(
      builder: (context, createFoodProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
              child: GestureDetector(
                onTap: createFoodProvider.isLoading ? null : _saveFoodItem,
                child: Container(
                  height: isTablet ? 30.h : 38.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: createFoodProvider.isLoading
                        ? Colors.grey.shade400
                        : const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: createFoodProvider.isLoading
                      ? SizedBox(
                          width: isTablet ? 24.w : 20.w,
                          height: isTablet ? 24.w : 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          "Save Food & Beverages",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 14.sp,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
