import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/reservation_management/reservation_list_screen.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import 'check_in_list_screen.dart';
import 'check_out_list_screen.dart';
import 'latest_reservation/latest_reservation_list_screen.dart';
import 'latest_reservation/new_checkin_list_screen.dart';
import 'latest_reservation/new_checkout_list_screen.dart';

class AllListScreen extends StatefulWidget {
  const AllListScreen({super.key});

  @override
  State<AllListScreen> createState() => _AllListScreenState();
}

class _AllListScreenState extends State<AllListScreen> {
  final List<MenuItemData> _items = [];

  @override
  void initState() {
    super.initState();
    _initMenuItems();
  }

  void _initMenuItems() {
    _items.addAll([
      MenuItemData(
        "Reservation List",
        "assets/images/person.png",
        onTap: () => pushFast(context, const LatestReservationListScreen(), ms: 100),
      ),
      MenuItemData(
        "Check-In List",
        "assets/images/person.png",
        onTap: () => pushFast(context, const CheckedInReservationListScreen(), ms: 100),
      ),
      MenuItemData(
        "Check-Out List",
        "assets/images/person.png",
        onTap: () => pushFast(context, const NewCheckoutListScreen(), ms: 100),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizing) {
        final isTablet = sizing.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(kToolbarHeight),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Image.asset(
                    'assets/images/back_button.png',
                    width: 30.w,
                    height: 30.h,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                centerTitle: true,
                title: Text(
                  'Reserved Bookings',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          body: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: isTablet ? 650.h : 600.h,
              decoration: const BoxDecoration(
                color: Color(0xffFAFAFA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.0)),
              ),
              child: ListView.separated(
                padding: EdgeInsets.only(top: 12.h),
                itemCount: _items.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  thickness: 0.5,
                  color: Colors.grey.shade300,
                ),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 1.h,
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Image.asset(
                        item.iconPath,
                        height: isTablet ? 20.h : 20.h,
                        width: isTablet ? 20.w : 20.w,
                      ),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: isTablet ? 10.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xff1E2022),
                        ),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: isTablet ? 10.w : 14.sp,
                        color: const Color(0xff64748B),
                      ),
                      onTap: item.onTap,
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ListItem {
  final String iconPath;
  final String title;
  final VoidCallback onTap;

  _ListItem({required this.iconPath, required this.title, required this.onTap});
}

class MenuItemData {
  final String title;
  final String iconPath;
  final VoidCallback? onTap;

  MenuItemData(this.title, this.iconPath, {this.onTap});
}
