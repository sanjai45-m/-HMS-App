import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/amenities/amenities_management.dart';
import 'package:hms_backoffice/views/expense_category/expense_category_screen.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:hms_backoffice/views/organization/organisation_management_screen.dart';
import 'package:hms_backoffice/views/package_category/package_category.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_management_screen/restaurant_management_screen.dart';
import 'package:hms_backoffice/views/room_type/room_type_ui.dart';
import 'package:hms_backoffice/views/service/service_management_screen.dart';
import 'package:hms_backoffice/views/taxes/tax_management_screen.dart';
import 'package:hms_backoffice/views/web_config/web_config_page.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../providers/web_config/get_web_config_provider.dart';
import '../account/account_list_screen.dart';
import '../add_on/add_on_management_screen.dart';
import '../agent/agent_main_screen.dart';
import '../branch/branch_management.dart';
import '../daily_issues_log/daily_issues_log_management.dart';
import '../department/department_management.dart';
import '../employee_type/employee_type_management.dart';
import '../employeemanagement/employee_management_screen.dart';
import '../food_beverage/food_beverage_management.dart';
import '../food_catageory/food_category_management_screen.dart';
import '../laundry/laundry_main_screen.dart';
import '../laundry_request/laundry_requests_screen.dart';
import '../ota_payment_track/ota_payment_track_list_screen.dart';
import '../package/package_management_screen.dart';
import '../rolemanagement/role_management_screen.dart';
import '../room/room_management_screen.dart';
import '../service_category/service_category_main_screen.dart';
import '../usermanagement/user_management.dart';
import '../vendor/lib/screen/vendor/vendorscreen.dart';

class AllControlsMasterPage extends StatefulWidget {
  final List<Map<String, dynamic>> masterItems;
  AllControlsMasterPage({super.key, required this.masterItems});
  static const Map<String, List<String>> _masterGroupMapping = {
    "User & Access": ["usermanagement", "rolemanagement", "employees"],
    "Organization Setup": [
      "organization",
      "branch",
      "employeetype",
      "department",
    ],
    "Location Data": ["location", "city", "state"],
    "Property & Service Configuration": [
      "amenities",
      "roomtype",
      "rooms",
      "dailyissueslog",

      "servicecategory",
      "services",
      "addons",
      "packagecategory",
      "packages",
      "taxes",
      "expensescategory",
      "laundryproduct",
      "restaurant",
      "foodcategory",
      "foodandbeverages",
      "blogs",
      "webconfig",
      "stayview",
      "roomrate",
       "laundryrequest",
      "vendor",
      "agent"
    ],
  };

  static const Map<String, String> _masterIconMapping = {
    "usermanagement": "assets/images/menuuser.png",
    "rolemanagement": "assets/images/menurole.png",
    "employees": "assets/images/menumasters.png",

    "organization": "assets/images/menuorg.png",
    "branch": "assets/images/menubranch.png",
    "employeetype": "assets/images/menuemptyp.png",
    "department": "assets/images/menudep.png",
    "dailyissueslog":"assets/images/menuservicecat.png",

    "amenities": "assets/images/menuame.png",
    "roomtype": "assets/images/menuroomtype.png",
    "rooms": "assets/images/menuroom.png",
    "servicecategory": "assets/images/menuservicecat.png",
    "services": "assets/images/menuservice.png",
    "addons": "assets/images/menuadd.png",
    "packagecategory": "assets/images/menupackagecat.png",
    "packages": "assets/images/menupackage.png",
    "taxes": "assets/images/menutaxes.png",
    "expensescategory": "assets/images/menuexpenseca.png",
    "laundryproduct": "assets/images/laundryproducts.png",
    "restaurant": "assets/images/menurest.png",
    "foodcategory": "assets/images/menufood.png",
    "foodandbeverages": "assets/images/menufoo.png",
    "blogs": "assets/images/menublogs.png",
    "webconfig": "assets/images/menuweb.png",
    "stayview": "assets/images/menumasters.png",
    "roomrate": "assets/images/menumasters.png",
    "agent": "assets/images/agents.png",
    "vendor": "assets/images/vendorss.png",
    "laundryrequest": "assets/images/laundryrequest.png",
  };

