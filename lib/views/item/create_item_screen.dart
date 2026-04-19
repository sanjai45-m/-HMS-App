import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../models/item/create_item_model.dart';
import '../../providers/item/create_item_provider.dart';
import '../../providers/item/item_list_provider.dart';
import '../../providers/measurement/measurement_provider.dart';
import '../../providers/tax/tax_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';
import 'item_screen.dart';

class CreateItemScreen extends StatefulWidget {
  const CreateItemScreen({super.key});

  @override
  State<CreateItemScreen> createState() => _CreateItemScreenState();
}

class _CreateItemScreenState extends State<CreateItemScreen>
    with SingleTickerProviderStateMixin {
  int selectedTabIndex = 0;
  late PageController _pageController;
  late TabController _tabController;
  String? _selectedUnit;
  List<String> _units = [];
  bool _showGstDetails = false;
  String? _selectedTaxRate;
  bool _unitField = false;

  DateTime? _selectedDate;

  String? _selectedPricingRateType;
  final List<String> _pricingRateTypes = ["With Tax", "Without Tax"];

  final List<String> tabs = ["Pricing", "Stock", "Others"];
  List<String> _taxRates = [];

  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _isLowStockAlertEnabled = false;

  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _tabController = TabController(length: 2, vsync: this);
    _selectedPricingRateType = _pricingRateTypes[0];
    _selectedDate = DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final measurementProvider = Provider.of<MeasurementProvider>(
        context,
        listen: false,
      );
      measurementProvider.fetchAllMeasurements().then((success) {
        if (success && measurementProvider.measurements.isNotEmpty) {
          setState(() {
            _units = measurementProvider.measurements
                .map((m) => m.displayText)
                .toList();
            _selectedUnit = _units.isNotEmpty ? _units[0] : null;
          });
        }
      });

      final taxProvider = Provider.of<GetAllTaxProvider>(
        context,
        listen: false,
      );
      taxProvider.fetchAllTaxes().then((success) {
        if (success && taxProvider.taxes != null) {
          setState(() {
            _taxRates = taxProvider.taxes!.tax.map((tax) {
              return "${tax.taxName} @ ${tax.percentage}%";
            }).toList();
            _selectedTaxRate = _taxRates.isNotEmpty ? _taxRates[0] : null;
          });
        }
      });
    });
  }

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _purchaseRateController = TextEditingController();
  final TextEditingController _hsnController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _openingStockController = TextEditingController();
  final TextEditingController _itemCodeController = TextEditingController();
  final TextEditingController _lowStockQuantityController =
      TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
      useRootNavigator: false,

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
              dayStyle: TextStyle(fontSize: isTablet ? 8.sp : 11.sp),
              weekdayStyle: TextStyle(fontSize: 10.sp),
              yearStyle: TextStyle(fontSize: isTablet ? 8.sp : 11.sp),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                textStyle: TextStyle(fontSize: isTablet ? 8.sp : 11.sp),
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

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Library'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await Future.delayed(const Duration(milliseconds: 300));

                  try {
                    final cameras = await availableCameras();
                    if (cameras.isEmpty) {
                      if (mounted) {
                        ToastService.showError(context, "No camera available");
                      }
                      return;
                    }

                    if (mounted) {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CameraScreen(
                            onImageCaptured: (File imageFile) {
                              setState(() {
                                _selectedImage = imageFile;
                              });

                              ToastService.showSuccess(
                                context,
                                "Photo captured successfully",
                              );
                            },
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ToastService.showError(context, "Camera error: $e");
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        await Future.delayed(Duration(milliseconds: 100));
        final fileExists = await file.exists();
        final fileSize = fileExists ? await file.length() : 0;

        if (fileExists && fileSize > 0) {
          setState(() {
            _selectedImage = file;
          });
        } else {
          _tryAlternativeImageApproach(pickedFile);
        }
      } else {}
    } catch (e) {
      ToastService.showError(context, "Error picking image: $e");
    }
  }

  void _tryAlternativeImageApproach(XFile pickedFile) {
    setState(() {
      _selectedImage = File(pickedFile.path);
    });
  }

  Widget _buildImageDisplay() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          "assets/images/add_image.png",
          height: isTablet ? 20.h : 25.h,
          width: isTablet ? 20.w : 25.w,
        ),
        Text(
          "Add Image",
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            color: Color(0xFF828282),
          ),
        ),
      ],
    );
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
                              fontSize: isTablet ? 8.sp : 12.sp,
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
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 14.w : 20.w,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveItem(CreateItemProvider createItemProvider) async {
    if (_nameController.text.isEmpty) {
      ToastService.showError(context, "Please enter item name");
      return;
    }

    if (_selectedUnit == null) {
      ToastService.showError(context, "Please select a unit for the item");
      return;
    }
    // if (_isLowStockAlertEnabled && _lowStockQuantityController.text.isEmpty) {
    //   ToastService.showError(context, "Please enter low stock quantity");
    //   return;
    // }

    if (_purchaseRateController.text.isEmpty) {
      ToastService.showError(context, "Please enter purchase rate");
      return;
    }

    final measurementProvider = Provider.of<MeasurementProvider>(
      context,
      listen: false,
    );
    final selectedMeasurement = measurementProvider.measurements.firstWhere(
      (m) => m.displayText == _selectedUnit,
      orElse: () => measurementProvider.measurements.first,
    );

    double? gstPercentage;
    if (_showGstDetails && _selectedTaxRate != null) {
      try {
        final percentagePart = _selectedTaxRate!.split('@').last.trim();
        final percentageValue = percentagePart.replaceAll('%', '').trim();
        gstPercentage = double.tryParse(percentageValue);
      } catch (e) {
        gstPercentage = 0.0;
      }
    }

    int? taxId;
    if (_showGstDetails && _selectedTaxRate != null) {
      final taxProvider = Provider.of<GetAllTaxProvider>(
        context,
        listen: false,
      );
      if (taxProvider.taxes != null) {
        final selectedTax = taxProvider.taxes!.tax.firstWhere(
          (tax) => "${tax.taxName} @ ${tax.percentage}%" == _selectedTaxRate,
          orElse: () => taxProvider.taxes!.tax.first,
        );
        taxId = selectedTax.taxId;
        print('Selected TaxId: $taxId');
      }
    } else {}

    final request = CreateItemRequest(
      name: _nameController.text,
      measurementId: selectedMeasurement.measurementId,
      purchaseRate: double.tryParse(_purchaseRateController.text) ?? 0.0,
      hsnCode: _hsnController.text.isNotEmpty ? _hsnController.text : '',
      itemType: _tabController.index == 0 ? "Product" : "Service",
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : '',
      gstPercentage: gstPercentage,
      minimumStockLevel: _isLowStockAlertEnabled
          ? int.tryParse(_lowStockQuantityController.text)
          : null,
      withTax: _selectedPricingRateType == "With Tax",
      lowStockAlert: _isLowStockAlertEnabled,
      openingStock: _openingStockController.text.isNotEmpty
          ? double.tryParse(_openingStockController.text)
          : null,
      asOfDate: _selectedDate != null
          ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
          : null,
      TaxId: taxId,
      ItemCode: _itemCodeController.text.isNotEmpty
          ? _itemCodeController.text
          : null,
    );

    final success = await createItemProvider.createItem(
      request,
      itemImage: _selectedImage,
      context: context,
    );

    if (success) {
      ToastService.showSuccess(context, "Item created successfully!");
      final itemListProvider = Provider.of<ItemListProvider>(
        context,
        listen: false,
      );
      await itemListProvider.fetchItems(context: context);
      pushAndRemoveUntilFast(
        context,
        ItemsScreen(),
        (route) => route.isFirst,
        ms: 100,
      );
    } else {
      ToastService.showError(
        context,
        createItemProvider.errorMessage ?? 'Failed to create item',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: GradientAppBar(
        title: "Create Items",
        onBack: () => Navigator.of(context).pop(),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: width * 0.05,
          right: width * 0.05,
          bottom: height * 0.04,
        ),
        child: Consumer<CreateItemProvider>(
          builder: (context, createItemProvider, child) {
            return SizedBox(
              height: isTablet ? (height * 0.04) : (height * 0.05),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: createItemProvider.isLoading
                    ? null
                    : () => _saveItem(createItemProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF75985E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: createItemProvider.isLoading
                    ? SizedBox(
                        width: isTablet ? 10.w : 20.w,
                        height: isTablet ? 10.h : 20.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        "Save Item",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            );
          },
        ),
      ),
      body: Consumer<MeasurementProvider>(
        builder: (context, measurementProvider, child) {
          if (_units.isEmpty && measurementProvider.measurements.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                _units = measurementProvider.measurements
                    .map((m) => m.displayText)
                    .toList();
                _selectedUnit = _units.isNotEmpty ? _units[0] : null;
              });
            });
          }
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.04),
            child: SingleChildScrollView(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: height * 0.02),
                    RichText(
                      softWrap: true,
                      text: TextSpan(
                        text: "Item Name",
                        style: AppTextStyles.baseTextStyle().copyWith(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          color: Color(0xFF4B5563),
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: ' *',
                            style: AppTextStyles.baseTextStyle().copyWith(
                              color: const Color(0xffEF4444),
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.005),
                    SizedBox(
                      height: isTablet ? 28.h : 35.h,
                      child: TextField(
                        controller: _nameController,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                        decoration: InputDecoration(
                          hintText: "Eg: Kissan Jam",
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: isTablet ? 8.sp : 10.sp,
                          ),
                          filled: true,
                          fillColor: Color(0xFFF6F6F6),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: width * 0.04,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.02),
                    Text(
                      "Item Type",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4B5563),
                        fontSize: isTablet ? 8.sp : 13.sp,
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Container(
                      height: 30.h,
                      width: 100.w,
                      padding: EdgeInsets.all(3.sp),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: false,
                        dividerColor: Colors.transparent,
                        indicatorColor: Colors.transparent,
                        indicator: BoxDecoration(
                          color: const Color(0xFF75985E),
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.black87,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 11.sp,
                        ),
                        unselectedLabelStyle: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: isTablet ? 8.sp : 11.sp,
                        ),
                        indicatorPadding: EdgeInsets.zero,
                        labelPadding: EdgeInsets.zero,
                        padding: EdgeInsets.zero,
                        indicatorSize: TabBarIndicatorSize.tab,
                        tabs: const [
                          Tab(child: Center(child: Text("Product"))),
                          // Tab(child: Center(child: Text("Service"))),
                        ],
                      ),
                    ),

                    SizedBox(height: height * 0.02),

                    // Tabs
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.0,
                          ),
                          bottom: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.0,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(tabs.length, (index) {
                          final isSelected = index == selectedTabIndex;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _pageController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                color: Colors.transparent,
                                padding: EdgeInsets.only(top: 10.h),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      tabs[index],
                                      style: TextStyle(
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? const Color(0xFF1FA155)
                                            : Colors.grey.shade600,
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                    ),
                                    SizedBox(height: height * 0.009),
                                    Container(
                                      height: 2,
                                      color: isSelected
                                          ? const Color(0xFF1FA155)
                                          : Colors.transparent,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    SizedBox(height: height * 0.02),
                    SizedBox(
                      height: height * 0.5,
                      child: PageView(
                        physics: const NeverScrollableScrollPhysics(),
                        controller: _pageController,
                        onPageChanged: (index) {
                          setState(() {
                            selectedTabIndex = index;
                          });
                        },
                        children: [
                          ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              if (measurementProvider.isLoading)
                                Container(
                                  height: 35.h,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF6F6F6),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(
                                    child: SizedBox(
                                      width: 20.w,
                                      height: 20.h,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                )
                              else if (measurementProvider.errorMessage != null)
                                Container(
                                  height: 35.h,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF6F6F6),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Error loading units',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Consumer<MeasurementProvider>(
                                  builder: (context, provider, _) {
                                    return buildCommonDropdown<String>(
                                      label: "Unit",
                                      hint: "Select",
                                      value: _selectedUnit,
                                      items: _units,
                                      isRequired: true,
                                      getItemLabel: (s) => s,
                                      onChanged: (val) {
                                        setState(() {
                                          _selectedUnit = val;
                                        });
                                      },
                                      validator: (value) {
                                        if (value == null) {
                                          return "Unit is required.";
                                        }
                                        return null;
                                      },
                                      context: context,
                                    );
                                  },
                                ),
                              SizedBox(height: height * 0.01),
                              GestureDetector(
                                onTap: () {
                                  setState(
                                    () => _showGstDetails = !_showGstDetails,
                                  );
                                },
                                child: Text(
                                  "+ Add GST & Tax Details",
                                  style: TextStyle(
                                    color: Color(0xFF1FA155),
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 10.sp,
                                  ),
                                ),
                              ),
                              if (_showGstDetails) ...[
                                SizedBox(height: height * 0.02),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "HSN",
                                              style: TextStyle(
                                                color: Color(0xFF4B5563),
                                              ),
                                            ),
                                            SizedBox(height: 5.h),
                                            SizedBox(
                                              height: isTablet ? 28.h : 37.h,
                                              child: TextField(
                                                controller: _hsnController,
                                                keyboardType:
                                                    TextInputType.number,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter.allow(
                                                    RegExp(r'^\d*\.?\d*'),
                                                  ),
                                                ],
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 13.sp,
                                                ),
                                                decoration: InputDecoration(
                                                  hintText: "Eg: 100",
                                                  hintStyle: TextStyle(
                                                    color: Colors.grey.shade400,
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 10.sp,
                                                  ),
                                                  filled: true,
                                                  fillColor: Color(0xFFF6F6F6),
                                                  contentPadding:
                                                      EdgeInsets.symmetric(
                                                        vertical: 0,
                                                        horizontal:
                                                            width * 0.04,
                                                      ),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                    borderSide: BorderSide.none,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: width * 0.04),
                                    Expanded(
                                      child: SizedBox(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Consumer<GetAllTaxProvider>(
                                              builder: (context, taxProvider, child) {
                                                if (taxProvider.isLoading) {
                                                  return Container(
                                                    height: 30.h,
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF6F6F6),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Center(
                                                      child: SizedBox(
                                                        width: 20.w,
                                                        height: 20.h,
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                            ),
                                                      ),
                                                    ),
                                                  );
                                                } else if (taxProvider
                                                        .errorMessage !=
                                                    null) {
                                                  return Container(
                                                    height: 30.h,
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF6F6F6),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        'Error loading taxes',
                                                        style: TextStyle(
                                                          color: Colors.red,
                                                          fontSize: isTablet
                                                              ? 8.sp
                                                              : 12.sp,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                } else {
                                                  return buildCommonDropdown<
                                                    String
                                                  >(
                                                    label: "Tax Rate",
                                                    hint: "Select",
                                                    value: _selectedTaxRate,
                                                    items: _taxRates,
                                                    isRequired: false,
                                                    getItemLabel: (s) => s,
                                                    onChanged:
                                                        (String? newValue) {
                                                          setState(() {
                                                            _selectedTaxRate =
                                                                newValue;
                                                          });
                                                        },
                                                    // validator: (value) {
                                                    //   if (value == null) {
                                                    //     return "Unit is required.";
                                                    //   }
                                                    //   return null;
                                                    // },
                                                    context: context,
                                                  );
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 3.h),
                                GestureDetector(
                                  onTap: () {
                                    setState(() => _showGstDetails = false);
                                  },
                                  child: Text(
                                    "Remove Details",
                                    style: TextStyle(
                                      color: Color(0xFFE73C3C),
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(height: height * 0.02),
                              RichText(
                                softWrap: true,
                                text: TextSpan(
                                  text: "Purchase Rate",
                                  style: AppTextStyles.baseTextStyle().copyWith(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: Color(0xFF4B5563),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: ' *',
                                      style: AppTextStyles.baseTextStyle()
                                          .copyWith(
                                            color: const Color(0xffEF4444),
                                            fontSize: isTablet ? 8.sp : 13.sp,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: height * 0.008),
                              SizedBox(
                                height: 35.h,
                                child: TextField(
                                  controller: _purchaseRateController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d*'),
                                    ),
                                  ],
                                  decoration: InputDecoration(
                                    hintText: "Eg: 100",
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: isTablet ? 8.sp : 10.sp,
                                    ),
                                    filled: true,
                                    fillColor: Color(0xFFF6F6F6),

                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: width * 0.04,
                                      vertical: 6.h,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide.none,
                                    ),
                                    suffixIcon: Padding(
                                      padding: EdgeInsets.only(right: 8.w),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedPricingRateType,
                                          isDense: true,
                                          icon: const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: Color(0xff727A84),
                                            size: 20,
                                          ),
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 10.sp,
                                            color: Colors.black,
                                          ),
                                          dropdownColor: Colors.white,
                                          onChanged: (String? newValue) {
                                            setState(() {
                                              _selectedPricingRateType =
                                                  newValue;
                                            });
                                          },
                                          items: _pricingRateTypes.map((value) {
                                            return DropdownMenuItem<String>(
                                              value: value,
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 6.w,
                                                ),
                                                child: Text(value),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: height * 0.1),
                            ],
                          ),
                          ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              SizedBox(height: height * 0.005),
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Stock Quantity",
                                            style: TextStyle(
                                              color: Color(0xFF4B5563),
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                            ),
                                          ),
                                          SizedBox(height: 5.h),
                                          SizedBox(
                                            height: isTablet ? 28.h : 35.h,
                                            child: TextField(
                                              controller:
                                                  _openingStockController,
                                              keyboardType:
                                                  TextInputType.number,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(
                                                  RegExp(r'^\d*\.?\d*'),
                                                ),
                                              ],
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                              ),
                                              decoration: InputDecoration(
                                                hintText: "Eg: 100",
                                                hintStyle: TextStyle(
                                                  color: Colors.grey.shade400,
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 10.sp,
                                                ),
                                                filled: true,
                                                fillColor: Color(0xFFF6F6F6),
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                      horizontal: width * 0.04,
                                                    ),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  borderSide: BorderSide.none,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: width * 0.04),
                                  Expanded(
                                    child: SizedBox(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "As of Date",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w400,
                                              color: Color(0xFF4B5563),
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                            ),
                                          ),
                                          SizedBox(height: 5.h),
                                          GestureDetector(
                                            onTap: () => _selectDate(context),
                                            child: Container(
                                              height: height * 0.051,
                                              padding: EdgeInsets.symmetric(
                                                horizontal: width * 0.04,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF6F6F6),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    _selectedDate == null
                                                        ? 'Select Date'
                                                        : DateFormat(
                                                            'dd MMM yyyy',
                                                          ).format(
                                                            _selectedDate!,
                                                          ),
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.black87,
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                    ),
                                                  ),
                                                  Image.asset(
                                                    "assets/images/date_picker.png",
                                                    height: isTablet
                                                        ? 10.h
                                                        : 15.h,
                                                    width: isTablet
                                                        ? 10.w
                                                        : 15.w,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: height * 0.02),
                              Text(
                                "Item Code",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF4B5563),
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              ),
                              SizedBox(height: height * 0.008),
                              SizedBox(
                                height: isTablet ? 28.h : 35.h,
                                child: TextField(
                                  controller: _itemCodeController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d*'),
                                    ),
                                  ],
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "Eg: 100",
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: isTablet ? 7.sp : 10.sp,
                                    ),
                                    filled: true,
                                    fillColor: Color(0xFFF6F6F6),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 0,
                                      horizontal: width * 0.04,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide.none,
                                    ),
                                    // suffixIcon: DropdownButton<String>(
                                    //   value: _selectedPricingRateType,
                                    //   underline:
                                    //       Container(),
                                    //   // icon: Row(
                                    //   //   mainAxisSize: MainAxisSize.min,
                                    //   //   children: [
                                    //   //     const Icon(
                                    //   //       Icons.keyboard_arrow_down_rounded,
                                    //   //       color: Colors.black54,
                                    //   //     ),
                                    //   //     SizedBox(width: 3),
                                    //   //   ],
                                    //   // ),
                                    //   // Set onChanged to null to disable the dropdown
                                    //   onChanged: null,
                                    //   items: _pricingRateTypes
                                    //       .map<DropdownMenuItem<String>>((
                                    //         String value,
                                    //       ) {
                                    //         return DropdownMenuItem<String>(
                                    //           value: value,
                                    //           child: Text(
                                    //             value,
                                    //             style: TextStyle(
                                    //               color: Colors.transparent,
                                    //               fontSize: isTablet ? 8.sp : 10.sp,
                                    //             ),
                                    //           ),
                                    //         );
                                    //       })
                                    //       .toList(),
                                    // ),
                                  ),
                                ),
                              ),
                              SizedBox(height: height * 0.02),
                              Row(
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/bell.png",
                                        height: isTablet ? 14.h : 18.h,
                                        width: isTablet ? 14.w : 18.w,
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(
                                        "Low Stock Alert",
                                        style: TextStyle(
                                          color: Color(0xFF4B5563),
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Switch(
                                    value: _isLowStockAlertEnabled,
                                    onChanged: (value) {
                                      setState(() {
                                        _isLowStockAlertEnabled = value;
                                      });
                                    },
                                    thumbIcon:
                                        MaterialStateProperty.resolveWith<
                                          Icon?
                                        >((Set<MaterialState> states) {
                                          return const Icon(
                                            null,
                                            color: Colors.white,
                                          );
                                        }),
                                    activeTrackColor: const Color(0xFF75985E),
                                    activeColor: Colors.white,
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: Colors.grey.shade300,
                                    trackOutlineColor:
                                        MaterialStateProperty.all(
                                          Colors.transparent,
                                        ),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ],
                              ),
                              if (_isLowStockAlertEnabled) ...[
                                SizedBox(height: height * 0.02),
                                Text(
                                  "Low Stock Quantity",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF4B5563),
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                                SizedBox(height: height * 0.008),
                                SizedBox(
                                  height: isTablet ? 28.h : 35.h,
                                  child: TextField(
                                    controller: _lowStockQuantityController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d*\.?\d*'),
                                      ),
                                    ],
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Ex: 05",
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: isTablet ? 8.sp : 10.sp,
                                      ),
                                      filled: true,
                                      fillColor: Color(0xFFF6F6F6),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 0,
                                        horizontal: width * 0.04,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: BorderSide.none,
                                      ),
                                      suffixIcon: Padding(
                                        padding: const EdgeInsets.only(
                                          right: 12.0,
                                        ),
                                        child: Center(
                                          widthFactor: 0,
                                          child: Text(
                                            '/ PCS',
                                            style: TextStyle(
                                              color: Color(0xFF6F6F6F),
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: height * 0.008),
                                Text(
                                  "Alert will be sent to you when stock goes below low stock Quantity",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 10.sp,
                                    color: Color(0xFFEB5569),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          ListView(
                            children: [
                              Text(
                                "Item Image",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF4B5563),
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              ),
                              SizedBox(height: isTablet ? 3.h : 5.h),
                              GestureDetector(
                                onTap: () => _showImagePicker(context),
                                child: Container(
                                  height: isTablet ? 55.h : 70.h,
                                  width: double.infinity,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: _selectedImage == null
                                      ? _buildImageDisplay()
                                      : Container(
                                          padding: EdgeInsets.all(
                                            isTablet ? 6.w : 12.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xffF9F9F9,
                                            ).withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xffE9E9E9),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Row(
                                                children: [
                                                  Image.asset(
                                                    'assets/images/file.png',
                                                    width: isTablet
                                                        ? 18.w
                                                        : 24.w,
                                                    height: isTablet
                                                        ? 18.h
                                                        : 24.h,
                                                  ),
                                                  SizedBox(width: 12.w),
                                                  Expanded(
                                                    child: Text(
                                                      path.basename(
                                                        _selectedImage!.path,
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 13.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () => setState(
                                                      () =>
                                                          _selectedImage = null,
                                                    ),
                                                    child: Image.asset(
                                                      'assets/images/trash.png',
                                                      width: isTablet
                                                          ? 18.w
                                                          : 24.w,
                                                      height: isTablet
                                                          ? 18.h
                                                          : 24.h,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(
                                                height: isTablet ? 2.h : 4.h,
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  left: isTablet ? 30.w : 36.w,
                                                ),
                                                child: GestureDetector(
                                                  onTap: () =>
                                                      _selectedImage != null
                                                      ? _viewImage(
                                                          _selectedImage!,
                                                        )
                                                      : null,
                                                  child: Text(
                                                    "Click to view",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                      color: const Color(
                                                        0xffE85829,
                                                      ),
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                ),
                              ),

                              SizedBox(height: height * 0.02),
                              Text(
                                "Item Description",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF4B5563),
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              ),
                              SizedBox(height: height * 0.008),
                              SizedBox(
                                child: TextField(
                                  controller: _descriptionController,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText: "Write Item Description here",
                                    hintStyle: TextStyle(
                                      color: Color(0xFF666666),
                                      fontSize: isTablet ? 7.sp : 13.sp,
                                    ),
                                    filled: true,
                                    fillColor: Color(0xFFF6F6F6),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                      horizontal: width * 0.04,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
