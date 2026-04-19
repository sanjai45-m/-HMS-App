import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/package_category/package_category_model.dart';
import 'package:hms_backoffice/views/package/package_detail_screen.dart';
import 'package:hms_backoffice/views/package/package_management_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../../models/package/package_response_model.dart';
import '../../models/packages/package_request_models.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/package_category/package_category_provider.dart';
import '../../providers/packages/create_package_provider.dart';
import '../../providers/packages/tourist_package_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';

class UpdatePackageScreen extends StatefulWidget {
  final PackageModel package;
  final bool canEditAndDelete;

  const UpdatePackageScreen({super.key, required this.package,required this.canEditAndDelete,});

  @override
  State<UpdatePackageScreen> createState() => _UpdatePackageScreenState();
}

class _UpdatePackageScreenState extends State<UpdatePackageScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();
  List<InclusionModel> _inclusionModels = [];
  List<ExclusionModel> _exclusionModels = [];
  bool _isActive = true;
  int _lastTabIndex = 0;
  String? _selectedCategory;

  int _getBranchId() {
    // Example: Use a session service or a global provider to get BranchId
    return 1; // Placeholder
  }

  List<int> _removedPackageImageIds = [];

  // Provider instance for fetching categories
  late PackageCategoryProvider _categoryProvider;
  bool _isCategoriesLoaded = false;
  List<int> _removedItineraryImageIds = [];
  List<XFile> _basicImages = [];
  List<XFile> _removedNewImages = [];
  List<Map<String, dynamic>> itineraryList = [];

  // Track removed itinerary image indices per day: Map<dayIndex, List<imageIndex>>
  Map<int, List<int>> _removedItineraryImageIndices = {};

  // --- STATE FOR INCLUSION/EXCLUSION LISTS ---
  List<String> _inclusions = [];
  List<String> _exclusions = [];
  List<AddOnTax> _selectedTaxes = [];
  List<int> _selectedTaxIds = [];

  // Temporary controllers for adding new items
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

  // Helper function to safely find an itinerary item by day
  Itinerary? _findItinerary(int day) {
    try {
      return widget.package.itinerary.firstWhere((item) => item.day == day);
    } catch (e) {
      return null;
    }
  }

  // 🎯 START: AUTOFILL LOGIC
  void _initializeData() {
    final package = widget.package;

    // 1. Basic Details Controllers
    _controllers["Package Name"]!.text = package.packageName;
    _controllers["No.of Days"]!.text = package.numberOfDays.toString();
    _controllers["Price Per Person"]!.text = package.packagePricePerPerson
        .toStringAsFixed(0);
    _controllers["Max Person Count"]!.text = package.maximumNoOfPerson
        .toString();

    // 2. Text Area Controllers
    _quickItineraryController.text = package.quickItinerary;
    _descriptionController.clear();

    // 3. Package Category (Dropdown)
    _selectedCategory = package.packageCategoryName;
    _controllers["Package Category"]!.text = package.packageCategoryName;

    // 4. Inclusion/Exclusion Lists
    // _inclusions = package.inclusions.map((inc) => inc.inclusionstext).toList();
    // _exclusions = package.exclusions.map((exc) => exc.exclusiontext).toList();
    _inclusionModels = package.inclusions
        .map(
          (inc) => InclusionModel(
            inclusionsId: inc.inclusionsId,
            inclusionsText: inc.inclusionstext,
            isDeleted: false, // Initialize as not deleted
          ),
        )
        .toList();

    _exclusionModels = package.exclusions
        .map(
          (exc) => ExclusionModel(
            exclusionId: exc.exclusionId,
            exclusionText: exc.exclusiontext,
            isDeleted: false, // Initialize as not deleted
          ),
        )
        .toList();

    _syncInclusionExclusionLists();

    _isActive = package.status;
    // 5. Taxes (Applicable Taxes)
    _selectedTaxes = package.taxes
        .map(
          (tax) => AddOnTax(
            taxId: tax.taxId,
            taxName: tax.taxName,
            taxPercentage: tax.taxPercentage,
          ),
        )
        .toList();
    _selectedTaxIds = package.taxes.map((tax) => tax.taxId).toList();

    // 6. Basic Images - Store existing image URLs
    _basicImages.clear();

    // 7. Itinerary Details
    final days = package.numberOfDays;
    itineraryList = List.generate(days, (index) {
      final dayNumber = index + 1;
      final existingItinerary = _findItinerary(dayNumber);

      return {
        "headingController": TextEditingController(
          text: existingItinerary?.dayHeading ?? 'Day $dayNumber Itinerary',
        ),
        "descController": TextEditingController(
          text: existingItinerary?.dayDescription ?? '',
        ),
        "images": <XFile>[],
        "itineraryImagePath": existingItinerary?.itineraryImagePath != null
            ? ["${BaseUrl.imageUrl}${existingItinerary!.itineraryImagePath}"]
            : <String>[],
      };
    });
  }

  // 🎯 END: AUTOFILL LOGIC

  // Helper method to sync UI lists with models (only show non-deleted items)
  void _syncInclusionExclusionLists() {
    _inclusions = _inclusionModels
        .where((inc) => inc.isDeleted == false)
        .map((inc) => inc.inclusionsText)
        .toList();
    _exclusions = _exclusionModels
        .where((exc) => exc.isDeleted == false)
        .map((exc) => exc.exclusionText)
        .toList();
  }

  // Helper method to get deleted items
  List<String> _getDeletedInclusions() {
    return _inclusionModels
        .where((inc) => inc.isDeleted == true)
        .map((inc) => inc.inclusionsText)
        .toList();
  }

  List<String> _getDeletedExclusions() {
    return _exclusionModels
        .where((exc) => exc.isDeleted == true)
        .map((exc) => exc.exclusionText)
        .toList();
  }

  // Restore deleted inclusion
  void _restoreInclusion(String text) {
    setState(() {
      final modelToRestore = _inclusionModels.firstWhere(
        (inc) => inc.inclusionsText == text && inc.isDeleted == true,
      );
      modelToRestore.isDeleted = false;
      _syncInclusionExclusionLists();
    });
  }

  // Restore deleted exclusion
  void _restoreExclusion(String text) {
    setState(() {
      final modelToRestore = _exclusionModels.firstWhere(
        (exc) => exc.exclusionText == text && exc.isDeleted == true,
      );
      modelToRestore.isDeleted = false;
      _syncInclusionExclusionLists();
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_tabListener);

    _initializeData();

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
        final days = int.tryParse(daysText);

        if (daysText.isEmpty || days == null || days <= 0) {
          ToastService.showError(
            context,
            "Please enter a valid number of days (positive integer).",
          );

          _tabController.index = 0;
          return;
        } else {
          _generateItineraryDays();
        }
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

    if (itineraryList.length != days) {
      final existingData = List.of(itineraryList);

      itineraryList = List.generate(days, (index) {
        final dayNumber = index + 1;

        if (dayNumber <= existingData.length) {
          return existingData[index];
        }

        return {
          "headingController": TextEditingController(
            text: 'Day $dayNumber Itinerary',
          ),
          "descController": TextEditingController(),
          "images": <XFile>[],
        };
      });
    }
    setState(() {});
  }

  Future<void> _pickImagesForDay(int dayIndex) async {
    try {
      final images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          itineraryList[dayIndex]["images"].clear();
          itineraryList[dayIndex]["itineraryImagePath"]?.clear();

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
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                    padding: EdgeInsets.all(isTablet ? 3.w : 4.w),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: isTablet ? 12.w : 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExistingImageChip(
    String imageUrl,
    bool isTablet,
    VoidCallback onRemove,
  ) {
    String fileName = imageUrl.split('/').last;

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
              // Show thumbnail for images
              Container(
                width: 20.w,
                height: 20.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4.r),
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 80.w),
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
                onTap: () {
                  onRemove();
                },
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
                // Show full image in dialog
                _showNetworkImageDialog(imageUrl);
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

  void _showNetworkImageDialog(String imageUrl) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                  child: Image.network(
                    imageUrl,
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
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 300.h,
                        width: 300.w,
                        color: Colors.grey[200],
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
                  ),
                ),
              ),
              Positioned(
                top: 8.w,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(isTablet ? 3.w : 4.w),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: isTablet ? 12.w : 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _deleteExistingImage(int imageId) {
    setState(() {
      _removedPackageImageIds.add(imageId);
      // Remove from UI immediately
      widget.package.images.removeWhere((image) => image.imageId == imageId);
    });

    ToastService.showSuccess(context, "Image marked for deletion");
  }

  Future<void> _submitPackage() async {
    List<int> days = [];
    List<String> dayHeadings = [];
    List<String> dayDescriptions = [];
    List<File> itineraryImages = [];



    final validInclusions = _inclusionModels
        .where((inc) => inc.isDeleted == false)
        .toList();

    final validExclusions = _exclusionModels
        .where((exc) => exc.isDeleted == false)
        .toList();
    for (int i = 0; i < itineraryList.length; i++) {
      final day = itineraryList[i];
      final headingController =
          day["headingController"] as TextEditingController;
      final descController = day["descController"] as TextEditingController;
      final images = day["images"] as List<XFile>;
      final existingImagePaths =
          day["itineraryImagePath"] as List<String>? ?? [];

      days.add(i + 1);
      final headingText = headingController.text.trim();
      dayHeadings.add(headingText);
      dayDescriptions.add(descController.text.trim());

      for (var xFile in images) {
        final file = File(xFile.path);
        if (await file.exists()) {
          itineraryImages.add(file);
        } else {}
      }
    }

    final categoryId = _categoryProvider.packageCategories
        .firstWhere((cat) => cat.packageCategoryName == _selectedCategory)
        .packageCategoryId;

    if (categoryId == 0) {
      if (categoryId == 0) {
        ToastService.showError(context, "Please select a package category.");
      }
      return;
    }

    if (_controllers['Package Name']!.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter a package name.");
      return;
    }
    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      ToastService.showError(context, "Please select a package category.");
      return;
    }
    final daysText = _controllers["No.of Days"]!.text.trim();
    if (daysText.isEmpty) {
      ToastService.showError(context, "Please enter number of days");
      return;
    }
    final day = int.tryParse(daysText);
    if (day == null || day <= 0) {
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

    if (_controllers['Price Per Person']!.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter a price per person");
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
    final taxIdList = _selectedTaxes.map((t) => t.taxId).toList();
    final taxJsonString = json.encode(taxIdList);

    // Prepare removed image IDs
    final removedImagePaths = _removedNewImages.map((img) => img.path).toSet();
    final imagesToUpload = _basicImages.where((image) {
      return !removedImagePaths.contains(image.path);
    }).toList();

    final packageData = PackageUpdateData(
      PackageId: widget.package.packageId,
      branchId: _getBranchId(),
      packageCategoryId: categoryId,
      packageName: _controllers["Package Name"]!.text.trim(),
      numberOfDays: int.parse(_controllers["No.of Days"]!.text.trim()),
      maximumNoOfPerson: int.parse(
        _controllers["Max Person Count"]!.text.trim(),
      ),
      quickItinerary: _quickItineraryController.text.trim(),
      packagePricePerPerson: double.parse(
        _controllers["Price Per Person"]!.text.trim(),
      ),
      taxJson: taxJsonString,
      packageDescription: _descriptionController.text.trim(),
      // Send ALL items (including deleted) so backend can properly handle deletions
      inclusions: validInclusions,
      exclusions: validExclusions,
      packageImageIdstoDelete: _removedPackageImageIds,
      status: _isActive, // Add this line
    );
    debugPrint(jsonEncode(packageData.toJson()));
    final updateProvider = Provider.of<CreatePackageProvider>(
      context,
      listen: false,
    );

    final success = await updateProvider.updatePackage(
      packageData: packageData,
      packageImages: _basicImages,
      Day: days,
      DayHeading: dayHeadings,
      DayDescription: dayDescriptions,
      ItineraryImage: itineraryImages,
      RemovedItineraryImageIndices: _removedItineraryImageIndices,
    );

    if (success) {
      ToastService.showSuccess(
        context,
        updateProvider.successMessage ?? "Package updated successfully!",
      );
      // Add a delay to allow server to process images
      await Future.delayed(const Duration(milliseconds: 500));

      // Refresh the items list (this clears cache and refetches)
      final itemListProvider =
          Provider.of<TouristPackageProviderWithPagination>(
            context,
            listen: false,
          );
      await itemListProvider.refreshPackages(context);

      // Navigate back after refresh completes
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const PackageManagementScreen(),
          ),
          (Route<dynamic> route) => route.isFirst,
        );
      }
    } else {
      ToastService.showError(
        context,
        updateProvider.errorMessage ?? "Failed to update package.",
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
            MaterialPageRoute(
              builder: (context) =>
                  PackageDetailScreen(package: widget.package,canEditAndDelete:  widget.canEditAndDelete,),
            ),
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
                  title: "Update Packages",
                  onBack: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PackageDetailScreen(
                        package: widget.package,
                        canEditAndDelete: widget.canEditAndDelete,
                      ),
                    ),
                  ),
                ),
                body: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                  },
                  behavior: HitTestBehavior.translucent,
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
          height: isTablet ? 28.h : 35.h,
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
              _buildField("No.of Days", "--Enter Days--", isrequired: true),
              _buildField("Price Per Person", "--Enter--", isrequired: true),
              _buildField("Max Person Count", "--Enter--", isrequired: true),
              // Dynamic Inclusion List
              _buildDynamicListField(
                label: "Inclusion",
                iconAsset: "assets/images/inclusion.png",
                hint: "--Enter inclusion detail--",
                controller: _tempInclusionController,
                list: _inclusions,
                deletedList: _getDeletedInclusions(),
                onAdd: () {
                  if (_tempInclusionController.text.trim().isNotEmpty) {
                    setState(() {
                      final newText = _tempInclusionController.text.trim();
                      _inclusionModels.add(
                        InclusionModel(
                          inclusionsId: null, // New items get null ID
                          inclusionsText: newText,
                          isDeleted: false, // New items are not deleted
                        ),
                      );
                      _syncInclusionExclusionLists();
                      _tempInclusionController.clear();
                    });
                  }
                },
                onRemove: (index) {
                  setState(() {
                    if (_inclusions.isEmpty) return;

                    final textToRemove = _inclusions[index];

                    final model = _inclusionModels.firstWhere(
                      (inc) =>
                          inc.inclusionsText == textToRemove &&
                          inc.isDeleted == false,
                    );

                    if (model != null) {
                      if (model.inclusionsId == null) {
                        _inclusionModels.remove(model);
                      } else {
                        model.isDeleted = true;
                      }
                    }

                    _syncInclusionExclusionLists();
                  });
                },
              ),
              _buildDynamicListField(
                label: "Exclusion",
                iconAsset: "assets/images/exclusion.png",
                hint: "--Enter exclusion detail--",
                controller: _tempExclusionController,
                list: _exclusions,
                deletedList: _getDeletedExclusions(),
                onAdd: () {
                  if (_tempExclusionController.text.trim().isNotEmpty) {
                    setState(() {
                      final newText = _tempExclusionController.text.trim();
                      _exclusionModels.add(
                        ExclusionModel(
                          exclusionId: null, // New items get null ID
                          exclusionText: newText,
                          isDeleted: false, // New items are not deleted
                        ),
                      );
                      _syncInclusionExclusionLists();
                      _tempExclusionController.clear();
                    });
                  }
                },
                onRemove: (index) {
                  setState(() {
                    if (_exclusions.isEmpty) return;

                    final textToRemove = _exclusions[index];

                    final model = _exclusionModels.firstWhere(
                      (exc) =>
                          exc.exclusionText == textToRemove &&
                          exc.isDeleted == false,
                    );

                    if (model != null) {
                      if (model.exclusionId == null) {
                        _exclusionModels.remove(model);
                      } else {
                        model.isDeleted = true;
                      }
                    }

                    _syncInclusionExclusionLists();
                  });
                },
              ),
              SizedBox(height: 10.h),
              _buildAttachment(),
              // Display uploaded files using the enhanced chip UI
              // Replace the basic images display section with this:
              if (_basicImages.isNotEmpty || widget.package.images.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      // Display existing package images from API
                      ...widget.package.images.map((packageImage) {
                        return _buildExistingImageChip(
                          packageImage.fullImageUrl,
                          isTablet,
                          () {
                            // Handle delete existing image (you'll need to implement this)
                            _deleteExistingImage(packageImage.imageId);
                          },
                        );
                      }).toList(),
                      // Display newly uploaded images
                      // Inside _buildBasicDetailsTab, where _basicImages are mapped:
                      ..._basicImages.asMap().entries.map((entry) {
                        final index = entry.key;
                        final selectedImage = entry.value;
                        return SizedBox(
                          // 👈 WRAP WITH SIZEDBOX
                          width: double.infinity, // 👈 SET FULL WIDTH
                          child: _buildAttachedFileChip(
                            selectedImage,
                            isTablet,
                            () {
                              setState(() {
                                _removedNewImages.add(selectedImage);
                                _basicImages.removeAt(index);
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ],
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
                      width: isTablet ? 18.w : 26.w,
                      height: isTablet ? 18.h : 26.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD43C3C),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add,
                        size: isTablet ? 8.sp : 16,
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
                                    size: isTablet ? 10 : 16,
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
        _buildStatusToggleRow(),
        SizedBox(height: 90.h),
      ],
    ),
  );

  Future<void> _openFile(String filePath) async {
    final result = await OpenFile.open(filePath);

    if (result.type != ResultType.done) {
      // Handle error, e.g., show a snackbar
      debugPrint('Error opening file: ${result.message}');
    }
  }

  // --- NEW WIDGET: File/Image Display Chip (Styled as requested) ---
  Widget _buildAttachedFileChip(
    XFile selectedImage,
    bool isTablet,
    VoidCallback onRemove,
  ) {
    // Simple file name extraction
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
                constraints: BoxConstraints(
                  maxWidth: double.infinity,
                ), // Limit max width for readability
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

  // --- NEW WIDGET: Dynamic List Field (Enhanced UI) ---
  Widget _buildDynamicListField({
    required String label,
    required String iconAsset,
    required String hint,
    required TextEditingController controller,
    required List<String> list,
    List<String> deletedList = const [],
    required VoidCallback onAdd,
    required Function(int) onRemove,
    Function(String)? onRestore,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final labelColor = Color(0xFF303030);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Input Row (Icon, Label, Text Field, Add Button)
        Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Row(
            children: [
              Image.asset(
                iconAsset,
                width: isTablet ? 12.w : 20.w,
                height: isTablet ? 12.w : 20.w,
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
                  height: isTablet ? 26.h : 32.h, // Compact height
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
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
                            width: isTablet ? 16.w : 24.w,
                            height: isTablet ? 16.w : 24.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF75985E),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: isTablet ? 10.w : 18.w,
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

        // Added Items List (Displayed as compact chips)
        if (list.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 35.w), // Indented slightly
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
                          color: const Color(0xFF75985E),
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
                    taxProvider.fetchTaxes();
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
                                    height: isTablet ? 28.h : 34.h,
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
                                      horizontal: isTablet ? 10.w : 12.w,
                                      vertical: isTablet ? 6.h : 8.h,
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
                                height: isTablet ? 32.h : 40.h,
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
    final packagecategories = provider.packageCategoryModels
        .where((st) => st.status == true)
        .map((item) => item.name);
    final label = "Package Category";
    final hint = "Select";
    final iconAsset = "assets/images/packagecategory.png";
    if (packagecategories != null &&
        !packagecategories.contains(_selectedCategory)) {
      _selectedCategory = null;
    }
    if (provider.isLoading && !_isCategoriesLoaded) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: isTablet ? 16.w : 20.w,
              height: isTablet ? 16.w : 20.w,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10.w),
            Text(
              "Loading Categories...",
              style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
            ),
          ],
        ),
      );
    }

    if (_isCategoriesLoaded && provider.packageCategoryModels.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Text(
          "No categories found.",
          style: TextStyle(
            color: Colors.red,
            fontSize: isTablet ? 7.sp : 12.sp,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Image.asset(
            iconAsset,
            width: isTablet ? 12.w : 20.w,
            height: isTablet ? 12.w : 20.w,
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
                    color: Color(0xFF303030),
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
                      .where((packstatus) => packstatus.status == true)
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
            width: isTablet ? 12.w : 20.w,
            height: isTablet ? 12.w : 20.w,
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
                  SizedBox(width: 5.w),
                  Text(
                    '* ',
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
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (itineraryList.isEmpty) {
      return Center(
        child: Text(
          "Enter number of days in Basic Details first.",
          style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
        ),
      );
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
    final descController = day["descController"] as TextEditingController;
    final images = day["images"] as List<XFile>;
    final existingImagePaths = day["itineraryImagePath"] as List<String>? ?? [];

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
          Row(
            children: [
              Image.asset(
                "assets/images/amenity_name.png",
                width: isTablet ? 12.w : 20.w,
                height: isTablet ? 12.w : 20.w,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  "Day ${index + 1} Heading",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          // Heading Input
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: TextField(
              controller: headingController,
              maxLines: 1,
              decoration: InputDecoration(
                hintText: "Enter day heading (e.g., Arrival at Destination)",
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

          // Description Label
          Text(
            "Description",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 13.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF303030),
            ),
          ),
          SizedBox(height: 6.h),

          // Description Input
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: TextField(
              controller: descController,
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
              height: isTablet ? 24.h : 30.h,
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
                    width: isTablet ? 10.w : 15.w,
                    height: isTablet ? 10.w : 15.w,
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

          // Show existing images AND newly uploaded images
          if (existingImagePaths.isNotEmpty || images.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                // Existing images from API
                ...existingImagePaths.map((imageUrl) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6.r),
                        child: Image.network(
                          imageUrl,
                          width: isTablet ? 55.w : 65.w,
                          height: isTablet ? 55.w : 65.w,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: isTablet ? 55.w : 65.w,
                              height: isTablet ? 55.w : 65.w,
                              color: Colors.grey[200],
                              child: Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: isTablet ? 55.w : 65.w,
                              height: isTablet ? 55.w : 65.w,
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.error,
                                color: Colors.grey,
                                size: isTablet ? 20 : 24,
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () {
                            // Remove existing image logic
                            _removeExistingItineraryImage(index, imageUrl);
                          },
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Icon(
                              Icons.close,
                              size: isTablet ? 10.w : 12.w,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),

                // Newly uploaded images
                ...images.asMap().entries.map((entry) {
                  final imgIndex = entry.key;
                  final img = entry.value;

                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6.r),
                        child: Image.file(
                          File(img.path),
                          width: isTablet ? 55.w : 65.w,
                          height: isTablet ? 55.w : 65.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              images.removeAt(imgIndex);
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Icon(
                              Icons.close,
                              size: isTablet ? 10.w : 12.w,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _removeExistingItineraryImage(int dayIndex, String imageUrl) {
    setState(() {
      final day = itineraryList[dayIndex];
      final existingImages = day["itineraryImagePath"] as List<String>;
      final imageIndex = existingImages.indexOf(imageUrl);

      if (imageIndex != -1) {
        // Track the removed image index for this day
        if (!_removedItineraryImageIndices.containsKey(dayIndex)) {
          _removedItineraryImageIndices[dayIndex] = [];
        }
        _removedItineraryImageIndices[dayIndex]!.add(imageIndex);

        // Remove from UI
        existingImages.removeAt(imageIndex);

        debugPrint(
          "🗑️ Removed image at index $imageIndex for Day ${dayIndex + 1}",
        );
      }
    });
  }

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
            height: isTablet ? 28.h : 40.h,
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
                  width: isTablet ? 10.w : 18.w,
                  height: isTablet ? 10.w : 18.w,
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

  Widget _buildStatusToggleRow() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          'assets/images/status.png',
          width: isTablet ? 12.w : 22.w,
          height: isTablet ? 12.h : 22.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Switch(
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                    activeTrackColor: const Color(0xFF2563EB),
                    activeColor: const Color(0xFFFFFFFF),
                    inactiveTrackColor: const Color(0xFFFDEAEA),
                    inactiveThumbColor: const Color(0xFFEB5757),
                    trackOutlineColor: MaterialStateProperty.all(
                      Colors.transparent,
                    ),
                  ),
                ),
              ),
            ],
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
          height: isTablet ? 28.h : 35.h,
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
                "Update Package",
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
