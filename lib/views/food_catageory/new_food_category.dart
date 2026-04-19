import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../providers/restaurant/restaurant_details_provider.dart';
import '../../providers/food_category/create_food_category_provider.dart';
import '../../widgets/new_label_fields.dart';
import 'food_category_management_screen.dart';

class NewFoodCategoryScreen extends StatefulWidget {
  const NewFoodCategoryScreen({super.key});

  @override
  State<NewFoodCategoryScreen> createState() => _NewFoodCategoryScreenState();
}

class _NewFoodCategoryScreenState extends State<NewFoodCategoryScreen> {
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  String? _selectedRestaurant;
  int? _selectedRestaurantId;
  bool _restaurantDropdownOpen = false;


  XFile? _pickedImage;
  ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRestaurants();
    });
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

  @override
  void dispose() {
    _categoryController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _pickedImage = file);
    }
  }

  Future<void> _submitForm() async {
    final createProvider = Provider.of<CreateFoodCategoryProvider>(
      context,
      listen: false,
    );
    final restaurantProvider = Provider.of<RestaurantDetailsProvider>(
      context,
      listen: false,
    );
    FocusScope.of(context).unfocus();


    if (_selectedRestaurant == null) {
      ToastService.showError(context, "Please select a restaurant");
      return;
    }

    if (_categoryController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter food category name");
      return;
    }

    final restaurantMap = restaurantProvider.getRestaurantNameIdMap();
    final restaurantId = restaurantMap[_selectedRestaurant];

    if (restaurantId == null) {
      ToastService.showError(context, "Invalid restaurant selected");
      return;
    }

    final success = await createProvider.createFoodCategory(
      foodCategoryName: _categoryController.text.trim(),
      restaurantId: restaurantId,
      description: _descController.text.trim(),
      image: _pickedImage,
    );

    if (success) {
      ToastService.showSuccess(
        context,
        createProvider.successMessage ?? "Food Category Created Successfully",
      );


      _categoryController.clear();
      _descController.clear();
      setState(() {
        _selectedRestaurant = null;
        _selectedRestaurantId = null;
        _pickedImage = null;
      });

      Future.delayed(const Duration(milliseconds: 1500), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const FoodCategoryManagementScreen(),
          ),
        );
      });
    } else {
      ToastService.showError(
        context,
        createProvider.errorMessage ?? "Failed to create food category",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FoodCategoryManagementScreen()),
          );
        }
      },
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CreateFoodCategoryProvider()),
        ],
        child: ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            return Scaffold(
              backgroundColor: const Color(0xFFF4F5F4),
              appBar: GradientAppBar(
                title: "Add New Food Category",
                onBack: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FoodCategoryManagementScreen(),
                  ),
                ),
              ),
              body: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Consumer<CreateFoodCategoryProvider>(
                  builder: (context, createProvider, _) {
                    return Stack(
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
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: _pickImage,
                                          child: Container(
                                            width: isTablet ? 45.w : 56.w,
                                            height: isTablet ? 50.h : 56.w,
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
                                            child: _pickedImage == null
                                                ? const Icon(
                                                    Icons.image_outlined,
                                                    size: 30,
                                                    color: Colors.grey,
                                                  )
                                                : ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.r,
                                                        ),
                                                    child: Image.file(
                                                      File(_pickedImage!.path),
                                                      fit: BoxFit.cover,
                                                    ),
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
                                                width: isTablet ? 45.w : 58.w,
                                                height: isTablet ? 20.h : 24.h,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(5.r),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFDFDFDF,
                                                    ),
                                                  ),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  "Upload",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 11.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: const Color(
                                                      0xFF4B5563,
                                                    ),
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
                                        if (restaurantProvider.isLoading) {
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        }

                                        if (restaurantProvider.errorMessage !=
                                            null) {
                                          return Text(
                                            'Error: ${restaurantProvider.errorMessage}',
                                            style: const TextStyle(
                                              color: Colors.red,
                                            ),
                                          );
                                        }

                                        final restaurantNames = restaurantProvider
                                            .getRestaurantNameIdMap()
                                            .keys
                                            .toList();

                                        if (restaurantNames.isEmpty) {
                                          return Text(
                                            'No restaurants available',
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              color: Colors.grey,
                                            ),
                                          );
                                        }

                                        return buildDropdownWithIcon<String>(
                                          width: isTablet?200.w:140.w,
                                          label: "Restaurant Name",
                                          iconPath:
                                              "assets/images/foodcategory.png",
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
                                    buildCommonDescriptionField(
                                      maxlength: 250,
                                      controller: _descController,
                                      label: "Description",

                                      hint:
                                          "Eg: High-speed Wi-Fi available in all rooms.",
                                      isRequired: false,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 100.h),
                            ],
                          ),
                        ),
                        if (createProvider.isLoading)
                          Container(
                            color: Colors.black.withOpacity(0.3),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                      ],
                    );
                  },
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
                      onTap: _submitForm,
                      child: Container(
                        height: isTablet ? 30.h : 38.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF75985E),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        alignment: Alignment.center,
                        child: Consumer<CreateFoodCategoryProvider>(
                          builder: (context, createProvider, _) {
                            if (createProvider.isLoading) {
                              return const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              );
                            }

                            return Text(
                              "Save Food Category",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: isTablet ? 8.sp : 14.sp,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
