import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/housekeeping/housekeeping_user_dashboard_model.dart';
import '../../../providers/dashboard/housekeeping_user_dashboard_provider.dart';
import '../../../providers/housekeeping/mark_complete_provider.dart';
import '../../menu/menu_screen.dart';

class HousekeepingMyTasks extends StatefulWidget {
  const HousekeepingMyTasks({super.key});

  @override
  State<HousekeepingMyTasks> createState() => _HousekeepingMyTasksState();
}

class _HousekeepingMyTasksState extends State<HousekeepingMyTasks> {
  int _selectedIndex = 0;
  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(3, (_) => GlobalKey<NavigatorState>());
  String _selectedSource = "Assigned Tasks";
  final List<String> _sources = [
    "Assigned Tasks",
    "In Progress",
    "Completed"
  ];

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

  Widget _buildTopTabs(bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 5.w : 10.w,
          vertical: isTablet ? 3.h : 6.h
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
              vertical: isTablet ? 2.h : 4.h,
              horizontal: isTablet ? 2.w : 4.w
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final source in _sources)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedSource = source;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 3.h : 6.h,
                          horizontal: isTablet ? 4.w : 7.w
                      ),
                      margin: EdgeInsets.symmetric(horizontal: 2.w),
                      decoration: BoxDecoration(
                        color: _selectedSource == source ? const Color(0xFF75985E) : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        source,
                        style: TextStyle(
                          // Tablet: 7.sp, Mobile: 11.sp
                          fontSize: isTablet ? 7.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                          color: _selectedSource == source ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<HouseKeepingRoom> _getCurrentList(HouseKeepingRoleDashboard? data) {
    if (data == null) return [];
    if (_selectedSource == "Assigned Tasks") return data.myTasks;
    if (_selectedSource == "In Progress") return data.inProgressData;
    if (_selectedSource == "Completed") return data.completedTask;
    return [];
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFE2E9E2),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(isTablet ? 65.h : 75.h),
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/new.png'),
                fit: BoxFit.cover,
              ),
            ),
            padding: EdgeInsets.only(
                top: isTablet ? 25.h : 30.h,
                left: 1.w,
                right: 12.w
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
                          pushFast(context, MenuScreen(), ms: 100, useRootNavigator: true);
                        },
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'My Tasks',
                    style: TextStyle(
                        color: Colors.white,
                        // Tablet: 8.sp, Mobile: 15.sp
                        fontSize: isTablet ? 8.sp : 15.sp,
                        fontWeight: FontWeight.w700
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
            final currentList = _getCurrentList(data);

            if (provider.isLoading && data == null) {
              return Center(
                child: SizedBox(
                  width: 28.w,
                  height: 28.w,
                  child: const CircularProgressIndicator(),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 12.w : 18.w,
                      vertical: isTablet ? 7.h : 12.h
                  ),
                  color: Colors.white,
                  width: double.infinity,
                  child: Text(
                    'View and manage your assigned rooms for today.',
                    style: TextStyle(
                      // Tablet: 7.sp, Mobile: 12.sp
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xff737373)
                    ),
                  ),
                ),
                SizedBox(height: 5.h),
                _buildTopTabs(isTablet),
                Expanded(
                  child: provider.errorMessage != null && currentList.isEmpty
                      ? Center(
                    child: Text(
                      provider.errorMessage ?? "Failed to load data",
                      style: TextStyle(
                        // Tablet: 7.sp, Mobile: 13.sp
                          fontSize: isTablet ? 7.sp : 13.sp,
                          color: Colors.red
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                      : currentList.isEmpty
                      ? Center(
                    child: Text(
                      'No tasks found',
                      style: TextStyle(
                        // Tablet: 7.sp, Mobile: 13.sp
                          fontSize: isTablet ? 7.sp : 13.sp,
                          color: Colors.black54
                      ),
                    ),
                  )
                      : SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Column(
                      children: [
                        ...currentList.map((room) {
                          return MyTaskCard(
                            title: room.roomTypeName,
                            roomLabel: room.roomNumber,
                            issueSummary: room.specialRequest,
                            reporterName: room.reportedBy,
                            reportedAt: room.scheduleDate,
                            roomColor: Colors.orange,
                            roomIcon: "assets/images/clean.png",
                            showIssueBox: true,
                            houseKeepingAndMaintanceId: room.houseKeepingId.toString(),
                            workDoneById: room.assignedTechnician,
                            workDoneBy: room.assignedTechnicianName,
                            onRefresh: () {
                              Provider.of<HousekeepingUserDashboardProvider>(context, listen: false)
                                  .getAllHousekeepingUserData();
                            },
                            cleaningStatus: room.roomStatus,
                            currentTab: _selectedSource,
                            isTablet: isTablet,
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
  }
}

class MyTaskCard extends StatelessWidget {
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
  final String currentTab;
  final bool isTablet;

  const MyTaskCard({
    super.key,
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
    required this.currentTab,
    required this.isTablet,
  });

  Future<void> _markAsComplete(BuildContext context) async {
    final markProvider = MarkCompleteProvider();
    markProvider.clearMessages();

    final success = await markProvider.markAsComplete(houseKeepingAndMaintanceId);

    if (success) {
      await Provider.of<HousekeepingUserDashboardProvider>(context, listen: false)
          .getAllHousekeepingUserData();

      ToastService.showSuccess(
        context,
        markProvider.successMessage ?? 'Marked as completed',
      );

      onRefresh();
    } else {
      ToastService.showError(
        context,
        markProvider.errorMessage ?? 'Failed to mark as complete',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String parsedDate = '';
    final parsed = DateTime.parse(reportedAt).toLocal();
    parsedDate = DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
    final isInProgressTab = currentTab == "In Progress";
    final isCompletedTab = currentTab == "Completed";

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 0.h, 4.w, 0),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 5.h),
        padding: EdgeInsets.all(isTablet ? 5.w : 10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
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
                    color: const Color(0xffEB9C25),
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
                              // Tablet: 8.sp, Mobile: 13.sp
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const Spacer(),
                          Image.asset(
                            "assets/images/calendar.png",
                            height: isTablet ? 8.h : 13.h,
                            width: isTablet ? 8.w : 13.w,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            parsedDate,
                            style: TextStyle(
                              // Tablet: 7.sp, Mobile: 10.sp
                              fontSize: isTablet ? 7.sp : 10.sp,
                              color: const Color(0xff63687D),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        title,
                        style: TextStyle(
                          color: const Color(0xff5B5B5B),
                          // Tablet: 7.sp, Mobile: 11.sp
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
                  vertical: isTablet ? 5.h : 8.h
              ),
              decoration: BoxDecoration(
                color: const Color(0xffF5F6FA),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                issueSummary,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: const Color(0xff63687D),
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

                if (isCompletedTab)
                  Row(
                    children: [
                      Container(
                        height: isTablet ? 10.h : 15.h,
                        width: isTablet ? 10.w : 15.w,
                        decoration: BoxDecoration(
                          color: Color(0xff43A047),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: isTablet ? 8.sp : 12.sp,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        "Completed",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )

                else if (!isInProgressTab && workDoneById != null && workDoneBy.trim().isNotEmpty)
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
                  )

                else
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff56B768),
                      padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 5.w : 7.w,
                          vertical: isTablet ? 2.h : 4.h
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      minimumSize: Size(7.w, 28.h),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      await _markAsComplete(context);
                    },
                    icon: Image.asset(
                      "assets/images/hoda4.png",
                      height: isTablet ? 10.h : 15.h,
                      width: isTablet ? 10.w : 15.w,
                    ),
                    label: Text(
                      "Mark as Complete",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }
}