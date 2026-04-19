import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/stay_view/stay_view_model.dart';
import '../../../providers/stay_view/stay_view_roomactivity_provider.dart';

class RecentActivityList extends StatefulWidget {
  final RoomDetail room;

  const RecentActivityList({super.key, required this.room});

  @override
  State<RecentActivityList> createState() => _RecentActivityListState();
}

class _RecentActivityListState extends State<RecentActivityList> {
  final DateFormat _df = DateFormat('dd MMM hh:mm a');
  final ScrollController _scrollController = ScrollController();
  bool _isFetchingMore = false;


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
      context.read<StayViewRoomActivityProvider>();

      provider.reset();
      provider.setFilters(
        roomId: widget.room.roomId,
      );

      provider.fetchStayViewRoomActivity();
    });
    _scrollController.addListener(() async {
      final provider =
      context.read<StayViewRoomActivityProvider>();

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !_isFetchingMore &&
          !provider.isLoading &&
          provider.hasMore) {

        _isFetchingMore = true;

        await provider.fetchStayViewRoomActivity(loadMore: true);

        _isFetchingMore = false;
      }
    });

  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<StayViewRoomActivityProvider>(
      builder: (context, provider, _) {
        final activities = provider.activityReservations;

        if (provider.isLoading && activities.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.errorMessage != null &&
            activities.isEmpty) {
          return Center(
            child: Text(
              provider.errorMessage!,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        if (activities.isEmpty) {
          return Center(
            child: Text(
              'No recent activity',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                color: Colors.grey[600],
              ),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
            ),
            constraints:
            BoxConstraints(maxHeight: isTablet ? 420.h : 260.h),
            child: ListView.separated(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              itemCount: activities.length +
                  (provider.hasMore ? 1 : 0),
              separatorBuilder: (context, index) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: dottedSeparator(),
              ),
                itemBuilder: (context, index) {
                  if (index >= activities.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final ra = activities[index];
                return Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 12.w, vertical: 8.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        margin: EdgeInsets.only(top: 6.h),
                        decoration: const BoxDecoration(
                          color: Color(0xFFD6864A),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              ra.description,
                              style: TextStyle(
                                fontSize:
                                isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              _df.format(ra.activityDate),
                              style: TextStyle(
                                fontSize:
                                isTablet ? 8.sp : 11.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

Widget dottedSeparator() {
  return LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final boxWidth = constraints.constrainWidth();
      const dashWidth = 4.0;
      const dashHeight = 1.0;
      final dashCount = (boxWidth / (2 * dashWidth)).floor();
      return Flex(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        direction: Axis.horizontal,
        children: List.generate(dashCount, (_) {
          return SizedBox(
            width: dashWidth,
            height: dashHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.grey.shade400),
            ),
          );
        }),
      );
    },
  );
}

