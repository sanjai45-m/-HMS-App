import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hms_backoffice/providers/account/account_list_provider.dart';
import 'package:hms_backoffice/providers/account/bank_transaction_provider.dart';
import 'package:hms_backoffice/providers/account/create_account_provider.dart';
import 'package:hms_backoffice/providers/account/update_account_provider.dart';
import 'package:hms_backoffice/providers/account_payment_tracker/account_payment_tracker_provider.dart';
import 'package:hms_backoffice/providers/account_payment_tracker/create_payment_tracker_provider.dart';
import 'package:hms_backoffice/providers/addon/addon_provider.dart';
import 'package:hms_backoffice/providers/addon/addon_with_pagination_provider.dart';
import 'package:hms_backoffice/providers/addon/create_addon_provider.dart';
import 'package:hms_backoffice/providers/addvendor/get_vendor_list_provider.dart';
import 'package:hms_backoffice/providers/addvendor/update_vendor_provider.dart';
import 'package:hms_backoffice/providers/amenity/amenity_provider.dart';
import 'package:hms_backoffice/providers/amenity/create_amenity_provider.dart';
import 'package:hms_backoffice/providers/amenity/update_amenity_provider.dart';
import 'package:hms_backoffice/providers/attendance/attendance_lookup_provider.dart';
import 'package:hms_backoffice/providers/attendance/attendance_provider.dart';
import 'package:hms_backoffice/providers/booking/booking_provider.dart';
import 'package:hms_backoffice/providers/booking/cancel_booking_provider.dart';
import 'package:hms_backoffice/providers/booking/get_booking_invoice_provider.dart';
import 'package:hms_backoffice/providers/booking/getall_booking_provider.dart';
import 'package:hms_backoffice/providers/booking/new_getall_booking_provider.dart';
import 'package:hms_backoffice/providers/booking/new_update_booking_provider.dart';
import 'package:hms_backoffice/providers/booking/no_show_booking_provider.dart';
import 'package:hms_backoffice/providers/booking/special_request_provider.dart';
import 'package:hms_backoffice/providers/booking/update_booking_provider.dart';
import 'package:hms_backoffice/providers/booking/update_pending_amount_provider.dart';
import 'package:hms_backoffice/providers/booking/void_booking_provider.dart';
import 'package:hms_backoffice/providers/branch/branch_list_provider.dart';
import 'package:hms_backoffice/providers/branch/create_branch_provider.dart';
import 'package:hms_backoffice/providers/branch/getall_branch_provider.dart';
import 'package:hms_backoffice/providers/branch/selected_branch_provider.dart';
import 'package:hms_backoffice/providers/branch/update_branch_provider.dart';
import 'package:hms_backoffice/providers/cart/cart_provider.dart';
import 'package:hms_backoffice/providers/cashbook/cashbook_list_provider.dart';
import 'package:hms_backoffice/providers/cashbook/create_cashbook_tracker_provider.dart';
import 'package:hms_backoffice/providers/charge/charge_provider.dart';
import 'package:hms_backoffice/providers/city/getall_cities_provider.dart';
import 'package:hms_backoffice/providers/cleaning/schedule_cleaning_provider.dart';
import 'package:hms_backoffice/providers/country/getall_country_provider.dart';
import 'package:hms_backoffice/providers/daily_issue_log/create_daily_issue_provider.dart';
import 'package:hms_backoffice/providers/daily_issue_log/daily_issue_log_list_provider.dart';
import 'package:hms_backoffice/providers/dashboard/account_dashboard_provider.dart';
import 'package:hms_backoffice/providers/dashboard/billdue_provider.dart';
import 'package:hms_backoffice/providers/dashboard/booking_overview_provider.dart';
import 'package:hms_backoffice/providers/dashboard/cashbook_provider.dart';
import 'package:hms_backoffice/providers/dashboard/dashboard_provider.dart';
import 'package:hms_backoffice/providers/dashboard/frontdesk_dashboard_provider.dart';
import 'package:hms_backoffice/providers/dashboard/get_top_selling_item_provider.dart';
import 'package:hms_backoffice/providers/dashboard/housekeeping_dashboard_provider.dart';
import 'package:hms_backoffice/providers/dashboard/housekeeping_user_dashboard_provider.dart';
import 'package:hms_backoffice/providers/dashboard/monthly_revenue_provider.dart';
import 'package:hms_backoffice/providers/dashboard/owner_dashboard_reservation_consolidation_provider.dart';
import 'package:hms_backoffice/providers/dashboard/restaurant_dashboard_provider.dart';
import 'package:hms_backoffice/providers/dashboard/revenue_details_provider.dart';
import 'package:hms_backoffice/providers/dashboard/revenue_drill_down_provider.dart';
import 'package:hms_backoffice/providers/dashboard/revenue_expense_summary_provider.dart';
import 'package:hms_backoffice/providers/dashboard/room_occupancy_provider.dart';
import 'package:hms_backoffice/providers/dashboard/room_rate_provider.dart';
import 'package:hms_backoffice/providers/dashboard/room_type_provider.dart';
import 'package:hms_backoffice/providers/daybook/daybook_list_provider.dart';
import 'package:hms_backoffice/providers/department/create_department_provider.dart';
import 'package:hms_backoffice/providers/department/getall_departments_Provider.dart';
import 'package:hms_backoffice/providers/driver_login/create_driver_login.dart';
import 'package:hms_backoffice/providers/driver_login/get_all_driver_login.dart';
import 'package:hms_backoffice/providers/driver_login/update_driver_login.dart';
import 'package:hms_backoffice/providers/employee/create_employee_provider.dart';
import 'package:hms_backoffice/providers/employee/getall_employees_provider.dart';
import 'package:hms_backoffice/providers/employee/update_employee_provider.dart';
import 'package:hms_backoffice/providers/employeetype/create_employeetype_provider.dart';
import 'package:hms_backoffice/providers/employeetype/employee_type_list_provider.dart';
import 'package:hms_backoffice/providers/employeetype/getall_employeetype_provider.dart';
import 'package:hms_backoffice/providers/employeetype/update_employee_type_provider.dart';
import 'package:hms_backoffice/providers/expense/delete_expense_provider.dart';
import 'package:hms_backoffice/providers/expense/expense_amount_bydate_provider.dart';
import 'package:hms_backoffice/providers/expense/expense_list_byid_provider.dart';
import 'package:hms_backoffice/providers/expense/expense_list_provider.dart';
import 'package:hms_backoffice/providers/expense/expense_provider.dart';
import 'package:hms_backoffice/providers/expense_category/create_expense_category_provider.dart';
import 'package:hms_backoffice/providers/expense_category/delete_expense_category_provider.dart';
import 'package:hms_backoffice/providers/expense_category/expense_category_provider.dart';
import 'package:hms_backoffice/providers/expense_category/update_expense_provider.dart';
import 'package:hms_backoffice/providers/food/best_selling_food_provider.dart';
import 'package:hms_backoffice/providers/food/food_items_provider.dart';
import 'package:hms_backoffice/providers/food/food_order_provider.dart';
import 'package:hms_backoffice/providers/food/food_type_provider.dart';
import 'package:hms_backoffice/providers/foodOrder/getall_order_provider.dart';
import 'package:hms_backoffice/providers/food_beverage/create_food_item_provider.dart';
import 'package:hms_backoffice/providers/food_beverage/get_food_item_provider.dart';
import 'package:hms_backoffice/providers/food_category/create_food_category_provider.dart';
import 'package:hms_backoffice/providers/food_category/food_category_provider.dart';
import 'package:hms_backoffice/providers/food_category/update_food_category_provider.dart';
import 'package:hms_backoffice/providers/guest/update_guest_details_provider.dart';
import 'package:hms_backoffice/providers/housekeeping/housekeeping_provider.dart';
import 'package:hms_backoffice/providers/housekeeping/mark_complete_provider.dart';
import 'package:hms_backoffice/providers/item/create_item_provider.dart';
import 'package:hms_backoffice/providers/item/item_list_provider.dart';
import 'package:hms_backoffice/providers/item/update_item_provider.dart';
import 'package:hms_backoffice/providers/laundary_product/get_laundry_product_provider.dart';
import 'package:hms_backoffice/providers/laundary_product/laundry_product_provider.dart';
import 'package:hms_backoffice/providers/laundary_product/laundry_service_provider.dart';
import 'package:hms_backoffice/providers/laundary_product/update_laundry_product_provider.dart';
import 'package:hms_backoffice/providers/laundry_request/create_laundry_request_provider.dart';
import 'package:hms_backoffice/providers/laundry_request/laundry_bill_provider.dart';
import 'package:hms_backoffice/providers/laundry_request/laundry_delivery_provider.dart';
import 'package:hms_backoffice/providers/laundry_request/laundry_request_list_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/create_laundry_service_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/laundry_invoice_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/laundry_service_product/create_laundry_service_product_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/laundry_service_product/list_laundry_service_product_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/laundry_service_product/update_laundry_service_product_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/list_laundry_service_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/update_laundry_service_provider.dart';
import 'package:hms_backoffice/providers/laundry_service/update_received_items_provider.dart';
import 'package:hms_backoffice/providers/laundry_vendor/create_edit_laundry_vendor_provider.dart';
import 'package:hms_backoffice/providers/laundry_vendor/laundry_vendor_provider.dart';
import 'package:hms_backoffice/providers/laundry_vendor/update_laundry_vendor_provider.dart';
import 'package:hms_backoffice/providers/login/change_password_provider.dart';
import 'package:hms_backoffice/providers/login/forgot_password_provider.dart';
import 'package:hms_backoffice/providers/login/login_provider.dart';
import 'package:hms_backoffice/providers/measurement/measurement_provider.dart';
import 'package:hms_backoffice/providers/organization/getall_organization_provider.dart';
import 'package:hms_backoffice/providers/organization_model/create_organization_service.dart';
import 'package:hms_backoffice/providers/organization_model/organization_list_provider.dart';
import 'package:hms_backoffice/providers/organization_model/update_organization_service.dart';
import 'package:hms_backoffice/providers/ota_payment_track/create_ota_payment_track_provider.dart';
import 'package:hms_backoffice/providers/ota_payment_track/ota_payment_track_list_provider.dart';
import 'package:hms_backoffice/providers/ota_payment_track/update_ota_payment_track_provider.dart';
import 'package:hms_backoffice/providers/package_category/create_package_category_provider.dart';
import 'package:hms_backoffice/providers/package_category/package_category_provider.dart';
import 'package:hms_backoffice/providers/package_category/update_package_category_provider.dart';
import 'package:hms_backoffice/providers/packages/create_package_provider.dart';
import 'package:hms_backoffice/providers/packages/itenarydetailsprovider.dart';
import 'package:hms_backoffice/providers/packages/package_provider.dart';
import 'package:hms_backoffice/providers/packages/tourist_package_provider.dart';
import 'package:hms_backoffice/providers/packages/update_discount_provider.dart';
import 'package:hms_backoffice/providers/packages/update_itenary_details_provider.dart';
import 'package:hms_backoffice/providers/payment/create_payment_provider.dart';
import 'package:hms_backoffice/providers/payment_method/create_edit_payment_method_provider.dart';
import 'package:hms_backoffice/providers/payment_method/payment_method_provider.dart';
import 'package:hms_backoffice/providers/payroll/employee_salary_provider.dart';
import 'package:hms_backoffice/providers/payroll/payroll_provider.dart';
import 'package:hms_backoffice/providers/purchase/add_payment_purchase_provider.dart';
import 'package:hms_backoffice/providers/purchase/create_purchase_provider.dart';
import 'package:hms_backoffice/providers/purchase/purchase_byid_provider.dart';
import 'package:hms_backoffice/providers/purchase/purchase_list_provider.dart';
import 'package:hms_backoffice/providers/purchase/update_purchase_provider.dart';
import 'package:hms_backoffice/providers/razorpay/create_razorpay_orderid.dart';
import 'package:hms_backoffice/providers/razorpay/create_razorpay_qr.dart';
import 'package:hms_backoffice/providers/razorpay/razorpay_qr_details.dart';
import 'package:hms_backoffice/providers/razorpay/razorpay_response.dart';
import 'package:hms_backoffice/providers/record_payment/add_payment_provider.dart';
import 'package:hms_backoffice/providers/reports/accountbook_report_pdf.dart';
import 'package:hms_backoffice/providers/reports/arrival_report_pdf.dart';
import 'package:hms_backoffice/providers/reports/arrival_report_provider.dart';
import 'package:hms_backoffice/providers/reports/bookings_bytes_report_provider.dart';
import 'package:hms_backoffice/providers/reports/bookings_report_provider.dart';
import 'package:hms_backoffice/providers/reports/cashbook_report_pdf.dart';
import 'package:hms_backoffice/providers/reports/credit_debit_report_provider.dart';
import 'package:hms_backoffice/providers/reports/day_cashbook_pdf_provider.dart';
import 'package:hms_backoffice/providers/reports/food_revenue_bytes_report_provider.dart';
import 'package:hms_backoffice/providers/reports/food_revenue_report_provider.dart';
import 'package:hms_backoffice/providers/reports/ota_booking_report_provider.dart';
import 'package:hms_backoffice/providers/reports/ota_bytes_report_provider.dart';
import 'package:hms_backoffice/providers/reports/ota_provider.dart';
import 'package:hms_backoffice/providers/reports/ota_report_provider.dart';
import 'package:hms_backoffice/providers/reports/ota_settlement_provider.dart';
import 'package:hms_backoffice/providers/reports/pending_ota_payment_list.dart';
import 'package:hms_backoffice/providers/reports/pending_ota_payment_summary_provider.dart';
import 'package:hms_backoffice/providers/reports/revenue_report_provider.dart';
import 'package:hms_backoffice/providers/reports/room_revenue_bytes_report_provider.dart';
import 'package:hms_backoffice/providers/reports/stock_bytes_report_provider.dart';
import 'package:hms_backoffice/providers/reports/stock_report_provider.dart';
import 'package:hms_backoffice/providers/reservation/check_availability_provider.dart';
import 'package:hms_backoffice/providers/reservation/checkout_provider.dart';
import 'package:hms_backoffice/providers/reservation/create_reservation_provider.dart';
import 'package:hms_backoffice/providers/restaurant/dining_establishment_provider.dart';
import 'package:hms_backoffice/providers/restaurant/restaurant_details_provider.dart';
import 'package:hms_backoffice/providers/restaurant_api/create_restaurant_provider.dart';
import 'package:hms_backoffice/providers/restaurant_api/update_restaurant_provider.dart';
import 'package:hms_backoffice/providers/revenue/monthly_revenue_provider.dart';
import 'package:hms_backoffice/providers/revenue/payment_type_provider.dart';
import 'package:hms_backoffice/providers/review/review_provider.dart';
import 'package:hms_backoffice/providers/room/assign_technician_provider.dart';
import 'package:hms_backoffice/providers/room/create_room_provider.dart';
import 'package:hms_backoffice/providers/room/get_all_rooms_provider.dart';
import 'package:hms_backoffice/providers/room/room_provider.dart';
import 'package:hms_backoffice/providers/room/room_type_provider.dart';
import 'package:hms_backoffice/providers/room/update_room_provider.dart';
import 'package:hms_backoffice/providers/room/update_room_status_provider.dart';
import 'package:hms_backoffice/providers/room_availability/get_all_roomavailability_provider.dart';
import 'package:hms_backoffice/providers/room_availability/ota_room_availability.dart';
import 'package:hms_backoffice/providers/room_availability/room_availability_provider.dart';
import 'package:hms_backoffice/providers/room_type/create_room_type_provider.dart';
import 'package:hms_backoffice/providers/room_type/room_type_provider.dart';
import 'package:hms_backoffice/providers/room_type/update_room_type_provider.dart';
import 'package:hms_backoffice/providers/service/create_service_provider.dart';
import 'package:hms_backoffice/providers/service/service_listing_provider.dart';
import 'package:hms_backoffice/providers/service/service_provider.dart';
import 'package:hms_backoffice/providers/service/update_service_provider.dart';
import 'package:hms_backoffice/providers/service_category/create_service_category_provider.dart';
import 'package:hms_backoffice/providers/service_category/service_category_provider.dart';
import 'package:hms_backoffice/providers/service_category/update_category_provider.dart';
import 'package:hms_backoffice/providers/state/getall_state_provider.dart';
import 'package:hms_backoffice/providers/stay_view/check_availablity_bybranch_provider.dart';
import 'package:hms_backoffice/providers/stay_view/confirm_room_transfer_provider.dart';
import 'package:hms_backoffice/providers/stay_view/get_userby_role_access.dart';
import 'package:hms_backoffice/providers/stay_view/housekeeping_provider.dart';
import 'package:hms_backoffice/providers/stay_view/stay_view_pastbookings_provider.dart';
import 'package:hms_backoffice/providers/stay_view/stay_view_provider.dart';
import 'package:hms_backoffice/providers/stay_view/stay_view_room_checkout.dart';
import 'package:hms_backoffice/providers/stay_view/stay_view_roomactivity_provider.dart';
import 'package:hms_backoffice/providers/tax/create_tax_provider.dart';
import 'package:hms_backoffice/providers/tax/tax_provider.dart';
import 'package:hms_backoffice/providers/tax/tax_provider_with_pagination.dart';
import 'package:hms_backoffice/providers/tax/update_tax_provider.dart';
import 'package:hms_backoffice/providers/tax_calculation_provider.dart';
import 'package:hms_backoffice/providers/travel_agent/create_agent_provider.dart';
import 'package:hms_backoffice/providers/travel_agent/travel_agent_provider.dart';
import 'package:hms_backoffice/providers/updaterate/update_rate_provider.dart';
import 'package:hms_backoffice/providers/user/createuser_provider.dart';
import 'package:hms_backoffice/providers/user/delete_user_provider.dart';
import 'package:hms_backoffice/providers/user/getall_users_provider.dart';
import 'package:hms_backoffice/providers/user/updateuser_provider.dart';
import 'package:hms_backoffice/providers/user_type/create_usertype_provider.dart';
import 'package:hms_backoffice/providers/user_type/getall_usertypes_provider.dart';
import 'package:hms_backoffice/providers/user_type/menu_submenu_list_provider.dart';
import 'package:hms_backoffice/providers/user_type/update_usertype_provider.dart';
import 'package:hms_backoffice/providers/vendor/create_vendor_provider.dart';
import 'package:hms_backoffice/providers/vendor/vendor_list_provider.dart';
import 'package:hms_backoffice/providers/web_config/get_web_config_provider.dart';
import 'package:hms_backoffice/providers/web_config/web_config_provider.dart';
import 'package:hms_backoffice/views/login/login_screen.dart';
import 'package:hms_backoffice/views/reports/overall_revenue_report.dart';
import 'package:hms_backoffice/views/splashscreen/splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

final RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
List<CameraDescription> cameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();

  await initializeDateFormatting('en_GB', null);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const HMSBackOfficeApp());
}

class HMSBackOfficeApp extends StatelessWidget {
  const HMSBackOfficeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: false,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => DiningEstablishmentRepository(),
            ),
            ChangeNotifierProxyProvider<
              DiningEstablishmentRepository,
              CartProvider
            >(
              create: (context) =>
                  CartProvider(context.read<DiningEstablishmentRepository>()),
              update: (context, establishmentRepo, previousCart) =>
                  previousCart ?? CartProvider(establishmentRepo),
            ),
            ChangeNotifierProvider(create: (_) => LoginProvider()),
            ChangeNotifierProvider(create: (_) => GetAllUsersProvider()),
            ChangeNotifierProvider(create: (_) => CreateUserProvider()),
            ChangeNotifierProvider(create: (_) => ReceiveLaundryItemsProvider()),
            ChangeNotifierProvider(create: (_) => LaundryInvoiceProvider()),
            ChangeNotifierProvider(create: (_) => GetAllUserTypesProvider()),
            ChangeNotifierProvider(create: (_) => GetAllBranchProvider()),
            ChangeNotifierProvider(create: (_) => FrontDeskDashboardProvider()),
            ChangeNotifierProvider(create: (_) => RevenueReportProvider()),
            ChangeNotifierProvider(create: (_) => CashbookProvider()),
            ChangeNotifierProvider(create: (_) => HousekeepingApiProvider()),
            ChangeNotifierProvider(create: (_) => FoodRevenueReportProvider()),
            ChangeNotifierProvider(create: (_) => StayViewRoomActivityProvider()),
            ChangeNotifierProvider(create: (_) => NewUpdateBookingProvider()),
            ChangeNotifierProvider(create: (_) => PastReservationByRoomPaginationProvider()),
            ChangeNotifierProvider(
              create: (_) => CreateLaundryProductProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => LaundryInvoicePaginationProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => UpdateLaundryServiceProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => LaundryProductPaginationProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => UpdateLaundryServiceProductProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => CreateLaundryServiceProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => CreateCashbookTrackerProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => CreateCashbookTrackerProvider(),
            ),
            ChangeNotifierProvider(create: (_) => RevenueOverviewProvider()),
            ChangeNotifierProvider(
              create: (_) => RoomRevenueBytesReportProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => FoodRevenueBytesReportProvider(),
            ),
            ChangeNotifierProvider(create: (_) => AssignTechnicianProvider()),
            ChangeNotifierProvider(create: (_) => StockReportProvider()),
            ChangeNotifierProvider(
              create: (_) => BookingsBytesReportProvider(),
            ),
            ChangeNotifierProvider(create: (_) => StockPdfReportProvider()),
            ChangeNotifierProvider(create: (_) => CreditDebitReportProvider()),
            ChangeNotifierProvider(
              create: (_) => HousekeepingDashboardProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => OwnerDashboardReservationConsolidationProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => RestaurantDashboardProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => GetAllOrganizationsProvider(),
            ),
            ChangeNotifierProvider(create: (_) => UpdateUserProvider()),
            ChangeNotifierProvider(create: (_) => BookingsReportProvider()),
            ChangeNotifierProvider(create: (_) => GetAllEmployeesProvider()),
            ChangeNotifierProvider(create: (_) => GetAllEmployeeTypeProvider()),
            ChangeNotifierProvider(create: (_) => GetAllDepartmentsProvider()),
            ChangeNotifierProvider(create: (_) => GetAllCountriesProvider()),
            ChangeNotifierProvider(create: (_) => GetAllCitiesProvider()),
            ChangeNotifierProvider(create: (_) => GetAllStatesProvider()),
            ChangeNotifierProvider(create: (_) => CreateEmployeeProvider()),
            ChangeNotifierProvider(create: (_) => BookingProvider()),
            ChangeNotifierProvider(create: (_) => RoomTypeProvider()),
            ChangeNotifierProvider(create: (_) => GetAllRoomsProvider()),
            ChangeNotifierProvider(create: (_) => PackageProvider()),
            ChangeNotifierProvider(create: (context) => AddonProvider()),
            ChangeNotifierProvider(
              create: (_) => ReservationCreationProvider(),
            ),
            ChangeNotifierProvider(create: (_) => GetMonthlyRevenueProvider()),
            ChangeNotifierProvider(create: (_) => BillDueProvider()),
            ChangeNotifierProvider(create: (_) => GetRoomOccupancyProvider()),
            ChangeNotifierProvider(create: (_) => GetTopSellingProvider()),
            ChangeNotifierProvider(create: (_) => MenuSubmenuListProvider()),
            ChangeNotifierProvider(create: (_) => CreateUserTypeProvider()),
            ChangeNotifierProvider(create: (_) => UpdateUsertypeProvider()),
            ChangeNotifierProvider(create: (_) => CheckAvailabilityProvider()),
            ChangeNotifierProvider(create: (_) => UpdateBookingProvider()),
            ChangeNotifierProvider(create: (_) => CancelBookingProvider()),
            ChangeNotifierProvider(create: (_) => VoidBookingProvider()),
            ChangeNotifierProvider(create: (_) => NoShowBookingProvider()),
            ChangeNotifierProvider(create: (_) => DashboardProvider()),
            ChangeNotifierProvider(create: (_) => MonthlyRevenueProvider()),
            ChangeNotifierProvider(create: (_) => PaymentTypeRevenueProvider()),
            ChangeNotifierProvider(create: (_) => RoomRateProvider()),
            ChangeNotifierProvider(create: (_) => RoomTypeProvider()),
            ChangeNotifierProvider(create: (_) => CheckoutProvider()),
            ChangeNotifierProvider(
              create: (_) => RoomTypePerformanceProvider(),
            ),
            ChangeNotifierProvider(create: (_) => StayViewProvider()),
            ChangeNotifierProvider(create: (_) => ScheduleCleaningProvider()),
            ChangeNotifierProvider(create: (_) => UpdateRoomStatusProvider()),
            ChangeNotifierProvider(create: (_) => GuestDetailUpdateProvider()),
            ChangeNotifierProvider(create: (_) => GetAllOrdersProvider()),
            ChangeNotifierProvider(create: (_) => FoodCategoryProvider()),
            ChangeNotifierProvider(create: (_) => GetBookingInvoiceProvider()),
            ChangeNotifierProvider(
              create: (_) => HousekeepingUserDashboardProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => CheckAvailablityBybranchProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => ConfirmRoomTransferProvider(),
            ),
            ChangeNotifierProvider(create: (_) => ServiceProvider()),
            ChangeNotifierProvider(create: (_) => ChargeProvider()),
            ChangeNotifierProvider(create: (_) => FoodItemsProvider()),
            ChangeNotifierProvider(create: (_) => RestaurantDetailsProvider()),
            ChangeNotifierProvider(create: (_) => BestSellingFoodProvider()),
            ChangeNotifierProvider(
              create: (_) => StayViewRoomCheckoutProvider(),
            ),
            ChangeNotifierProvider(create: (_) => GetUserByRoleAccess()),
            ChangeNotifierProvider(create: (_) => OrderProvider()),
            ChangeNotifierProvider(create: (_) => HousekeepingProvider()),
            ChangeNotifierProvider(create: (_) => UpdateEmployeeProvider()),
            ChangeNotifierProvider(
              create: (context) => RoomAvailabilityProvider(),
            ),
            ChangeNotifierProvider(create: (_) => FoodTypeProvider()),
            ChangeNotifierProvider(create: (_) => MarkCompleteProvider()),
            ChangeNotifierProvider(create: (_) => ExpenseProvider()),
            ChangeNotifierProvider(create: (_) => ExpenseCategoryProvider()),
            ChangeNotifierProvider(create: (_) => CreateExpenseProvider()),
            ChangeNotifierProvider(create: (_) => DeleteExpenseProvider()),
            ChangeNotifierProvider(create: (_) => ItemListProvider()),
            ChangeNotifierProvider(create: (_) => MeasurementProvider()),
            ChangeNotifierProvider(create: (_) => GetAllTaxProvider()),
            ChangeNotifierProvider(create: (_) => CreateItemProvider()),
            ChangeNotifierProvider(create: (_) => UpdateItemProvider()),
            ChangeNotifierProvider(create: (_) => PurchaseListProvider()),
            ChangeNotifierProvider(create: (_) => CreatePurchaseProvider()),
            ChangeNotifierProvider(create: (_) => UpdatePurchaseProvider()),
            ChangeNotifierProvider(create: (_) => VendorListProvider()),
            ChangeNotifierProvider(create: (_) => CreateVendorProvider()),
            ChangeNotifierProvider(create: (_) => TaxProvider()),
            ChangeNotifierProvider(
              create: (_) => AddonWithPaginationProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => CreateExpenseCategoryProvider(),
            ),

            ChangeNotifierProvider(
              create: (_) => CreateExpenseCategoryProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => UpdateExpenseCategoryProvider(),
            ),
            ChangeNotifierProvider(create: (_) => AddPaymentPurchaseProvider()),
            ChangeNotifierProvider(create: (_) => UpdateRateProvider()),
            ChangeNotifierProvider(create: (_) => DeleteUserProvider()),
            ChangeNotifierProvider(
              create: (_) => DeleteExpenseCategoryProvider(),
            ),
            ChangeNotifierProvider(create: (_) => SelectedBranchProvider()),
            ChangeNotifierProvider(create: (_) => AmenityProvider()),
            ChangeNotifierProvider(create: (_) => CreateAmenityProvider()),
            ChangeNotifierProvider(create: (_) => UpdateAmenityProvider()),
            ChangeNotifierProvider(create: (_) => ReviewProvider()),
            ChangeNotifierProvider(create: (_) => ServiceListingProvider()),
            ChangeNotifierProvider(create: (_) => GetAllServiceProvider()),
            ChangeNotifierProvider(create: (_) => TouristPackageProvider()),
            ChangeNotifierProvider(create: (_) => CreateBookingProvider()),
            ChangeNotifierProvider(create: (_) => CreateDepartmentProvider()),
            ChangeNotifierProvider(create: (_) => PackageCategoryProvider()),
            ChangeNotifierProvider(create: (_) => UpdateServiceProvider()),
            ChangeNotifierProvider(create: (_) => CreateAccountProvider()),
            ChangeNotifierProvider(create: (_) => UpdateAccountProvider()),
            ChangeNotifierProvider(create: (_) => OtaPaymentsListProvider()),
            ChangeNotifierProvider(create: (_) => CreateOtaPaymentProvider()),
            ChangeNotifierProvider(create: (_) => UpdateOtaPaymentProvider()),
            ChangeNotifierProvider(
              create: (_) => CreatePackageCategoryProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => UpdatePackageCategoryProvider(),
            ),
            ChangeNotifierProvider(create: (_) => EmployeeTypeProvider()),
            ChangeNotifierProvider(create: (_) => CashbookReportPdf()),
            ChangeNotifierProvider(create: (_) => AccountBookReportPdf()),
            ChangeNotifierProvider(create: (_) => DayCashBookProvider()),
            ChangeNotifierProvider(create: (_) => AccountsListProvider()),
            ChangeNotifierProvider(create: (_) => UpdateEmployeeTypeProvider()),
            ChangeNotifierProvider(create: (_) => CreateEmployeeTypeProvider()),
            ChangeNotifierProvider(
              create: (_) => CreatePackageCategoryProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => UpdatePackageCategoryProvider(),
            ),
            ChangeNotifierProvider(
              create: (context) => RoomTypeWithPaginationProvider(),
            ),
            ChangeNotifierProvider(create: (_) => CreateRoomTypeProvider()),
            ChangeNotifierProvider(create: (_) => UpdateRoomTypeProvider()),
            ChangeNotifierProvider(create: (_) => CreateTaxProvider()),
            ChangeNotifierProvider(create: (_) => UpdateTaxProvider()),
            ChangeNotifierProvider(create: (_) => CreateEmployeeTypeProvider()),
            ChangeNotifierProvider(create: (_) => BranchListProvider()),
            ChangeNotifierProvider(create: (_) => UpdateBranchProvider()),
            ChangeNotifierProvider(create: (_) => CreateBranchProvider()),
            ChangeNotifierProvider(create: (_) => ServiceCategoryProvider()),
            ChangeNotifierProvider(create: (_) => CreateCategoryProvider()),
            ChangeNotifierProvider(create: (_) => CreateRazorpayOrderId()),
            ChangeNotifierProvider(create: (_) => CreateAddOnProvider()),
            ChangeNotifierProvider(create: (_) => RazorpayResponseProvider()),
            ChangeNotifierProvider(
              create: (_) => CreateRazorpayQrCodeProvider(),
            ),
            ChangeNotifierProvider(create: (_) => GetPaymentStatusProvider()),
            ChangeNotifierProvider(create: (_) => RazorpayResponseProvider()),
            ChangeNotifierProvider(create: (_) => UpdateCategoryProvider()),
            ChangeNotifierProvider(create: (_) => CreateServiceProvider()),
            ChangeNotifierProvider(
              create: (_) => RoomSeparatedBookingProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => GetAllRoomAvailabilityProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => OTARoomAvailabilityProvider(),
            ),
            ChangeNotifierProvider(create: (_) => UpdateFoodCategoryProvider()),
            ChangeNotifierProvider(create: (_) => CreateFoodCategoryProvider()),
            ChangeNotifierProvider(
              create: (_) => TouristPackageProviderWithPagination(),
            ),
            ChangeNotifierProvider(create: (_) => CreatePackageProvider()),
            ChangeNotifierProvider(create: (_) => UpdateDiscountProvider()),
            ChangeNotifierProvider(create: (_) => TravelAgentProvider()),
            ChangeNotifierProvider(create: (_) => CreateTAgentProvider()),
            ChangeNotifierProvider(create: (_) => RoomProvider()),
            ChangeNotifierProvider(create: (_) => CreateRoomProvider()),
            ChangeNotifierProvider(create: (_) => GetLaundryProductProvider()),
            ChangeNotifierProvider(create: (_) => LaundryServiceProvider()),
            ChangeNotifierProvider(create: (_) => LaundryProductProvider()),
            ChangeNotifierProvider(
              create: (_) => UpdateLaundryProductProvider(),
            ),
            ChangeNotifierProvider(create: (_) => UpdateRoomProvider()),
            ChangeNotifierProvider(create: (_) => AttendanceProvider()),
            ChangeNotifierProvider(create: (_) => AttendanceLookupProvider()),
            ChangeNotifierProvider(create: (context) => PayrollProvider()),
            ChangeNotifierProvider(
              create: (context) => EmployeeSalaryProvider(),
            ),
            //ChangeNotifierProvider(create: (context) => FoodBeverageProvider(),),
            ChangeNotifierProvider(create: (_) => CreateFoodItemProvider()),
            ChangeNotifierProvider(create: (_) => GetFoodItemProvider()),

            ChangeNotifierProvider(create: (_) => CreateDriverLoginProvider()),

            ChangeNotifierProvider(
              create: (context) => CreatePaymentProvider(),
            ),
            ChangeNotifierProvider(
              create: (context) => EmployeeSalaryProvider(),
            ),
            ChangeNotifierProvider(create: (_) => WebConfigProvider()),
            ChangeNotifierProvider(create: (_) => GetWebConfigProvider()),
            ChangeNotifierProvider(create: (_) => CreateVendorProvider()),
            ChangeNotifierProvider(create: (_) => GetVendorListProvider()),
            ChangeNotifierProvider(create: (_) => UpdateVendorProvider()),
            ChangeNotifierProvider(create: (_) => CreateRestaurantProvider()),
            ChangeNotifierProvider(create: (_) => UpdateRestaurantProvider()),
            ChangeNotifierProvider(create: (_) => MarkOtaSettlementProvider()),
            ChangeNotifierProvider(create: (_) => CreateOrganizationProvider()),
            ChangeNotifierProvider(create: (_) => UpdateOrganizationProvider()),
            ChangeNotifierProvider(
              create: (_) => PendingOtaSettlementProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => PendingOtaSourceSummaryProvider(),
            ),
            ChangeNotifierProvider(create: (_) => OrganizationListProvider()),
            ChangeNotifierProvider(create: (_) => ItineraryDetailsProvider()),
            ChangeNotifierProvider(
              create: (_) => UpdateItenaryDetailsProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => CreateLaundryRequestProvider(),
            ),
            ChangeNotifierProvider(create: (_) => LaundryRequestListProvider()),
            ChangeNotifierProvider(create: (_) => LaundryBillProvider()),
            ChangeNotifierProvider(create: (_) => RevenueDrillDownProvider()),
            ChangeNotifierProvider(create: (_) => LaundryDeliveryProvider()),
            ChangeNotifierProvider(create: (_) => OtaProvider()),
            ChangeNotifierProvider(create: (_) => OtaReportPdfProvider()),
            ChangeNotifierProvider(create: (_) => ArrivalReportProvider()),
            ChangeNotifierProvider(create: (_) => OTABookingReportProvider()),
            ChangeNotifierProvider(create: (_) => ArrivalReportPdf()),
            ChangeNotifierProvider(
              create: (_) => UpdatePendingAmountProvider(),
            ),
            ChangeNotifierProvider(create: (_) => AddPaymentProvider()),
            ChangeNotifierProvider(create: (_) => PurchaseByIdProvider()),
            ChangeNotifierProvider(
              create: (_) => ExpenseAmountByDateProvider(),
            ),
            ChangeNotifierProvider(create: (_) => ExpenseListByIdProvider()),
            ChangeNotifierProvider(
              create: (_) => RevenueExpenseSummaryProvider(),
            ),
            ChangeNotifierProvider<OtaReportProvider>(
              create: (_) => OtaReportProvider(),
            ),
            ChangeNotifierProvider(create: (_) => DailyIssueLogListProvider()),
            ChangeNotifierProvider(create: (_) => CreateDailyIssueProvider()),
            ChangeNotifierProvider(create: (_) => GetAllDriverLogin()),
            ChangeNotifierProvider(create: (_) => UpdateDriverLogProvider()),
            ChangeNotifierProvider(create: (_) => TaxCalculationProvider()),

            ChangeNotifierProvider(create: (_) => BookingOverviewProvider()),
            ChangeNotifierProvider(create: (_) => ForgotPasswordProvider()),
            ChangeNotifierProvider(create: (_) => ChangePasswordProvider()),
            ChangeNotifierProvider(create: (_) => SpecialRequestProvider()),
            ChangeNotifierProvider(create: (_) => BankTransactionProvider()),
            ChangeNotifierProvider(create: (_) => CashBookProvider()),
            ChangeNotifierProvider(create: (_) => AccountDashboardProvider()),
            ChangeNotifierProvider(create: (_) => DayCashBookPdfProvider()),
            ChangeNotifierProvider(
              create: (_) => AccountPaymentTrackerProvider(),
            ),
            ChangeNotifierProvider(
              create: (_) => CreatePaymentTrackerProvider(),
            ),
            ChangeNotifierProvider(create: (_) => RevenueDetailsProvider()),
            ChangeNotifierProvider(
              create: (_) => CreateLaundryVendorProvider(),
            ),
            ChangeNotifierProvider(create: (_) => LaundryVendorProvider()),
            ChangeNotifierProvider(
              create: (_) => UpdateLaundryVendorProvider(),
            ),
            ChangeNotifierProvider(create: (_) => PaymentMethodProvider()),
            ChangeNotifierProvider(
              create: (_) => CreateEditPaymentMethodProvider(),
            ),
          ],
          child: Builder(
            builder: (providerContext) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                child: MaterialApp(
                  navigatorObservers: [routeObserver],
                  debugShowCheckedModeBanner: false,
                  title: 'HMS BackOffice',
                  theme: ThemeData(
                    textTheme: GoogleFonts.instrumentSansTextTheme(
                      Theme.of(context).textTheme,
                    ),
                  ),
                  builder: (context, child) {
                    return SafeArea(top: false, bottom: true, child: child!);
                  },
                  navigatorKey: navigatorKey,
                  home: SplashScreen(),
                  routes: {
                    '/login': (context) => LoginScreen(),
                    // '/production': (context) => ProductionOverviewScreen(),
                    // '/employee': (context) => EmployeeOverviewScreen(),
                    // '/stock': (context) => MainDashboardScreen(),
                    // '/startup': (context) => const StartupScreen(),
                  },
                  supportedLocales: const [
                    Locale('en', 'GB'),
                    Locale('en', 'US'),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
