import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../models/stay_view/stay_view_model.dart';
import '../../providers/stay_view/housekeeping_provider.dart';
import '../stay_view/action_button_section.dart';

class HousekeepingCard extends StatefulWidget {
  final RoomDetail room;
  final RoomType roomType;
  const HousekeepingCard({
    super.key,
    required this.room,
    required this.roomType,
  });

  @override
  State<HousekeepingCard> createState() => _HousekeepingCardState();
}

class _HousekeepingCardState extends State<HousekeepingCard> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final provider =
      Provider.of<HousekeepingApiProvider>(context, listen: false);

      if (provider.currentRoomId != widget.room.roomId) {
        provider.fetchHousekeepingDetails(widget.room.roomId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<HousekeepingApiProvider>(
      builder: (context, provider, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: provider.isLoading
              ? _buildLoadingState(isTablet)
              : provider.errorMessage != null
              ? _buildErrorState(provider.errorMessage!, isTablet)
              : _buildContent(context, provider, isTablet),
        );
      },
    );
  }

  Widget _buildLoadingState(bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.h),
        child: CircularProgressIndicator(strokeWidth: 2.w),
      ),
    );
  }

  Widget _buildErrorState(String error, bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.h),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: isTablet ? 20.sp : 30.sp,
            ),
            SizedBox(height: 8.h),
            Text(
              'Failed to load housekeeping data',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    HousekeepingApiProvider provider,
    bool isTablet,
  ) {
    final detail = provider.housekeepingDetail;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Housekeeping & Maintenance',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: isTablet ? 8.sp : 14.sp,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),

        if (detail != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _labelColumn(
                'Cleaning Status:',
                provider.getCleaningStatus(),
                provider.getStatusColor(),
                isTablet,
              ),
              _labelColumn(
                'Next Cleaning:',
                provider.getNextCleaning(),
                Colors.black87,
                isTablet,
              ),
            ],
          ),
          SizedBox(height: 6.h),

          _labelColumn(
            'Last Cleaned By',
            detail.lastReportedBy.isNotEmpty ? detail.lastReportedBy : 'N/A',
            Colors.black87,
            isTablet,
          ),
          SizedBox(height: 6.h),

          ...[
            _labelColumn(
              'Last Cleaned Date',
              provider.getFormattedLastCleanedDate(),
              Colors.black87,
              isTablet,
            ),
            SizedBox(height: 6.h),
          ],

          if (detail.specialInstructions.isNotEmpty) ...[
            Text(
              'Maintenance Notes:',
              style: TextStyle(
                color: Colors.black54,
                fontSize: isTablet ? 8.sp : 12.sp,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              detail.specialInstructions,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6.h),
          ],
        ] else ...[
          _buildFallbackContent(),
        ],

        ActionButtonsSection(room: widget.room, roomType: widget.roomType),
      ],
    );
  }

  Widget _buildFallbackContent() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _labelColumn(
              'Cleaning Status:',
              _getCleaningStatus(widget.room),
              _getStatusColor(_getCleaningStatus(widget.room)),
              ScreenUtil().screenWidth > 600,
            ),
            _labelColumn(
              'Next Cleaning:',
              _getNextCleaning(widget.room),
              Colors.black87,
              ScreenUtil().screenWidth > 600,
            ),
          ],
        ),
        SizedBox(height: 6.h),
        if (widget.room.houseKeepingDetails.isNotEmpty) ...[
          _labelColumn(
            'Last Cleaned By',
            widget.room.houseKeepingDetails.first.lastReportedBy,
            Colors.black87,
            ScreenUtil().screenWidth > 600,
          ),
          SizedBox(height: 6.h),
        ],
        if (widget.room.houseKeepingDetails.isNotEmpty &&
            widget.room.houseKeepingDetails.first.specialInstructions != null &&
            widget.room.houseKeepingDetails.first.specialInstructions!.isNotEmpty) ...[
          Text(
            'Maintenance Notes:',
            style: TextStyle(
              color: Colors.black54,
              fontSize: ScreenUtil().screenWidth > 600 ? 8.sp : 12.sp,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            widget.room.houseKeepingDetails.first.specialInstructions!,
            style: TextStyle(
              fontSize: ScreenUtil().screenWidth > 600 ? 8.sp : 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _labelColumn(
    String title,
    String subtitle,
    Color textColor,
    bool isTablet,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.black54,
            fontSize: isTablet ? 8.sp : 12.sp,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ],
    );
  }

  String _getCleaningStatus(RoomDetail room) {
    if (room.roomStatus.toLowerCase().contains('dirty')) {
      return 'Needs Cleaning';
    } else if (room.roomStatus.toLowerCase().contains('clean')) {
      return 'Clean';
    }
    return room.roomStatus;
  }

  String _getNextCleaning(RoomDetail room) {
    if (room.roomStatus.toLowerCase().contains('dirty')) {
      return 'As soon as possible';
    } else if (room.isCheckedIn) {
      return 'After checkout';
    }
    return 'When requested';
  }

  Color _getStatusColor(String status) {
    if (status.toLowerCase().contains('clean')) return const Color(0xFF34AA65);
    if (status.toLowerCase().contains('dirty')) return const Color(0xFFE53636);
    if (status.toLowerCase().contains('maintenance'))
      return const Color(0xFFFFA500);
    return Colors.black87;
  }
}
