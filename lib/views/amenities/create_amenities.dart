import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/providers/amenity/create_amenity_provider.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/amenity/create_amenity_model.dart';
import '../../providers/amenity/amenity_provider.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';

class CreateAmenities extends StatefulWidget {
  const CreateAmenities({super.key});

  @override
  State<CreateAmenities> createState() => _CreateAmenitiesState();
}

class _CreateAmenitiesState extends State<CreateAmenities> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  late TextEditingController amenityNameController;
  late TextEditingController amenityCodeController;
  late TextEditingController addressController;

  @override
  void initState() {
    super.initState();
    amenityNameController = TextEditingController();
    amenityCodeController = TextEditingController();
    addressController = TextEditingController();
  }

  @override
  void dispose() {
    amenityNameController.dispose();
    amenityCodeController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 70);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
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
                                _profileImage = imageFile;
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
              if (_profileImage != null)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text("Remove Photo"),
                  onTap: () {
                    setState(() => _profileImage = null);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveAmenity() async {
    if (amenityNameController.text.trim().isEmpty) {
      _showErrorDialog('Please enter amenity name');
      return;
    }

    if (_profileImage == null) {
      _showErrorDialog('Please select an image for the amenity');
      return;
    }

    final amenityProvider = Provider.of<CreateAmenityProvider>(
      context,
      listen: false,
    );

    final amenity = CreateAmenityModel(
      amenityName: amenityNameController.text.trim(),
      description: addressController.text.trim(),
      //amenityCode: amenityCodeController.text.trim(),
    );

    final success = await amenityProvider.createAmenity(
      amenity,
      amenityImage: _profileImage,
    );

    if (success && mounted) {
      ToastService.showSuccess(context, "Amenity created successfully!");

      final bookingProvider = Provider.of<AmenityProvider>(
        context,
        listen: false,
      );
      bookingProvider.fetchAmenities(context: context);

      Navigator.of(context).pop();
    } else if (mounted) {
      _showErrorDialog(
        amenityProvider.errorMessage ?? 'Failed to create amenity',
      );
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;

    ToastService.showError(context, message);
  }

  void _resetForm() {
    amenityNameController.clear();
    amenityCodeController.clear();
    addressController.clear();
    setState(() {
      _profileImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          appBar: const GradientAppBar(title: "Add New Amenity"),
          backgroundColor: Color(0xFFF4F5F4),
          body: Consumer<AmenityProvider>(
            builder: (context, amenityProvider, child) {
              return Stack(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: Color(0xFFF4F5F4),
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
                      children: [
                        Text(
                          "Define an amenity that can be assigned to rooms, services, or packages.",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 10.h,
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  GestureDetector(
                                    onTap: _showImagePickerSheet,
                                    child: CircleAvatar(
                                      radius: isTablet ? 20.r : 32.r,
                                      backgroundImage: _profileImage != null
                                          ? FileImage(_profileImage!)
                                          : const AssetImage(
                                                  'assets/images/dummy.png',
                                                )
                                                as ImageProvider,
                                      child: _profileImage == null
                                          ? null
                                          : null,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      OutlinedButton(
                                        onPressed: _showImagePickerSheet,
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: Size(
                                            isTablet ? 50.w : 100.w,
                                            isTablet ? 20.h : 28.h,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10.w,
                                            vertical: 6.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFFDFDFDF),
                                          ),
                                        ),
                                        child: Text(
                                          "Upload",
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 12.sp,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 1.h),
                                      Row(
                                        children: [
                                          Text(
                                            "PNG/JPEG (Max 5MB)",
                                            style: TextStyle(
                                              fontSize: isTablet ? 6.sp : 11.sp,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          SizedBox(width: 3.w),
                                          Text(
                                            "*",
                                            style: TextStyle(
                                              fontSize: isTablet ? 6.sp : 11.sp,
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              buildHypenLabeledField(
                                "Amenity Name",
                                "--Enter Amenity Name--",
                                controller: amenityNameController,
                                hintImagePath: "assets/images/amenity_name.png",
                                isRequired: true,
                              ),
                              // buildHypenLabeledField(
                              //   "Amenity Code",
                              //   "--Enter Amenity Code--",
                              //   controller: amenityCodeController,
                              //   hintImagePath: "assets/images/branch_code.png",
                              //   isRequired: true,
                              // ),
                              SizedBox(height: 8.h),
                              buildCommonDescriptionField(
                                controller: addressController,
                                label: "Description",
                                hint:
                                    "Eg: High-speed Wi-Fi available in all rooms.",
                                isRequired: false,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (amenityProvider.isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              );
            },
          ),
          bottomNavigationBar: Container(
            height: isTablet ? 60.h : 70.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  spreadRadius: 0,
                  blurRadius: 2,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Center(
              child: Container(
                height: isTablet ? 30.h : 35.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: ElevatedButton(
                  onPressed: _saveAmenity,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff75985E),
                    minimumSize: Size(double.infinity, isTablet ? 35.h : 50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Save Amenity',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: Colors.white,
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
