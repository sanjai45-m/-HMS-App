import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/stay_view/stay_view_model.dart';
import '../../providers/room/update_room_status_provider.dart';
import '../dailog/room_status_dialog.dart';
import '../stay_view_details/report_maitainance_dialog.dart';
import '../stay_view_details/schedule_housekeeping.dart';

class ActionButtonsSection extends StatelessWidget {
  final RoomDetail room;
  final RoomType roomType;

  const ActionButtonsSection({
    super.key,
    required this.room,
    required this.roomType,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet = ScreenUtil().screenWidth > 600;
        double baseWidth = sizingInfo.screenSize.width;

        double padding = baseWidth * 0.04;
        double spacing = baseWidth * 0.03;
        double fontSize = isTablet ? 8.sp : baseWidth * 0.032;
        double iconSize = isTablet ? 8.sp : baseWidth * 0.045;
        double horizontalPadding = baseWidth * 0.03;
        double verticalPadding = baseWidth * 0.02;

        return Padding(
          padding: EdgeInsets.symmetric(vertical: baseWidth * 0.015),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              if (!(room.roomStatus.toLowerCase() == 'occupied' ||
                  room.roomStatus.toLowerCase() == 'maintenance' ||
                  room.roomStatus.toLowerCase() == 'dirty'))
                _buildButton(
                  color: const Color(0xFFFFEDED),
                  imagePath: 'assets/images/log.png',
                  imageColor: Colors.red,
                  text: 'Log Maintenance',
                  textColor: Colors.red,
                  fontSize: fontSize,
                  iconSize: iconSize,
                  horizontalPadding: horizontalPadding,
                  verticalPadding: verticalPadding,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => ReportMaintenanceDialogWrapper(
                        roomNumber: room.roomNumber,
                        roomId: room.roomId,
                        onCancel: () => Navigator.pop(context),
                        onSubmit: () {
                          Navigator.pop(context);
                        },
                        cleaningStatusId: room.houseKeepingDetails.isNotEmpty
                            ? room.houseKeepingDetails.first.cleaningStatusId
                            : 0,
                      ),
                    );
                  },
                ),

              _buildButton(
                color: const Color(0xFFEAF2FF),
                imagePath: 'assets/images/reserve.png',
                imageColor: const Color(0xFF1D4ED8),
                text: 'Schedule Cleaning',
                textColor: const Color(0xFF1D4ED8),
                fontSize: fontSize,
                iconSize: iconSize,
                horizontalPadding: horizontalPadding,
                verticalPadding: verticalPadding,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => ScheduleHousekeeping(
                      roomNumber: room.roomNumber,
                      roomId: room.roomId,
                      onCancel: () => Navigator.pop(context),
                      onSubmit: () {
                        Navigator.pop(context);
                      },
                      checkoutDate:
                          room.reservation?.roomDetail.checkOutDate
                              .toString() ??
                          '',
                      cleaningStatusId: room.houseKeepingDetails.isNotEmpty
                          ? room.houseKeepingDetails.first.cleaningStatusId
                          : 0,
                    ),
                  );
                },
              ),

              if (!(room.roomStatus.toLowerCase() == 'occupied' ||
                  room.roomStatus.toLowerCase() == 'dirty' ||
                  room.roomStatus.toLowerCase() == 'maintenance' ||
                  (room.houseKeepingDetails.isNotEmpty &&
                      room.houseKeepingDetails.first.cleaningStatus.toLowerCase() == 'dirty')))
                _buildButton(
                  color: const Color(0xFFFFF3E0),
                  imagePath: 'assets/images/dirty.png',
                  imageColor: const Color(0xFFF59E0B),
                  text: 'Mark as Dirty',
                  textColor: const Color(0xFFF59E0B),
                  fontSize: fontSize,
                  iconSize: iconSize,
                  horizontalPadding: horizontalPadding,
                  verticalPadding: verticalPadding,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => ChangeNotifierProvider(
                        create: (context) => UpdateRoomStatusProvider(),
                        child: RoomStatusDialog(
                          roomId: room.roomId,
                          roomNumber: room.roomNumber,
                          currentStatus: room.roomStatus,
                        ),
                      ),
                    ).then((success) {
                      if (success == true) {
                      }
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildButton({
    required Color color,
    String? imagePath,
    Color? imageColor,
    required String text,
    required Color textColor,
    required double fontSize,
    required double iconSize,
    required double horizontalPadding,
    required double verticalPadding,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath != null)
              Image.asset(imagePath, color: imageColor, width: iconSize),
            SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: fontSize,
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AmenitiesSection extends StatelessWidget {
  final List<Amenity> amenities;

  const AmenitiesSection({super.key, required this.amenities});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isTablet = width > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Amenities",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: isTablet ? 8.sp : 12,
            color: Color(0xFF737373),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: amenities.map((amenity) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(3),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.network(
                    amenity.iconUrl,
                    color: const Color(0xFF403D3D),
                    height: isTablet ? 8.sp : 13.sp,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.image_not_supported_outlined,
                        color: const Color(0xFF403D3D),
                        size: isTablet ? 10.sp : 13.sp,
                      );
                    },
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      amenity.name,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class Amenity {
  final String name;
  final String iconUrl;

  Amenity(this.name, this.iconUrl);
}
