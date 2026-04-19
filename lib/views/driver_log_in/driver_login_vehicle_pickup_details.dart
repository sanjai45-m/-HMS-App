import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/driver_login/get_all_response_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/utils/helpers.dart';
import '../../models/driver_login/update_driver_login_model.dart';
import '../../providers/driver_login/update_driver_login.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/expenses/camera_screen.dart';
import 'driver_log_in_management.dart';

class VehiclePickupDetailsScreen extends StatefulWidget {
  final DriverLog log;
  const VehiclePickupDetailsScreen({super.key, required this.log});

  @override
  State<VehiclePickupDetailsScreen> createState() =>
      _VehiclePickupDetailsScreenState();
}

class _VehiclePickupDetailsScreenState
    extends State<VehiclePickupDetailsScreen> {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  final List<File> _capturedPhotos = [];
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(
        title: "${widget.log.vehicleNumber}",
        onBack: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Vehicle Details"),
            SizedBox(height: 8.h),
            _buildVehicleDetailsCard(widget.log),
            SizedBox(height: 20.h),
            _buildSectionTitle("Vehicle Photos"),
            SizedBox(height: 8.h),
            _buildVehiclePhotosCard(widget.log),
            SizedBox(height: 20.h),
            _buildCaptureCard(),
            if (_capturedPhotos.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Text(
                "Selected Images:",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
              SizedBox(height: 8.h),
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
            SizedBox(height: 100.h), // Space for bottom button
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 14.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
    );
  }

  Widget _buildVehicleDetailsCard(DriverLog log) {
    String formattedTime = log != null
        ? DateFormat('HH:mm MMM dd').format(log.driverLogDate)
        : "N/A";
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "VEHICLE NO",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 10.sp,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                log.vehicleNumber ?? "N/A",
                style: TextStyle(
                  fontSize: isTablet ? 9.sp : 15.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE65100).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  "Picked Up",
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 10.sp,
                    color: const Color(0xFFE65100),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/timetaken.png',
                      width: isTablet ? 20.w : 28.w,
                      height: isTablet ? 20.h : 28.h,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.access_time_filled,
                        size: isTablet ? 14.sp : 18.sp,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Taken Time",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          "${formattedTime}",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.w),
              // Expanded(
              //     child: Row(
              //       children: [
              //         Image.asset(
              //           'assets/images/roomnumber.png',
              //           width: isTablet ? 20.w : 28.w,
              //           height: isTablet ? 20.h : 28.h,
              //           errorBuilder: (context, error, stackTrace) => Icon(
              //             Icons.meeting_room,
              //             size: isTablet ? 14.sp : 18.sp,
              //             color: Colors.grey,
              //           ),
              //         ),
              //         SizedBox(width: 8.w),
              //         Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Text(
              //               "Room Number",
              //               style: TextStyle(
              //                 fontSize: isTablet ? 7.sp : 11.sp,
              //                 color: Colors.grey,
              //               ),
              //             ),
              //             Text(
              //               "302",
              //               style: TextStyle(
              //                 fontSize: isTablet ? 8.sp : 12.sp,
              //                 fontWeight: FontWeight.w600,
              //                 color: Colors.black,
              //               ),
              //             ),
              //           ],
              //         ),
              //       ],
              //     ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclePhotosCard(DriverLog log) {
    final List<String> allImages = [];
    String? damageStatus;
    String? description;

    for (var desc in log.driverLogDescriptions) {
      if (desc.pickedUpImages != null && desc.pickedUpImages!.isNotEmpty) {
        for (var docImage in desc.pickedUpImages!) {
          if (docImage.document != null && docImage.document!.isNotEmpty) {
            allImages.add(docImage.document!);
          }
        }

        damageStatus = desc.isDamaged;
        description = desc.description;
        break;
      }
    }

    final imageUrls = allImages.toSet().toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrls.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 4 : 2,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 1.5,
              ),
              itemCount: imageUrls.length,
              itemBuilder: (context, index) {
                return _buildPhotoThumbnail(imageUrls[index]);
              },
            )
          else
            Container(
              height: 100.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Text(
                  "No photos available",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),

          if (imageUrls.isNotEmpty &&
              damageStatus != null &&
              description != null) ...[
            SizedBox(height: 16.h),
            Text(
              damageStatus == "Yes" ? "Damage Present" : "No Damage",
              style: TextStyle(
                fontSize: isTablet ? 6.sp : 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              description,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              height: 21.h,
              width: 80.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5.r),
                color: const Color(0xFFE2E8F0),
              ),
              child: Center(
                child: Text(
                  "AT PICKED UP",
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 10.sp,
                    color: const Color(0xFF43568E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail([String? imageUrl]) {
    return GestureDetector(
      onTap: () {
        _showimageDialog(imageUrl!);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          height: isTablet ? 60.h : 80.h,
          width: double.infinity,
          color: Colors.grey[200],
          child: imageUrl != null
              ? Image.network(
                  '${BaseUrl.imageUrl}${imageUrl}',
                  fit: BoxFit.cover,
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
                    return Center(
                      child: Icon(
                        Icons.broken_image,
                        size: isTablet ? 16.w : 24.w,
                        color: Colors.grey[400],
                      ),
                    );
                  },
                )
              : Center(
                  child: Icon(
                    Icons.photo,
                    size: isTablet ? 16.w : 24.w,
                    color: Colors.grey[400],
                  ),
                ),
        ),
      ),
    );
  }

  void _showimageDialog(String imageurl) {
    final isTablet = ScreenUtil().screenWidth > 600;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(10.w),
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: InteractiveViewer(
                // Allows zooming
                panEnabled: true,
                minScale: 0.5,
                maxScale: 4,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? 300.w : double.infinity,
                    maxHeight: isTablet ? 400.h : double.infinity,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.network(
                      '${BaseUrl.imageUrl}$imageurl',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptureCard() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/vehicle_sample.png',
            width: isTablet ? 28.w : 36.w,
            height: isTablet ? 28.h : 36.h,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.directions_car,
              color: const Color(0xFF4285F4),
              size: isTablet ? 20.w : 24.w,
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
                      "Capture After Parking",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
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
                Text(
                  "Capture Vehicle Photos",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: Colors.grey,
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
            onTap: _markAsParked,
            child: Container(
              height: isTablet ? 30.h : 38.h,
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: Text(
                "Mark as Parked",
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

  Future<void> _markAsParked() async {
    if (_capturedPhotos.isEmpty) {
      ToastService.showError(
        context,
        "Please capture at least one vehicle photo",
      );
      return;
    }
    final updateProvider = UpdateDriverLogProvider();

    try {
      final List<DriverLogImage> newImages = await updateProvider
          .convertFilesToDriverLogImages(_capturedPhotos);

      final description = updateProvider.createDriverLogDescription(
        isDamaged:
            widget.log.driverLogDescriptions.map(
                  (damage) => damage.isDamaged,
                ) ==
                "Yes"
            ? true
            : false,
        description: widget.log.driverLogDescriptions
            .map((damage) => damage.description)
            .toString(),
        driverLogsImages: newImages,
        docIdsToDelete: [],
      );

      // Call the update API
      final success = await updateProvider.updateDriverLog(
        driverLogId: widget.log.driverLogId!,
        actionType: "Parked",
        parkedTime: DateTime.now(),
        returnedTime: null,
        driverLogDescriptions: [description],
      );

      if (success) {
        // Show success message and navigate back
        ToastService.showSuccess(
          context,
          "Vehicle marked as parked successfully",
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DriverLoginScreen()),
        );
      } else {
        ToastService.showError(context, "Failed to Vehicle Marked");
      }
    } catch (e) {
      // Show error message
      ToastService.showError(context, "${e}");
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        imageQuality: 70,
      );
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
                                _capturedPhotos.add(imageFile);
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
}
