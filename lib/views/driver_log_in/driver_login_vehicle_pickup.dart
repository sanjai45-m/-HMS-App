import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/driver_login/create_driver_login_model.dart';
import 'package:hms_backoffice/views/driver_log_in/driver_log_in_management.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../providers/driver_login/create_driver_login.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/expenses/camera_screen.dart';

class VehiclePickupScreen extends StatefulWidget {
  const VehiclePickupScreen({super.key});

  @override
  State<VehiclePickupScreen> createState() => _VehiclePickupScreenState();
}

class _VehiclePickupScreenState extends State<VehiclePickupScreen> {
  final _vehicleNoController = TextEditingController();
  final _damageNotesController = TextEditingController();
  String _selectedDamageOption = 'No Damage';
  List<File> _vehiclePhotos = [];
  final ImagePicker _picker = ImagePicker();
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  String username = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userName = await secureStorage.read(key: 'userName') ?? "";
    setState(() {
      username = userName;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        imageQuality: 70,
      );
      if (pickedFiles.isNotEmpty) {
        setState(() {
          _vehiclePhotos.addAll(pickedFiles.map((x) => File(x.path)).toList());
        });
      }
    } else {
      final picked = await _picker.pickImage(source: source, imageQuality: 70);
      if (picked != null) {
        setState(() {
          _vehiclePhotos.add(File(picked.path));
        });
      }
    }
    Navigator.of(context).pop();
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Take Photo"),
                onTap: () async {
                  Navigator.of(context).pop(); // Close bottom sheet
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
                                _vehiclePhotos.add(imageFile);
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
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Choose from Gallery"),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _viewImage(File file, bool isTablet) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(10.w),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.file(
                    file,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Text(
                          'Unable to load image',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.grey[600],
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
                    decoration: const BoxDecoration(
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

  @override
  void dispose() {
    _vehicleNoController.dispose();
    _damageNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DriverLoginScreen()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F4),
        appBar: GradientAppBar(
          title: "Vehicle Pickup",
          onBack: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DriverLoginScreen(),
              ),
            );
          },
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFF75985E)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF75985E),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        "AUTO CAPTURED INFO",
                        style: TextStyle(
                          fontSize: isTablet ? 6.sp : 9.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "DRIVER NAME/ID",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF666666),
                          ),
                        ),
                        Text(
                          username,
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D2D2D),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "DATE/TIME",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF666666),
                          ),
                        ),
                        Text(
                          DateFormat(
                            'MMM dd, yyyy - HH:mm a',
                          ).format(DateTime.now()),
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D2D2D),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  "Vehicle Details",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 10.w),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: _buildTextField(
                  isrequired: true,
                  label: "Vehicle No",
                  hint: "e.g: TN 40 AS 4544",
                  controller: _vehicleNoController,
                  isTablet: isTablet,
                ),
              ),
              SizedBox(height: 10.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  "Damage Assessment",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 10.w),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildRadioOption(
                            label: "No Damage",
                            value: "No Damage",
                            isTablet: isTablet,
                          ),
                        ),
                        SizedBox(width: 20.w),
                        Expanded(
                          child: _buildRadioOption(
                            label: "Damage Present",
                            value: "Damage Present",
                            isTablet: isTablet,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    _buildTextField(
                      isrequired: false,
                      label: "Damage Notes (Optional)",
                      hint: "Describe any existing damage...",
                      controller: _damageNotesController,
                      isTablet: isTablet,
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  "Vehicle Photos",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 10.w),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPhotoCard(
                      title: "Upload Photos",
                      subtitle: "Capture Vehicle Photos",
                      isTablet: isTablet,
                    ),
                    if (_vehiclePhotos.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: _vehiclePhotos.asMap().entries.map((entry) {
                          final index = entry.key;
                          final file = entry.value;
                          return Stack(
                            children: [
                              Container(
                                width: isTablet ? 60.w : 80.w,
                                height: isTablet ? 60.h : 80.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: const Color(0xFFEAECF0),
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: Image.file(
                                    file,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey[200],
                                        child: const Icon(Icons.error),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _vehiclePhotos.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    width: isTablet ? 14.w : 20.w,
                                    height: isTablet ? 14.h : 20.h,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      size: isTablet ? 8.sp : 14.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 100.h),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomBar(isTablet),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool isTablet,
    int maxLines = 1,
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
                fontSize: isTablet ? 7.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF2D2D2D),
              ),
            ),
            SizedBox(width: 3),
            if (isrequired == true) ...[
              Text(
                ' *',
                style: AppTextStyles.baseTextStyle().copyWith(
                  color: Color(0xffEF4444),
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 6.h),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            color: const Color(0xFF2D2D2D),
          ),
          // textCapitalization: TextCapitalization.characters,
          // inputFormatters: [
          //   FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9\- ]')),
          //   LengthLimitingTextInputFormatter(15),
          // ],
          // onChanged: (value) {
          //   if (value != value.toUpperCase()) {
          //     final cursorPosition = controller.selection.base.offset;
          //     controller.text = value.toUpperCase();
          //     controller.selection = TextSelection.collapsed(
          //       offset: cursorPosition,
          //     );
          //   }
          // },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w400,
              color: Colors.grey,
            ),
            filled: true,
            fillColor: const Color(0xFFF5F5F5),

            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: maxLines > 1 ? 12.h : 10.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(
                color: Color(0xFF75985E),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioOption({
    required String label,
    required String value,
    required bool isTablet,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDamageOption = value;
        });
      },
      child: Row(
        children: [
          Container(
            width: isTablet ? 16.w : 20.w,
            height: isTablet ? 16.h : 20.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: _selectedDamageOption == value
                    ? const Color(0xFF1DC9A0)
                    : const Color(0xFFCBD5E1),
                width: 2,
              ),
            ),
            child: _selectedDamageOption == value
                ? Center(
                    child: Container(
                      width: isTablet ? 8.w : 10.w,
                      height: isTablet ? 8.h : 10.h,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF1DC9A0),
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2D2D2D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoCard({
    required String title,
    required String subtitle,
    required bool isTablet,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(
          'assets/images/vehicle_sample.png',
          width: isTablet ? 28.w : 36.w,
          height: isTablet ? 28.h : 36.h,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.directions_car,
            size: isTablet ? 16.sp : 20.sp,
            color: const Color(0xFF4285F4),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                  SizedBox(width: 3),
                  Text(
                    ' *',
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: Color(0xffEF4444),
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isTablet ? 6.sp : 10.sp,
                  color: const Color(0xFF666666),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: _showImagePickerSheet,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/camer_image.png',
                  width: isTablet ? 14.w : 18.w,
                  height: isTablet ? 14.h : 18.h,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.camera_alt,
                    size: isTablet ? 14.w : 18.w,
                    color: Colors.black,
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  "Camera",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(bool isTablet) {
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
            onTap: savevehiclepickup,

            child: Container(
              height: isTablet ? 30.h : 38.h,
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: Text(
                "Confirm",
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
  }

  void savevehiclepickup() async {
    if (_vehicleNoController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter vehicle number");
      return;
    }

    if (_vehiclePhotos.isEmpty) {
      ToastService.showError(
        context,
        "Please capture at least one vehicle photo",
      );
      return;
    }
    final createdriverlogin = Provider.of<CreateDriverLoginProvider>(
      context,
      listen: false,
    );
    List<DriverLogImage> driverLogImages = [];
    for (var files in _vehiclePhotos) {
      final bytes = await files.readAsBytes();
      final base64String = base64Encode(bytes);
      driverLogImages.add(DriverLogImage(docId: 0, document: base64String));
    }

    final description = DriverLogDescription(
      isDamaged: _selectedDamageOption == 'No Damage' ? false : true,
      description: _damageNotesController.text,
      driverLogsImages: driverLogImages,
    );

    final success = await createdriverlogin.createDriverLog(
      driverLogDate: DateTime.now(),
      vehicleNumber: _vehicleNoController.text,
      returnedTime: DateTime.now(),
      parkedTime: DateTime.now(),
      driverLogDescriptions: [description],
    );
    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const DriverLoginScreen()),
      );
      ToastService.showSuccess(context, 'Vehicle Pickup recorded Successfully');
    } else {
      ToastService.showError(context, 'Failed to Vehicle Pickup');
    }
  }
}
