// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
// import 'package:provider/provider.dart';
// import 'package:responsive_builder/responsive_builder.dart';
// import '../../core/utils/helpers.dart';
// import '../../providers/dashboard/housekeeping_dashboard_provider.dart';
// import '../../widgets/custom/custom_appbar.dart';
// import '../../widgets/dashboard/dashboard_card.dart';
// import '../stay_view/stay_view_ui.dart';
//
// class HousekeepingDashboardScreen  extends StatefulWidget {
//   const HousekeepingDashboardScreen({super.key});
//
//   @override
//   State<HousekeepingDashboardScreen> createState() => _HousekeepingDashboardScreenState();
// }
//
// class _HousekeepingDashboardScreenState extends State<HousekeepingDashboardScreen> {
//   DateTime? _lastBackPressed;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider = context.read<HousekeepingDashboardProvider>();
//       provider.fetchHouseKeepingDashboardDetails();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizingInfo) {
//         final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//         final hkDetails = context.watch<HousekeepingDashboardProvider>().frontDeskDashboardData?.houseKeepingDetails;
//         final boards = hkDetails?.liveProgressBoards ?? [];
//         return PopScope(
//             canPop: false,
//             onPopInvoked: (didPop) async {
//               if (!didPop) {
//                 await _handleRootBack();
//               }
//             },
//             child: Scaffold(
//               extendBody: true,
//               backgroundColor: Color(0xffE2E9E2),
//               appBar: CustomAppBar(
//                 isTablet: isTablet,
//                 title: 'House Keeping Dashboard',
//               ),
//               body: Container(
//                 color:Color(0xffE2E9E2),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: <Widget>[
//                       buildDashboardCardsStatic(context),
//                       SizedBox(height: 4.h,),
//                       HoStatusOverviewCard(details: hkDetails,),
//                       MaintenanceCard(boards: boards),
//                       SizedBox(height: 10.h,),
//                     ],
//                   ),
//                 ),
//               ),
//             ) );
//       },
//     );
//   }
//
//   Widget buildDashboardCardsStatic(BuildContext context, {bool isTablet = false}) {
//     final provider = context.watch<HousekeepingDashboardProvider>();
//     final details = provider.frontDeskDashboardData?.houseKeepingDetails;
//
//     final totalRoomsToClean = details?.totalRoomsToClean ?? 0;
//     final completedCleaning = details?.completedCleaning ?? 0;
//     final completedPercentage = details?.completedPercentage ?? 0;
//     final pendingCleaning = details?.pendingCleaning ?? 0;
//     final cleaningInProgress = details?.cleaningInProgress ?? 0;
//     final notStarted = details?.notStarted ?? 0;
//     final outOfOrder = details?.outOfOrder ?? 0;
//
//     return GestureDetector(
//       onTap: () {
//         pushFast(context, StayViewScreen(fromDashboard: true), ms: 100);
//       },
//       child:  Container(
//         width: double.infinity,
//         padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 8.h),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(5.r),
//           boxShadow: [
//             BoxShadow(
//               color: const Color(0x12000000),
//               offset: const Offset(0, 4),
//               blurRadius: 32,
//               spreadRadius: 0,
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: HoDashboardCardSimple(
//                     title: "Total Rooms to Clean",
//                     value: "$totalRoomsToClean",
//                     subtitle: "Scheduled today",
//                     imagePath: "assets/images/hoda1.jpg",
//                     backgroundColor: const Color(0xFFF3F5FF),
//                     bottomBorderColor: Color(0xFF2F4DFF),
//                   ),
//                 ),
//                 SizedBox(width: 10.w),
//                 Expanded(
//                   child: HoDashboardCardSimple(
//                     title: "Completed Cleaning",
//                     value: "$completedCleaning",
//                     subtitle: "$completedPercentage% Done",
//                     imagePath: "assets/images/hoda2.jpg",
//                     backgroundColor: const Color(0xFFEAF1F0),
//                     bottomBorderColor: Color(0xFF1FA155),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 8.h,),
//             Row(
//               children: [
//                 Expanded(
//                   child: HoDashboardCardSimple(
//                     title: "Pending Cleaning",
//                     value: "$pendingCleaning",
//                     subtitle: "$cleaningInProgress In-progress "
//                         "$notStarted Not started",
//                     imagePath: "assets/images/hoda1.jpg",
//                     backgroundColor: const Color(0xFFFFF9F1),
//                     bottomBorderColor: Color(0xFFEB9C25),
//                   ),
//                 ),
//                 SizedBox(width: 10.w),
//                 Expanded(
//                   child: HoDashboardCardSimple(
//                     title: "Out of Order",
//                     value: "$outOfOrder",
//                     subtitle: "Under maintenance",
//                     imagePath: "assets/images/hoda2.jpg",
//                     backgroundColor: const Color(0xFFFFF6F5),
//                     bottomBorderColor: Color(0xFFFF725E),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Future<bool> _handleRootBack() async {
//     final now = DateTime.now();
//
//     if (_lastBackPressed == null ||
//         now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
//       _lastBackPressed = now;
//
//       ScaffoldMessenger.of(context).removeCurrentSnackBar();
//       ToastService.show(
//         context: context,
//         message: "Press again to exit the app",
//         imagePath: "assets/images/warning.png",
//       );
//
//       return false;
//     }
//     try {
//       await SystemNavigator.pop();
//     } catch (_) {}
//     return true;
//   }
//
// }
