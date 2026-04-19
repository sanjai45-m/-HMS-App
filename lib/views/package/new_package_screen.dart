import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/package_category/package_category_model.dart';
import 'package:hms_backoffice/views/package/package_management_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../../models/packages/package_request_models.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/package_category/package_category_provider.dart';
import '../../providers/packages/create_package_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';

class NewPackageScreen extends StatefulWidget {
  const NewPackageScreen({super.key});

  @override
  State<NewPackageScreen> createState() => _NewPackageScreenState();
}

class _NewPackageScreenState extends State<NewPackageScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  int _lastTabIndex = 0;
  String? _selectedCategory;
  int _getBranchId() {
    return 1;
  }

  late PackageCategoryProvider _categoryProvider;
  bool _isCategoriesLoaded = false;

  List<XFile> _basicImages = [];
  List<Map<String, dynamic>> itineraryList = [];

  List<String> _inclusions = [];
  List<String> _exclusions = [];
  List<AddOnTax> _selectedTaxes = [];
  List<int> _selectedTaxIds = [];
  final TextEditingController _tempInclusionController =
      TextEditingController();
  final TextEditingController _tempExclusionController =
      TextEditingController();

  final Map<String, TextEditingController> _controllers = {
    "Package Name": TextEditingController(),
    "Package Category": TextEditingController(),
    "No.of Days": TextEditingController(),
    "Price Per Person": TextEditingController(),
    "Max Person Count": TextEditingController(),
    "Inclusion": TextEditingController(),
    "Exclusion": TextEditingController(),
  };

  final TextEditingController _quickItineraryController =
      TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final Map<String, bool> _errorFlags = {
    "Package Name": false,
    "Package Category": false,
    "No.of Days": false,
    "Price Per Person": false,
    "Max Person Count": false,
    "Inclusion": false,
    "Exclusion": false,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_tabListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _categoryProvider = Provider.of<PackageCategoryProvider>(
        context,
        listen: false,
      );
      _fetchCategories();
    });
  }

  void _tabListener() {
    if (_tabController.index != _lastTabIndex) {
      if (_lastTabIndex == 0 && _tabController.index == 1) {
        final daysText = _controllers["No.of Days"]!.text.trim();

        if (daysText.isEmpty) {
          ToastService.showError(context, "Please enter number of days");
          _tabController.index = 0;
          return;
        }

        final days = int.tryParse(daysText);
        if (days == null || days <= 0) {
          ToastService.showError(
            context,
            "Please enter a valid number of days",
          );
          _tabController.index = 0;
          return;
        }

        _generateItineraryDays();
      }
      _lastTabIndex = _tabController.index;
    }
    setState(() {});
  }

  Future<void> _fetchCategories() async {
    final success = await _categoryProvider.fetchAllPackageCategories();
    setState(() {
      _isCategoriesLoaded = true;
    });
    if (!success) {
      ToastService.showError(
        context,
        _categoryProvider.errorMessage ?? "Failed to load package categories.",
      );
    }
  }


  void _generateItineraryDays() {
    final days = int.tryParse(_controllers["No.of Days"]!.text) ?? 0;
    itineraryList = List.generate(days, (index) {
      return {
        "headingController": TextEditingController(),
        "descController": TextEditingController(),
        "images": <XFile>[],
      };
    });
    setState(() {});
  }

  Future<void> _pickImagesForDay(int dayIndex) async {
    try {
      final images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          itineraryList[dayIndex]["images"].clear();
          itineraryList[dayIndex]["images"].addAll(images);
        });
      }
    } catch (e) {
      ToastService.showError(context, "Error: $e");
    }
  }

  Future<void> _pickBasicAttachments() async {
    try {
      final images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _basicImages.addAll(images);
        });
      }
    } catch (e) {
      ToastService.showError(context, "Error: $e");
    }
  }

  Future<void> _viewImage(File imageFile) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.file(
                    imageFile,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 300.h,
                        width: 300.w,
                        color: Colors.grey[200],
                        child: Center(
                          child: Text(
                            'Unable to load image',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 8.w,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitPackage() async {
    // Individual field validations with specific toast messages
    if (_controllers["Package Name"]!.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter package name");
      return;
    }

    if (_selectedCategory == null) {
      ToastService.showError(context, "Please select a package category");
      return;
    }

    final daysText = _controllers["No.of Days"]!.text.trim();
    if (daysText.isEmpty) {
      ToastService.showError(context, "Please enter number of days");
      return;
    }

    final days = int.tryParse(daysText);
    if (days == null || days <= 0) {
      ToastService.showError(context, "Please enter a valid number of days");
      return;
    }

    final priceText = _controllers["Price Per Person"]!.text.trim();
    if (priceText.isEmpty) {
      ToastService.showError(context, "Please enter price per person");
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null || price <= 0) {
      ToastService.showError(context, "Please enter a valid price");
      return;
    }

    final maxPersonText = _controllers["Max Person Count"]!.text.trim();
    if (maxPersonText.isEmpty) {
      ToastService.showError(context, "Please enter maximum person count");
      return;
    }

    final maxPerson = int.tryParse(maxPersonText);
    if (maxPerson == null || maxPerson <= 0) {
      ToastService.showError(context, "Please enter a valid person count");
      return;
    }

    if (_inclusions.isEmpty) {
      ToastService.showError(context, "Please add at least one inclusion");
      return;
    }

    if (_exclusions.isEmpty) {
      ToastService.showError(context, "Please add at least one exclusion");
      return;
    }

    final categoryId = _categoryProvider.packageCategories
        .firstWhere((cat) => cat.packageCategoryName == _selectedCategory)
        .packageCategoryId;

    if (categoryId == 0) {
      ToastService.showError(context, "Please select a valid package category");
      return;
    }

    // Validate itinerary if on itinerary tab
    if (_tabController.index == 1) {
      bool hasInvalidItinerary = false;
      for (int i = 0; i < itineraryList.length; i++) {
        final day = itineraryList[i];
        final headingController =
            day["headingController"] as TextEditingController;
        final descController = day["descController"] as TextEditingController;

        if (headingController.text.trim().isEmpty) {
          ToastService.showError(
            context,
            "Please enter heading for Day ${i + 1}",
          );
          hasInvalidItinerary = true;
          break;
        }

        if (descController.text.trim().isEmpty) {
          ToastService.showError(
            context,
            "Please enter description for Day ${i + 1}",
          );
          hasInvalidItinerary = true;
          break;
        }
      }

      if (hasInvalidItinerary) return;
    }

    // Prepare data for API call
    List<int> daysList = [];
    List<String> dayHeadings = [];
    List<String> dayDescriptions = [];
    List<File> itineraryImages = [];

    for (int i = 0; i < itineraryList.length; i++) {
      final day = itineraryList[i];
      final headingController =
          day["headingController"] as TextEditingController;
      final descController = day["descController"] as TextEditingController;
      final images = day["images"] as List<XFile>;

      daysList.add(i + 1);
      dayHeadings.add(headingController.text.trim());
      dayDescriptions.add(descController.text.trim());

      for (var xFile in images) {
        final file = File(xFile.path);
        if (await file.exists()) {
          itineraryImages.add(file);
        }
      }
    }

    final taxIdList = _selectedTaxes.map((t) => t.taxId).toList();
    final taxJsonString = json.encode(taxIdList);

    final packageData = PackageCreationData(
      branchId: _getBranchId(),
      packageCategoryId: categoryId,
      packageName: _controllers["Package Name"]!.text.trim(),
      numberOfDays: days,
      maximumNoOfPerson: maxPerson,
      quickItinerary: _quickItineraryController.text.trim(),
      packagePricePerPerson: price,
      taxJson: taxJsonString,
      packageDescription: _descriptionController.text.trim(),
      inclusions: _inclusions
          .map(
            (text) => InclusionModel(inclusionsId: null, inclusionsText: text),
          )
          .toList(),
      exclusions: _exclusions
          .map((text) => ExclusionModel(exclusionId: null, exclusionText: text))
          .toList(),
    );

    final createProvider = Provider.of<CreatePackageProvider>(
      context,
      listen: false,
    );

    final success = await createProvider.createPackage(
      packageData: packageData,
      packageImages: _basicImages,
      Day: daysList,
      DayHeading: dayHeadings,
      DayDescription: dayDescriptions,
      ItineraryImage: itineraryImages,
    );

    if (success) {
      ToastService.showSuccess(
        context,
        createProvider.successMessage ?? "Package created successfully!",
      );
      Navigator.pop(context, true);
    } else {
      ToastService.showError(
        context,
        createProvider.errorMessage ?? "Failed to create package.",
      );
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_tabListener);
    _tabController.dispose();
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _quickItineraryController.dispose();
    _descriptionController.dispose();
    _tempInclusionController.dispose();
    _tempExclusionController.dispose();
    for (var day in itineraryList) {
      day["headingController"]?.dispose();
      day["descController"]?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => PackageManagementScreen()),
          );
        }
      },
      child: Consumer<PackageCategoryProvider>(
        builder: (context, categoryProvider, child) {
          return ResponsiveBuilder(
            builder: (context, deviceScreenType) {
              bool isTablet = deviceScreenType.isTablet;

              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: GradientAppBar(
                  title: "Add New Packages",
                  onBack: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => PackageManagementScreen()),
                  ),
                ),
                body: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                  },
                  behavior: HitTestBehavior.translucent, // allows tap anywhere
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderDescription(),
                      _buildTabs(),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildBasicDetailsTab(categoryProvider, isTablet),
                            _buildItineraryDetailsTab(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: SafeArea(child: _buildSaveButton()),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeaderDescription() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
      child: Text(
        "Create and manage travel packages with dynamic itineraries",
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 13.sp,
          color: const Color(0xFF303030),
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(left: 16.w, top: 1.h, bottom: 14.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          height: isTablet ? 30.h : 35.h,
          width: isTablet ? 200.w : 240.w,
          padding: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F2F2),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: const Color(0xFF303030),
            labelStyle: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              fontWeight: FontWeight.w600,
            ),
            indicator: BoxDecoration(
              color: const Color(0xFF75985E),
              borderRadius: BorderRadius.circular(8.r),
            ),
            indicatorPadding: EdgeInsets.symmetric(
              horizontal: 2.w,
              vertical: 2.h,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            tabs: const [
              Tab(text: "Basic Details"),
              Tab(text: "Itinerary Details"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicDetailsTab(
    PackageCategoryProvider provider,
    bool isTablet,
  ) => SingleChildScrollView(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField(
                "Package Name",
                "--Enter Package Name--",
                isrequired: true,
              ),
              _buildPackageCategoryField(provider),
              _buildField("No.of Days", "--Enter Days--",isrequired: true),
              _buildField("Price Per Person", "--Enter--", isrequired: true),
              _buildField("Max Person Count", "--Enter--",isrequired: true),
              _buildDynamicListField(
                label: "Inclusion",
                iconAsset: "assets/images/inclusion.png",
                hint: "--Enter inclusion detail--",

                controller: _tempInclusionController,
                list: _inclusions,
                onAdd: () {
                  if (_tempInclusionController.text.trim().isNotEmpty) {
                    setState(() {
                      _inclusions.add(_tempInclusionController.text.trim());
                      _tempInclusionController.clear();
                    });
                  }
                },
                onRemove: (index) {
                  setState(() {
                    _inclusions.removeAt(index);
                  });
                },
              ),
              _buildDynamicListField(
                label: "Exclusion",
                iconAsset: "assets/images/exclusion.png",
                hint: "--Enter exclusion detail--",
                controller: _tempExclusionController,
                list: _exclusions,
                onAdd: () {
                  if (_tempExclusionController.text.trim().isNotEmpty) {
                    setState(() {
                      _exclusions.add(_tempExclusionController.text.trim());
                      _tempExclusionController.clear();
                    });
                  }
                },
                onRemove: (index) {
                  setState(() {
                    _exclusions.removeAt(index);
                  });
                },
              ),
              SizedBox(height: 10.h),
              _buildAttachment(),
              if (_basicImages.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: List.generate(_basicImages.length, (index) {
                      return _buildAttachedFileChip(
                        _basicImages[index],
                        isTablet,
                        () {
                          setState(() {
                            _basicImages.removeAt(index);
                          });
                        },
                      );
                    }),
                  ),
                ),
              SizedBox(height: 12.h),
              _buildLargeInputEditable(
                label: "Quick Itinerary",
                controller: _quickItineraryController,
                hint: "Eg: High-speed Wi-Fi available in all rooms.",
              ),
              SizedBox(height: 12.h),
              _buildLargeInputEditable(
                label: "Description",
                controller: _descriptionController,
                hint: "Eg: High-speed Wi-Fi available in all rooms.",
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        Container(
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
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                  GestureDetector(
                    onTap: _openTaxSheet,
                    child: Container(
                      width: isTablet ? 20.w : 26.w,
                      height: isTablet ? 20.h : 26.h,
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
                        fontSize: isTablet ? 7.sp : 12.sp,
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
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: const Color(0xFF2D2D2D),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedTaxIds.remove(tax.taxId);
                                    _selectedTaxes.remove(tax);
                                  });
                                },
                                child: CircleAvatar(
                                  radius: isTablet ? 8.r : 10.r,
                                  backgroundColor: Color(0xFF4B8C96),
                                  child: Icon(
                                    Icons.close,
                                    size: isTablet ? 12 : 16,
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
        ),

        SizedBox(height: 90.h),
      ],
    ),
  );
  Future<void> _openFile(String filePath) async {
    final result = await OpenFile.open(filePath);

    if (result.type != ResultType.done) {}
  }

  Widget _buildAttachedFileChip(
    XFile selectedImage,
    bool isTablet,
    VoidCallback onRemove,
  ) {
    String fileName = selectedImage.path.split('/').last;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xffF9F9F9).withOpacity(0.8),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xffE9E9E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Image.asset('assets/images/file.png', width: 20.w, height: 20.h),
              SizedBox(width: 8.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 150.w),
                child: Text(
                  fileName,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onRemove,
                child: Image.asset(
                  'assets/images/trash.png',
                  width: 20.w,
                  height: 20.h,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Padding(
            padding: EdgeInsets.only(left: 28.w),
            child: GestureDetector(
              onTap: () async {
                if (selectedImage.path.isNotEmpty) {
                  await _openFile(selectedImage.path);
                }
              },
              child: Text(
                "Click to view",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  color: const Color(0xffE85829),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicListField({
    required String label,
    required String iconAsset,
    required String hint,
    required TextEditingController controller,
    required List<String> list,
    required VoidCallback onAdd,
    required Function(int) onRemove,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final labelColor = Color(0xFF303030);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Row(
            children: [
              Image.asset(
                iconAsset,
                width: isTablet ? 16.w : 20.w,
                height: isTablet ? 16.w : 20.w,
              ),
              SizedBox(width: 10.w),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                        color: labelColor,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      '* ',
                      style: AppTextStyles.baseTextStyle().copyWith(
                        color: const Color(0xffEF4444),
                        fontSize: isTablet ? 8.sp : 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 5.w),
              Expanded(
                flex: 3,
                child: Container(
                  height: isTablet ? 28.h : 32.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    // border: Border.all(
                    //   color: _errorFlags[label]!
                    //       ? Colors.redAccent
                    //       : const Color(0xFFE8E8E8),
                    // ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: TextInputType.text,
                          textAlign: TextAlign.left,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: hint,
                            hintStyle: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              color: const Color(0xFF8A8A8A),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                          ),
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            color: const Color(0xFF303030),
                          ),
                          onSubmitted: (_) => onAdd(),
                        ),
                      ),
                      GestureDetector(
                        onTap: onAdd,
                        child: Padding(
                          padding: EdgeInsets.only(right: 4.w),
                          child: Container(
                            width: isTablet ? 14.w : 24.w,
                            height: isTablet ? 14.w : 24.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF75985E),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: isTablet ? 12.w : 18.w,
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

        if (list.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 35.w),
            child: Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: list.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4EE), // Light background
                    borderRadius: BorderRadius.circular(
                      15.r,
                    ), // Rounded corners
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF303030),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      GestureDetector(
                        onTap: () => onRemove(index),
                        child: Icon(
                          Icons.close,
                          size: isTablet ? 12.w : 14.w,
                          color: const Color(0xFF75985E), // Theme color delete
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        SizedBox(height: 8.h),
      ],
    );
  }

  void _openTaxSheet() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                            margin: EdgeInsets.symmetric(vertical: 10.h),
                            width: 45.w,
                            height: 5.h,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 6.h,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Select Applicable Taxes",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    color: const Color(0xFF2D2D2D),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Icon(
                                    Icons.close,
                                    size: isTablet ? 16 : 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1.h, color: Colors.grey.shade200),
                          Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: isTablet ? 30.h : 34.h,
                                    child: TextField(
                                      controller: _searchController,
                                      onChanged: filterTaxes,
                                      decoration: InputDecoration(
                                        hintText: 'Search for taxes...',
                                        hintStyle: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          color: Colors.grey.shade500,
                                        ),
                                        prefixIcon: Icon(
                                          Icons.search,
                                          size: isTablet ? 14.w : 18.w,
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
                                      horizontal: 12.w,
                                      vertical: 8.h,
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
                                        fontSize: isTablet ? 7.sp : 12.sp,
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
                                    size: isTablet ? 32.w : 40.w,
                                    color: Colors.grey.shade400,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'No taxes available',
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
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
                                        horizontal: 16.w,
                                        vertical: 10.h,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: isTablet ? 16.w : 20.w,
                                            height: isTablet ? 16.h : 20.h,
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
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tax.taxName,
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 7.sp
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
                              horizontal: 16.w,
                              vertical: 12.h,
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
                                height: isTablet ? 34.h : 40.h,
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
                                    fontSize: isTablet ? 7.sp : 12.sp,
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

  Widget _buildPackageCategoryField(PackageCategoryProvider provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final label = "Package Category";
    final hint = "Select";
    final iconAsset = "assets/images/packagecategory.png";

    if (provider.isLoading && !_isCategoriesLoaded) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20.w,
              height: 20.w,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10.w),
            const Text("Loading Categories..."),
          ],
        ),
      );
    }

    if (_isCategoriesLoaded && provider.packageCategoryModels.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: const Text(
          "No categories found.",
          style: TextStyle(color: Colors.red),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Image.asset(
            iconAsset,
            width: isTablet ? 14.w : 20.w,
            height: isTablet ? 14.w : 20.w,
          ),
          SizedBox(width: 10.w),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF303030),
                  ),
                ),
                Text(
                  ' *',
                  style: AppTextStyles.baseTextStyle().copyWith(
                    color: const Color(0xffEF4444),
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: DropdownButtonHideUnderline(
              child: Align(
                alignment: Alignment.centerRight,
                child: DropdownButton<String>(
                  alignment: Alignment.centerRight,
                  isExpanded: true,
                  value: _selectedCategory,
                  hint: Text(
                    hint,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF8A8A8A),
                    ),
                  ),
                  items: provider.packageCategoryModels
                  .where((packstatus)=>packstatus.status==true)
                      .map(
                        (PackageCategoryModel item) => DropdownMenuItem(
                          value: item.name,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              item.name,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 12.sp,
                                color: const Color(0xFF303030),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCategory = val;
                      _controllers[label]!.text =
                          val!; // Update the hidden text controller
                      _errorFlags[label] = false; // Clear error on selection
                    });
                  },
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: isTablet ? 14.sp : 18.sp,
                    color: const Color(0xFF777777),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(
    String label,
    String hint, {
    bool dropdown = false,
    bool isrequired = false,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (label == "Package Category" ||
        label == "Inclusion" ||
        label == "Exclusion") {
      return const SizedBox.shrink();
    }

    final iconAssets = {
      "Package Name": "assets/images/packagename.png",
      "No.of Days": "assets/images/amenity_name.png",
      "Price Per Person": "assets/images/price.png",
      "Max Person Count": "assets/images/Maxpersoncount.png",
    };

    final keyboard =
        (label == "No.of Days" ||
            label == "Price Per Person" ||
            label == "Max Person Count")
        ? TextInputType.number
        : TextInputType.text;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Image.asset(
            iconAssets[label]!,
            width: isTablet ? 14.w : 20.w,
            height: isTablet ? 14.w : 20.w,
          ),
          SizedBox(width: 10.w),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF303030),
                  ),
                ),

                if (isrequired == true) ...[
                  Text(
                    ' *',
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: const Color(0xffEF4444),
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _controllers[label],
              keyboardType: keyboard,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: const Color(0xFF8A8A8A),
                ),
                border: InputBorder.none,
              ),
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: const Color(0xFF303030),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryDetailsTab() {
    if (itineraryList.isEmpty) {
      return const Center(child: Text("Enter number of days in Basic Details"));
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        children: [
          for (int i = 0; i < itineraryList.length; i++) _buildDayCard(i),
          SizedBox(height: 80.h),
        ],
      ),
    );
  }

  Widget _buildDayCard(int index) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final day = itineraryList[index];
    final headingController = day["headingController"] as TextEditingController;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ADDED: Day Heading input field
          Row(
            children: [
              Image.asset(
                "assets/images/amenity_name.png",
                width: isTablet ? 16.w : 20.w,
                height: isTablet ? 16.w : 20.w,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: TextField(
                  controller: headingController,
                  decoration: InputDecoration(
                    labelText: "Day ${index + 1} Heading",
                    labelStyle: TextStyle(
                      fontSize: isTablet ? 7.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    hintText: "Enter day heading...",
                    hintStyle: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF8A8A8A),
                    ),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            "Description",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 13.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF303030),
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: TextField(
              controller: day["descController"],
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Eg: High-speed Wi-Fi available in all rooms.",
                hintStyle: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: const Color(0xFF8A8A8A),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 10.h,
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            "Upload Multiple Images",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF303030),
            ),
          ),
          SizedBox(height: 6.h),
          GestureDetector(
            onTap: () => _pickImagesForDay(index),
            child: Container(
              height: isTablet ? 26.h : 30.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    "assets/images/add_addtachment.png",
                    width: isTablet ? 12.w : 15.w,
                    height: isTablet ? 12.w : 15.w,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Add Attachments",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF75985E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (day["images"].isNotEmpty) ...[
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: (day["images"] as List<XFile>)
                  .map(
                    (img) => ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: Image.file(
                        File(img.path),
                        width: isTablet ? 55.w : 65.w,
                        height: isTablet ? 55.w : 65.w,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  // _buildAttachment simplified to just the input button, list display is in _buildBasicDetailsTab
  Widget _buildAttachment() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Upload Multiple Images",
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 13.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6.h),
        GestureDetector(
          onTap: _pickBasicAttachments,
          child: Container(
            height: isTablet ? 34.h : 40.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: const Color(0xFFE8E8E8)),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/images/add_addtachment.png",
                  width: isTablet ? 14.w : 18.w,
                  height: isTablet ? 14.w : 18.w,
                ),
                SizedBox(width: 8.w),
                Text(
                  "Add Attachments",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 13.sp,
                    color: const Color(0xFF75985E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLargeInputEditable({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6.h),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFE8E8E8)),
          ),
          child: TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: const Color(0xFF8A8A8A),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 10.h,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: GestureDetector(
        onTap: _submitPackage, // Connect to submission logic
        child: Container(
          height: isTablet ? 30.h : 35.h,
          decoration: BoxDecoration(
            color: const Color(0xFF75985E),
            borderRadius: BorderRadius.circular(8.r),
          ),
          alignment: Alignment.center,
          child: Consumer<CreatePackageProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return SizedBox(
                  height: isTablet ? 16.h : 20.h,
                  width: isTablet ? 16.w : 20.w,
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.0,
                  ),
                );
              }
              return Text(
                "Save Package",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
