import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/providers/amenity/update_amenity_provider.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/constant.dart';
import '../../models/amenity/amenity_model.dart';
import '../../models/amenity/update_amenity_model.dart';
import '../../providers/amenity/amenity_provider.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';
import 'amenities_management.dart';

class UpdateAmenities extends StatefulWidget {
  final AmenityModel amenity;
  const UpdateAmenities({super.key, required this.amenity});

  @override
  State<UpdateAmenities> createState() => _UpdateAmenitiesState();
}

class _UpdateAmenitiesState extends State<UpdateAmenities> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController amenityNameController;
  late TextEditingController amenityCodeController;
  late TextEditingController addressController;
  late bool _isActive;
  late String amenityImage;

  @override
  void initState() {
    super.initState();
    amenityNameController = TextEditingController(
      text: widget.amenity.amenityName,
    );

    amenityCodeController = TextEditingController(
      text: widget.amenity.amenityCode,
    );
    addressController = TextEditingController(text: widget.amenity.description);
    amenityImage = widget.amenity.amenityImage ?? "";
    _isActive = widget.amenity.status;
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

  Future<void> _updateAmenity() async {
    if (amenityNameController.text.trim().isEmpty) {
      _showErrorDialog('Please enter amenity name');
      return;
    }

    final updateAmenityProvider = Provider.of<UpdateAmenityProvider>(
      context,
      listen: false,
    );

    final amenity = UpdateAmenityModel(
      amenityName: amenityNameController.text.trim(),
      description: addressController.text.trim(),
      status: _isActive,
      //amenitycode: amenityCodeController.text.trim(),
    );

    final success = await updateAmenityProvider.updateAmenity(
      amenityId: widget.amenity.amenityId,
      amenity: amenity,
      amenityImage: _profileImage,
    );

    if (success && mounted) {
      ToastService.showSuccess(
        context,
        updateAmenityProvider.successMessage ?? 'Amenity updated successfully!',
      );

      final amenityProvider = Provider.of<AmenityProvider>(
        context,
        listen: false,
      );
      await amenityProvider.fetchAmenities(context: context);
      Navigator.of(context).pop(
        MaterialPageRoute(
          builder: (context) => const AmenitiesManagementWrapper(),
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      _showErrorDialog(
        updateAmenityProvider.errorMessage ?? 'Failed to update amenity',
      );
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    ToastService.showError(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          appBar: GradientAppBar(title: "Update Amenity"),
          backgroundColor: Color(0xFFF4F5F4),
          body: Consumer<UpdateAmenityProvider>(
            builder: (context, updateAmenityProvider, child) {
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
                          "Update amenity details that can be assigned to rooms, services, or packages.",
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
                                                as ImageProvider
                                          : (amenityImage.isNotEmpty
                                                    ? NetworkImage(
                                                        "${BaseUrl.imageUrl}${widget.amenity.amenityImage}",
                                                      )
                                                    : const AssetImage(
                                                        'assets/images/profile_imgg.png',
                                                      ))
                                                as ImageProvider,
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
                                            isTablet ? 70.w : 100.w,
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
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 1.h),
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

                              SizedBox(height: 5.h),

                              buildCommonDescriptionField(
                                controller: addressController,
                                label: "Description",
                                hint:
                                    "Eg: High-speed Wi-Fi available in all rooms.",
                                isRequired: false,
                              ),
                              SizedBox(height: 5.h),
                              _buildStatusToggleRow(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (updateAmenityProvider.isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              );
            },
          ),
          bottomNavigationBar: Container(
            height: isTablet ? 50.h : 70.h,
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
                  onPressed: _updateAmenity,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff75985E),
                    minimumSize: Size(double.infinity, 50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Update Amenity',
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

  Widget _buildStatusToggleRow() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          'assets/images/status.png',
          width: isTablet ? 18.w : 22.w,
          height: isTablet ? 18.h : 22.h,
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
                  fontSize: isTablet ? 8.sp : 13.sp,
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
}
