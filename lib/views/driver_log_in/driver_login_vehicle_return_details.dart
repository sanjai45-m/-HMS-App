import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/driver_log_in/driver_log_in_management.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/driver_login/get_all_response_model.dart';
import '../../models/driver_login/update_driver_login_model.dart';
import '../../providers/driver_login/update_driver_login.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class VehicleReturnDetailsScreen extends StatefulWidget {
  final String? vehicleNumber;
  final String? parkedTime;
  final String? returnedTime;
  final DriverLog log;
  
  const VehicleReturnDetailsScreen({
    super.key,
    this.vehicleNumber, this.parkedTime, this.returnedTime, required this.log,
  });

  @override
  State<VehicleReturnDetailsScreen> createState() => _VehicleReturnDetailsScreenState();
}

class _VehicleReturnDetailsScreenState extends State<VehicleReturnDetailsScreen> {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  String _selectedDamageOption = 'No Damage';
  final _damageNotesController = TextEditingController();
  final List<File> _capturedPhotos = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(imageQuality: 70);
      if (pickedFiles.isNotEmpty) {
        setState(() {
          _capturedPhotos.addAll(pickedFiles.map((x) => File(x.path)).toList());
        });
      }
    } else {
      final picked = await _picker.pickImage(source: source, imageQuality: 70);
      if (picked != null) {
        setState(() {
          _capturedPhotos.add(File(picked.path));
        });
      }
    }
    if (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Take Photo"),
                onTap: () => _pickImage(ImageSource.camera),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(
        title: "Vehicle Return",
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vehicle Info Card
            _buildVehicleInfoCard(),
            SizedBox(height: 16.h),

            // Return Condition Section
            _buildReturnConditionSection(),
            SizedBox(height: 16.h),

            // Return Photos Section
            _buildReturnPhotosSection(),
            SizedBox(height: 100.h),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildVehicleInfoCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            assetPath: 'assets/images/vehicle_card.png',
            label: "VEHICLE NUMBER",
            value: widget.vehicleNumber ?? "TN 40 AS 4544",
          ),
          SizedBox(height: 12.h),
          _buildInfoRow(
            assetPath: 'assets/images/timetaken.png',
            label: "RETURN DATE & TIME",
            value: "${widget.returnedTime}",
            isGreenSquare: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required String assetPath,
    required String label,
    required String value,
    bool isGreenSquare = false,
  }) {
    return Container(
      height: 40.h,
      width: 371.w,
      decoration: BoxDecoration(
        color:  Color(0xFF4C8543).withOpacity(0.1),
        borderRadius: BorderRadius.circular(5.r)
      ),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Row(
          children: [
            Image.asset(
              assetPath,
              width: isTablet ? 24.w : 32.w,
              height: isTablet ? 24.h : 32.h,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.directions_car,
                size: isTablet ? 24.sp : 32.sp,
                color: const Color(0xFF4C8543),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: isTablet ? 9.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReturnConditionSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "RETURN CONDITION",
            style: TextStyle(
              fontSize: isTablet ? 9.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildRadioOption("No Damage"),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildRadioOption("Damage Present"),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            "Damage Notes (Optional)",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 11.sp,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _damageNotesController,
            maxLines: 3,
            style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
            decoration: InputDecoration(
              hintText: "Describe any existing damage...",
              hintStyle: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.grey[400],
              ),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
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
                borderSide: const BorderSide(color: Color(0xFF75985E)),
              ),
              contentPadding: EdgeInsets.all(12.w),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(String label) {
    final isSelected = _selectedDamageOption == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDamageOption = label;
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
                color: isSelected ? const Color(0xFF1DC9A0) : const Color(0xFFCBD5E1),
                width: 2,
              ),
            ),
            child: isSelected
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
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2D2D2D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnPhotosSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Return Photos",
            style: TextStyle(
              fontSize: isTablet ? 9.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Image.asset(
                'assets/images/vehicle_sample.png',
                width: isTablet ? 28.w : 36.w,
                height: isTablet ? 28.h : 36.h,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.directions_car,
                  size: isTablet ? 20.sp : 24.sp,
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
                          "Upload Photos",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D2D2D),
                          ),
                        ),
                        SizedBox(width: 3,),
                        Text(' *',style: AppTextStyles.baseTextStyle().copyWith(
                          color: Color(0xffEF4444),
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),)
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Capture Vehicle Photos",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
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
          ),
          if (_capturedPhotos.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: _capturedPhotos.asMap().entries.map((entry) {
                final index = entry.key;
                final file = entry.value;
                return Stack(
                  children: [
                    Container(
                      width: isTablet ? 60.w : 80.w,
                      height: isTablet ? 60.h : 80.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: const Color(0xFFEAECF0)),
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
                            _capturedPhotos.removeAt(index);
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
    );
  }

  Widget _buildBottomButton() {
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
            onTap:_markasreturned,
            //   () {
            //  Navigator.push(context, MaterialPageRoute(builder: (context)=>DriverLoginScreen()));
            // },
            child: Container(
              height: isTablet ? 30.h : 38.h,
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: Text(
                "Mark as Returned",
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
  Future<void> _markasreturned() async {
    if (_capturedPhotos.isEmpty) {
      ToastService.showError(context, "Please capture at least one vehicle photo");
      return;
    }
    final updateProvider = UpdateDriverLogProvider();

    try {
      final List<DriverLogImage> newImages =
      await updateProvider.convertFilesToDriverLogImages(_capturedPhotos);

      final description = updateProvider.createDriverLogDescription(
        isDamaged: _selectedDamageOption == "Damage Present" ? true : false,
        description: _damageNotesController.text,
        driverLogsImages: newImages,
        docIdsToDelete: [],
      );

      // Call the update API
      final success = await updateProvider.updateDriverLog(
        driverLogId: widget.log.driverLogId!,
        actionType: "Returned", // Or whatever action type you need
        parkedTime: null, // Current time as parked time
        returnedTime: DateTime.now(), // Set if needed
        driverLogDescriptions: [description],
      );

      if (success) {
        // Show success message and navigate back
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Vehicle marked as parked successfully"),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back after a short delay
          Navigator.push(context, MaterialPageRoute(builder: (context)=>DriverLoginScreen()));

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(updateProvider.errorMessage ?? "Failed to mark as parked"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _damageNotesController.dispose();
    super.dispose();
  }
}
