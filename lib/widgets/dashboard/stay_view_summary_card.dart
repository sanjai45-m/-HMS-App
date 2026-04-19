import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/dashboard/dashboard_model.dart';

class StayViewSummaryCard extends StatelessWidget {
  final StayDetails? stayDetails;
  final int? totalRooms;
  final VoidCallback? onViewAllTap;
  final Function(String filter)? onFilterTap;
  final bool isLoading;

  const StayViewSummaryCard({
    Key? key,
    required this.stayDetails,
    required this.totalRooms,
    this.onViewAllTap,
    this.onFilterTap,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.00, -1.00),
          end: Alignment(0, 1),
          colors: [
            Color(0xFFE0FFF0),
            Color(0xFFDEF6FF),
            Color(0xFFF6FFE6),
            Color(0xFFE0FFF0),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x0F000000),
                    offset: const Offset(0, 6),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child:(isLoading && stayDetails == null)
                            ? _buildShimmerContainer(width: 120.w, height: 16.h)
                            : Text(
                                'Stay View Summary',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                      ),
                      (isLoading && stayDetails == null)
                          ? _buildShimmerContainer(width: 60.w, height: 16.h)
                          : GestureDetector(
                              onTap: onViewAllTap,
                              child: Text(
                                'View All',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF111111),
                                ),
                              ),
                            ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  (isLoading && stayDetails == null)
                      ? _buildShimmerContainer(width: 100.w, height: 14.h)
                      : Text(
                          'Total Rooms - ${stayDetails?.total ?? 0}',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 10.sp,
                            color: const Color(0xFF37474F),
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                  SizedBox(height: 8.h),

                  Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF5EA275), Color(0xFFCAE7C9), Color(0xFFFAEFD6)],
                          ),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: (isLoading && stayDetails == null)
                                        ? _buildShimmerSummaryCard()
                                        : _summaryCard(
                                      label: 'Occupied',
                                      count: stayDetails?.occupied ?? 0,
                                      color: const Color(0xFF3A72FF),
                                      filterType: 'Occupied',
                                      onTap: onFilterTap,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: (isLoading && stayDetails == null)
                                        ? _buildShimmerSummaryCard()
                                        : _summaryCard(
                                      label: 'Available',
                                      count: stayDetails?.clean ?? 0,
                                      color: const Color(0xFF1FA155),
                                      filterType: 'Available', // Add filter type
                                      onTap: onFilterTap,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: (isLoading && stayDetails == null)
                                        ? _buildShimmerSummaryCard()
                                        : _summaryCard(
                                      label: 'Under Maintenance',
                                      count: stayDetails?.maintenance ?? 0,
                                      color: const Color(0xFFF39F29),
                                      filterType: 'Maintenance',
                                      onTap: onFilterTap,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: (isLoading && stayDetails == null)
                                        ? _buildShimmerSummaryCard()
                                        : _summaryCard(
                                      label: 'Dirty',
                                      count: stayDetails?.dirty ?? 0,
                                      color: const Color(0xFFFF1F23),
                                      filterType: 'Dirty',
                                      onTap: onFilterTap,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 8.h),
                      Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: (isLoading && stayDetails == null)
                                    ? _buildShimmerSummaryCard()
                                    : _summaryCard(
                                  label: 'Stay Over',
                                  count: stayDetails?.stayOver ?? 0,
                                  color: Colors.black54,
                                  filterType: 'stayover',
                                  //onTap: onFilterTap,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: (isLoading && stayDetails == null)
                                    ? _buildShimmerSummaryCard()
                                    : _summaryCard(
                                  label: 'VIP Guest',
                                  count: stayDetails?.vip ?? 0,
                                  color: const Color(0xFFD83AD6),
                                  filterType: 'VIP', // Add filter type
                                  onTap: onFilterTap,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Expanded(
                                child: (isLoading && stayDetails == null)
                                    ? _buildShimmerSummaryCard()
                                    : _summaryCard(
                                  label: 'Reserved',
                                  count: stayDetails?.reserved ?? 0,
                                  color: const Color(0xFF792BDE),
                                  filterType: 'Reserved',
                                  onTap: onFilterTap,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // SizedBox(height: 8.h),
                      // Row(
                      //   children: [
                      //     Expanded(
                      //       child: isLoading
                      //           ? _buildShimmerSummaryCard()
                      //           : _summaryCard(
                      //               label: 'Under Maintenance',
                      //               count: stayDetails?.maintenance ?? 0,
                      //               color: const Color(0xFFF39F29),
                      //               filterType:
                      //                   'Maintenance',
                      //               onTap: onFilterTap,
                      //             ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ],
              ),
            ),
             SizedBox(height: 4.h),
            // Container(
            //   padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: BorderRadius.circular(8.r),
            //     boxShadow: [
            //       BoxShadow(
            //         color: const Color(0x0F000000),
            //         offset: const Offset(0, 6),
            //         blurRadius: 20,
            //       ),
            //     ],
            //   ),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Row(
            //         crossAxisAlignment: CrossAxisAlignment.center,
            //         children: [
            //           Expanded(
            //             child: isLoading
            //                 ? _buildShimmerContainer(width: 120.w, height: 16.h)
            //                 : Text(
            //                     'Other Summary',
            //                     style: TextStyle(
            //                       fontSize: isTablet ? 8.sp : 14.sp,
            //                       fontWeight: FontWeight.w800,
            //                       color: Colors.black,
            //                     ),
            //                   ),
            //           ),
            //           // isLoading
            //           //     ? _buildShimmerContainer(width: 60.w, height: 16.h)
            //           //     : GestureDetector(
            //           //         onTap: onViewAllTap,
            //           //         child: Text(
            //           //           'View All',
            //           //           style: TextStyle(
            //           //             fontSize: isTablet ? 8.sp : 13.sp,
            //           //             fontWeight: FontWeight.w600,
            //           //             color: const Color(0xFF111111),
            //           //           ),
            //           //         ),
            //           //       ),
            //         ],
            //       ),
            //
            //       SizedBox(height: 8.h),
            //
            //       Column(
            //         children: [
            //           Row(
            //             children: [
            //               Expanded(
            //                 child: isLoading
            //                     ? _buildShimmerSummaryCard()
            //                     : _summaryCard(
            //                         label: 'Stay Over',
            //                         count: stayDetails?.stayOver ?? 0,
            //                         color: Colors.black54,
            //                         filterType: 'stayover',
            //                         //onTap: onFilterTap,
            //                       ),
            //               ),
            //               SizedBox(width: 10.w),
            //               Expanded(
            //                 child: isLoading
            //                     ? _buildShimmerSummaryCard()
            //                     : _summaryCard(
            //                         label: 'VIP Guest',
            //                         count: stayDetails?.vip ?? 0,
            //                         color: const Color(0xFFD83AD6),
            //                         filterType: 'VIP', // Add filter type
            //                         onTap: onFilterTap,
            //                       ),
            //               ),
            //             ],
            //           ),
            //           SizedBox(height: 8.h),
            //           Row(
            //             children: [
            //               Expanded(
            //                 child: isLoading
            //                     ? _buildShimmerSummaryCard()
            //                     : _summaryCard(
            //                         label: 'Reserved',
            //                         count: stayDetails?.reserved ?? 0,
            //                         color: const Color(0xFF792BDE),
            //                         filterType: 'Reserved',
            //                         onTap: onFilterTap,
            //                       ),
            //               ),
            //             ],
            //           ),
            //         ],
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String label,
    required int count,
    required Color color,
    required String filterType, // New parameter
    Function(String)? onTap, // New parameter
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        if (onTap != null && count > 0) {
          onTap(filterType);
        }
      },
      child: Container(
        height: 40.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1C1C1C),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              width: isTablet ? 20.w : 25.w,
              height: isTablet ? 20.h : 25.h,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Shimmer effect widgets
  Widget _buildShimmerContainer({
    required double width,
    required double height,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Stack(
        children: [
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          Positioned.fill(child: ShimmerEffect()),
        ],
      ),
    );
  }

  Widget _buildShimmerSummaryCard() {
    return Container(
      height: 40.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Stack(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          Positioned.fill(child: ShimmerEffect()),
        ],
      ),
    );
  }
}

class ShimmerEffect extends StatefulWidget {
  const ShimmerEffect({Key? key}) : super(key: key);

  @override
  _ShimmerEffectState createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [Colors.grey[300]!, Colors.grey[100]!, Colors.grey[300]!],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(-1.0 + (_controller.value * 2), 0.0),
              end: Alignment(1.0 + (_controller.value * 2), 0.0),
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: Container(color: Colors.grey[300]),
        );
      },
    );
  }
}
