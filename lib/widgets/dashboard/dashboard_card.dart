import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../models/dashboard/housekeeping_dashboard_model.dart';
import '../../models/room/assign_technician_model.dart';
import '../../providers/dashboard/housekeeping_dashboard_provider.dart';
import '../../providers/room/assign_technician_provider.dart';
import '../../providers/stay_view/get_userby_role_access.dart';

class DashboardCardSimple extends StatelessWidget {
  final String title;
  final String value;
  final String imagePath;
  final Color backgroundColor;
  final bool checkcount;
  final int? completecheckouts;
  final int? yetToCheckinToday;

  const DashboardCardSimple({
    super.key,
    required this.title,
    required this.value,
    required this.imagePath,
    required this.backgroundColor,
     this.completecheckouts, required this.checkcount,
    this.yetToCheckinToday
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    fontWeight: FontWeight.w600,
                    color: Color(0xff000000),
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    if (checkcount && completecheckouts != null) ...[
                      Text(
                        '$completecheckouts / ',
                        style: TextStyle(
                          fontSize: isTablet ? 7.5.sp : 12.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                    ] else if (!checkcount && yetToCheckinToday != null) ...[
                      Text(
                        '$yetToCheckinToday / ',
                        style: TextStyle(
                          fontSize: isTablet ? 7.5.sp : 12.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                    ],
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: isTablet ? 7.5.sp : 12.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 10.h),
            child: Image.asset(
              imagePath,
              height: 40.h,
              width: 40.w,
            ),
          )
        ],
      ),
    );
  }
}

class HoDashboardCardSimple extends StatelessWidget {
  final String title;
  final String value;
  final String imagePath;
  final Color backgroundColor;
  final String? subtitle;
  final Color bottomBorderColor;

