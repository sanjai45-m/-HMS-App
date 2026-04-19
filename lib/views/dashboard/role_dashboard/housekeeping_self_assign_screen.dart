import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/room/assign_technician_model.dart';
import '../../../providers/dashboard/housekeeping_user_dashboard_provider.dart';
import '../../../providers/room/assign_technician_provider.dart';
import '../../../providers/stay_view/get_userby_role_access.dart';
import '../../menu/menu_screen.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

class HousekeepingSelfAssignScreen extends StatefulWidget {
  const HousekeepingSelfAssignScreen({super.key});

  @override
  State<HousekeepingSelfAssignScreen> createState() =>
      _HousekeepingSelfAssignScreenState();
}

class _HousekeepingSelfAssignScreenState
    extends State<HousekeepingSelfAssignScreen> {
  int _selectedIndex = 0;
  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(
    3,
        (_) => GlobalKey<NavigatorState>(),
  );

  Future<bool> _onWillPop() async {
    if (_selectedIndex == 0) {
      return true;
    }
    final nav = _navKeys[_selectedIndex].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return WillPopScope(
          onWillPop: _onWillPop,
          child: Scaffold(
            extendBody: true,
            backgroundColor: const Color(0xFFE2E9E2),
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(isTablet ? 65.h : 75.h),
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/new.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                padding: EdgeInsets.only(
                  top: isTablet ? 25.h : 30.h,
                  left: 1.w,
                  right: 12.w,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: (80.h / 2) - (33.h / 2) - 4.h,
                      left: 20.w,
                      child: Row(
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            icon: Image.asset(
                              "assets/images/menu.png",
                              width: isTablet ? 24.w : 34.w,
                              height: isTablet ? 24.w : 34.w,
                              fit: BoxFit.contain,
                            ),
                            onPressed: () {
                              pushFast(
                                context,
                                MenuScreen(),
                                ms: 100,
                                useRootNavigator: true,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Self Assign',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            body: Consumer<HousekeepingUserDashboardProvider>(
              builder: (context, provider, _) {
                final data = provider.housekeepingUserData;
                final rooms = data?.availableForSelfAssignRooms ?? [];
                final count = rooms.length;

                if (provider.isLoading && rooms.isEmpty) {
                  return Center(
                    child: SizedBox(
                      width: isTablet ? 20.w : 28.w,
                      height: isTablet ? 20.w : 28.w,
                      child: const CircularProgressIndicator(),
                    ),
                  );
                }

                if (provider.errorMessage != null && rooms.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 18.w,
                          vertical: isTablet ? 5.h : 7.h,
                        ),
                        color: Colors.white,
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available for Self-Assign',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              '0 rooms',
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 11.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            provider.errorMessage ?? 'Failed to load data',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 13.sp,
                              color: Colors.red,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 12.w : 18.w,
                        vertical: isTablet ? 5.h : 7.h,
                      ),
                      color: Colors.white,
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Available for Self-Assign',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            '$count room${count == 1 ? '' : 's'}',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Expanded(
                      child: rooms.isEmpty
                          ? Center(
                        child: Text(
                          'No rooms available for self-assign',
                          style: TextStyle(
                            // Tablet: 7.sp, Mobile: 13.sp
                            fontSize: isTablet ? 7.sp : 13.sp,
                            color: Colors.black54,
                          ),
                        ),
                      )
                          : SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Column(
                          children: [
                            ...rooms.map((room) {
                              final workDoneById =
                                  room.assignedTechnician;
                              final workDoneBy =
                                  room.assignedTechnicianName;
                              return SelfAssignCard(
                                isTablet: isTablet,
                                title: room.roomTypeName,
                                roomLabel: room.roomNumber,
                                issueSummary: room.specialRequest,
                                reporterName: room.reportedBy,
                                reportedAt: room.scheduleDate,
                                roomColor: Colors.orange,
                                roomIcon: "assets/images/clean.png",
                                showIssueBox: true,
                                houseKeepingAndMaintanceId: room
                                    .houseKeepingId
                                    .toString(),
                                workDoneById: workDoneById,
                                workDoneBy: workDoneBy,
                                cleaningStatus: room.roomStatus,
                                onRefresh: () {
                                  Provider.of<
                                      HousekeepingUserDashboardProvider
                                  >(context, listen: false)
                                      .getAllHousekeepingUserData();
                                },
                              );
                            }).toList(),
                            SizedBox(height: 20.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class SelfAssignCard extends StatelessWidget {
  final bool isTablet;
  final String title;
  final String roomLabel;
  final String issueSummary;
  final String reporterName;
  final String reportedAt;
  final String? roomIcon;
  final Color? roomColor;
  final bool showIssueBox;
  final String houseKeepingAndMaintanceId;
  final VoidCallback onRefresh;
  final String cleaningStatus;
  final int? workDoneById;
  final String workDoneBy;

  const SelfAssignCard({
    super.key,
    required this.isTablet,
    required this.title,
    required this.roomLabel,
    required this.issueSummary,
    required this.reporterName,
    required this.reportedAt,
    this.roomIcon,
    this.roomColor,
    this.showIssueBox = true,
    required this.houseKeepingAndMaintanceId,
    required this.onRefresh,
    required this.cleaningStatus,
    this.workDoneById,
    required this.workDoneBy,
  });

  Future<void> _assignToMe(BuildContext context) async {
    final storage = const FlutterSecureStorage();
    final userIdStr = await storage.read(key: 'user_id');

    if (userIdStr == null || userIdStr.trim().isEmpty) {
      ToastService.showError(context, "User id not found. Please login again");
      return;
    }

    final hkId = int.tryParse(houseKeepingAndMaintanceId);
    final userId = int.tryParse(userIdStr.trim());

    if (hkId == null || userId == null) {
      ToastService.showError(context, "Invalid id values");
      return;
    }

    final assignProvider = AssignTechnicianProvider();
    assignProvider.resetMessages();

    final model = AssignTechnicianModel(houseKeepingId: hkId, userId: userId);

    final success = await assignProvider.assignTechnician(model);

    if (success) {
      Provider.of<HousekeepingUserDashboardProvider>(
        context,
        listen: false,
      ).getAllHousekeepingUserData();
      ToastService.showSuccess(
        context,
        assignProvider.successMessage ?? 'Assigned successfully',
      );
      onRefresh();
    } else {
      ToastService.showError(
        context,
        assignProvider.errorMessage ?? 'Failed to assign',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String parsedDate = '';
    final parsed = DateTime.parse(reportedAt).toLocal();
    parsedDate = DateFormat('dd MMM yyyy, hh:mm a').format(parsed);

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 0.h, 4.w, 0),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 5.h),
        padding: EdgeInsets.all(isTablet ? 8.w : 10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isTablet ? 8.r : 12.r),
          boxShadow: [
            const BoxShadow(
              color: Color(0xff1A000000),
              blurRadius: 32,
              offset: Offset(0, 4),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.asset(
                    "assets/images/door.png",
                    height: isTablet ? 12.h : 17.h,
                    width: isTablet ? 12.w : 17.w,
                    color: Color(0xffEB9C25),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "Room $roomLabel",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Spacer(),
                          Image.asset(
                            "assets/images/calendar.png",
                            height: isTablet ? 8.h : 13.h,
                            width: isTablet ? 8.w : 13.w,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            parsedDate,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              color: Color(0xff63687D),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        title,
                        style: TextStyle(
                          color: Color(0xff5B5B5B),
                          fontSize: isTablet ? 7.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 8.w : 12.w,
                vertical: isTablet ? 5.h : 8.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xffF5F6FA),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                issueSummary,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: Color(0xff63687D),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 5.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Reported by :",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          color: Color(0xff63687D),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        reporterName,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (workDoneById != null && workDoneBy.trim().isNotEmpty) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Assigned to :",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          color: Color(0xff63687D),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        workDoneBy,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          color: Color(0xff333540),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff2670DF),
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 5.w : 7.w,
                        vertical: isTablet ? 3.h : 4.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      minimumSize: Size(7.w, 28.h),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      await _assignToMe(context);
                    },
                    icon: Image.asset(
                      "assets/images/hoda4.png",
                      height: isTablet ? 10.h : 15.h,
                      width: isTablet ? 10.w : 15.w,
                    ),
                    label: Text(
                      "Assign to me",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
