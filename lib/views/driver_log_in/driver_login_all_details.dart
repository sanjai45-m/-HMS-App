import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:intl/intl.dart';
import '../../core/utils/constant.dart';
import '../../models/driver_login/get_all_response_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import 'driver_log_in_management.dart';
import 'driver_login_vehicle_return_details.dart';
extension DurationFormatting on String {
  String toDurationFormat() {
    try {
      final dateTime = DateTime.parse(this);
      final hours = dateTime.hour;
      final minutes = dateTime.minute;
      final seconds = dateTime.second;


      if (hours > 0 && minutes > 0) {
        return '${hours}h ${minutes}m';
      } else if (hours > 0) {
        return '${hours}h';
      } else if (minutes > 0) {
        return '${minutes}m';
      }else if (minutes > 0 && seconds > 0) {
        return '${minutes}m ${seconds}s';
      }

      else if (seconds > 0) {
        return '${seconds}s';
      }

      else {
        return '< 1s';
      }
    } catch (e) {
      return '0m';
    }
  }
}
class DriverLoginAllDetails extends StatefulWidget {
  final String? vehicleNumber;
  final String? parkedTime;
  final String? roomNumber;
  final String? returnedTime;
  final DriverLog log;

  const DriverLoginAllDetails({
    super.key,
    this.vehicleNumber,
    this.parkedTime,
    this.roomNumber,
    this.returnedTime, required this.log,
  });

  @override
  State<DriverLoginAllDetails> createState() => _DriverLoginAllDetailsState();
}

