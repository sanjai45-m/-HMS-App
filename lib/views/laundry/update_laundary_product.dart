import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../models/laundary_product/laundary_product_model.dart';
import '../../models/laundary_product/update_laundry_product_model.dart';
import '../../providers/laundary_product/get_laundry_product_provider.dart';
import '../../providers/laundary_product/laundry_service_provider.dart';
import '../../providers/laundary_product/update_laundry_product_provider.dart';
import '../../widgets/new_label_fields.dart';
import 'laundry_main_screen.dart';

class UpdateLaundryProductScreen extends StatefulWidget {
  final LaundryProduct laundryProduct;

  const UpdateLaundryProductScreen({super.key, required this.laundryProduct});

  @override
  State<UpdateLaundryProductScreen> createState() =>
      _UpdateLaundryProductScreenState();
}

class _UpdateLaundryProductScreenState
    extends State<UpdateLaundryProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  List<ServiceRate> _serviceRates = [];
  bool _isActive = true;
  bool _isImageLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.laundryProduct.name;
    _isActive = widget.laundryProduct.status;

    _fetchLaundryServicesAndInitialize();
  }

  Future<void> _fetchLaundryServicesAndInitialize() async {
    final laundryProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );

    if (laundryProvider.laundryServices.isEmpty) {
      await laundryProvider.fetchLaundryServices();
    }

    if (mounted) {
      setState(() {
        if (widget.laundryProduct.serviceMaps.isNotEmpty) {
          _serviceRates = widget.laundryProduct.serviceMaps.map((serviceMap) {
            final serviceName = _getServiceNameFromApi(serviceMap.serviceId);
            return ServiceRate(
              serviceId: serviceMap.serviceId,
              productServiceId: serviceMap.productServiceId,
              service: serviceName,
              rate: serviceMap.prices.toString(),
            );
          }).toList();

          final selectedServicesCount = _serviceRates.length;
          final availableServicesCount = laundryProvider.laundryServices.length;

          if (selectedServicesCount < availableServicesCount) {
            _serviceRates.add(ServiceRate());
          }
        } else {
          _serviceRates = [ServiceRate()];
        }
      });
    }
  }

  Future<void> _fetchLaundryServices() async {
    final laundryProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );

    if (laundryProvider.laundryServices.isEmpty) {
      await laundryProvider.fetchLaundryServices();
    }
  }

  String? _getServiceNameFromApi(int serviceId) {
    final laundryProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );

    try {
      final service = laundryProvider.laundryServices.firstWhere(
        (service) => service.laundryServiceId == serviceId,
      );
      return service.laundryServiceName;
    } catch (e) {
      return null;
    }
  }

  int? _getServiceIdFromApi(
    String serviceName,
    LaundryServiceProvider laundryProvider,
  ) {
    try {
      final service = laundryProvider.laundryServices.firstWhere(
        (service) => service.laundryServiceName == serviceName,
      );
      return service.laundryServiceId;
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (var serviceRate in _serviceRates) {
      serviceRate.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      setState(() {
        _isImageLoading = true;
      });

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        final fileSize = await file.length();

        if (fileSize > 5 * 1024 * 1024) {
          ToastService.showError(context, 'Image size must be less than 5MB');
          return;
        }

        setState(() {
          _selectedImage = file;
        });
      }
    } catch (e) {
      ToastService.showError(context, 'Failed to pick image: ${e.toString()}');
    } finally {
      setState(() {
        _isImageLoading = false;
      });
    }
  }

  void _updateService(int index, String? service) {
    final laundryProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );
    final availableServices = laundryProvider.getServiceNames();

    final currentSelectedCount = _serviceRates
        .where((rate) => rate.service != null && rate.service!.isNotEmpty)
        .length;

    final wasPlaceholder =
        _serviceRates[index].service == null ||
        _serviceRates[index].service!.isEmpty;

    setState(() {
      _serviceRates[index].service = service;

      if (wasPlaceholder && service != null && service.isNotEmpty) {
        final newSelectedCount = currentSelectedCount + 1;
        if (newSelectedCount < availableServices.length) {
          final hasPlaceholderAtEnd =
              _serviceRates.isNotEmpty &&
              (_serviceRates.last.service == null ||
                  _serviceRates.last.service!.isEmpty);

          // if (!hasPlaceholderAtEnd) {
          //   _serviceRates.add(ServiceRate());
          // }
        }
      }
    });
  }

  void _removeService(int index) {
    final laundryProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );
    final availableServices = laundryProvider.getServiceNames();

    final removedService = _serviceRates[index];

    final currentSelectedCount = _serviceRates
        .where((rate) => rate.service != null && rate.service!.isNotEmpty)
        .length;

    setState(() {
      _serviceRates.removeAt(index);

      final newSelectedCount = currentSelectedCount - 1;
      final hasPlaceholder = _serviceRates.any(
        (rate) => rate.service == null || rate.service!.isEmpty,
      );

      if (newSelectedCount >= 1 &&
          newSelectedCount < availableServices.length &&
          !hasPlaceholder) {
        _serviceRates.add(ServiceRate());
      }

      if (_serviceRates.isEmpty) {
        _serviceRates.add(ServiceRate());
      }
    });
  }

  void _addService() {
    final laundryProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );
    final availableServices = laundryProvider.getServiceNames();

    final selectedServicesCount = _serviceRates
        .where((rate) => rate.service != null && rate.service!.isNotEmpty)
        .length;

    if (selectedServicesCount >= availableServices.length) {
      ToastService.showError(context, 'All available services have been added');
      return;
    }

    setState(() {
      _serviceRates.removeWhere(
        (rate) => rate.service == null || rate.service!.isEmpty,
      );

      _serviceRates.add(ServiceRate());
    });
  }

  List<ServiceMapItem> _convertToServiceMapItems() {
    final List<ServiceMapItem> serviceMaps = [];
    final laundryProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );

    final filledServices = _serviceRates
        .where((rate) => rate.service != null && rate.service!.isNotEmpty)
        .toList();

    for (final serviceRate in filledServices) {
      final serviceId = _getServiceIdFromApi(
        serviceRate.service!,
        laundryProvider,
      );
      if (serviceId != null) {
        serviceMaps.add(
          ServiceMapItem(
            serviceId: serviceId,
            prices:
                double.tryParse(serviceRate.rateController.text.trim()) ?? 0.0,
            productServiceId: serviceRate.productServiceId == 0
                ? null
                : serviceRate.productServiceId,
          ),
        );
      }
    }

    return serviceMaps;
  }

  bool _validateForm() {
    if (_nameController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter product name');
      return false;
    }

    final filledServices = _serviceRates
        .where((rate) => rate.service != null && rate.service!.isNotEmpty)
        .toList();

    if (filledServices.isEmpty) {
      ToastService.showError(context, 'Please add at least one service');
      return false;
    }

    for (int i = 0; i < filledServices.length; i++) {
      final serviceRate = filledServices[i];

      if (serviceRate.rateController.text.trim().isEmpty) {
        ToastService.showError(
          context,
          'Please enter rate for ${serviceRate.service}',
        );
        return false;
      }

      final rate = double.tryParse(serviceRate.rateController.text.trim());
      if (rate == null || rate <= 0) {
        ToastService.showError(
          context,
          'Please enter a valid rate for ${serviceRate.service}',
        );
        return false;
      }
    }

    final selectedServices = filledServices
        .map((rate) => rate.service!)
        .toList();
    final uniqueServices = selectedServices.toSet();
    if (selectedServices.length != uniqueServices.length) {
      ToastService.showError(context, 'Duplicate services are not allowed');
      return false;
    }

    return true;
  }

  Future<void> _updateProduct() async {
    if (!_validateForm()) return;

    final updateProvider = Provider.of<UpdateLaundryProductProvider>(
      context,
      listen: false,
    );

    final serviceMapItems = _convertToServiceMapItems();

    print(
      'Service Map Items: ${serviceMapItems.map((e) => e.toJson()).toList()}',
    );

    XFile? imageFile;
    if (_selectedImage != null) {
      imageFile = XFile(_selectedImage!.path);
    }

    final response = await updateProvider.updateLaundryProduct(
      productId: widget.laundryProduct.laundryProductId,
      name: _nameController.text.trim(),
      serviceMap: serviceMapItems,
      status: _isActive,
      image: imageFile,
    );

    if (response.status) {
      ToastService.showSuccess(context, response.message);

      final getLaundryProductProvider = Provider.of<GetLaundryProductProvider>(
        context,
        listen: false,
      );
      await getLaundryProductProvider.fetchLaundryProducts();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LaundryMainScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } else {
      ToastService.showError(context, response.message);
    }
  }

  Widget _buildImageSection() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        GestureDetector(
          onTap: _isImageLoading ? null : _pickImage,
          child: Container(
            width: isTablet ? 40.w : 50.w,
            height: isTablet ? 40.w : 50.w,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(5.r),
            ),
            child: _isImageLoading
                ? Center(
                    child: SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : _selectedImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(5.r),
                    child: Image.file(
                      _selectedImage!,
                      fit: BoxFit.cover,
                      width: isTablet ? 30.w : 50.w,
                      height: isTablet ? 30.w : 50.w,
                    ),
                  )
                : widget.laundryProduct.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(5.r),
                    child: Image.network(
                      _getFullImageUrl(widget.laundryProduct.imageUrl!),
                      fit: BoxFit.cover,
                      width: isTablet ? 30.w : 50.w,
                      height: isTablet ? 30.w : 50.w,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.image,
                          size: isTablet ? 23.sp : 28.sp,
                          color: Colors.grey,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.image,
                    size: isTablet ? 23.sp : 28.sp,
                    color: Colors.grey,
                  ),
          ),
        ),
        SizedBox(width: 10.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _isImageLoading ? null : _pickImage,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFDFDFDF)),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Text(
                  "Upload",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 9.sp,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              "PNG/JPEG (Max 5mb)",
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 10.sp,
                color: Colors.green.shade700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Text(
          "Status",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(width: 8.w),
        Switch(
          value: _isActive,
          onChanged: (value) {
            setState(() {
              _isActive = value;
            });
          },
          activeColor: const Color(0xFF75985E),
          inactiveThumbColor: Colors.grey,
        ),
        SizedBox(width: 8.w),
        Text(
          _isActive ? "Active" : "Inactive",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: _isActive ? const Color(0xFF75985E) : Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildServicesHeader() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Text(
          "Services and Rates*",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w900,
            color: Colors.black87,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: 2.w),
          child: Text(
            "*",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              color: Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: _isActive ? const Color(0xFF75985E) : Colors.grey,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            _isActive ? "Active" : "Inactive",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 10.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceRow({
    required int index,
    required ServiceRate serviceRate,
    required bool isLast,
    required List<String> availableServices,
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    bool isPlaceholderRow =
        serviceRate.service == null || serviceRate.service!.isEmpty;

    bool isOnlyRow = _serviceRates.length == 1;

    final selectedServicesCount = _serviceRates
        .where((rate) => rate.service != null && rate.service!.isNotEmpty)
        .length;
    bool canAddMore = selectedServicesCount < availableServices.length;

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            height: isTablet ? 27.h : 30.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: serviceRate.service,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  size: isTablet ? 15.sp : 18.sp,
                ),
                hint: Text(
                  "Select Service",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: Colors.grey.shade700,
                  ),
                ),
                items: _getAvailableServices(index, availableServices)
                    .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value,
                          style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                        ),
                      );
                    })
                    .toList(),
                onChanged: (String? newValue) {
                  _updateService(index, newValue);
                },
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          flex: 2,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            height: isTablet ? 27.h : 30.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: TextField(
              controller: serviceRate.rateController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "0.00",
                hintStyle: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.grey.shade600,
                ),
                prefixText: "₹",
                prefixStyle: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black87,
                ),
              ),
              style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        if (!isPlaceholderRow && !isLast)
          GestureDetector(
            onTap: () => _removeService(index),
            child: Image.asset(
              'assets/images/delete_icon.png',
              height: isTablet ? 16.sp : 24.sp,
              width: isTablet ? 16.sp : 24.sp,
            ),
          ),
        if (isLast)
          GestureDetector(
            onTap: () {
              if (isLast) {
                _addService();
              } else {
                _removeService(index);
              }
            },
            child: Image.asset(
              'assets/images/add_green.png',
              height: isTablet ? 16.sp : 24.sp,
              width: isTablet ? 16.sp : 24.sp,
            ),
          ),
      ],
    );
  }

  List<String> _getAvailableServices(
    int currentIndex,
    List<String> allServices,
  ) {
    final selectedServices = _serviceRates
        .where((rate) => rate.service != null && rate.service!.isNotEmpty)
        .map((rate) => rate.service!)
        .toList();

    return allServices.where((service) {
      final currentService = _serviceRates[currentIndex].service;
      if (currentService == service) return true;
      return !selectedServices.contains(service);
    }).toList();
  }

  String _getFullImageUrl(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }
    return "${BaseUrl.imageUrl}$imageUrl";
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final laundryProvider = Provider.of<LaundryServiceProvider>(context);
    final updateProductProvider = Provider.of<UpdateLaundryProductProvider>(
      context,
    );
    final availableServices = laundryProvider.getServiceNames();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: GradientAppBar(title: "Update Laundry Product"),

      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Update laundry item and modify service rates such as wash, iron, and dry clean.",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 18.h),

            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageSection(),
                  SizedBox(height: 10.h),
                  buildLabelFieldWithIcon(
                    label: "Product Name",
                    hint: "--Enter Product Name--",
                    controller: _nameController,
                    iconPath: 'assets/images/product_name.png',
                    isRequired: true,
                  ),
                  SizedBox(height: 10.h),
                  _buildStatusSection(),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            _buildServicesHeader(),

            SizedBox(height: 10.h),

            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5.r),
              ),
              child: laundryProvider.isLoading
                  ? Center(child: CircularProgressIndicator())
                  : laundryProvider.errorMessage != null
                  ? Text(
                      'Error: ${laundryProvider.errorMessage}',
                      style: TextStyle(color: Colors.red),
                    )
                  : Column(
                      children: [
                        ..._serviceRates.asMap().entries.map((entry) {
                          final index = entry.key;
                          final serviceRate = entry.value;
                          return Column(
                            children: [
                              _buildServiceRow(
                                index: index,
                                serviceRate: serviceRate,
                                isLast: index == _serviceRates.length - 1,
                                availableServices: availableServices,
                              ),
                              if (index < _serviceRates.length - 1)
                                SizedBox(height: 12.h),
                            ],
                          );
                        }),
                      ],
                    ),
            ),

            SizedBox(height: 40.h),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16.w),
        color: Colors.white,
        child: SizedBox(
          height: isTablet ? 30.h : 35.h,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF75985E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.r),
              ),
            ),
            onPressed: updateProductProvider.isLoading ? null : _updateProduct,
            child: updateProductProvider.isLoading
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    "Update Product",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class ServiceRate {
  String? service;
  String rate = "0.00";
  int? serviceId;
  int? productServiceId;
  TextEditingController rateController = TextEditingController();

  ServiceRate({
    this.service,
    this.serviceId,
    this.productServiceId,
    String? rate,
  }) {
    if (rate != null) {
      this.rate = rate;
      rateController.text = rate;
    }
    rateController.addListener(() {
      rate = rateController.text;
    });
  }

  bool get isValid {
    return service != null &&
        service!.isNotEmpty &&
        rateController.text.trim().isNotEmpty &&
        double.tryParse(rateController.text.trim()) != null;
  }

  void dispose() {
    rateController.dispose();
  }
}
