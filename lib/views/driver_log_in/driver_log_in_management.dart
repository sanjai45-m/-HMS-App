import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/models/driver_login/get_all_response_model.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:hms_backoffice/views/driver_log_in/driver_login_all_details.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../providers/driver_login/get_all_driver_login.dart';
import '../login/login_screen.dart';
import 'driver_login_vehicle_pickup.dart';
import 'driver_login_vehicle_pickup_details.dart';
import 'driver_login_vehicle_return.dart';

class DriverLoginScreen extends StatefulWidget {
  const DriverLoginScreen({super.key});

  @override
  State<DriverLoginScreen> createState() => _DriverLoginScreenState();
}

class _DriverLoginScreenState extends State<DriverLoginScreen> {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  String username = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<GetAllDriverLogin>(context, listen: false);

      provider.resetState();
      provider.fetchdriverlog(context: context).then((success) {
        print('Fetch completed: $success');
        print('Data count: ${provider.driverlogdata.length}');
      });
    });
  }

  Future<void> _loadUserData() async {
    final userName = await secureStorage.read(key: 'userName') ?? "";
    setState(() {
      username = userName;
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'parked':
        return const Color(0xFF4C8543);
      case 'returned':
        return const Color(0xFF3B5BDB);
      case 'pickedup':
        return const Color(0xFFE65100);
      default:
        return Colors.grey;
    }
  }

  Color _getStatusBg(String status) {
    switch (status.toLowerCase()) {
      case 'parked':
        return const Color(0xFFF0F5F1);
      case 'returned':
        return const Color(0xFFEFF4FF);
      case 'pickedup':
        return const Color(0xFFFFF3E0);
      default:
        return Colors.grey.shade100;
    }
  }
  String _formatStatusDisplay(String status) {
    switch (status.toLowerCase()) {
      case 'pickedup':
        return 'Picked Up';
      case 'parked':
        return 'Parked';
      case 'returned':
        return 'Returned';
      default:
        if (status.isNotEmpty) {
          return status[0].toUpperCase() + status.substring(1).toLowerCase();
        }
        return status;
    }
  }
  DateTime? _lastBackPressed;

  Future<bool> _handleRootBack() async {
    final now = DateTime.now();

    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ToastService.show(
        context: context,
        message: "Press again to exit the app",
        imagePath: "assets/images/warning.png",
      );

      return false;
    }
    try {
      await SystemNavigator.pop();
    } catch (_) {}
    return true;
  }
  void _showLogoutConfirmation(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final FlutterSecureStorage secureStorage = FlutterSecureStorage();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          title: Text(
            "Confirm Logout",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            "Are you sure you want to log out?",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff75985E),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context);
                await secureStorage.deleteAll();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                        (route) => false,
                  );
                }
              },
              child: Text(
                "Logout",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 14.sp,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final driverProvider = Provider.of<GetAllDriverLogin>(context);
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await _handleRootBack();
        }
      },

      child: Scaffold(
        backgroundColor: const Color(0xFF75985E),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: isTablet ? 14.w : 15.w,
                      backgroundColor: Colors.grey[300],

                      child: Icon(Icons.person, color: Colors.grey, size: isTablet ? 14.sp : 24.sp),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${username}",
                            style: TextStyle(
                              fontSize: isTablet ? 10.sp : 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                        ],
                      ),
                    ),
                    Center(
                      child: InkWell(
                        onTap: () {
                          _showLogoutConfirmation(context);
                        },
                        borderRadius: BorderRadius.circular(
                          8.r,
                        ),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              "assets/images/logout.png",
                              height: isTablet ? 15.w : 22.h,
                              width: isTablet ? 15.w : 22.w,
                              color: Colors.white,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              "Logout",
                              style: TextStyle(
                                fontSize: isTablet
                                    ? 8.sp
                                    : 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stack(
                    //   alignment: Alignment.topRight,
                    //   children: [
                    //     Image.asset(
                    //       'assets/images/app_notification.png',
                    //       width: isTablet ? 20.w : 28.w,
                    //       height: isTablet ? 20.w : 28.w,
                    //       errorBuilder: (context, error, stackTrace) => Icon(
                    //         Icons.notifications_none,
                    //         color: Colors.white,
                    //         size: isTablet ? 20.w : 28.w,
                    //       ),
                    //     ),
                    //     Positioned(
                    //       top: 2.h,
                    //       right: 2.w,
                    //       child: Container(
                    //         width: 8.w,
                    //         height: 8.w,
                    //         decoration: const BoxDecoration(
                    //           color: Colors.red,
                    //           shape: BoxShape.circle,
                    //         ),
                    //       ),
                    //     )
                    //   ],
                    // ),
                  ],
                ),
              ),

              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F9F9),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30.r),
                      topRight: Radius.circular(30.r),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30.r),
                      topRight: Radius.circular(30.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Fixed Summary Section
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Total Summary",
                                style: TextStyle(
                                  fontSize: isTablet ? 10.sp : 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildSummaryCard(
                                      "Parked",
                                      "${driverProvider.totalParked}",
                                      const Color(0xFF4C8543),
                                      const Color(0xFFF0F5F1),
                                      isTablet,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: _buildSummaryCard(
                                      "Returned",
                                      "${driverProvider.totalReturned}",
                                      const Color(0xFF3B5BDB),
                                      const Color(0xFFEFF4FF),
                                      isTablet,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 24.h),
                              Text(
                                "Recent Activity",
                                style: TextStyle(
                                  fontSize: isTablet ? 10.sp : 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 12.h),
                            ],
                          ),
                        ),

                        // Scrollable Activity List
                        Expanded(
                          child: driverProvider.isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : RefreshIndicator(
                                  onRefresh: () => driverProvider
                                      .fetchdriverlog(context: context),
                                  child: ListView.builder(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                    ),
                                    itemCount:
                                        driverProvider.driverlogdata.length,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                          final log = driverProvider
                                              .driverlogdata[index];
                                          return _buildActivityItem(
                                            vehicleNumber: log.vehicleNumber,
                                            date: DateFormat(
                                              'MMM dd, yyyy - HH:mm',
                                            ).format(log.driverLogDate),
                                            status: log.driverLogStatus.toLowerCase(),
                                            statusColor: _getStatusColor(
                                              log.driverLogStatus,
                                            ),
                                            statusBg: _getStatusBg(
                                              log.driverLogStatus,
                                            ),
                                            isTablet: isTablet,
                                            log: driverProvider
                                                .driverlogdata[index],
                                          );
                                        },
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomBar(context, isTablet),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const VehiclePickupScreen(),
                ),
              );
            },
            child: Container(
              height: isTablet ? 30.h : 38.h,
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/vehicle_key.png',
                    width: isTablet ? 14.w : 18.w,
                    height: isTablet ? 14.h : 18.h,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.vpn_key,
                      color: Colors.white,
                      size: isTablet ? 12.sp : 18.sp,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Vehicle Pickup",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String count,
    Color textColor,
    Color bgColor,
    bool isTablet,
  ) {
    return GestureDetector(
      // onTap: () {
      //   if (title == "Parked") {
      //     // Navigate to Vehicle Return page
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => const VehicleReturnScreen(),
      //       ),
      //     );
      //   } else if (title == "Returned") {
      //     // Navigate to Pickup Details page
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => const VehiclePickupDetailsScreen(log: DriverLog,),
      //       ),
      //     );
      //   }
      // },
      child: Container(
        height: 61.h,
        width: 183.w,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: textColor.withOpacity(0.8),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              count,
              style: TextStyle(
                fontSize: isTablet ? 12.sp : 16.sp,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required String vehicleNumber,
    required String date,
    required String status,
    required Color statusColor,
    required Color statusBg,
    required bool isTablet,
    required DriverLog log,
  }) {
    return GestureDetector(
      onTap: () {
        if (status == "pickedup") {
          // Changed from "Picked Up"
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VehiclePickupDetailsScreen(log: log),
            ),
          );
        } else if (status.toLowerCase() == "parked") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VehicleReturnScreen(
                vehicleNumber: vehicleNumber,
                parkedTime: "14:30 Today",
                roomNumber: "302",
                returnedTime: "18:45 Oct 24",
                log: log,
              ),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DriverLoginAllDetails(
                vehicleNumber: vehicleNumber,
                parkedTime: "14:30 Today",
                roomNumber: "302",
                returnedTime: "18:45 Oct 24",
                log: log,
              ),
            ),
          );
        }
      },
      child: Container(
        height: isTablet ? 62.h : 58.h,
        width: 371.w,
        margin: EdgeInsets.only(bottom: 4.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/images/vehicle_card.png',
              width: isTablet ? 24.w : 36.w,
              height: isTablet ? 24.h : 36.h,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.directions_car,
                color: const Color(0xFF4C8543),
                size: isTablet ? 24.sp : 36.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicleNumber,
                    style: TextStyle(
                      fontSize: isTablet ? 9.sp : 14.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    date,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                _formatStatusDisplay(status),
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
