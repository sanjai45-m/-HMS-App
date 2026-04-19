import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/reports/revenue_and_expense_report.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../providers/reports/cashbook_transaction_report.dart';
import '../account/account_list_screen.dart';
import '../account_payment_tracker/account_payment_tracker_screen.dart';
import '../branch/branch_management.dart';
import '../cashbook/cashbook_list_screen.dart';
import '../daily_issues_log/daily_issues_log_management.dart';
import '../dashboard/admin_dashboard/admin_dashboard_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../dashboard/frontoffice_dashboard_screen.dart';
import '../dashboard/role_dashboard/housekeeping_dashboard.dart';
import '../dashboard/role_dashboard/restaurant_dashboard_screen.dart';
import '../daybook/daybook_list_screen.dart';
import '../driver_log_in/driver_log_in_management.dart';
import '../employee_type/employee_type_management.dart';
import '../employeemanagement/employee_management_screen.dart';
import '../expenses/expenses_screen.dart';
import '../food_beverage/food_beverage_management.dart';
import '../guest_feedback/guest_feedback_ui.dart';
import '../housekeeping/new_housekeeping_screen.dart';
import '../item/item_screen.dart';
import '../laundry_service/add_laundry_service.dart';
import '../laundry_service/laundry_service_product/list_laundry_service_product.dart';
import '../laundry_service/laundry_vendor/laundry_vendor_main_screen.dart';
import '../laundry_service/list_laundry_service.dart';
import '../login/login_screen.dart';
import '../new_reservation/direct_walk_in_screen.dart';
import '../package/package_management_screen.dart';
import '../purchase_management/purchase_list_view_page.dart';
import '../reports/accountbook_transaction_report.dart';
import '../reports/cancellation_report_screen.dart';
import '../reports/completed_report.dart';
import '../reports/credit_debit_report_screen.dart';
import '../reports/day_cashbook_report.dart';
import '../reports/departure_report.dart';
import '../reports/inhouse_guest_report_screen.dart';
import '../reports/item_stock_timeline_report.dart';
import '../reports/no_show_reports_screen.dart';
import '../reports/ota_booking_and_revenue_report.dart';
import '../reports/ota_booking_report_screen.dart';
import '../reports/ota_booking_revenue_pending_payment_screen.dart';
import '../reports/reservation_report_screen.dart';
import '../reports/revenue_report_screen.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkout_list_screen.dart';
import '../reservation_management/latest_reservation/todays_checkout_screen.dart';
import '../restaurent/create_restaurent_order_screen.dart';
import '../restaurent/restaurent_order_screen.dart';
import '../rolemanagement/role_management_screen.dart';
import '../room_availability/room_availability_ui.dart';
import '../room_rate/room_rate_hotel.dart';
import '../salary_staff/staff_attentance_ui.dart';
import '../stay_view/stay_view_ui.dart';
import '../usermanagement/user_management.dart';
import 'allcontrols_master_page.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String _userName = "";
  String _role = "";
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _appVersion = "";
  final List<String> _staticMenus = [
    "RESERVATION",
    "ROOM DETAILS",
    "ACCOUNTS",
    "OTHERS",
    "ALL CONTROLS",
    // "REPORTS",
    "Reservation & Guest",
    "Finance & Accounting",
    "OTA Reports",
    "Inventory",
  ];

  final Map<String, List<String>> _manualMapping = {
    "RESERVATION": [
      "reservation",
      "directwalkin",
      "checkin",
      "checkout",
      "completedreservation",
    ],
    "ROOM DETAILS": [
      "stayview",
      "roomrate",
      "roomavailability",
      "guestfeedback",
    ],
    "ACCOUNTS": [
      "bankaccount",
      "accountbook",
      "cashbook",
      "daybook",
      "otapayment",
    ],
    "OTHERS": [
      "staffattendanceandpayroll",
      "restaurantorder",
      "housekeeping",
      "purchaseorder",
      "items",
      "employees",
      "expenses",
      "laundryservice",
      "laundryitems",
      "laundryvendor"
    ],
    "ALL CONTROLS": [
      "usermanagement",
      "rolemanagement",
      "organization",
      "branch",
      "employeetype",
      "department",
      "amenities",
      "roomtype",
      "rooms",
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
      "foodbeverages",
      // "blogs",
      "webconfig",
      "laundryrequest",
      "agent",
      "dailyissueslog",
      "vendor",
    ],

    "Reservation & Guest": [
      "arrivalreport",
      "departurereport",
      "inhouseguestreport",
      "noshowreport",
      "cancelledreport",
      "completedreservationreport",
    ],

    "Finance & Accounting": [
      "accountbookreport",
      "cashbookreport",
      "daybookreport",
      "expenseandrevenuereport",
      "creditanddebit",
    ],

    "OTA Reports": ["otabookingreport", "otarevenuereport"],

    "Inventory": ["stockreport"],

    // "REPORTS": [
    //   "creditanddebit",
    //   "inhouseguestreport",
    //   "departurereport",
    //   "arrivalreport",
    //   "noshowreport",
    //   "cancelledreport",
    //   "completedreservationreport",
    //   "stockreport",
    //   "otabookingreport",
    //   "otarevenuereport",
    //   "expenseandrevenuereport",
    //   "cashbookreport",
    //   "accountbookreport",
    //   "daybookreport",
    // ],
  };
  Future<void> _loadPackageInfo() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = "${packageInfo.version}+${packageInfo.buildNumber}";
      });
    } catch (e) {
      debugPrint('Failed to get package info: $e');
    }
  }

  final Map<String, List<String>> _sectionIcons = {
    "RESERVATION": [
      "assets/images/menures.png",
      "assets/images/menudirect.png",
      "assets/images/menuin.png",
      "assets/images/menuout.png",
      "assets/images/iconz.png",
    ],
    "ROOM DETAILS": [
      "assets/images/menuview.png",
      "assets/images/menurate.png",
      "assets/images/menuavail.png",
      "assets/images/menuguest.png",
    ],
    "ACCOUNTS": [
      "assets/images/menufood.png",
      "assets/images/creditanddebit.png",
      "assets/images/noshow.png",
      "assets/images/otarevenuereport.png",
      "assets/images/menuexpenseca.png",
    ],
    "OTHERS": [
      "assets/images/menuemp.png",
      "assets/images/menuitems.png",
      "assets/images/menukeep.png",
      "assets/images/menuadd.png",
      "assets/images/laundryproducts.png",
      "assets/images/laundryrequest.png",
      "assets/images/agents.png",
      "assets/images/menureport.png",
      "assets/images/menuorder.png",
      "assets/images/menustaff.png",
    ],
    "ALL CONTROLS": [
      "assets/images/person.png",
      "assets/images/checkin.png",
      "assets/images/green_date_picker.png",
    ],

    // "REPORTS": [
    //   "assets/images/reservationreport.png",
    //   "assets/images/cancelled.png",
    //   "assets/images/completed.png",
    //   "assets/images/creditanddebit.png",
    //   "assets/images/departure.png",
    //   "assets/images/inhouse.png",
    //   "assets/images/noshow.png",
    //   "assets/images/otareport.png",
    //   "assets/images/otarevenuereport.png",
    //   "assets/images/stockreport.png",
    //   "assets/images/menufood.png",
    //   "assets/images/creditanddebit.png",
    //   "assets/images/inhouse.png",
    //   "assets/images/stockreport.png",
    // ],
    "Reservation & Guest": [
      "assets/images/reservationreport.png",
      "assets/images/otareport.png",
      "assets/images/inhouse.png",
      "assets/images/noshow.png",
      "assets/images/cancelled.png",
      "assets/images/departure.png",
    ],

    "Finance & Accounting": [
      "assets/images/reservationreport.png",
      "assets/images/creditanddebit.png",
      "assets/images/noshow.png",
      "assets/images/otarevenuereport.png",
      "assets/images/inhouse.png",
    ],

    "OTA Reports": [
      "assets/images/creditanddebit.png",
      "assets/images/inhouse.png",
    ],

    "Inventory": ["assets/images/stockreport.png"],
  };

  final Map<String, List<String>> _masterSubGroups = {};

  Map<String, List<Map<String, dynamic>>> _userAccessibleMenus = {};

  @override
  void initState() {
    super.initState();
    _loadUserAccess();
    _loadUserData();
    _loadPackageInfo();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final userName = await _secureStorage.read(key: 'userName') ?? "";
      final role = await _secureStorage.read(key: 'role') ?? "";

      setState(() {
        _userName = userName;
        _role = role;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _userName = "User";
        _role = "Guest";
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUserAccess() async {
    final accessJson = await _secureStorage.read(key: 'access');
    if (accessJson == null) return;

    final List<dynamic> accessData = jsonDecode(accessJson);
    final Map<String, List<Map<String, dynamic>>> groupedMenus = {
      for (var section in _staticMenus) section: [],
    };

    for (var app in accessData) {
      final menuList = app['menuSubmenu'] ?? [];
      for (var menu in menuList) {
        final String originalName = menu['menuName'] ?? '';
        final String normName = originalName
            .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
            .toLowerCase();

        for (var section in _manualMapping.keys) {
          if (_manualMapping[section]!.contains(normName)) {
            if (menu['read'] == true) {
              groupedMenus[section]!.add({
                ...menu,
                'originalName': originalName,
                'normalized': normName,
              });
            }
          }
        }
      }
    }

    groupedMenus.forEach((key, value) {
      if (value.isNotEmpty) {
        if (key == "ACCOUNTS" ||
            key == "OTHERS" ||
            key == "ALL CONTROLS" ||
            key == "REPORTS" ||
            key == "Reservation & Guest" ||
            key == "Finance & Accounting" ||
            key == "OTA Reports") {
          value.sort(
            (a, b) =>
                a['originalName']?.compareTo(b['originalName'] ?? '') ?? 0,
          );
        }
      }
    });

    groupedMenus.removeWhere((key, value) => value.isEmpty);
    if (groupedMenus.containsKey("ALL CONTROLS")) {
      final allControls = groupedMenus["ALL CONTROLS"]!;
      if (allControls.isNotEmpty) {
        groupedMenus["ALL CONTROLS"] = [
          {"menuName": "MASTER", "children": allControls},
        ];
      }
    }

    setState(() {
      _userAccessibleMenus = groupedMenus;
    });
  }

  Map<String, List<Map<String, dynamic>>> get _filteredMenus {
    if (_searchQuery.isEmpty) {
      return _userAccessibleMenus;
    }

    Map<String, List<Map<String, dynamic>>> filtered = {};
    _userAccessibleMenus.forEach((key, value) {
      List<Map<String, dynamic>> filteredItems = [];
      for (var item in value) {
        if (item.containsKey('children') && item['children'] is List) {
          List<dynamic> children = item['children'];

          var filteredChildren = children.where((child) {
            String name = (child['originalName'] ?? child['menuName'] ?? '')
                .toString()
                .toLowerCase();
            return name.contains(_searchQuery);
          }).toList();
          if (filteredChildren.isNotEmpty) {
            filteredItems.add({
              "menuName": item['menuName'],
              "children": filteredChildren,
            });
          }
        } else {
          String name = (item['originalName'] ?? item['menuName'] ?? '')
              .toString()
              .toLowerCase();
          if (name.contains(_searchQuery)) {
            filteredItems.add(item);
          }
        }
      }

      if (filteredItems.isNotEmpty) {
        filtered[key] = filteredItems;
      }
    });

    return filtered;
  }

  void _navigateToPage(BuildContext context, String menuName) {
    final normalized = menuName
        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .toLowerCase();

    switch (normalized) {
      case "reservation":
        pushFast(context, const LatestReservationListScreen(), ms: 100);
        break;
      case "checkin":
        pushFast(context, const CheckedInReservationListScreen(), ms: 100);
        break;
      case "completedreservation":
        pushFast(context, const NewCheckoutListScreen(), ms: 100);
        break;
      case "checkout":
        pushFast(context, const TodaysCheckoutScreen(), ms: 100);
        break;
      case "stayview":
        pushFast(context, StayViewScreen(), ms: 100);
        break;
      case "roomrate":
        pushFast(context, HotelRoomRateScreen(), ms: 100);
        break;
      case "directwalkin":
        pushFast(context, DirectWalkInScreen(), ms: 100);
        break;
      case "usermanagement":
        pushFast(context, UserManagementScreen(), ms: 100);
        break;
      case "rolemanagement":
        pushFast(context, RoleManagementScreen(), ms: 100);
        break;
      case "foodorder":
        pushFast(context, RestaurantOrdersScreen(), ms: 100);
        break;
      case "housekeeping":
        pushFast(context, NewHousekeepingScreen(showBackButton: true), ms: 100);
        break;
      case "items":
        pushFast(context, ItemsScreen(), ms: 100);
        break;
      case "purchaseorder":
        pushFast(context, PurchaseListViewPage(), ms: 100);
        break;
      case "employeetype":
        pushFast(context, EmployeeTypeManagement(), ms: 100);
        break;
      case "expenses":
        pushFast(context, ExpensesScreen(), ms: 100);
        break;
      case "guestfeedback":
        pushFast(context, GuestFeedbackScreen(), ms: 100);
        break;
      case "restaurantorder":
        pushFast(context, CreateRestaurantOrderScreen(), ms: 100);
        break;
      case "staffattendanceandpayroll":
        pushFast(context, AttendanceScreen(), ms: 100);
        break;
      case "allreports":
        pushFast(context, BranchManagementScreen(), ms: 100);
        break;
      case "roomavailability":
        pushFast(context, RoomAvailabilityUi(), ms: 100);
        break;
      case "employees":
        pushFast(context, EmployeeManagementScreen(), ms: 100);
        break;
      case "packages":
        pushFast(context, PackageManagementScreen(), ms: 100);
        break;
      case "foodbeverages":
        pushFast(context, FoodBeverageManagementScreen(), ms: 100);
        break;
      case "creditanddebit":
        pushFast(context, CreditDebitReportScreen(), ms: 100);
        break;
      case "arrivalreport":
        pushFast(context, ReservationReportScreen(), ms: 100);
        break;
      case "departurereport":
        pushFast(context, DepartureReportScreen(), ms: 100);
        break;
      case "inhouseguestreport":
        pushFast(context, InhouseGuestReportScreen(), ms: 100);
        break;
      case "noshowreport":
        pushFast(context, NoShowReportsScreen(), ms: 100);
        break;
      case "cancelledreport":
        pushFast(context, CancellationReportScreen(), ms: 100);
        break;
      case "completedreservationreport":
        pushFast(context, CompletedReportScreen(), ms: 100);
        break;
      case "revenuereport":
        pushFast(context, RevenueReportScreen(), ms: 100);
        break;
      case "stockreport":
        pushFast(context, ItemStockTimelineReportScreen(), ms: 100);
        break;
      case "otabookingreport":
        pushFast(context, OTABookingReport(), ms: 100);
        break;
      case "expenseandrevenuereport":
        pushFast(context, RevenueAndExpenseReport(), ms: 100);
        break;
      case "otarevenuereport":
        pushFast(context, OtaBookingAndRevenueReportView(), ms: 100);
        break;
      case "bankaccount":
        pushFast(context, AccountListScreen(), ms: 100);
        break;
      case "accountbook":
        pushFast(context, AccountPaymentTrackerScreen(), ms: 100);
        break;
      case "cashbook":
        pushFast(context, CashbookListScreen(), ms: 100);
        break;
      case "daybook":
        pushFast(context, UnifiedTransactionsScreen(), ms: 100);
        break;
      case "otapayment":
        pushFast(context, OtaBookingRevenuePendingPaymentScreen(), ms: 100);
        break;
      case "dailyissueslog":
        pushFast(context, DailyIssuesLogManagement(), ms: 100);
        break;
      case "cashbookreport":
        pushFast(context, CashbookTransactionReport(), ms: 100);
        break;
      case "accountbookreport":
        pushFast(context, AccountBookTransactionReport(), ms: 100);
        break;
      case "daybookreport":
        pushFast(context, DayCashBookReport(), ms: 100);
        break;
      case "laundryservice":
        pushFast(context, ListLaundryInvoiceScreen(), ms: 100);
        break;
      case "laundryitems":
        pushFast(context, ListLaundryServiceProduct(), ms: 100);
        break;
      case "laundryvendor":
        pushFast(context, LaundryVendorMainScreen(), ms: 100);
        break;
      default:
        ToastService.showError(context, "No page implemented for $menuName");
    }
  }

  Future<void> _navigateAfterLoginByRole() async {
    final storage = const FlutterSecureStorage();
    final roleRaw = await storage.read(key: 'role') ?? '';
    final role = roleRaw.replaceAll(" ", "").toLowerCase();

    Widget destination;

    if (role == 'housekeeping') {
      destination = HousekeepingDashboardScreen();
    } else if (role == 'frontoffice') {
      destination = const FrontOfficeDashboardScreen();
    } else if (role == 'restaurant') {
      destination = const RestaurantDashboardScreen();
    } else if (role == 'superadmin') {
      destination = const DashboardScreen();
    } else if (role == 'admin') {
      destination = const AdminDashboardScreen();
    } else if (role == 'driver') {
      destination = const DriverLoginScreen();
    } else {
      destination = const DashboardScreen();
    }
    pushReplacementFast(context, destination, ms: 100);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return PopScope(
          canPop: false,
          onPopInvoked: (didPop) async {
            if (didPop) return;
            _navigateAfterLoginByRole();
          },
          child: Scaffold(
            backgroundColor: const Color(0xffF9F9F9),
            body: Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: 60.h,
                    left: 20.w,
                    right: 20.w,
                    bottom: 15.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundImage: AssetImage(
                              'assets/images/owner.png',
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isLoading ? "Loading..." : _userName,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                _isLoading ? "" : _role,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: () => _navigateAfterLoginByRole(),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          padding: EdgeInsets.all(isTablet ? 5.w : 8.w),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: isTablet ? 14.sp : 18.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFE4F2FD),
                          Color(0xFFF1F0D1),
                          Color(0xFFD7F8D7),
                        ],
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
                              style: TextStyle(
                                fontSize: isTablet ? 10.sp : 12.sp,
                              ),
                              decoration: InputDecoration(
                                hintText: "Search menu...",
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
                                  vertical: 10.h,
                                ),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.clear,
                                          color: Colors.grey,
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
                            onTap: () => FocusScope.of(context).unfocus(),
                            child: ListView(
                              padding: EdgeInsets.zero,
                              children: [
                                ..._filteredMenus.entries.map((entry) {
                                  final sectionName = entry.key;
                                  final subMenus = entry.value;
                                  return Container(
                                    color: Colors.transparent,
                                    child: buildSection(
                                      sectionName,
                                      subMenus.asMap().entries.map((entry) {
                                        int index = entry.key;
                                        var menu = entry.value;
                                        String iconPath =
                                            (_sectionIcons[sectionName]
                                                ?.elementAtOrNull(index)) ??
                                            "assets/images/person.png";
                                        return MenuItemData(
                                          menu['originalName'] ??
                                              menu['menuName'],
                                          iconPath,
                                          onTap: () => _navigateToPage(
                                            context,
                                            menu['menuName'],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  );
                                }).toList(),
                                if (_userAccessibleMenus.isEmpty)
                                  SizedBox(height: 250.h),
                                if (_userAccessibleMenus.isNotEmpty ||
                                    _userAccessibleMenus.isEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: 25.h,
                                      bottom: 15.h,
                                    ),
                                    child: Center(
                                      child: InkWell(
                                        onTap: () {
                                          _showLogoutConfirmation(context);
                                        },
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              "App Version: $_appVersion",
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 7.sp
                                                    : 11.sp,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            SizedBox(height: 10.h),

                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Image.asset(
                                                  "assets/images/logout.png",
                                                  height: isTablet
                                                      ? 15.w
                                                      : 22.h,
                                                  width: isTablet ? 15.w : 22.w,
                                                ),
                                                SizedBox(width: 10.w),
                                                Text(
                                                  "Logout",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 14.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                      0xff1E2022,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildSection(String title, List<MenuItemData> items) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: title.toUpperCase() == "RESERVATION" ? 15.h : 4.h,
        bottom: 5.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Text(
              title.toUpperCase(),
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
              // boxShadow: [
              //   BoxShadow(
              //     color: Colors.white.withOpacity(0.5),
              //     spreadRadius: 1,
              //     blurRadius: 3,
              //     offset: const Offset(0, 2),
              //   ),
              // ],
            ),
            child: Column(
              children: List.generate(items.length, (index) {
                final item = items[index];
                if (title == "ALL CONTROLS" && item.title == "MASTER") {
                  return InkWell(
                    onTap: () {
                      final masterItems =
                          _userAccessibleMenus["ALL CONTROLS"]!
                                  .first["children"]
                              as List<Map<String, dynamic>>;
                      pushFast(
                        context,
                        AllControlsMasterPage(masterItems: masterItems),
                        ms: 100,
                      );
                    },
                    borderRadius: BorderRadius.only(
                      topLeft: index == 0 ? Radius.circular(16.r) : Radius.zero,
                      topRight: index == 0
                          ? Radius.circular(16.r)
                          : Radius.zero,
                      bottomLeft: index == items.length - 1
                          ? Radius.circular(16.r)
                          : Radius.zero,
                      bottomRight: index == items.length - 1
                          ? Radius.circular(16.r)
                          : Radius.zero,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 5.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: isTablet ? 24.w : 34.w,
                                width: isTablet ? 24.w : 34.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xffF9F9F9),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Image.asset(
                                    "assets/images/menumasters.png",
                                    height: isTablet ? 14.w : 20.h,
                                    width: isTablet ? 14.w : 20.w,
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Text(
                                "MASTER",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xff423B3B),
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: const Color(0xff757575),
                            size: 12.sp,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return InkWell(
                  onTap: item.onTap,
                  borderRadius: BorderRadius.only(
                    topLeft: index == 0 ? Radius.circular(16.r) : Radius.zero,
                    topRight: index == 0 ? Radius.circular(16.r) : Radius.zero,
                    bottomLeft: index == items.length - 1
                        ? Radius.circular(16.r)
                        : Radius.zero,
                    bottomRight: index == items.length - 1
                        ? Radius.circular(16.r)
                        : Radius.zero,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 5.h,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: isTablet ? 24.w : 34.w,
                              width: isTablet ? 24.w : 34.w,
                              decoration: const BoxDecoration(
                                color: Color(0xffF9F9F9),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Image.asset(
                                  item.iconPath,
                                  height: isTablet ? 14.w : 20.h,
                                  width: isTablet ? 14.w : 20.w,
                                ),
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xff423B3B),
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Color(0xff757575),
                          size: 12.sp,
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
  }

  Widget buildMasterSection(
    BuildContext context,
    String title,
    List<Map<String, dynamic>> masterMenus,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final normalizedMenus = masterMenus
        .map(
          (m) => {
            ...m,
            "normalized": m['menuName']
                .toString()
                .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
                .toLowerCase(),
          },
        )
        .toList();
    final Map<String, String> subgroupIcons = {
      "User & Access": "assets/images/person.png",
      "Organizational Setup": "assets/images/person.png",
      "Location Data": "assets/images/person.png",
      "Property & Service Configuration": "assets/images/person.png",
    };
    final List<Widget> subgroupTiles = [];
    _masterSubGroups.forEach((subGroupName, itemKeys) {
      final matchedItems = normalizedMenus
          .where((m) => itemKeys.contains(m['normalized']))
          .map(
            (menu) => MenuItemData(
              menu['menuName'],
              "assets/images/menumasters.png",
              onTap: () => _navigateToPage(context, menu['menuName']),
            ),
          )
          .toList();

      if (matchedItems.isNotEmpty) {
        subgroupTiles.add(
          Column(
            children: [
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
                  childrenPadding: EdgeInsets.only(left: 20.w, bottom: 4.h),
                  leading: Image.asset(
                    subgroupIcons[subGroupName] ?? "assets/images/person.png",
                    height: isTablet ? 20.h : 22.h,
                    width: isTablet ? 20.w : 22.w,
                  ),
                  title: Text(
                    subGroupName,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xff1E2022),
                    ),
                  ),
                  iconColor: const Color(0xff64748B),
                  collapsedIconColor: const Color(0xff64748B),
                  backgroundColor: Colors.white,
                  collapsedBackgroundColor: Colors.white,
                  shape: const Border(),
                  collapsedShape: const Border(),
                  children: matchedItems.map((item) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      child: InkWell(
                        onTap: item.onTap,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(width: 12.w),
                                Image.asset(
                                  item.iconPath,
                                  height: 20.h,
                                  width: 20.w,
                                  color: Colors.green,
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 13.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xff1E2022),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Color(0xff757575),
                              size: 14.sp,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Divider(height: 1, thickness: 0.8, color: Colors.grey.shade300),
            ],
          ),
        );
      }
    });
    if (subgroupTiles.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          color: const Color(0xffF9F9F9),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          width: double.infinity,
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xff5B6B79),
            ),
          ),
        ),
        ...subgroupTiles,
      ],
    );
  }
}

class MenuItemData {
  final String title;
  final String iconPath;
  final VoidCallback? onTap;

  MenuItemData(this.title, this.iconPath, {this.onTap});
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
