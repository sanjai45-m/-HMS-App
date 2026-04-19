import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../models/dashboard/room_rate_model.dart';
import '../../../providers/dashboard/room_rate_provider.dart';
import '../../core/utils/constant.dart';

class TodaysRateCard extends StatefulWidget {
  const TodaysRateCard({Key? key}) : super(key: key);

  @override
  State<TodaysRateCard> createState() => _TodaysRateCardState();
}

class _TodaysRateCardState extends State<TodaysRateCard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => Provider.of<RoomRateProvider>(
        context,
        listen: false,
      ).fetchRoomRates(context: context),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final provider = Provider.of<RoomRateProvider>(context);
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(top: 10.h, left: 8.w, right: 8.w, bottom: 2.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 0.7),
      ),
      padding: EdgeInsets.all(9.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Room Rate",
                style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          if (provider.isLoading)
            _buildShimmerEffect(height)
          else if (provider.errorMessage != null)
            Center(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  provider.errorMessage!,
                  style: TextStyle(color: Colors.red, fontSize:isTablet ? 8.sp : 12.sp),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else if (provider.roomRates.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    "No room rates available.",
                    style: TextStyle(fontSize: isTablet ? 8.sp :12.sp, color: Colors.grey),
                  ),
                ),
              )
            else
              SizedBox(
                height: height * 0.2,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  addAutomaticKeepAlives: true,
                  addRepaintBoundaries: true,
                  cacheExtent: 1000,
                  itemCount: provider.roomRates.length,
                  separatorBuilder: (context, index) => SizedBox(width: 12.w),
                  itemBuilder: (context, index) {
                    final room = provider.roomRates[index];
                    return _roomCard(context, room);
                  },
                ),
              ),

        ],
      ),
    );
  }

  Widget _buildShimmerEffect(double height) {
    return SizedBox(
      height: height * 0.2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (context, index) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          return _buildShimmerCard();
        },
      ),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      width: 133.w,
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 4.h),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 70.h,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 7.w),
              child: Container(
                height: 12.h,
                width: 80.w,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 7.w),
              child: Container(
                height: 14.h,
                width: 60.w,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 7.w),
              child: Container(
                height: 10.h,
                width: 50.w,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roomCard(BuildContext context, RoomRate room) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    String? imageUrl;
    if (room.roomTypeImages.isNotEmpty) {
      imageUrl = room.roomTypeImages.first.imagePath;
    }

    return Container(
      width: isTablet ? 90.w : 133.w,
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 4.h),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _buildRoomImage(imageUrl),
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 7.w),
              child: Text(
                room.roomTypeName,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1C1C1C),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 7.w),
              child: Text(
                '₹${room.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1C1C),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 7.w),
              child: Text(
                'Per Room Rate',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  color: const Color(0xFF8B8B8B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomImage(String? imageUrl) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    if (imageUrl == null || imageUrl.isEmpty) {
      return Image.asset(
        'assets/images/room-1.png',
        height: isTablet ? 55.h : 70.h,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }
    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        key: ValueKey(imageUrl),
        height: 70.h,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 400,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'assets/images/room-1.png',
            height: 70.h,
            width: double.infinity,
            fit: BoxFit.cover,
          );
        },
      );
    } else {
      String fullImageUrl = '${BaseUrl.imageUrl}$imageUrl';

      return Image.network(
        fullImageUrl,
        key: ValueKey(fullImageUrl),
        height: 70.h,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: 400,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          try {
            return Image.asset(
              imageUrl,
              height: 70.h,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildFallbackImage();
              },
            );
          } catch (e) {
            return _buildFallbackImage();
          }
        },
      );
    }
  }

  Widget _buildFallbackImage() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Image.asset(
      'assets/images/room-1.png',
      height: isTablet ? 55.h : 70.h,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }
}