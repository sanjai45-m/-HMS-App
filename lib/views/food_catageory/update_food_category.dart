import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/food_catageory/food_category_detail.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/food_category/food_category_model.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/food_category/update_food_category_provider.dart';
import '../../providers/restaurant/restaurant_details_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';
import 'food_category_management_screen.dart';

class UpdateFoodCategoryScreen extends StatefulWidget {
  final FoodCategoryModel foodCategory;
  final bool canEditAndDelete;
  const UpdateFoodCategoryScreen({
    super.key,
    required this.foodCategory,
    required this.canEditAndDelete,
  });

  @override
  State<UpdateFoodCategoryScreen> createState() =>
      _UpdateFoodCategoryScreenState();
}

class _UpdateFoodCategoryScreenState extends State<UpdateFoodCategoryScreen> {
  late TextEditingController _categoryController;
  late TextEditingController _descController;

  String? _selectedRestaurant;
  int? _selectedRestaurantId;
  bool _restaurantDropdownOpen = false;
  bool _status = true;
  String? _descriptionError;

  XFile? _pickedImage;
  final ImagePicker _picker = ImagePicker();

  final UpdateFoodCategoryProvider _updateProvider =
      UpdateFoodCategoryProvider();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _categoryController = TextEditingController(
      text: widget.foodCategory.foodCategoryName,
    );
    _descController = TextEditingController(
      text: widget.foodCategory.description,
    );
    _status = widget.foodCategory.status;
    _selectedRestaurant = widget.foodCategory.restaurantName;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRestaurants();
    });


    _updateProvider.addListener(_onProviderUpdate);
  }

  Future<void> _loadRestaurants() async {
    final restaurantProvider = Provider.of<RestaurantDetailsProvider>(
      context,
      listen: false,
    );
    final branchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );

    String? branchId;
    if (branchProvider.hasSelectedBranch) {
      branchId = branchProvider.selectedBranchId;
    }

    await restaurantProvider.fetchAllRestaurantDetails(
      context: context,
      branchId: branchId,
    );
  }

  void _onProviderUpdate() {
    if (_updateProvider.isLoading != _isLoading) {
      setState(() {
        _isLoading = _updateProvider.isLoading;
      });
    }

    if (_updateProvider.successMessage != null) {
      ToastService.showSuccess(context, _updateProvider.successMessage!);
      _navigateToManagementScreen();
    }

    if (_updateProvider.errorMessage != null) {
      ToastService.showError(context, _updateProvider.errorMessage!);
    }
  }

  void _navigateToManagementScreen() {
    Future.delayed(const Duration(milliseconds: 1500), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const FoodCategoryManagementScreen()),
      );
    });
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _descController.dispose();
    _updateProvider.removeListener(_onProviderUpdate);
    _updateProvider.resetMessages();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (file != null) {
        setState(() => _pickedImage = file);
      }
    } catch (e) {
      ToastService.showError(context, "Failed to pick image: ${e.toString()}");
    }
  }

  Widget _buildDescriptionFieldWithCounter() {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildRequiredlabel("Description", false),
        SizedBox(height: 6.h),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(4.r),
            border: Border.all(
              color: _descController.text.length > 250
                  ? Colors.red
                  : Colors.transparent,
              width: 1.3.w,
            ),
          ),
          child: Column(
            children: [
              TextFormField(
                controller: _descController,
                maxLines: 3,
                maxLength: 250,
                onChanged: (value) {
                  setState(() {});
                },
                style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                decoration: InputDecoration(
                  hintText: "Eg: High-speed Wi-Fi available in all rooms.",
                  counterText: '',
                  hintStyle: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xff727A84),
                    fontWeight: FontWeight.w400,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: 12.w, bottom: 8.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      "${_descController.text.length}/250",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: _descController.text.length > 250
                            ? Colors.red
                            : Colors.grey,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (_descController.text.length > 250)
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: Text(
              "Cannot exceed 250 characters",
              style: TextStyle(
                color: Colors.red,
                fontSize: isTablet ? 7.sp : 11.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _updateFoodCategory() async {
    final restaurantProvider = Provider.of<RestaurantDetailsProvider>(
      context,
      listen: false,
    );

    // Validate required fields
    if (_categoryController.text.isEmpty) {
      ToastService.showError(context, "Food Category Name is required");
      return;
    }

    if (_selectedRestaurant == null || _selectedRestaurant!.isEmpty) {
      ToastService.showError(context, "Restaurant Name is required");
      return;
    }

    // Get restaurant ID from name
    final restaurantMap = restaurantProvider.getRestaurantNameIdMap();
    final restaurantId = restaurantMap[_selectedRestaurant];

    if (restaurantId == null) {
      ToastService.showError(context, "Invalid restaurant selected");
      return;
    }
    if (_descController.text.length > 250) {
      ToastService.showError(
        context,
        "Description cannot exceed 250 characters",
      );
      return;
    }
    // Convert XFile? to File? before passing it to the provider.
    final imageFile = _pickedImage != null ? File(_pickedImage!.path) : null;

    final success = await _updateProvider.updateFoodCategory(
      foodCategoryId: widget.foodCategory.foodCategoryId,
      foodCategoryName: _categoryController.text.trim(),
      restaurantId: restaurantId,
      description: _descController.text.trim(),
      status: _status,
      image: imageFile,
    );

    if (!success && _updateProvider.errorMessage == null) {
      ToastService.showError(context, "Failed to update food category");
    }
  }

  Widget _buildStatusToggle() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/status.png',
                width: 20.w,
                height: 20.h,
                color: const Color(0xFF75985E),
              ),
              SizedBox(width: 12.w),
              Text(
                "Status",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF374151),
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                "*",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: _status,
              onChanged: (value) {
                setState(() {
                  _status = value;
                });
              },
              activeColor: const Color(0xFF75985E),
              activeTrackColor: const Color(0xFF75985E).withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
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
              builder: (context) => FoodCategoryDetailScreen(
                foodCategory: widget.foodCategory,
                hotelAsset: widget.foodCategory.imageUrl,
                canEditAndDelete: widget.canEditAndDelete,
              ),
            ),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: GradientAppBar(
              title: "Update Food Category",
              onBack: () => Navigator.pop(context),
            ),
            body: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 18.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Manage food categories to keep your restaurant menu organized and easy to navigate.",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: const Color(0xFF4A4A4A),
                            height: 1.35,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 18.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Upload Image Section
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: _pickImage,
                                    child: Container(
                                      width: isTablet ? 50.w : 56.w,
                                      height: isTablet ? 50.w : 56.w,
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(
                                          255,
                                          235,
                                          237,
                                          235,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        child: _pickedImage != null
                                            ? Image.file(
                                                File(_pickedImage!.path),
                                                fit: BoxFit.cover,
                                              )
                                            : (widget
                                                      .foodCategory
                                                      .fullImageUrl
                                                      .isNotEmpty
                                                  ? Image.network(
                                                      widget
                                                          .foodCategory
                                                          .fullImageUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) {
                                                            // Fallback if the network image fails to load
                                                            return const Icon(
                                                              Icons.fastfood,
                                                              size: 30,
                                                              color:
                                                                  Colors.grey,
                                                            );
                                                          },
                                                    )
                                                  : const Icon(
                                                      Icons.fastfood,
                                                      size: 30,
                                                      color: Colors.grey,
                                                    )),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      GestureDetector(
                                        onTap: _pickImage,
                                        child: Container(
                                          width: isTablet ? 50.w : 58.w,
                                          height: isTablet ? 30.h : 24.h,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFDFDFDF),
                                            ),
                                          ),
                                          child: Text(
                                            "Upload",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 11.sp,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF4B5563),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        "PNG/JPEG (Max 5mb)",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 11.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF75985E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),

                              Consumer<RestaurantDetailsProvider>(
                                builder: (context, restaurantProvider, _) {
                                  final restaurantMap = restaurantProvider
                                      .getRestaurantNameIdMap();
                                  final restaurantNames = restaurantMap.keys
                                      .toList();

                                  print('Restaurant count in Update: ${restaurantNames.length}',);

                                  print(
                                    'Selected restaurant: $_selectedRestaurant',
                                  );
                                  print(
                                    'Available restaurants: $restaurantNames',
                                  );

                                  if (restaurantProvider.isLoading) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }

                                  if (restaurantProvider.errorMessage != null) {
                                    return Text(
                                      'Error: ${restaurantProvider.errorMessage}',
                                      style: const TextStyle(color: Colors.red),
                                    );
                                  }

                                  if (restaurantNames.isEmpty) {
                                    return Text(
                                      'No restaurants available',
                                      style: TextStyle(
                                        fontSize: isTablet ? 9.sp : 12.sp,
                                        color: Colors.grey,
                                      ),
                                    );
                                  }

                                  if (_selectedRestaurant != null &&
                                      !restaurantNames.contains(
                                        _selectedRestaurant,
                                      )) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                          setState(() {
                                            _selectedRestaurant = null;
                                          });
                                        });
                                  }

                                  return buildDropdownWithIcon<String>(
                                    width: isTablet ? 200.w : 100.w,

                                    label: "Restaurant Name",
                                    iconPath: "assets/images/foodcategory.png",
                                    hint: "Select Restaurant",
                                    value: _selectedRestaurant,
                                    items: restaurantNames,
                                    isRequired: true,
                                    onChanged: (v) {
                                      setState(() {
                                        _selectedRestaurant = v;
                                        _restaurantDropdownOpen = false;
                                      });
                                    },
                                    getItemLabel: (v) => v,
                                    showField: _restaurantDropdownOpen,
                                    onTapToggle: () {
                                      setState(
                                        () => _restaurantDropdownOpen =
                                            !_restaurantDropdownOpen,
                                      );
                                    },
                                  );
                                },
                              ),

                              SizedBox(height: 8.h),
                              buildLabelFieldWithIcon(
                                label: "Food Category Name",
                                hint: "--Enter Name--",
                                controller: _categoryController,
                                iconPath: "assets/images/foodcategory.png",
                                isRequired: true,
                              ),
                              SizedBox(height: 16.h),
                              _buildDescriptionFieldWithCounter(),

                              SizedBox(height: 16.h),
                              _buildStatusToggle(),
                            ],
                          ),
                        ),
                        SizedBox(height: 100.h),
                      ],
                    ),
                  ),
                  if (_isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.3),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),
            bottomNavigationBar: Container(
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
                    onTap: _isLoading ? null : _updateFoodCategory,
                    child: Container(
                      height: isTablet ? 30.h : 38.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _isLoading
                            ? Colors.grey
                            : const Color(0xFF75985E),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              "Update Food Category",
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
            ),
          );
        },
      ),
    );
  }
}
