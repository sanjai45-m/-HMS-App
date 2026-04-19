// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
// import 'package:provider/provider.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../core/utils/helpers.dart';
// import '../../models/housekeeping/housekeeping_model.dart';
// import '../../providers/booking/getall_booking_provider.dart';
// import '../../providers/housekeeping/housekeeping_provider.dart';
// import '../../widgets/custom/custom_navbar.dart';
// import '../../widgets/housekeeping/app_bar_with_tabs.dart';
// import '../../widgets/housekeeping/maintenance_card.dart';
// import '../../widgets/housekeeping/search_bar.dart';
// import '../dashboard/dashboard_screen.dart';
// import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
// import '../reservation_management/reservation_list_screen.dart';
// import '../restaurent/restaurent_order_screen.dart';
// import 'new_housekeeping_screen.dart';
//
// class HouseKeepingScreen extends StatefulWidget {
//   final bool showBackButton;
//   final bool fromAdminDashboard;
//   const HouseKeepingScreen({super.key, this.showBackButton = true,this.fromAdminDashboard = false});
//
//   @override
//   State<HouseKeepingScreen> createState() => _HouseKeepingScreenState();
// }
//
// class _HouseKeepingScreenState extends State<HouseKeepingScreen> {
//   final PageController _pageController = PageController();
//   int selectedTab = 0;
//   final Map<int, String> _searchQueries = {0: '', 1: '', 2: ''};
//   DateTime? _lastBackPressed;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _fetchHousekeepingData();
//     });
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
//
//       ToastService.showError(context, "Press Again to exit the App");
//
//       return false;
//     }
//     try {
//       await SystemNavigator.pop();
//     } catch (_) {}
//     return true;
//   }
//
//   Future<void> _fetchHousekeepingData() async {
//     final provider = Provider.of<HousekeepingProvider>(context, listen: false);
//     await provider.fetchHousekeepingDetails();
//
//     if (mounted) {
//       setState(() {});
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted && _pageController.hasClients) {
//           _pageController.jumpToPage(selectedTab);
//         }
//       });
//     }
//   }
//
//   void onTabChange(int index) {
//     setState(() => selectedTab = index);
//     _pageController.animateToPage(
//       index,
//       duration: const Duration(milliseconds: 300),
//       curve: Curves.easeInOut,
//     );
//   }
//
//   void _onSearch(String query, int tabIndex) {
//     setState(() {
//       _searchQueries[tabIndex] = query;
//     });
//
//     final provider = Provider.of<HousekeepingProvider>(context, listen: false);
//     provider.searchData(query);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<HousekeepingProvider>(
//       builder: (context, provider, child) {
//         return ResponsiveBuilder(
//           builder: (context, sizingInfo) {
//             final bool isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//             final double appBarHeight = isTablet ? 200.h : 163.h;
//             final double horizontalPadding = isTablet ? 32.w : 0.w;
//             final double verticalPadding = isTablet ? 20.h : 16.h;
//
//             return PopScope(
//               canPop: false,
//               onPopInvoked: (didPop) async {
//                 if (!didPop) {
//                   Navigator.popUntil(context, (route) => route.isFirst);
//                   pushFast(context, DashboardScreen(), ms: 100);
//                 }
//               },
//               child: Scaffold(
//                 backgroundColor: const Color(0xFFFFFFFF),
//                 bottomNavigationBar: widget.fromAdminDashboard
//                     ? null
//                     : CustomBottomNavbar(
//                   currentIndex: 3,
//                   onItemSelected: (int index) {
//                     switch (index) {
//                       case 0:
//                         if (ModalRoute.of(context)?.settings.name !=
//                             '/dashboard') {
//                           Navigator.pushAndRemoveUntil(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => const DashboardScreen(),
//                             ),
//                             (route) => false,
//                           );
//                         }
//                         break;
//                       case 1:
//                         // Navigate to reservations screen
//                         if (ModalRoute.of(context)?.settings.name !=
//                             '/reservations') {
//                           Navigator.pushAndRemoveUntil(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => const LatestReservationListScreen(),
//                             ),
//                             (route) => false,
//                           );
//                           // Fetch bookings after navigation
//                           WidgetsBinding.instance.addPostFrameCallback((_) {
//                             context
//                                 .read<BookingProvider>()
//                                 .fetchAllBookingsWithoutFilter();
//                           });
//                         }
//                         break;
//                       case 2:
//                         // // Navigate to restaurant screen
//                         if (ModalRoute.of(context)?.settings.name !=
//                             '/restaurant') {
//                           Navigator.pushAndRemoveUntil(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => const RestaurantOrdersScreen(),
//                             ),
//                             (route) => false,
//                           );
//                         }
//                         break;
//                       case 3:
//                         // Navigate to housekeeping screen
//                         if (ModalRoute.of(context)?.settings.name !=
//                             '/housekeeping') {
//                           Navigator.pushAndRemoveUntil(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => const NewHousekeepingScreen(),
//                             ),
//                             (route) => false,
//                           );
//                         }
//                         break;
//                       default:
//                         break;
//                     }
//                   },
//                 ),
//                 appBar: PreferredSize(
//                   preferredSize: Size.fromHeight(appBarHeight),
//                   child: AppBarWithTabs(
//                     selectedIndex: selectedTab,
//                     onTabChanged: onTabChange,
//                     showBackButton: widget.showBackButton,
//                     fromAdminDashboard: widget.fromAdminDashboard,
//                   ),
//                 ),
//                 body: _buildBody(
//                   provider: provider,
//                   isTablet: isTablet,
//                   horizontalPadding: horizontalPadding,
//                   verticalPadding: verticalPadding,
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildBody({
//     required HousekeepingProvider provider,
//     required bool isTablet,
//     required double horizontalPadding,
//     required double verticalPadding,
//   }) {
//     if (provider.isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }
//
//     if (provider.errorMessage != null) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               'Error: ${provider.errorMessage}',
//               style: const TextStyle(color: Colors.red),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 16.h),
//             ElevatedButton(
//               onPressed: _fetchHousekeepingData,
//               child: const Text('Retry'),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return PageView(
//       controller: _pageController,
//       onPageChanged: (index) => setState(() => selectedTab = index),
//       children: [
//         _buildTabContent(
//           data: provider.getFilteredDataForTab(0),
//           allData: provider.getAllDataForTab(0),
//           tabIndex: 0,
//           tabName: 'Maintenance',
//           color: const Color(0xFF2F80ED),
//           showIssueBox: true,
//           horizontalPadding: horizontalPadding,
//           verticalPadding: verticalPadding,
//           isTablet: isTablet,
//         ),
//
//         _buildTabContent(
//           data: provider.getFilteredDataForTab(1),
//           allData: provider.getAllDataForTab(1),
//           tabIndex: 1,
//           tabName: 'Dirty',
//           color: const Color(0xFFE13535),
//           showIssueBox: false,
//           horizontalPadding: horizontalPadding,
//           verticalPadding: verticalPadding,
//           isTablet: isTablet,
//         ),
//
//         // 🟢 Cleaning Tab
//         _buildTabContent(
//           data: provider.getFilteredDataForTab(2),
//           allData: provider.getAllDataForTab(2),
//           tabIndex: 2,
//           tabName: 'Cleaning',
//           color: const Color(0xFF1FA155),
//           showIssueBox: true,
//           horizontalPadding: horizontalPadding,
//           verticalPadding: verticalPadding,
//           isTablet: isTablet,
//         ),
//       ],
//     );
//   }
//
//   Widget _buildTabContent({
//     required List<HousekeepingData> data,
//     required List<HousekeepingData> allData,
//     required int tabIndex,
//     required String tabName,
//     required Color color,
//     required bool showIssueBox,
//     required double horizontalPadding,
//     required double verticalPadding,
//     required bool isTablet,
//   }) {
//     final bool hasSearchQuery = _searchQueries[tabIndex]?.isNotEmpty ?? false;
//     final List<HousekeepingData> displayData = hasSearchQuery ? data : allData;
//
//     if (displayData.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               hasSearchQuery
//                   ? 'No rooms found for "${_searchQueries[tabIndex]}"'
//                   : 'No rooms available',
//               style: const TextStyle(
//                 fontSize: 13,
//                 color: Colors.black,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             if (hasSearchQuery) ...[
//               SizedBox(height: 16.h),
//               ElevatedButton(
//                 onPressed: () {
//                   _onSearch('', tabIndex);
//                 },
//                 child: const Text('Clear Search'),
//               ),
//             ],
//           ],
//         ),
//       );
//     }
//
//     return Padding(
//       padding: EdgeInsets.symmetric(
//         horizontal: horizontalPadding,
//         vertical: verticalPadding,
//       ),
//       child: Column(
//         children: [
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 15.0),
//             child: SearchBarWidget(
//               initialValue: _searchQueries[tabIndex] ?? '',
//               onSearch: (query) => _onSearch(query, tabIndex),
//             ),
//           ),
//           SizedBox(height: isTablet ? 16.h : 12.h),
//           Expanded(
//             child: ListView.separated(
//               itemCount: displayData.length,
//               separatorBuilder: (_, __) =>
//                   SizedBox(height: isTablet ? 4.h : 2.h),
//               itemBuilder: (context, index) {
//                 final item = displayData[index];
//                 return Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 15.0),
//                   child: MaintenanceCard(
//                     title: 'Room ${item.roomNumber}',
//                     roomLabel: 'Room ${item.roomNumber}',
//                     issueSummary: item.specialInstructions,
//                     reporterName: item.reportedBy,
//                     reportedAt: item.formattedDate,
//                     roomColor: item.statusColor,
//                     roomIcon: item.statusIcon,
//                     showIssueBox: showIssueBox,
//                     houseKeepingAndMaintanceId: item.houseKeepingAndMaintanceId
//                         .toString(),
//                     onRefresh: _fetchHousekeepingData,
//                     cleaningStatus: item.cleaningStatus,
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }
// }