class _DriverLoginAllDetailsState extends State<DriverLoginAllDetails> {
  final bool isTablet = ScreenUtil().screenWidth > 600;

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(
        title: widget.vehicleNumber ?? 'TN 40 AS 4544',
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Vehicle Details", isTablet),
            SizedBox(height: 8.h),
            _buildVehicleDetailsCard(isTablet,widget.log),
            SizedBox(height: 20.h),
            _buildSectionTitle("Vehicle Photos", isTablet),
            SizedBox(height: 8.h),
            _buildVehiclePhotosCard(isTablet,widget.log),
            SizedBox(height: 8.h),

            _buildParkedPhotosCard(isTablet, widget.log),
            SizedBox(height: 8.h),

            _buildReturnedPhotosCard(isTablet, widget.log)

          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context, isTablet,widget.log),
    );
  }

  Widget _buildSectionTitle(String title, bool isTablet) {
    return Text(
      title,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 14.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
    );
  }

  Widget _buildVehicleDetailsCard(bool isTablet,DriverLog log) {
    String parkedtime = log.parkedTime != null
        ? DateFormat('HH:mm MMM dd').format(log.parkedTime!)
        : "Not Parked";

    String returnedtime = log.returnedTime != null
        ? DateFormat('HH:mm MMM dd').format(log.returnedTime!)
        : "In Use";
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
          // Vehicle Number with Status
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "VEHICLE NO",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    log.vehicleNumber ?? "TN 40 AS 4544",
                    style: TextStyle(
                      fontSize: isTablet ? 9.sp : 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B5BDB).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  "Returned",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3B5BDB),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Time and Room Info
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  assetPath: 'assets/images/timetaken.png',
                  label: "Parked Time",
                  value: parkedtime ?? "14:30 Today",
                  isTablet: isTablet,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildInfoItem(
                  assetPath: 'assets/images/timetaken.png',
                  label: "Returned Time",
                  value: returnedtime ?? "18:45 Oct 24",
                  isTablet: isTablet,
                ),
              ),
              // Expanded(
              //   child: _buildInfoItem(
              //     assetPath: 'assets/images/roomnumber.png',
              //     label: "Room Number",
              //     value: widget.roomNumber ?? "302",
              //     isTablet: isTablet,
              //   ),
              // ),
            ],
          ),
          SizedBox(height: 12.h),
          _buildInfoItem(
            assetPath: 'assets/images/timetaken.png',
            label: "Duration",
            value: log.duration.toDurationFormat() ?? "18:45 Oct 24",
            isTablet: isTablet,
            isduration: true
          ),

        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required String assetPath,
    required String label,
    required String value,
    required bool isTablet,
     bool isduration = false,

  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          assetPath,
          width: isTablet ? 18.w : 24.w,
          height: isTablet ? 18.h : 24.h,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.access_time,
            size: isTablet ? 18.sp : 24.sp,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 9.sp : 12.sp,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 10.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                  color:isduration == true?Color(0xFF2F58FF): Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVehiclePhotosCard(bool isTablet, DriverLog log) {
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

          if (imageUrls.isNotEmpty && damageStatus != null && description != null) ...[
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
                  color: const Color(0xFFE2E8F0)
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

// Updated thumbnail widget to accept image URL
  Widget _buildPhotoThumbnail([String? imageUrl]) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: (){
        _showimageDialog ( imageUrl!);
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

  void _showimageDialog (String imageurl){
    final isTablet = ScreenUtil().screenWidth > 600;
    showDialog(context: context, builder: (context)=>Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(10.w),
      child: Stack(
        alignment: Alignment.center,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: InteractiveViewer( // Allows zooming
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

    ));
  }


  Widget _buildParkedPhotosCard(bool isTablet, DriverLog log) {
    final List<String> allImages = [];
    for (var desc in log.driverLogDescriptions) {
      if (desc.parkedImages != null) {
        for (var docImage in desc.parkedImages!) {
          if (docImage.document != null && docImage.document!.isNotEmpty) {
            allImages.add(docImage.document!);
          }
        }
      }
    }
    // If you want to keep only unique images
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
          // Display images in a grid
          if (imageUrls.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 4 : 2, // 2 images per row
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 1.5, // Adjust aspect ratio as needed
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



          SizedBox(height: 12.h),
          Container(
            height: 21.h,
            width: 80.w,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5.r),
                color: const Color(0xFFE2E8F0)
            ),
            child: Center(
              child: Text(
                "AT Parked",
                style: TextStyle(
                  fontSize: isTablet ? 6.sp : 10.sp,
                  color: const Color(0xFF43568E),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnedPhotosCard(bool isTablet, DriverLog log) {
    final List<String> allImages = [];
    String? damageStatus;
    String? description;

    // Find the first description with returned images
    for (var desc in log.driverLogDescriptions) {
      if (desc.returnedImages != null && desc.returnedImages!.isNotEmpty) {
        // Collect images from this description
        for (var docImage in desc.returnedImages!) {
          if (docImage.document != null && docImage.document!.isNotEmpty) {
            allImages.add(docImage.document!);
          }
        }

        // Get damage info from this description
        damageStatus = desc.isDamaged;
        description = desc.description;
        break;
      }
    }

    // If you want to keep only unique images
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
          // Display images in a grid
          if (imageUrls.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet ? 4 : 2, // 2 images per row
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 1.5, // Adjust aspect ratio as needed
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

          // Only show damage info if we have images AND damage info
          if (imageUrls.isNotEmpty && damageStatus != null && description != null) ...[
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
              description, // Remove the ${} - just use the variable directly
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
                  color: const Color(0xFFE2E8F0)
              ),
              child: Center(
                child: Text(
                  "AT RETURNED", // Fixed typo: Returned (not Returned)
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

  Widget _buildBottomBar(BuildContext context, bool isTablet,DriverLog log) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DriverLoginScreen(
                   ),
                ),
              );
            },
            child: Container(
              height: isTablet ? 30.h : 38.h,
              decoration: BoxDecoration(
                color: const Color(0xFF4C8543),
                borderRadius: BorderRadius.circular(6.r),

              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/white_car.png',
                    width: isTablet ? 14.w : 20.w,
                    height: isTablet ? 14.h : 20.h,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.directions_car,
                      color: Colors.white,
                      size: isTablet ? 12.sp : 18.sp,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Close",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