  const HoDashboardCardSimple({
    super.key,
    required this.title,
    required this.value,
    required this.imagePath,
    required this.backgroundColor,
    this.subtitle,
    this.bottomBorderColor = const Color(0xFF3D5AFE),
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    final double imageW = isTablet ? 22.w : 45.w;
    final double imageH = isTablet ? 22.h : 45.h;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border(
          bottom: BorderSide(
            color: bottomBorderColor,
            width: isTablet ? 3.h : 4.h,
          ),
        ),
      ),
      constraints: BoxConstraints(
        minHeight: imageH,
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff000000),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: 4.h),
                Padding(
                  padding: EdgeInsets.only(right: imageW + 4.w),
                  child: Text(
                    subtitle!,
                    softWrap: true,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned(
            right: 0,
            top: 10.h,
            child: Image.asset(
              imagePath,
              height: imageH,
              width: imageW,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class HoStatusOverviewCard extends StatelessWidget {
  final HouseKeepingDetails? details;
  const HoStatusOverviewCard({super.key, this.details});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final clean = details?.clean ?? 0;
    final inProgress = details?.inProgress ?? 0;
    final dirty = details?.dirty ?? 0;
    final maintenance = details?.maintenance ?? 0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              offset: Offset(0, 6),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Status Overview',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        label: 'Clean',
                        count: clean,
                        color: Color(0xFF1FA155),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        label: 'In-Progress',
                        count: inProgress,
                        color: Color(0xFF3A72FF),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        label: 'Dirty',
                        count: dirty,
                        color: Color(0xFF792BDE),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        label: 'Maintenance',
                        count: maintenance,
                        color: Color(0xFFEB5569),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String label,
    required int count,
    required Color color,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      height: 40.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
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
                color: Color(0xFF1C1C1C),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: 30.w,
            height: 30.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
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
    );
  }
}

class MaintenanceCard extends StatefulWidget {
  final List<LiveProgressBoard> boards;
  const MaintenanceCard({super.key, this.boards = const []});

  @override
  State<MaintenanceCard> createState() => _MaintenanceCardState();
}

class _MaintenanceCardState extends State<MaintenanceCard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<LiveProgressBoard> get maintenanceItems =>
      widget.boards.where((b) => b.isMaintenance == true).toList();

  List<LiveProgressBoard> get dirtyItems => widget.boards
      .where((b) =>
  b.isMaintenance == false && b.roomStatus.toLowerCase() == 'dirty')
      .toList();

  List<LiveProgressBoard> get scheduledItems => widget.boards
      .where((b) =>
  b.isMaintenance == false && b.roomStatus.toLowerCase() != 'dirty')
      .toList();

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Live Progress Board",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    "View All",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.5.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: EdgeInsets.zero,
              labelPadding: EdgeInsets.symmetric(horizontal: 12.w),
              indicator: BoxDecoration(
                color: Color(0xFF7DA669),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Color(0xff737373),
              overlayColor: MaterialStatePropertyAll(Colors.transparent),
              dividerColor: Color(0xffE8E8E8),
              tabs: [
                SizedBox(
                  height: 28.h,
                  child: Center(
                    child: Text(
                      "Maintanence",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 28.h,
                  child: Center(
                    child: Text(
                      "Dirty",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 28.h,
                  child: Center(
                    child: Text(
                      "Scheduled Cleaning",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            SizedBox(
              height: 300.h,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _tabContentBuilder(maintenanceItems),
                  _tabContentBuilder(dirtyItems),
                  _tabContentBuilder(scheduledItems),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabContentBuilder(List<LiveProgressBoard> list) {
    if (list.isEmpty) {
      return buildEmptyState(
        title: "No records found",
        description: "There are no items in this category .",
        imagePath: 'assets/images/liveProg1.png',
      );
    }

    final displayList = list.length > 5 ? list.sublist(0, 5) : list;

    return SingleChildScrollView(
      child: Column(
        children: displayList.map((b) => buildMaintenanceCardFor(b)).toList(),
      ),
    );
  }

  Widget buildMaintenanceCardFor(LiveProgressBoard b) {
    final isTablet = ScreenUtil().screenWidth > 600;
    String roomTypeName = b.roomTypeName.isNotEmpty ? b.roomTypeName : 'Room';
    String roomNumber = b.roomNumber.isNotEmpty ? b.roomNumber : 'N/A';
    String scheduleText = '';
    try {
      if (b.scheduleDate.isNotEmpty) {
        final parsed = DateTime.parse(b.scheduleDate).toLocal();
        scheduleText = DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
      }
    } catch (e) {
      scheduleText = b.scheduleDate;
    }

    final specialRequest =
    b.specialRequest.isNotEmpty ? b.specialRequest : "No special request";
    final reportedBy = b.reportedBy.isNotEmpty ? b.reportedBy : '-';

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 0.h, 4.w, 0),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 5.h),
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 34.w,
                  width: 34.w,
                  decoration: const BoxDecoration(
                    color: Color(0xffFFF7D9),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      "assets/images/hoda3.png",
                      height: 18.h,
                      width: 18.w,
                    ),
                  ),
                ),
                SizedBox(width: 5.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        roomTypeName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Row(
                        children: [
                          Image.asset(
                            "assets/images/door.png",
                            height: 17.h,
                            width: 17.w,
                            color: Color(0xffEB9C25),
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            roomNumber,
                            style: TextStyle(
                              color: Color(0xffF4A600),
                              fontSize: isTablet ? 7.sp : 11.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Spacer(),
                          Image.asset(
                            "assets/images/calendar.png",
                            height: 13.h,
                            width: 13.w,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            scheduleText,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              color: Color(0xff63687D),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xffF5F6FA),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                specialRequest,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: Color(0xff63687D),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 1.h),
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
                        reportedBy,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (b.assignedTechnician != null &&
                    (b.assignedTechnicianName ?? '').trim().isNotEmpty) ...[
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
                        b.assignedTechnicianName ?? '',
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          color: Color(0xff333540),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                ] else ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff2670DF),
                      padding:
                      EdgeInsets.symmetric(horizontal: 7.w, vertical: 4.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      minimumSize: Size(7.w, 28.h),
                      elevation: 0,
                    ),
                    onPressed: () {
                      showAssignStaffSheet(context,
                          houseKeepingId: b.houseKeepingId.toString(),
                          parentContext: context);
                    },
                    icon: Image.asset(
                      "assets/images/hoda4.png",
                      height: 15.h,
                      width: 15.w,
                    ),
                    label: Text(
                      "Assign Technician",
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

Future<bool?> showAssignStaffSheet(
    BuildContext context, {
      required String houseKeepingId,
      required BuildContext parentContext,
    }) async {
  final isTablet = ScreenUtil().screenWidth > 600;
  String? selectedStaffId;
  return await showModalBottomSheet<bool?>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final media = MediaQuery.of(context);
      final maxSheetHeight = media.size.height * 0.75;
      return ChangeNotifierProvider(
        create: (_) => AssignTechnicianProvider(),
        child: StatefulBuilder(
          builder: (context, setState) {
            final formKey = GlobalKey<FormState>();
            final assignProvider = Provider.of<AssignTechnicianProvider>(context);
            return AnimatedPadding(
              duration: const Duration(milliseconds: 160),
              padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxSheetHeight),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                        bottom: media.viewInsets.bottom + (isTablet ? 8.h : 12.h)),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20.w, vertical: 10.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Assign Staff",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 15.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context, false),
                                      child: Image.asset(
                                        'assets/images/close.png',
                                        width: isTablet ? 14.sp : 21.w,
                                        height: isTablet ? 14.sp : 21.h,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),
                                ChangeNotifierProvider(
                                  create: (ctx) => GetUserByRoleAccess(),
                                  child: Consumer<GetUserByRoleAccess>(
                                    builder: (ctx, userAccessProvider, child) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) async {
                                        if (!ctx.mounted) return;
                                        if (userAccessProvider
                                            .userByRoleAccessData.isEmpty &&
                                            !userAccessProvider.isLoading) {
                                          final storage =
                                          const FlutterSecureStorage();
                                          final accessJson =
                                          await storage.read(key: 'access');
                                          if (!ctx.mounted) return;
                                          if (accessJson != null) {
                                            final accessList =
                                            json.decode(accessJson)
                                            as List<dynamic>;
                                            for (var app in accessList) {
                                              final menuList =
                                                  app['menuSubmenu'] ?? [];
                                              for (var menu in menuList) {
                                                final String normName =
                                                menu['menuName']
                                                    .toString()
                                                    .replaceAll(
                                                    RegExp(r'[^A-Za-z0-9]'),
                                                    '')
                                                    .toLowerCase();
                                                if (normName == "housekeeping") {
                                                  final int menuId =
                                                  menu['menuId'];
                                                  final bool canRead =
                                                      menu['read'] ?? false;
                                                  final bool canWrite =
                                                      menu['write'] ?? false;
                                                  await userAccessProvider
                                                      .fetchUserByRoleAccess(
                                                      menuId, canRead, canWrite);
                                                  break;
                                                }
                                              }
                                            }
                                          }
                                        }
                                      });

                                      if (userAccessProvider.isLoading) {
                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 16.h),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F5F5),
                                            borderRadius:
                                            BorderRadius.circular(8.r),
                                          ),
                                          child: Center(
                                            child: SizedBox(
                                              width: 20.w,
                                              height: 20.w,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2),
                                            ),
                                          ),
                                        );
                                      }

                                      if (userAccessProvider.errorMessage !=
                                          null) {
                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 16.h),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F5F5),
                                            borderRadius:
                                            BorderRadius.circular(8.r),
                                          ),
                                          child: Center(
                                            child: Text(
                                              userAccessProvider.errorMessage ??
                                                  "Failed to load users",
                                              style: TextStyle(
                                                  fontSize:
                                                  isTablet ? 8.sp : 14.sp,
                                                  color: Colors.red),
                                            ),
                                          ),
                                        );
                                      }

                                      final dropdownItems = userAccessProvider
                                          .userByRoleAccessData
                                          .map(
                                            (user) => DropdownMenuItem<String>(
                                          value: user.userId.toString(),
                                          child: Text(
                                            user.userName,
                                            style: TextStyle(
                                                fontSize:
                                                isTablet ? 8.sp : 14.sp),
                                          ),
                                        ),
                                      )
                                          .toList();

                                      if (dropdownItems.isEmpty) {
                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 16.h),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F5F5),
                                            borderRadius:
                                            BorderRadius.circular(8.r),
                                          ),
                                          child: Center(
                                            child: Text(
                                              "No Staff found",
                                              style: TextStyle(
                                                fontSize: isTablet ? 8.sp : 14.sp,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ),
                                        );
                                      }

                                      return Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12.w),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF5F5F5),
                                          borderRadius: BorderRadius.circular(8.r),
                                        ),
                                        child: DropdownButtonFormField<String>(
                                          value: selectedStaffId,
                                          decoration: const InputDecoration(
                                            hintText: 'Select Staff',
                                            border: InputBorder.none,
                                          ),
                                          dropdownColor: const Color(0xFFF5F5F5),
                                          borderRadius: BorderRadius.circular(8.r),
                                          style: TextStyle(
                                              color: Colors.grey[800],
                                              fontSize: isTablet ? 8.sp : 14.sp),
                                          icon: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: Colors.black54,
                                            size: 20.sp,
                                          ),
                                          elevation: 2,
                                          items: dropdownItems,
                                          onChanged: (String? userId) {
                                            setState(() {
                                              selectedStaffId = userId;
                                            });
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: isTablet ? 8.h : 10.h),
                                Padding(
                                  padding: EdgeInsets.only(
                                      bottom: media.padding.bottom +
                                          (isTablet ? 8.h : 12.h)),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: assignProvider.isLoading
                                          ? null
                                          : () async {
                                        if (selectedStaffId == null) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    'Please select a staff member')),
                                          );
                                          return;
                                        }
                                        final int? hkId =
                                        int.tryParse(houseKeepingId);
                                        final int? userId =
                                        int.tryParse(selectedStaffId!);
                                        if (hkId == null || userId == null) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text('Invalid ids')),
                                          );
                                          return;
                                        }
                                        assignProvider.resetMessages();
                                        final model = AssignTechnicianModel(
                                            houseKeepingId: hkId,
                                            userId: userId);
                                        final success = await assignProvider
                                            .assignTechnician(model);
                                        if (success) {
                                          Provider.of<HousekeepingDashboardProvider>(
                                              parentContext,
                                              listen: false)
                                              .fetchHouseKeepingDashboardDetails();
                                          ToastService.showSuccess(
                                              context,
                                              assignProvider.successMessage ??
                                                  'Assigned successfully');
                                          Navigator.pop(context, true);
                                        } else {
                                          ToastService.showError(
                                              context,
                                              assignProvider.errorMessage ??
                                                  'Failed to assign');
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                          const Color(0xff75985E),
                                          minimumSize: Size(double.infinity,
                                              isTablet ? 34.h : 37.h),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(10.r),
                                          ),
                                          elevation: 0),
                                      child: assignProvider.isLoading
                                          ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white)))
                                          : Text(
                                        'Assign Now',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: isTablet ? 8.sp : 14.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

Widget buildEmptyState({
  required String title,
  required String description,
  String imagePath = 'assets/images/liveProg1.png',
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          imagePath,
          width: isTablet ? 150.w : 150.w,
          height: isTablet ? 100.h : 100.h,
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        SizedBox(
          width: 250.w,
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: const Color(0xff606A77),
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}