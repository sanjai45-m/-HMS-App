import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/item/update_item_request.dart';
import 'package:hms_backoffice/providers/item/update_item_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/item/item_response_model.dart';
import '../../providers/item/item_list_provider.dart';
import '../../providers/measurement/measurement_provider.dart';
import '../../providers/tax/tax_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';
import 'item_screen.dart';

class UpdateItemScreen extends StatefulWidget {
  final Item? item;

  const UpdateItemScreen({super.key, this.item});

  @override
  State<UpdateItemScreen> createState() => _UpdateItemScreenState();
}

class _UpdateItemScreenState extends State<UpdateItemScreen>
    with SingleTickerProviderStateMixin {
  int selectedTabIndex = 0;
  late PageController _pageController;
  late TabController _tabController;
  String? _selectedUnit;
  List<String> _units = [];
  bool _deleteImage = false;
  bool _showGstDetails = false;
  String? _selectedTaxRate;
  String? _existingImageUrl;
  DateTime? _selectedDate;
  bool isActive = true;
  String? _selectedPricingRateType;
  final List<String> _pricingRateTypes = ["With Tax", "Without Tax"];
  final List<String> tabs = ["Pricing", "Stock", "Others"];
  List<String> _taxRates = [];
  bool get isTablet => ScreenUtil().screenWidth > 600;
  bool _isLowStockAlertEnabled = false;
  File? _selectedImage;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _purchaseRateController = TextEditingController();
  final TextEditingController _hsnController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _openingStockController = TextEditingController();
  final TextEditingController _lowStockQuantityController =
      TextEditingController();
  final TextEditingController _itemCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _tabController = TabController(length: 2, vsync: this);
    _selectedPricingRateType = _pricingRateTypes[0];
    _selectedDate = DateTime.now();
    _initializeFormData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final measurementProvider = Provider.of<MeasurementProvider>(
        context,
        listen: false,
      );
      measurementProvider.fetchAllMeasurements().then((success) {
        if (success && measurementProvider.measurements.isNotEmpty) {
          setState(() {
            final uniqueMeasurements = <String>{};
            _units = measurementProvider.measurements
                .where((m) {
                  final displayText = m.displayText.trim();
                  return uniqueMeasurements.add(displayText);
                })
                .map((m) => m.displayText.trim())
                .toList();

            if (widget.item != null) {
              final itemMeasurement = widget.item!.measurementName.trim();
              if (_units.contains(itemMeasurement)) {
                _selectedUnit = itemMeasurement;
              } else {
                final lowerItemMeasurement = itemMeasurement.toLowerCase();
                final matchingUnit = _units.firstWhere(
                  (unit) => unit.toLowerCase() == lowerItemMeasurement,
                  orElse: () => _units.isNotEmpty ? _units[0] : '',
                );
                _selectedUnit = matchingUnit;
              }
            } else {
              _selectedUnit = _units.isNotEmpty ? _units[0] : null;
            }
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

            if (widget.item != null && widget.item!.gstpercentage! > 0) {
              final matchingTax = _taxRates.firstWhere(
                (tax) => tax.contains(widget.item!.gstpercentage.toString()),
                orElse: () => _taxRates.isNotEmpty ? _taxRates[0] : '',
              );
              _selectedTaxRate = matchingTax;
              _showGstDetails = true;
            } else {
              _selectedTaxRate = _taxRates.isNotEmpty ? _taxRates[0] : null;
            }
          });
        }
      });
    });
  }

  List<String> _getUniqueUnits() {
    final uniqueUnits = <String>{};
    final result = <String>[];

    for (final unit in _units) {
      if (uniqueUnits.add(unit)) {
        result.add(unit);
      }
    }

    return result;
  }

  void _initializeFormData() {
    final item = widget.item;
    if (item == null) return;

    _nameController.text = item.itemName ?? '';
    _purchaseRateController.text = (item.purchaseRate ?? 0).toStringAsFixed(2);
    _hsnController.text = item.hsnCode ?? '';
    _itemCodeController.text = item.itemCode ?? '';

    final description = item.description ?? '';
    if (description.toLowerCase() == '' || description.trim().isEmpty) {
      _descriptionController.text = '';
    } else {
      _descriptionController.text = description;
    }

    _openingStockController.text = (item.openingStock ?? 0).toStringAsFixed(1);
    _existingImageUrl = item.itemImage;
    _itemCodeController.text = item.itemCode;
    isActive = item.status;
    final itemType = (item.itemType ?? '').toLowerCase();
    final itemTypeIndex = itemType == "service" ? 1 : 0;
    if (_tabController.length > itemTypeIndex) {
      _tabController.index = itemTypeIndex;
    }

    if (item.taxId != null) {
      _selectedPricingRateType = "With Tax";
    } else {
      _selectedPricingRateType = "Without Tax";
    }

    _isLowStockAlertEnabled = (item.minimumStockLevel ?? 0) > 0;
    if (_isLowStockAlertEnabled) {
      _lowStockQuantityController.text = (item.minimumStockLevel ?? 0)
          .toString();
    }

    _showGstDetails = (item.gstpercentage ?? 0) > 0;
    _selectedDate = item.updatedDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
    _nameController.dispose();
    _purchaseRateController.dispose();
    _hsnController.dispose();
    _descriptionController.dispose();
    _openingStockController.dispose();
    _lowStockQuantityController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      useRootNavigator: false,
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
      isScrollControlled: true,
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
            _deleteImage = false;
          });
        } else {
          _tryAlternativeImageApproach(pickedFile);
        }
      }
    } catch (e) {
      ToastService.showError(context, 'Error picking image: $e');
    }
  }

  void _tryAlternativeImageApproach(XFile pickedFile) {
    setState(() {
      _selectedImage = File(pickedFile.path);
    });
  }

  Widget _buildSelectedImageView() {
    return Container(
      padding: EdgeInsets.all(isTablet ? 6.w : 12.w),
      decoration: BoxDecoration(
        color: const Color(0xffF9F9F9),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xffE9E9E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/file.png',
                width: isTablet ? 18.w : 24.w,
                height: isTablet ? 18.h : 24.h,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  path.basename(_selectedImage!.path),
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedImage = null;
                  });
                },
                child: Image.asset(
                  'assets/images/trash.png',
                  width: isTablet ? 18.w : 24.w,
                  height: isTablet ? 18.h : 24.h,
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 2.h : 4.h),
          Padding(
            padding: EdgeInsets.only(left: isTablet ? 30.w : 36.w),
            child: GestureDetector(
              onTap: () => _viewImage(_selectedImage!),
              child: Text(
                "Click to view",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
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

  Widget _buildImageDisplay() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset("assets/images/add_image.png", height: 25.h, width: 25.w),
        Text(
          "Add Image",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 10.sp,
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

  Future<void> _updateItem(UpdateItemProvider createItemProvider) async {
    if (_nameController.text.isEmpty) {
      ToastService.showError(context, 'Please enter item name');
      return;
    }

    if (_isLowStockAlertEnabled && _lowStockQuantityController.text.isEmpty) {
      ToastService.showError(context, 'Please enter low stock quantity');
      return;
    }

    if (_purchaseRateController.text.isEmpty) {
      ToastService.showError(context, 'Please enter purchase rate');
      return;
    }

    if (_purchaseRateController.text.isEmpty) {
      ToastService.showError(context, 'Please enter purchase rate');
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

    bool finalDeleteImageStatus = _deleteImage;

    if (_selectedImage != null) {
      finalDeleteImageStatus = false;
    }

    bool originalImageExists =
        widget.item?.itemImage != null && widget.item!.itemImage!.isNotEmpty;
    if (!originalImageExists) {
      finalDeleteImageStatus = false;
    }
    final request = UpdateItemRequest(
      TaxId: taxId,
      itemId: widget.item!.itemId.toString(),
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
      Status: isActive,
      DeleteImage: finalDeleteImageStatus,
    );
    File? imageToSend;
    if (finalDeleteImageStatus) {
      imageToSend = null;
    } else {
      imageToSend = _selectedImage;
    }

    final success = await createItemProvider.updateItem(
      request,
      itemImage: imageToSend,
      context: context,
    );
    if (success) {
      ToastService.showSuccess(context, 'Item updated successfully!');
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
      ToastService.showError(context, 'Failed to update item');
    }
  }

  Widget _buildNetworkImageView() {
    return Container(
      padding: EdgeInsets.all(isTablet ? 6.w : 12.w),
      decoration: BoxDecoration(
        color: const Color(0xffF9F9F9),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xffE9E9E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/file.png',
                width: isTablet ? 18.w : 24.w,
                height: isTablet ? 18.h : 24.h,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  _existingImageUrl!.split('/').last,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _existingImageUrl = null;
                    _deleteImage = true;
                  });
                },
                child: Image.asset(
                  'assets/images/trash.png',
                  width: isTablet ? 18.w : 24.w,
                  height: isTablet ? 18.h : 24.h,
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 2.h : 4.h),
          Padding(
            padding: EdgeInsets.only(left: isTablet ? 30.w : 36.w),
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.black,
                    child: Image.network(
                      BaseUrl.imageUrl + _existingImageUrl!,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
              child: Text(
                "Click to view",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: GradientAppBar(
        title: "Update Items",
        onBack: () => Navigator.of(context).pop(),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: width * 0.05,
          right: width * 0.05,
          bottom: height * 0.04,
        ),
        child: Consumer<UpdateItemProvider>(
          builder: (context, createItemProvider, child) {
            return SizedBox(
              height: height * 0.05,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: createItemProvider.isLoading
                    ? null
                    : () => _updateItem(createItemProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF75985E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: createItemProvider.isLoading
                    ? SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        "Save Item",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 16.sp,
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
                    .map((m) => m.displayText.toUpperCase())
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
                          hintStyle: TextStyle(color: Colors.grey.shade400),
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
                          borderRadius: BorderRadius.circular(8.r),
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

                                              if (newValue == "Without Tax") {
                                                _showGstDetails = false;
                                                _selectedTaxRate = null;
                                                _hsnController.clear();
                                              } else if (newValue ==
                                                      "With Tax" &&
                                                  widget.item?.taxId != null) {
                                                _showGstDetails = true;
                                              }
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
                                  child: _selectedImage != null
                                      ? _buildSelectedImageView()
                                      : _existingImageUrl != null &&
                                            _existingImageUrl!.isNotEmpty
                                      ? _buildNetworkImageView()
                                      : _buildImageDisplay(),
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
                              SizedBox(height: height * 0.008),

                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 9.w,
                                  vertical: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        text: 'Status ',
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xff474747),
                                        ),
                                        children: [
                                          TextSpan(
                                            text: isActive
                                                ? '(Active)'
                                                : '(Inactive)',
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w500,
                                              color: isActive
                                                  ? const Color(0xFF0CB417)
                                                  : const Color(0xFFF82929),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Transform.scale(
                                      scale: 0.7,
                                      child: Material(
                                        type: MaterialType.transparency,
                                        child: SwitchTheme(
                                          data: SwitchThemeData(
                                            thumbColor:
                                                MaterialStateProperty.all(
                                                  Colors.white,
                                                ),
                                            trackColor:
                                                MaterialStateProperty.resolveWith<
                                                  Color
                                                >((states) {
                                                  return states.contains(
                                                        MaterialState.selected,
                                                      )
                                                      ? const Color(0xFF75985E)
                                                      : const Color(0xFFE0E0E0);
                                                }),
                                            trackOutlineColor:
                                                MaterialStateProperty.all(
                                                  Colors.transparent,
                                                ),
                                            trackOutlineWidth:
                                                MaterialStateProperty.all(0.0),
                                          ),
                                          child: Switch(
                                            value: isActive,
                                            onChanged: (value) {
                                              setState(() {
                                                isActive = value;
                                              });
                                            },
                                            materialTapTargetSize:
                                                MaterialTapTargetSize.padded,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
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
