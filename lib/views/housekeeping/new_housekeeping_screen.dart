import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import '../../core/utils/helpers.dart';
import '../../models/housekeeping/housekeeping_model.dart';
import '../../providers/booking/getall_booking_provider.dart';
import '../../providers/booking/new_getall_booking_provider.dart';
import '../../widgets/custom/custom_navbar.dart';
import '../../widgets/housekeeping/maintenance_card.dart';
import '../../providers/housekeeping/housekeeping_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../menu/menu_screen.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../restaurent/restaurent_order_screen.dart';

class NewHousekeepingScreen extends StatefulWidget {
  final bool fromAdminDashboard;
  final bool showBackButton;

  const NewHousekeepingScreen({
    super.key,
    this.fromAdminDashboard = false,
    this.showBackButton = false,
  });

  @override
  State<NewHousekeepingScreen> createState() => _NewHousekeepingScreenState();
}

class _NewHousekeepingScreenState extends State<NewHousekeepingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  bool _isSearching = false;
  DateTime? _lastBackPressed;
  String _role = '';

  @override
  void initState() {
    super.initState();
    _loadRole();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HousekeepingProvider>(context, listen: false,).fetchHousekeepingDetails();
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchQuery = '';
        Provider.of<HousekeepingProvider>(context, listen: false).clearSearch();
      }
    });
  }

  Future<void> _loadRole() async {
    final storage = FlutterSecureStorage();
    final savedRole = await storage.read(key: 'role') ?? '';

    setState(() {
      _role = savedRole.trim().toLowerCase().replaceAll(' ', '');
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        if (widget.showBackButton) {
          Navigator.pop(context);
          return;
        }

        Navigator.popUntil(context, (route) => route.isFirst);

        Future.microtask(() {
          pushFast(context, DashboardScreen(), ms: 100);
        });
      },
      child: Scaffold(
      resizeToAvoidBottomInset: false,
        backgroundColor: Color(0xFFE2E9E2),
        bottomNavigationBar: widget.showBackButton
            ? null
            : widget.fromAdminDashboard
            ? null
            : (_role == 'superadmin' || _role == 'supervisor'
            ? CustomBottomNavbar(
          currentIndex: 3,
          onItemSelected: (int index) {
            switch (index) {
              case 0:
                if (ModalRoute.of(context)?.settings.name != '/dashboard') {
                  pushAndRemoveUntilFast(
                    context,
                    DashboardScreen(),
                        (route) => false,
                    ms: 100,
                  );
                }
                break;
              case 1:
                if (ModalRoute.of(context)?.settings.name != '/reservations') {
                  pushAndRemoveUntilFast(context, LatestReservationListScreen(isFromNavbar: true,), (route) => false, ms: 100,);
                }
                break;
              case 2:
                if (ModalRoute.of(context)?.settings.name != '/restaurant') {
                  pushAndRemoveUntilFast(context, RestaurantOrdersScreen(isFromNavbar: true,), (route) => false, ms: 100,);
                }
                break;
              case 3:
                if (ModalRoute.of(context)?.settings.name != '/housekeeping') {
                  pushAndRemoveUntilFast(
                    context,
                    NewHousekeepingScreen(),
                        (route) => false,
                    ms: 100,
                  );
                }
                break;
              default:
                break;
            }
          },
        )
            : null),

        appBar: PreferredSize(
          preferredSize: Size.fromHeight(75.h),
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/housekeeping.png'),
                fit: BoxFit.cover,
              ),
            ),
            padding: EdgeInsets.only(top: 30.h, left: 1.w, right: 12.w),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.showBackButton)
                  Positioned(
                    top: (90.h / 2) - (33.h / 2) - 4.h,
                    left: 20.w,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Image.asset(
                        'assets/images/white_back_button.png',
                        width: isTablet ? 20.w : 28.w,
                        height: isTablet ? 20.h : 28.h,
                      ),
                    ),
                  )
                else
                  Positioned(
                    top: (80.h / 2) - (33.h / 2) - 4.h,
                    left: 20.w,
                    child: Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          icon: Image.asset(
                            "assets/images/menu.png",
                            width: isTablet ? 20.w : 34.w,
                            height: isTablet ? 20.w : 34.w,

                            fit: BoxFit.contain,
                          ),
                          onPressed: () {
                            pushFast(context, MenuScreen(), ms: 100, useRootNavigator: true,);
                          },
                        ),
                      ],
                    ),
                  ),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'House Keeping',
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
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: isTablet ? 10.w : 12.w, vertical: isTablet ? 6.h : 8.h),
              height: isTablet ? 48.h : 55.h,
              color: Colors.white,
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 300),
                child: _isSearching
                    ? TextField(
                  key: ValueKey('search_field'),
                  autofocus: true,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    Provider.of<HousekeepingProvider>(
                      context,
                      listen: false,
                    ).searchData(value);
                  },
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: isTablet ? 5.h : 7.h),
                    hintText: 'Search...',
                    hintStyle: TextStyle(
                      color: Color(0xff63687D),
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                    prefixIcon: Icon(Icons.search, size: isTablet ? 12.sp : 18.sp),
                    suffixIcon: _searchQuery.isEmpty
                        ? IconButton(
                      icon: Icon(
                        Icons.close,
                        size: isTablet ? 12.sp : 18.sp,
                      ),
                      onPressed: _toggleSearch,
                    )
                        : IconButton(
                      icon: Icon(
                        Icons.clear,
                        size: isTablet ? 12.sp : 18.sp,
                      ),
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                        });
                        Provider.of<HousekeepingProvider>(
                          context,
                          listen: false,
                        ).clearSearch();
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(color: Color(0xFFEAECF0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(color: Color(0xFFEAECF0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(color: Color(0xFFE37515)),
                    ),
                  ),
                )
                    : Row(
                  key: ValueKey('header_title'),
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(child: _buildHeaderTitle()),
                    InkWell(
                      onTap: _toggleSearch,
                      child: Image.asset(
                        "assets/images/search_icons.png",
                        width: isTablet ? 30.w : 38.w,
                        height: isTablet ? 22.h : 28.h,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: Colors.white,
              padding: EdgeInsets.only(left: 10.w),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: EdgeInsets.zero,
                labelPadding: EdgeInsets.symmetric(horizontal: 8.w),
                indicator: BoxDecoration(
                  color: Color(0xFF75985E),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                  ),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.white,
                unselectedLabelColor: Color(0xff737373),
                overlayColor: MaterialStatePropertyAll(Colors.transparent),
                dividerColor: Colors.transparent,
                tabs: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Text(
                      "Maintenance",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Text(
                      "Dirty",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Text(
                      "Scheduled Cleaning",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            Expanded(
              child: Consumer<HousekeepingProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return Center(child: CircularProgressIndicator());
                  }

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildTabContent(
                        data: provider.getFilteredDataForTab(0),
                        allData: provider.getAllDataForTab(0),
                        tabName: "Maintenance",
                        showIssueBox: true,
                      ),

                      _buildTabContent(
                        data: provider.getFilteredDataForTab(1),
                        allData: provider.getAllDataForTab(1),
                        tabName: "Dirty",
                        showIssueBox: false,
                      ),

                      _buildTabContent(
                        data: provider.getFilteredDataForTab(2),
                        allData: provider.getAllDataForTab(2),
                        tabName: "Scheduled Cleaning",
                        showIssueBox: true,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent({
    required List<HousekeepingData> data,
    required List<HousekeepingData> allData,
    required String tabName,
    required bool showIssueBox,
  }) {
    final bool hasSearch = _searchQuery.isNotEmpty;
    final List<HousekeepingData> result = hasSearch ? data : allData;

    if (result.isEmpty) {
      return Center(child: Text("No $tabName Rooms Found"));
    }

    return ListView.separated(
      itemCount: result.length,
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      separatorBuilder: (_, __) => SizedBox(height: 2.h),
      itemBuilder: (context, index) {
        final item = result[index];

        return MaintenanceCard(
          title: "Room ${item.roomTypeName}",
          roomLabel: "Room ${item.roomNumber}",
          issueSummary: item.specialInstructions,
          reporterName: item.reportedBy,
          reportedAt: item.formattedDate,
          roomColor: item.statusColor,
          roomIcon: item.statusIcon,
          showIssueBox: showIssueBox,

          workDoneById: item.workDoneById,
          workDoneBy: item.workDoneBy.toString(),
          onRefresh: () {
            Provider.of<HousekeepingProvider>(
              context,
              listen: false,
            ).fetchHousekeepingDetails();
          },
          cleaningStatus: item.cleaningStatus,
          houseKeepingAndMaintanceId: item.houseKeepingAndMaintanceId
              .toString(),
        );
      },
    );
  }

  Widget _buildHeaderTitle() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assign Tasks to Staff',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: isTablet ? 8.sp : 13.sp,
          ),
        ),
        Text(
          'Assign staff for room issues.',
          style: TextStyle(
            color: Color(0xFF737373),
            fontSize: isTablet ? 8.sp : 11.sp,
          ),
        ),
      ],
    );
  }
}