  @override
  State<AllControlsMasterPage> createState() => _AllControlsMasterPageState();
}

class _AllControlsMasterPageState extends State<AllControlsMasterPage> {
  GetWebConfigProvider? _configProvider;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _configProvider = context.read<GetWebConfigProvider>();
      _configProvider?.fetchWebConfig();
    });
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  void _navigate(BuildContext context, String name) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final normalized = name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
    final provider = context.read<GetWebConfigProvider>();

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
      case "branch":
        pushFast(context, BranchManagementScreen(), ms: 100);
        break;
      case "amenities":
        pushFast(context, AmenitiesManagement(), ms: 100);
        break;
      case "packagecategory":
        pushFast(context, PackageCategoryManagement(), ms: 100);
        break;
      case "roomtype":
        pushFast(context, RoomTypeManagement(), ms: 100);
        break;
      case "taxes":
        pushFast(context, TaxManagementScreen(), ms: 100);
        break;
      case "services":
        pushFast(context, ServiceManagementScreen(), ms: 100);
        break;
      case "expensescategory":
        pushFast(context, ExpenseCategoryScreen(), ms: 100);
        break;
      case "employeetype":
        pushFast(context, EmployeeTypeManagement(), ms: 100);
        break;
      case "department":
        pushFast(context, DepartmentManagementScreen(), ms: 100);
        break;
      case "foodbeverages":
        pushFast(context, FoodBeverageManagementScreen(), ms: 100);
        break;
      case "servicecategory":
        pushFast(context, ServiceCategoryMainScreen(), ms: 100);
        break;
      case "foodcategory":
        pushFast(context, FoodCategoryManagementScreen(), ms: 100);
        break;
      case "packages":
        pushFast(context, PackageManagementScreen(), ms: 100);
        break;
      case "rooms":
        pushFast(context, RoomManagementScreen(), ms: 100);
        break;
      case "restaurant":
        pushFast(context, RestaurantManagementScreen(), ms: 100);
        break;
      case "organization":
        pushFast(context, OrganisationManagementScreen(), ms: 100);
        break;
      case "webconfig":
        pushFast(context, WebConfigScreen(webconfig: provider), ms: 100);
        break;
      // case "laundryrequest":
      //   pushFast(context, LaundryRequestsScreen(), ms: 100);
      //   break;

      case "vendor":
        pushFast(context, VendorScreen(), ms: 100);
        break;

      case "agent":
        pushFast(context, AgentMainScreen(), ms: 100);
        break;
      case "laundryproduct":
        pushFast(context, LaundryMainScreen(), ms: 100);
        break;
      case "laundryrequest":
        pushFast(context, LaundryRequestsScreen(), ms: 100);
        break;
      case "addons":
        pushFast(context, AddOnManagementScreen(), ms: 100);
        break;
      case "dailyissueslog":
        pushFast(context, DailyIssuesLogManagement(), ms: 100);
        break;
      default:
        ToastService.showError(context, "No page implemented for $name");
    }
  }

  Map<String, List<Map<String, String>>> _buildGroupedSections() {
    var normalized = widget.masterItems.map((m) {
      final rawName = (m['menuName'] ?? m['originalName'] ?? m['name'] ?? '')
          .toString();
      final norm = rawName
          .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
          .toLowerCase();
      return {
        "menuName": rawName,
        "normalized": norm,
        "icon": AllControlsMasterPage._masterIconMapping[norm] ?? "assets/images/menumasters.png",
      };
    }).toList();
    if (_searchQuery.isNotEmpty) {
      normalized = normalized.where((item) {
        return item['menuName']!.toLowerCase().contains(_searchQuery);
      }).toList();
    }
    final Map<String, List<Map<String, String>>> grouped = {};

    for (var group in AllControlsMasterPage._masterGroupMapping.keys) {
      grouped[group] = [];
    }
    grouped["OTHER"] = [];

    for (var item in normalized) {
      final norm = item['normalized']!;
      bool placed = false;
      for (var entry in AllControlsMasterPage._masterGroupMapping.entries) {
        if (entry.value.contains(norm)) {
          grouped[entry.key]!.add({
            "menuName": item['menuName']!,
            "icon": item['icon']!,
          });
          placed = true;
          break;
        }
      }
      if (!placed) {
        // fallback
        grouped["OTHER"]!.add({
          "menuName": item['menuName']!,
          "icon": item['icon']!,
        });
      }
    }
    for (var key in grouped.keys) {
      grouped[key]!.sort((a, b) =>
          a['menuName']!.toLowerCase().compareTo(b['menuName']!.toLowerCase()));
    }
    grouped.removeWhere((k, v) => v.isEmpty);

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final groupedSections = _buildGroupedSections();

    return
      PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop) {
            await  Navigator.push(context, MaterialPageRoute(builder: (context)=>MenuScreen())) ;
          }
        },
        child: Scaffold(
        backgroundColor: const Color(0xffF9F9F9),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(120.h),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: EdgeInsets.only(top: 48.h, left: 12.w, right: 12.w),
            child: Row(
              children: [
                Container(
                  height: isTablet ? 22.h : 30.h,
                  width: isTablet ? 22.w : 29.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.only(left: 6.w),
                    icon: Icon(
                      Icons.arrow_back_ios,
                      size: isTablet ? 12.sp : 14.sp,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context)=>MenuScreen())),
                  ),
                ),
                Expanded(
                  child: Text(
                    "Master Control",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Image.asset(
                    'assets/images/helper.png',
                    width: 33.w,
                    color: Colors.transparent,
                    height: 33.h,
                  ),
                ),
              ],
            ),
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE4F2FD), Color(0xFFF1F0D1), Color(0xFFD7F8D7)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 2.h),
                child: Container(
                  height: 30.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                    decoration: InputDecoration(
                      hintText: "Search master...",
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: isTablet ? 8.sp : 12.sp,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.grey,
                        size: isTablet ? 12.sp : 20.sp,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: isTablet ? 8.h : 10.h,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.grey,
                          size: isTablet ? 8.sp : 18.sp,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          // FocusScope.of(context).unfocus(); // Optional: close keyboard
                        },
                      )
                          : null,
                    ),
                  ),
                ),
              ),
              
              Expanded(
                child: GestureDetector(
                  onTap: (){
                    FocusScope.of(context).unfocus();
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
                    child: ListView(
                      children: groupedSections.entries.map((section) {
                        final sectionName = section.key;
                        final items = section.value;

                        return Padding(
                          padding: EdgeInsets.only(bottom: 20.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(bottom: 6.h, left: 2.w),
                                child: Text(
                                  sectionName.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xff545454),
                                  ),
                                ),
                              ),

                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(color: const Color(0xFFF4F4F6)),
                                ),
                                child: Column(
                                  children: List.generate(items.length, (index) {
                                    final item = items[index];
                                    final isFirst = index == 0;
                                    final isLast = index == items.length - 1;

                                    return InkWell(
                                      onTap: () => _navigate(context, item['menuName']!),
                                      borderRadius: BorderRadius.only(
                                        topLeft: isFirst
                                            ? Radius.circular(10.r)
                                            : Radius.zero,
                                        topRight: isFirst
                                            ? Radius.circular(10.r)
                                            : Radius.zero,
                                        bottomLeft: isLast
                                            ? Radius.circular(10.r)
                                            : Radius.zero,
                                        bottomRight: isLast
                                            ? Radius.circular(10.r)
                                            : Radius.zero,
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14.w,
                                          vertical: 8.h,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  height: isTablet ? 26.w : 34.w,
                                                  width: isTablet ? 26.w : 34.w,
                                                  decoration: const BoxDecoration(
                                                    color: Color(0xffF9F9F9),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Center(
                                                    child: Image.asset(
                                                      item['icon'] ??
                                                          "assets/images/person.png",
                                                      height: isTablet ? 14.h : 20.h,
                                                      width: isTablet ? 14.w : 20.w,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 14.w),
                                                Text(
                                                  item['menuName']!,
                                                  style: TextStyle(
                                                    fontSize: isTablet ? 7.sp : 14.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(0xff423B3B),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: const Color(0xff757575),
                                              size: isTablet ? 8.sp : 12.sp,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
            ),
      );
  }
}
