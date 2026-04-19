import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/restaurant/new_restaurant_screen/new_restaurant_screen.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_model.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:hms_backoffice/widgets/restaurant_management/restaurant_filter_area.dart';
import 'package:hms_backoffice/widgets/restaurant_management/restaurant_list.dart';
import 'package:hms_backoffice/widgets/restaurant_management/restaurant_management_controller.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/utils/permission_helper.dart';

class RestaurantManagementScreen extends StatefulWidget {
  final RestaurantModel? newRestaurant;

  const RestaurantManagementScreen({super.key, this.newRestaurant});

  @override
  State<RestaurantManagementScreen> createState() =>
      _RestaurantManagementScreenState();
}

class _RestaurantManagementScreenState
    extends State<RestaurantManagementScreen> {
  final RestaurantManagementController _controller =
      RestaurantManagementController();
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _controller.init(widget.newRestaurant, context);
    _controller.addListener(_onControllerChanged);
    _loadPermissions();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final route = ModalRoute.of(context);
      if (route != null && route.settings.arguments == true) {
        _controller.refreshData();
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("restaurant");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizing) {
          final bool isTablet =
              sizing.deviceScreenType == DeviceScreenType.tablet;

          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            resizeToAvoidBottomInset: false,
            appBar: _buildAppBar(isTablet),
            body: _buildBody(isTablet),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isTablet) {
    return PreferredSize(
      preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF75985E), Color(0xFF567A3F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: isTablet
            ? EdgeInsets.only(top: 45.h, left: 12.w, right: 12.w, bottom: 5.h)
            : EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 10.h,
                left: 16.w,
                right: 16.w,
                bottom: 10.h,
              ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () {
                if (_controller.isSearching) {
                  _controller.toggleSearch();
                } else {
                  NavigationHelper.navigateToMasterControl(context);
                }
              },
              child: Image.asset(
                'assets/images/green_back.png',
                width: isTablet ? 20.w : 26.w,
                height: isTablet ? 20.h : 26.h,
                fit: BoxFit.contain,
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: _controller.isSearching
                    ? Container(
                        key: const ValueKey('search'),
                        height: isTablet ? 26.h : 28.h,
                        margin: EdgeInsets.symmetric(horizontal: 10.w),
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: TextField(
                          controller: _controller.searchController,
                          focusNode: _controller.searchFocusNode,
                          autofocus: true,
                          cursorColor: Colors.white,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: "Search Restaurants...",
                            hintStyle: TextStyle(
                              color: Colors.white70,
                              fontSize: isTablet ? 7.sp : 11.sp,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                            suffixIcon:
                                _controller.searchController.text.isNotEmpty
                                ? GestureDetector(
                                    onTap: _controller.toggleSearch,
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 2.h),
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: isTablet ? 15 : 18,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      )
                    : Text(
                        "Restaurant Management",
                        key: const ValueKey('title'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                      ),
              ),
            ),
            GestureDetector(
              onTap: _controller.toggleSearch,
              child: Image.asset(
                'assets/images/search_image.png',
                width: isTablet ? 20.w : 26.w,
                height: isTablet ? 20.h : 26.h,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(bool isTablet) {
    return GestureDetector(
      onTap: () {
        if (_controller.isSearching) {
          _controller.toggleSearch();
          FocusScope.of(context).unfocus();
        }
      },
      behavior: HitTestBehavior.translucent,
      child: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async => _controller.refreshData(),
            child: Column(
              children: [
                _buildFilterArea(isTablet),
                Expanded(
                  child: _controller.isInitialLoading
                      ? _buildShimmer(isTablet)
                      : _controller.displayRestaurants.isEmpty
                      ? _buildEmptyState(isTablet)
                      : _buildRestaurantList(isTablet),
                ),
              ],
            ),
          ),
          if (_canCreate) _buildAddButton(isTablet),
        ],
      ),
    );
  }

  Widget _buildFilterArea(bool isTablet) {
    return RestaurantFilterArea(controller: _controller, isTablet: isTablet);
  }

  Widget _buildShimmer(bool isTablet) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: isTablet ? 12.h : 10.h),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: isTablet ? 480.w : 382.w,
              height: isTablet ? 100.h : 90.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(top: 60.h, bottom: 180.h),
      child: Align(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/empty_restaurant.png',
              width: isTablet ? 200.w : 217.w,
              height: isTablet ? 200.h : 217.h,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 5.h),
            SizedBox(
              width: 320.w,
              child: Column(
                children: [
                  Text(
                    "No Restaurants Found",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'You haven\'t added any restaurants yet. Tap below to create your first one!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 9.sp,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                      height: 1.4,
                      color: const Color(0xff606A77),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantList(bool isTablet) {
    return RestaurantList(
      controller: _controller,
      isTablet: isTablet,
      canEditAndDelete: _canCreate,
    );
  }

  Widget _buildAddButton(bool isTablet) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: 20.h),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(5.r),
                onTap: () {
                  pushFast(context, NewRestaurantScreen(), ms: 100);
                },
                child: Ink(
                  width: isTablet ? 110.w : 170.w,
                  height: isTablet ? 28.h : 40.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(5.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF75985E).withOpacity(0.35),
                        blurRadius: 30,
                        offset: const Offset(0, 4),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: isTablet ? 7.r : 8.r,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.add,
                          size: isTablet ? 10.sp : 12.sp,
                          color: const Color(0xFF75985E),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        "Add Restaurant",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
