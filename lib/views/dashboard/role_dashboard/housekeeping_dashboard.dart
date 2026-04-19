import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/helpers.dart';
import '../../../providers/dashboard/housekeeping_user_dashboard_provider.dart';
import '../../menu/menu_screen.dart';
import 'housekeeping_mytasks.dart';
import 'housekeeping_self_assign_screen.dart';

class HousekeepingDashboardScreen extends StatefulWidget {
  const HousekeepingDashboardScreen({super.key});

  @override
  State<HousekeepingDashboardScreen> createState() =>
      _HousekeepingDashboardScreenState();
}

class _HousekeepingDashboardScreenState
    extends State<HousekeepingDashboardScreen> {
  int _selectedIndex = 0;
  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(
    3,
        (_) => GlobalKey<NavigatorState>(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<HousekeepingUserDashboardProvider>(
        context,
        listen: false,
      );
      provider.getAllHousekeepingUserData();
    });
  }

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
    // Tablet check
    bool isTablet = ScreenUtil().screenWidth > 600;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFE2E9E2),
        appBar: _selectedIndex == 0 ? _dashboardAppBar(isTablet) : null,
        bottomNavigationBar: _buildBottomNavBar(isTablet),
        body: Stack(
          children: [
            Offstage(
              offstage: _selectedIndex != 0,
              child: Padding(
                padding: EdgeInsets.only(bottom: 60.h),
                child: Consumer<HousekeepingUserDashboardProvider>(
                  builder: (context, provider, _) {
                    return _dashboardMainUI(provider, isTablet);
                  },
                ),
              ),
            ),
            _buildOffstagePage(
              1,
              const HousekeepingSelfAssignScreen(),
              _navKeys[1],
            ),
            _buildOffstagePage(2, const HousekeepingMyTasks(), _navKeys[2]),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _dashboardAppBar(bool isTablet) {
    return PreferredSize(
      preferredSize: Size.fromHeight(isTablet ? 85.h : 95.h),
      child: Container(
        decoration: BoxDecoration(
          image: const DecorationImage(
            image: AssetImage('assets/images/new.png'),
            fit: BoxFit.cover,
          ),
        ),
        padding: EdgeInsets.only(
          top: isTablet ? 25.h : 33.h,
          left: 14.w,
          right: 10.w,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                pushFast(context, MenuScreen(), ms: 100, useRootNavigator: true,);
              },
              child: Image.asset(
                "assets/images/menu.png",
                width: isTablet ? 25.w : 35.w,
                height: isTablet ? 25.w : 35.w,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 12.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Housekeeping Dashboard",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 8.sp : 14.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  "Welcome back! Here's your today's\noverview",
                  style: TextStyle(
                    color: Colors.white.withOpacity(.92),
                    fontSize: isTablet ? 7.sp : 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardMainUI(
      HousekeepingUserDashboardProvider provider,
      bool isTablet,
      ) {
    final data = provider.housekeepingUserData;
    final availableForSelfAssign = data?.availableforSelfAssignCount ?? 0;
    final assignedRooms = data?.assignedRoomsCount ?? 0;
    final inProgress = data?.inProgressCount ?? 0;
    final completed = data?.completedCount ?? 0;
    final recentTasks = data?.recentHouseKeepingTasks ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              Expanded(
                child: dashboardCard(
                  'Available for Self-Assign',
                  availableForSelfAssign.toString(),
                  const Color(0xFF2670DF),
                  isTablet,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: dashboardCard(
                  'Assigned Rooms',
                  assignedRooms.toString(),
                  const Color(0xFFFF8061),
                  isTablet,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              Expanded(
                child: dashboardCard(
                  'In Progress',
                  inProgress.toString(),
                  const Color(0xFFF1C644),
                  isTablet,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: dashboardCard(
                  'Completed',
                  completed.toString(),
                  const Color(0xFF75985E),
                  isTablet,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 9.h),
        Expanded(
          child: Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Expanded(
                  child: recentTasks.isEmpty
                      ? Center(
                    child: Text(
                      'No recent activity',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        color: const Color(0xff5B5B5B),
                      ),
                    ),
                  )
                      : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: recentTasks.length,
                    itemBuilder: (context, index) {
                      final task = recentTasks[index];
                      String parsedDate = '';
                      final parsed = DateTime.parse(task.date).toLocal();
                      parsedDate = DateFormat(
                        'dd MMM yyyy, hh:mm a',
                      ).format(parsed);
                      final title = task.description;
                      final time = parsedDate;
                      return activityTile(title, time, isTablet);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOffstagePage(
      int index,
      Widget page,
      GlobalKey<NavigatorState> navKey,
      ) {
    final bottomPad = 60.h;
    return Offstage(
      offstage: _selectedIndex != index,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPad),
        child: Navigator(
          key: navKey,
          onGenerateRoute: (settings) {
            return MaterialPageRoute(builder: (_) => page, settings: settings);
          },
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.r),
          topRight: Radius.circular(8.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          _navItem(
            index: 0,
            label: "Overview",
            activeImage: "assets/images/pnavh1.png",
            inactiveImage: "assets/images/pnavh0.png",
            isTablet: isTablet,
          ),
          _navItem(
            index: 1,
            label: "Available for Self-Assign",
            activeImage: "assets/images/hksa1.png",
            inactiveImage: "assets/images/hksa0.png",
            isTablet: isTablet,
          ),
          _navItem(
            index: 2,
            label: "My Tasks",
            activeImage: "assets/images/hkmt1.png",
            inactiveImage: "assets/images/hkmt0.png",
            isTablet: isTablet,
          ),
        ],
      ),
    );
  }

  Widget _navItem({
    required int index,
    required String label,
    required String activeImage,
    required String inactiveImage,
    required bool isTablet,
  }) {
    final bool isActive = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () async {
          if (_selectedIndex == index) {
            if (index == 0) {
              return;
            }
            final nav = _navKeys[index].currentState;
            if (nav != null && nav.canPop()) {
              nav.popUntil((r) => r.isFirst);
            }
            return;
          }

          setState(() => _selectedIndex = index);

          final provider = Provider.of<HousekeepingUserDashboardProvider>(
            context,
            listen: false,
          );
          await provider.getAllHousekeepingUserData();
        },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 1.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                isActive ? activeImage : inactiveImage,
                height: isTablet ? 15.h : 20.h,
                width: isTablet ? 15.h : 20.h,
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? const Color(0xFF75985E)
                      : const Color(0xff484C52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget dashboardCard(
      String title,
      String count,
      Color iconColor,
      bool isTablet,
      ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: isTablet ? 20.r : 28.r,
            width: isTablet ? 20.r : 28.r,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(5.r),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              'assets/images/active_housekeeping.png',
              height: isTablet ? 10.r : 15.r,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 10.sp,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            count,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget activityTile(String title, String time, bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Row(
        children: [
          Container(
            width: isTablet ? 5.r : 8.r,
            height: isTablet ? 5.r : 8.r,
            decoration: const BoxDecoration(
              color: Color(0xffDC8758),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: const Color(0xff5B5B5B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
