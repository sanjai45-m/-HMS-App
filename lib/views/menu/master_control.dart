import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../employeemanagement/employee_management_screen.dart';
import '../reservation_management/all_list_screen.dart';
import '../rolemanagement/role_management_screen.dart';
import '../stay_view/stay_view_ui.dart';
import '../usermanagement/user_management.dart';

class MasterControlScreen extends StatelessWidget {
  const MasterControlScreen({super.key});

  void _navigateToPage(BuildContext context, String name) {
    final normalized = name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

    switch (normalized) {
      case "rolemanagement":
        pushFast(context, RoleManagementScreen(), ms: 100);
        break;
      case "usermanagement":
        pushFast(context, UserManagementScreen(), ms: 100);
        break;
      case "employees":
        pushFast(context, EmployeeManagementScreen(), ms: 100);
        break;
      case "stayview":
        pushFast(context, StayViewScreen(), ms: 100);
        break;
      case "directwalkin":
        pushFast(context, AllListScreen(), ms: 100);
        break;
      default:
        ToastService.showError(context, "No page implemented for $name");
    }
  }

  Widget _buildMasterItem(
    BuildContext context,
    String title, {
    String? assetIcon,
    bool isMaster = false,
    bool isTablet = false,
  }) {
    final iconBgColor = const Color(0xFFF1FFF2);

    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: InkWell(
        onTap: () => _navigateToPage(context, title),
        borderRadius: BorderRadius.circular(5.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Row(
            children: [
              Container(
                height: 30.h,
                width: 30.w,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(6.w),
                  child: assetIcon != null
                      ? Image.asset(
                          assetIcon,
                          fit: BoxFit.contain,
                          height: 16.h,
                        )
                      : Icon(Icons.settings, size: 18.sp),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 10.sp : 11.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF423B3B),
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF423B3B)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // groups and their items
    final Map<String, List<Map<String, String?>>> masterGroups = {
      "User & Access": [
        {"label": "Users", "icon": "assets/images/menuuser.png"},
        {"label": "Role", "icon": "assets/images/menurole.png"},
      ],
      "Organizational Setup": [
        {"label": "Organization", "icon": "assets/images/menuorg.png"},
        {"label": "Branch", "icon": "assets/images/menubranch.png"},
        {"label": "Employee Type", "icon": "assets/images/menuemptyp.png"},
        {"label": "Departments", "icon": "assets/images/menudep.png"},
      ],
      "Property & Service Configuration": [
        {"label": "Amenities", "icon": "assets/images/menuame.png"},
        {"label": "Room Type", "icon": "assets/images/menuroomtype.png"},
        {"label": "Rooms", "icon": "assets/images/menuroom.png"},
        {
          "label": "Service Categories",
          "icon": "assets/images/menuservicecat.png",
        },
        {"label": "Services", "icon": "assets/images/menuservice.png"},
        {"label": "Add-Ons", "icon": "assets/images/menuadd.png"},
        {
          "label": "Package Category",
          "icon": "assets/images/menupackagecat.png",
        },
        {"label": "Packages", "icon": "assets/images/menupackage.png"},
        {"label": "Taxes", "icon": "assets/images/menutaxes.png"},
        {
          "label": "Expense Category",
          "icon": "assets/images/menuexpenseca.png",
        },
        {"label": "Laundry Product", "icon": "assets/images/menulaund.png"},
      ],
      "RESTAURANT": [
        {"label": "Restaurant", "icon": "assets/images/menurest.png"},
        {"label": "Food Category", "icon": "assets/images/menufood.png"},
        {"label": "Food & Beverages", "icon": "assets/images/menufoo.png"}, //
      ],
      "WEBSITE SETTINGS": [
        {"label": "Blogs", "icon": "assets/images/menublogs.png"},
        {"label": "Web Config", "icon": "assets/images/menuweb.png"},
      ],
    };

    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF75985E), Color(0xFF567A3F)],
            ),
          ),
        ),
        backgroundColor:
            Colors.transparent,
        title: Text(
          "Master Control",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: isTablet ? 11.sp : 14.sp,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(10.w),
        itemCount: masterGroups.length,
        itemBuilder: (context, index) {
          final groupName = masterGroups.keys.elementAt(index);
          final subItems = masterGroups[groupName]!;

          return Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5.r),
              ),
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(
                    groupName,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp :11.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF423B3B),
                    ),
                  ),
                  childrenPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 6.h,
                      ),
                      child: Column(
                        children: subItems.map((item) {
                          final title = item["label"] ?? "";
                          final iconPath = item["icon"];
                          final isMasterItem = title.toLowerCase().contains(
                            "role",
                          );
                          return _buildMasterItem(
                            context,
                            title,
                            assetIcon: iconPath,
                            isMaster: isMasterItem,
                            isTablet: isTablet,
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
