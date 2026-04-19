import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/laundary_product/laundry_model.dart';
import '../../models/laundary_product/laundry_service_model.dart';
import '../../providers/laundary_product/get_laundry_product_provider.dart';
import '../../providers/laundary_product/laundry_product_provider.dart';
import '../../providers/laundary_product/laundry_service_provider.dart';
import '../../widgets/new_label_fields.dart';
import 'laundry_main_screen.dart';

class AddLaundryProductScreen extends StatefulWidget {
  const AddLaundryProductScreen({super.key});

  @override
  State<AddLaundryProductScreen> createState() =>
      _AddLaundryProductScreenState();
}

class _AddLaundryProductScreenState extends State<AddLaundryProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final double fieldGap = 12.0;
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  List<ServiceRate> _serviceRates = [];

  @override
  void initState() {
    super.initState();
    _serviceRates.add(ServiceRate());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLaundryServices();
    });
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
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      ToastService.showError(context, "Failed to pick image");
    }
  }

  void _addService() {
    setState(() {
      _serviceRates.add(ServiceRate());
    });
  }

  void _removeService(int index) {
    setState(() {
      _serviceRates.removeAt(index);
    });
  }

  void _updateService(int index, String? service) {
    setState(() {
      _serviceRates[index].service = service;
    });
  }

  void _updateRate(int index, String rate) {
    setState(() {
      _serviceRates[index].rate = rate;
    });
  }

  int? _getServiceId(
    String serviceName,
    LaundryServiceProvider laundryProvider,
  ) {
    final service = laundryProvider.laundryServices.firstWhere(
      (service) => service.laundryServiceName == serviceName,
      orElse: () => LaundryServiceData(),
    );
    return service?.laundryServiceId;
  }

  Future<void> _saveProduct() async {
    if (_nameController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter product name');

      return;
    }

    for (int i = 0; i < _serviceRates.length; i++) {
      final serviceRate = _serviceRates[i];
      if (serviceRate.service == null) {
        ToastService.showError(
          context,
          'Please select service for row ${i + 1}',
        );

        return;
      }

      if (serviceRate.rateController.text.trim().isEmpty) {
        ToastService.showError(
          context,
          'Please enter rate for ${serviceRate.service}',
        );

        return;
      }
    }

    final laundryServiceProvider = Provider.of<LaundryServiceProvider>(
      context,
      listen: false,
    );
    final laundryProductProvider = Provider.of<LaundryProductProvider>(
      context,
      listen: false,
    );

    List<ServiceMap> serviceMaps = [];
    for (var serviceRate in _serviceRates) {
      final serviceId = _getServiceId(
        serviceRate.service!,
        laundryServiceProvider,
      );
      if (serviceId != null) {
        serviceMaps.add(
          ServiceMap(
            productServiceId: serviceId,
            serviceId: serviceId,
            prices: double.parse(serviceRate.rateController.text.trim()),
          ),
        );
      }
    }

    final response = await laundryProductProvider.createLaundryProduct(
      name: _nameController.text.trim(),
      image: _selectedImage,
      serviceMaps: serviceMaps,
      context: context,
    );

    if (response.status) {
      ToastService.showSuccess(
        context,
        response.message ?? "Product created successfully!",
      );

      final getLaundryProductProvider = Provider.of<GetLaundryProductProvider>(
        context,
        listen: false,
      );
      await getLaundryProductProvider.fetchLaundryProducts();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LaundryMainScreen()),
        (Route<dynamic> route) => false,
      );
    } else {
      ToastService.showError(
        context,
        response.message ?? "Failed to create laundry product",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final laundryProvider = Provider.of<LaundryServiceProvider>(context);
    final laundryProductProvider = Provider.of<LaundryProductProvider>(context);
    final availableServices = laundryProvider.getServiceNames();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: GradientAppBar(title: "Add Laundry Product"),

      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Create a new laundry item and set individual service rates such as wash, iron, and dry clean.",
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
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: isTablet ? 40.w : 50.w,
                            height: isTablet ? 40.w : 50.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F1F1),
                              borderRadius: BorderRadius.circular(5.r),
                              border: _selectedImage != null
                                  ? Border.all(color: Colors.green, width: 2)
                                  : null,
                            ),
                            child: _selectedImage != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(5.r),
                                    child: Image.file(
                                      _selectedImage!,
                                      fit: BoxFit.cover,
                                      width: isTablet ? 40.w : 50.w,
                                      height: isTablet ? 40.w : 50.w,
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
                              onTap: _pickImage,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 3.h,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Color(0xFFDFDFDF)),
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
                    ),

                    SizedBox(height: 10.h),

                    buildLabelFieldWithIcon(
                      label: "Product Name",
                      hint: "--Enter Product Name--",
                      controller: _nameController,
                      iconPath: 'assets/images/product_name.png',
                      isRequired: true,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),

              Text(
                "Services and Rates*",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),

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
                                _serviceRow(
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
            onPressed: laundryProductProvider.isCreating ? null : _saveProduct,
            child: laundryProductProvider.isCreating
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    "Save Product",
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

  Widget _serviceRow({
    required int index,
    required ServiceRate serviceRate,
    required bool isLast,
    required List<String> availableServices,
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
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
              onChanged: (value) {
                _updateRate(index, value);
              },
            ),
          ),
        ),

        SizedBox(width: 10.w),

        GestureDetector(
          onTap: () {
            if (isLast && _serviceRates.length < availableServices.length) {
              _addService();
            } else if (_serviceRates.length > 1) {
              _removeService(index);
            }
          },
          child: Image.asset(
            (isLast || _serviceRates.length < availableServices.length)
                ? 'assets/images/add_green.png'
                : (_serviceRates.length > 1)
                ? 'assets/images/delete_icon.png'
                : 'assets/images/add_green.png',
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
        .where((rate) => rate.service != null)
        .map((rate) => rate.service!)
        .toList();

    return allServices.where((service) {
      final currentService = _serviceRates[currentIndex].service;
      if (currentService == service) return true;
      return !selectedServices.contains(service);
    }).toList();
  }
}

class ServiceRate {
  String? service;
  String rate = "0.00";
  TextEditingController rateController = TextEditingController();

  ServiceRate() {
    rateController.addListener(() {
      rate = rateController.text;
    });
  }

  void dispose() {
    rateController.dispose();
  }
}
