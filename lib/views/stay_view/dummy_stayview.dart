// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hms_backoffice/views/stay_view/stay_view_details/stay_view_details_screen.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../core/utils/helpers.dart';
// import '../../core/utils/permission_helper.dart';
// import '../../models/stay_view/stay_view_model.dart';
// import '../../providers/dashboard/dashboard_provider.dart';
// import '../../providers/stay_view/stay_view_provider.dart';
// import '../../widgets/custom/gradient_app_bar.dart';
// import '../menu/menu_screen.dart';
// import '../new_reservation/direct_walk_in_screen.dart';
//
// class StayViewscreen extends StatefulWidget {
//   final String? initialFilter;
//   final bool fromDashboard;
//   final bool fromOccupancy;
//   final bool fromFrontDesk;
//   final bool fromAdminDashboard;
//   final DateTime? initialDate;
//
//   const StayViewscreen({
//     super.key,
//     this.fromDashboard = false,
//     this.fromOccupancy = false,
//     this.fromFrontDesk = false,
//     this.fromAdminDashboard = false,
//     this.initialFilter,
//     this.initialDate,
//   });
//
//   @override
//   State<StayViewscreen> createState() => _StayViewScreenState();
// }
//
// class _StayViewScreenState extends State<StayViewscreen> {
//   Map<String, bool> _isExpanded = {};
//   String _searchQuery = '';
//   DateTime _selectedDate = DateTime.now();
//   String? _selectedRoomStatus;
//   String? _selectedRoomType;
//   bool _isSearching = false;
//   final TextEditingController _searchController = TextEditingController();
//   bool _canCreate = false;
//
//   @override
//   void initState() {
//     super.initState();
//     if (widget.initialDate != null) {
//       _selectedDate = DateTime(
//         widget.initialDate!.year,
//         widget.initialDate!.month,
//         widget.initialDate!.day,
//       );
//     }
//     if (widget.initialFilter != null) {
//       if (widget.initialFilter == 'VIP') {
//         _selectedRoomStatus = null;
//       } else {
//         _selectedRoomStatus = _mapDashboardFilterToRoomStatus(widget.initialFilter!);
//       }
//     }
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadStayViewData();
//       // _applyInitialFilter();
//     });
//     _loadPermissions();
//   }
//
//   Future<void> _loadPermissions() async {
//     try {
//       final canWrite = await PermissionHelper.canWrite("stayview");
//       if (!mounted) return;
//       setState(() {
//         _canCreate = canWrite;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _canCreate = false);
//     }
//   }
//
//   void _applyInitialFilter() {
//     if (widget.initialFilter != null) {
//       setState(() {
//         if (widget.initialFilter == 'VIP') {
//           _selectedRoomStatus = null;
//         } else {
//           _selectedRoomStatus = _mapDashboardFilterToRoomStatus(
//             widget.initialFilter!,
//           );
//         }
//       });
//     }
//   }
//
//   String? _mapDashboardFilterToRoomStatus(String dashboardFilter) {
//     final Map<String, String> filterMap = {
//       'Occupied': 'Occupied',
//       'Available': 'Clean',
//       'Reserved': 'Reserved',
//       'Dirty': 'Dirty',
//       'Maintenance': 'Maintenance',
//     };
//
//     return filterMap[dashboardFilter]  ?? dashboardFilter;
//   }
//
//   bool get _shouldGroupByCheckout {
//     return widget.fromDashboard &&
//         widget.initialFilter == 'Occupied' &&
//         _selectedRoomStatus?.toLowerCase() == 'occupied';
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   void _loadStayViewData() {
//     final provider = Provider.of<StayViewProvider>(context, listen: false);
//     provider.fetchStayView(date: _selectedDate).then((success) {
//       if (success && provider.roomTypes != null) {
//         final roomTypes = provider.roomTypes!;
//         _isExpanded.clear();
//
//         for (var roomType in roomTypes) {
//           _isExpanded[roomType.roomTypeName] = true;
//         }
//         setState(() {});
//       }
//     });
//   }
//
//   Widget _buildOccupancyEmptyMessage(String text, bool isTablet) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 40.h),
//       child: Center(
//         child: Text(
//           text,
//           style: TextStyle(
//             fontSize: isTablet ? 9.sp : 14.sp,
//             fontWeight: FontWeight.w500,
//             color: Colors.black54,
//           ),
//         ),
//       ),
//     );
//   }
//
//
//   void _toggleExpansion(String title) {
//     setState(() {
//       _isExpanded[title] = !(_isExpanded[title] ?? true);
//     });
//   }
//
//   void _previousDay() {
//     setState(() {
//       _selectedDate = _selectedDate.subtract(const Duration(days: 1));
//     });
//     _loadStayViewData();
//   }
//
//   void _nextDay() {
//     setState(() {
//       _selectedDate = _selectedDate.add(const Duration(days: 1));
//     });
//     _loadStayViewData();
//   }
//
//   void _toggleSearch() {
//     setState(() {
//       _isSearching = !_isSearching;
//       if (!_isSearching) {
//         _searchQuery = '';
//       }
//     });
//   }
//   //
//
//   Future<void> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2101),
//       initialEntryMode: DatePickerEntryMode.calendarOnly,
//       useRootNavigator: false,
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: const ColorScheme.light(
//               primary: Color(0xFF567A3F),
//               onPrimary: Colors.white,
//               onSurface: Colors.black,
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );
//     if (picked != null && picked != _selectedDate) {
//       setState(() {
//         _selectedDate = picked;
//       });
//       _loadStayViewData();
//     }
//   }
//
//   List<String> _getUniqueRoomStatuses(StayViewProvider provider) {
//     if (provider.roomTypes == null) return [];
//     final Set<String> statuses = {};
//     for (var roomType in provider.roomTypes!) {
//       for (var room in roomType.styViwRoomDetails) {
//         final status = room.roomStatus.trim();
//         if (status.isNotEmpty) {
//           statuses.add(status);
//         }
//       }
//     }
//     return statuses.toList()..sort();
//   }
//
//   (
//   Color bgColor,
//   Color sideColor,
//   String statusTagText,
//   Color statusTagTextColor,
//   Color statusTagBgColor,
//   bool showGuest,
//   )
//   _getRoomStatusStyle(RoomDetail room) {
//     final statusLower = room.roomStatus.trim().toLowerCase();
//     final hasGuest = room.reservation?.customerDetailDto != null;
//
//     if (statusLower.contains('dirty')) {
//       return (
//       const Color(0xFFFFECEC),
//       const Color(0xFFD32F2F),
//       'Dirty Room',
//       const Color(0xFFD32F2F),
//       const Color(0xFFFEE8E8),
//       false,
//       );
//     } else if (statusLower.contains('maintenance')) {
//       return (
//       const Color(0xFFFFF5E0),
//       const Color(0xFFCC8500),
//       'In Maintenance',
//       const Color(0xFFCC8500),
//       const Color(0xFFFEE5C2),
//       false,
//       );
//     } else if (statusLower.contains('available') ||
//         statusLower.contains('clean')) {
//       return (
//       const Color(0xFFEFFAF2),
//       const Color(0xFF2E7D32),
//       'Ready for Booking',
//       const Color(0xFF2E7D32),
//       const Color(0xFFECFFF1),
//       false,
//       );
//     } else if (statusLower.contains('occupied')) {
//       return (
//       Colors.transparent,
//       const Color(0xFF0066CC),
//       '',
//       Colors.transparent,
//       Colors.transparent,
//       true,
//       );
//     } else if (statusLower.contains('reserved')) {
//       return (
//       const Color(0xFFF6F3FF),
//       const Color(0xFF7B1FA2),
//       '',
//       Colors.transparent,
//       Colors.transparent,
//       true,
//       );
//     }
//     return (
//     const Color(0xFFEFFAF2),
//     const Color(0xFF2E7D32),
//     'Ready for Booking',
//     const Color(0xFF2E7D32),
//     const Color(0xFFECFFF1),
//     false,
//     );
//   }
//
//   Widget _buildRoomCard(RoomDetail room, RoomType roomType) {
//     final (
//     bgColor,
//     sideColor,
//     statusTagText,
//     statusTagTextColor,
//     statusTagBgColor,
//     showGuest,
//     ) = _getRoomStatusStyle(
//       room,
//     );
//     final guestName =
//         room.reservation?.customerDetailDto.customerName ?? 'Guest';
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     final bool isVipGuest =
//         room.reservation?.overAllBookingDetails.isVipGuest == true;
//
//     Widget buildStatusTag() {
//       if (showGuest) {
//         Color statusColor = _getSideColorByStatus(room.roomStatus);
//         return Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Image.asset(
//               'assets/images/occpied.png',
//               width: isTablet ? 10.w : 12.w,
//               height: isTablet ? 10.h : 12.h,
//               color: statusColor,
//             ),
//             SizedBox(width: 4.w),
//             Flexible(
//               child: Text(
//                 guestName,
//                 style: TextStyle(
//                   fontWeight: FontWeight.w600,
//                   fontSize: isTablet ? 8.sp : 11.sp,
//                   color: Colors.black87,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         );
//       } else {
//         String status = room.roomStatus.trim().toLowerCase();
//         Map<String, dynamic> statusConfig = {
//           'clean': {
//             'image': 'assets/images/cleans.png',
//             'borderColor': Color(0xFFEBFAF2),
//             'textColor': const Color(0xFF1F7A3D),
//           },
//           'occupied': {
//             'image': 'assets/images/occpied.png',
//             'borderColor': const Color(0xFFDEE7FF),
//             'textColor': const Color(0xFF6B31B5),
//           },
//           'dirty': {
//             'image': 'assets/images/dirt.png',
//             'borderColor': const Color(0xFFFFDCDC),
//             'textColor': const Color(0xFFD70015),
//           },
//           'maintenance': {
//             'image': 'assets/images/maintane.png',
//             'borderColor': const Color(0xFFFFEDD4),
//             'textColor': const Color(0xFFC93400),
//           },
//         };
//         String matchedStatus = statusConfig.keys.firstWhere(
//               (key) => status.contains(key),
//           orElse: () => 'clean',
//         );
//
//         var config = statusConfig[matchedStatus]!;
//         return CustomPaint(
//           painter: PartialLeftBorderPainter(
//             color: config['textColor'],
//             strokeWidth: 1.2,
//             borderRadius: 5,
//           ),
//           child: Container(
//             padding: EdgeInsets.symmetric(vertical: 3.h, horizontal: 8.w),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(5.r),
//               gradient: LinearGradient(
//                 begin: Alignment.centerLeft,
//                 end: Alignment.centerRight,
//                 colors: [
//                   Colors.white,
//                   config['borderColor'].withOpacity(0.25),
//                   config['borderColor'].withOpacity(0.5),
//                 ],
//                 stops: const [0.0, 0.4, 1.0],
//               ),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Image.asset(
//                   config['image'],
//                   width: isTablet ? 10.w : 12.w,
//                   height: isTablet ? 10.h : 12.h,
//                 ),
//                 SizedBox(width: 3.w),
//                 Text(
//                   statusTagText,
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: isTablet ? 7.sp : 9.5.sp,
//                     color: config['textColor'],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       }
//     }
//
//     return GestureDetector(
//       onTap: () {
//         showReservationBottomSheet(
//           context,
//           room: room,
//           roomType: roomType,
//           canCreate: _canCreate,
//         );
//       },
//       child: Padding(
//         padding: isTablet
//             ? const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 8.0)
//             : const EdgeInsets.all(0),
//         child: Container(
//           height: isTablet ? 50.h : 1.h,
//           padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
//           decoration: BoxDecoration(
//             border: Border(
//               left: BorderSide(
//                 color: _getSideColorByStatus(room.roomStatus),
//                 width: 5.w,
//               ),
//             ),
//             borderRadius: BorderRadius.all(Radius.circular(8.r)),
//             gradient: room.roomStatus.trim().toLowerCase().contains('dirty')
//                 ? const LinearGradient(
//               colors: [Color(0xFFFFFFFF), Color(0xFFFFDCDC)],
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//             )
//                 : room.roomStatus.trim().toLowerCase().contains('occupied')
//                 ? const LinearGradient(
//               colors: [Color(0xFFFFFFFF), Color(0xFFDEE7FF)],
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//             )
//                 : room.roomStatus.trim().toLowerCase().contains('reserved')
//                 ? const LinearGradient(
//               colors: [Color(0xFFFFFFFF), Color(0xFFEBDBFF)],
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//             )
//                 : room.roomStatus.trim().toLowerCase().contains('clean')
//                 ? const LinearGradient(
//               colors: [Color(0xFFFFFFFF), Color(0xFFEBFAF2)],
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//             )
//                 : room.roomStatus.trim().toLowerCase().contains('maintenance')
//                 ? const LinearGradient(
//               colors: [Color(0xFFFFFFFF), Color(0xFFFFEDD4)],
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//             )
//                 : null,
//           ),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.spaceAround,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(
//                           children: [
//                             Text(
//                               room.roomNumber,
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: isTablet ? 8.sp : 12.sp,
//                                 color: Colors.black,
//                               ),
//                             ),
//                             if (room
//                                 .reservation
//                                 ?.overAllBookingDetails
//                                 .isVipGuest ==
//                                 true)
//                               Padding(
//                                 padding: EdgeInsets.only(left: 4.w),
//                                 child: Image.asset(
//                                   'assets/images/vip.png',
//                                   width: isTablet ? 10.w : 14.w,
//                                   height: isTablet ? 10.h : 14.h,
//                                 ),
//                               ),
//                           ],
//                         ),
//
//                         GestureDetector(
//                           onTap: () {
//                             showReservationBottomSheet(
//                               context,
//                               room: room,
//                               roomType: roomType,
//                               canCreate: _canCreate,
//                             );
//                           },
//                           child: Icon(
//                             Icons.more_vert,
//                             size: isTablet ? 10.sp : 17.sp,
//                             color: Colors.black87,
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (room.houseKeepingDetails.isNotEmpty &&
//                         room.houseKeepingDetails.first.isMaintance &&
//                         room.houseKeepingDetails.first.specialInstructions != null &&
//                         room.houseKeepingDetails.first.specialInstructions!.trim().isNotEmpty)
//                       Text(
//                         room.houseKeepingDetails.first.specialInstructions!,
//                         style: TextStyle(
//                           fontWeight: FontWeight.w500,
//                           fontSize: isTablet ? 6.5.sp : 9.7.sp,
//                           color: const Color(0xFF9299A4),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     Text(
//                       roomType.roomTypeName.length > 25
//                           ? '${roomType.roomTypeName.substring(0, 25)}...'
//                           : roomType.roomTypeName,
//                       style: TextStyle(
//                         fontWeight: FontWeight.w500,
//                         fontSize: isTablet ? 8.sp : 10.sp,
//                         color: Colors.black54,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 1,
//                       softWrap: false,
//                     ),
//                     buildStatusTag(),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   bool _isSameDay(DateTime a, DateTime b) {
//     return a.year == b.year && a.month == b.month && a.day == b.day;
//   }
//
//   String _getCheckoutGroup(RoomDetail room) {
//     final checkoutDate = room.reservation!.roomDetail.checkOutDate;
//
//     final baseDate = DateTime(
//       _selectedDate.year,
//       _selectedDate.month,
//       _selectedDate.day,
//     );
//
//     final tomorrow = baseDate.add(const Duration(days: 1));
//
//     if (_isSameDay(checkoutDate, baseDate)) {
//       return 'Today Checkout';
//     } else if (_isSameDay(checkoutDate, tomorrow)) {
//       return 'Tomorrow Checkout';
//     }
//     return 'Later Checkout';
//   }
//
//   Future<void> _onRefresh() async {
//     final provider = Provider.of<StayViewProvider>(context, listen: false);
//     await provider.fetchStayView(date: _selectedDate);
//
//     if (!mounted) return;
//
//     if (provider.roomTypes != null) {
//       _isExpanded.clear();
//       for (var roomType in provider.roomTypes!) {
//         _isExpanded[roomType.roomTypeName] = true;
//       }
//       setState(() {});
//     }
//   }
//
//   String _getOccupancyGroup(RoomDetail room) {
//     final roomDetail = room.reservation!.roomDetail;
//
//     final selected = DateTime(
//       _selectedDate.year,
//       _selectedDate.month,
//       _selectedDate.day,
//     );
//
//     final checkIn = DateTime(
//       roomDetail.checkInDate.year,
//       roomDetail.checkInDate.month,
//       roomDetail.checkInDate.day,
//     );
//
//     final checkOut = DateTime(
//       roomDetail.checkOutDate.year,
//       roomDetail.checkOutDate.month,
//       roomDetail.checkOutDate.day,
//     );
//
//     if (checkIn.isAtSameMomentAs(selected)) {
//       return 'Today Checked In';
//     }
//
//     if (checkIn.isBefore(selected) && checkOut.isAfter(selected)) {
//       return 'Stayover';
//     }
//
//     return '';
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizing) {
//         final screenWidth = MediaQuery.of(context).size.width;
//         final bool isTablet = ScreenUtil().screenWidth > 600;
//
//         return PopScope(
//           canPop: false,
//           onPopInvoked: (didPop) async {
//             if (didPop) return;
//
//             if (widget.fromDashboard) {
//               await handleBackAction(context, BackAction.pop);
//             } else if (widget.fromFrontDesk) {
//               await handleBackAction(
//                 context,
//                 BackAction.goToFrontDeskDashboard,
//               );
//             } else if (widget.fromOccupancy) {
//               await handleBackAction(context, BackAction.pop);
//             }else if (widget.fromAdminDashboard) {
//               await pushFast(
//                 context,
//                 MenuScreen(),
//                 ms: 100,
//                 useRootNavigator: true,
//               );
//             } else {
//               await handleBackAction(context, BackAction.goToMenu);
//             }
//           },
//           child: Scaffold(
//             backgroundColor: Color(0xFFF6F6F6),
//             appBar: GradientAppBar(
//               title: 'Stay View',
//               showHelper: true,
//               onHelperPressed: () {},
//               onBack: () async {
//                 if (widget.fromDashboard) {
//                   await handleBackAction(context, BackAction.pop);
//                 } else if (widget.fromFrontDesk) {
//                   await handleBackAction(
//                     context,
//                     BackAction.goToFrontDeskDashboard,
//                   );
//                 } else if (widget.fromOccupancy) {
//                   await handleBackAction(context, BackAction.pop);
//                 }else if (widget.fromAdminDashboard) {
//                   await pushFast(
//                     context,
//                     MenuScreen(),
//                     ms: 100,
//                     useRootNavigator: true,
//                   );
//                 } else {
//                   await handleBackAction(context, BackAction.goToMenu);
//                 }
//               },
//             ),
//             body: Consumer<StayViewProvider>(
//               builder: (context, provider, child) {
//                 final Map<String, int> roomStatusCounts = {};
//                 if (provider.roomTypes != null) {
//                   for (var roomType in provider.roomTypes!) {
//                     for (var room in roomType.styViwRoomDetails) {
//                       final status = room.roomStatus.trim();
//                       roomStatusCounts[status] =
//                           (roomStatusCounts[status] ?? 0) + 1;
//                     }
//                   }
//                 }
//
//                 int occupiedCount = 0;
//                 int stayOverCount = 0;
//
//                 if (widget.fromOccupancy && provider.roomTypes != null) {
//                   for (final roomType in provider.roomTypes!) {
//                     for (final room in roomType.styViwRoomDetails) {
//                       final status = room.roomStatus.trim().toLowerCase();
//                       if (!status.contains('occupied')) continue;
//
//                       occupiedCount++;
//
//                       final roomDetail = room.reservation?.roomDetail;
//                       if (roomDetail == null) continue;
//
//                       final checkIn = DateTime(roomDetail.checkInDate.year, roomDetail.checkInDate.month, roomDetail.checkInDate.day,);
//                       final checkOut = DateTime(roomDetail.checkOutDate.year, roomDetail.checkOutDate.month, roomDetail.checkOutDate.day,);
//                       final selected = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day,);
//
//                       if (checkIn.isBefore(selected) && checkOut.isAfter(selected)) {
//                         stayOverCount++;
//                       }
//                     }
//                   }
//                 }
//                 final uniqueRoomStatuses = _getUniqueRoomStatuses(provider);
//                 String? effectiveSelectedRoomStatus = _selectedRoomStatus;
//                 if (effectiveSelectedRoomStatus != null && !uniqueRoomStatuses.contains(effectiveSelectedRoomStatus)) {
//                   effectiveSelectedRoomStatus = null;
//                 }
//                 final bool showCheckoutGrouping = _shouldGroupByCheckout;
//
//                 return GestureDetector(
//                     onTap: () => FocusScope.of(context).unfocus(),
//                     behavior: HitTestBehavior.opaque,
//                     child: RefreshIndicator(
//                       color: const Color(0xFF75985E),
//                       onRefresh: _onRefresh,
//                       child: CustomScrollView(
//                         slivers: [
//                           SliverToBoxAdapter(
//                             child: Container(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 14.w,
//                                 vertical: isTablet ? 4.h : 6.h,
//                               ),
//                               color: Colors.white,
//                               child: Column(
//                                 children: [
//                                   Padding(
//                                     padding: EdgeInsets.only(bottom: 8.h),
//                                     child: TextField(
//                                       key: const ValueKey('search_field'),
//                                       controller: _searchController,
//                                       onChanged: (value) {
//                                         setState(() {
//                                           _searchQuery = value;
//                                         });
//                                       },
//                                       textInputAction: TextInputAction.search,
//                                       autofocus: false,
//                                       decoration: InputDecoration(
//                                         isDense: true,
//                                         hintText: 'Search room or guest...',
//                                         hintStyle: TextStyle(
//                                           color: Colors.black,
//                                           fontSize: isTablet ? 8.sp : 12.5.sp,
//                                         ),
//                                         prefixIcon: Padding(
//                                           padding: EdgeInsets.all(10.w),
//                                           child: Image.asset(
//                                             'assets/images/search_green.png',
//                                             width: isTablet ? 16.w : 18.w,
//                                             height: isTablet ? 16.h : 18.h,
//                                           ),
//                                         ),
//                                         suffixIcon: _searchQuery.isEmpty
//                                             ? null
//                                             : IconButton(
//                                           splashRadius: 20,
//                                           padding: EdgeInsets.zero,
//                                           icon: Image.asset(
//                                             'assets/images/resclose.png',
//                                             width: isTablet ? 10.w : 20.w,
//                                             height: isTablet ? 10.h : 20.h,
//                                             fit: BoxFit.contain,
//                                             color: Colors.black,
//                                           ),
//                                           onPressed: () {
//                                             _searchController.clear();
//                                             setState(() {
//                                               _searchQuery = '';
//                                               _isSearching = false;
//                                             });
//                                             FocusScope.of(context).unfocus();
//                                           },
//                                         ),
//                                         border: OutlineInputBorder(
//                                           borderRadius: BorderRadius.circular(8.r),
//                                           borderSide: BorderSide(
//                                             color: Color(0xFFEAECF0),
//                                           ),
//                                         ),
//                                         enabledBorder: OutlineInputBorder(
//                                           borderRadius: BorderRadius.circular(8.r),
//                                           borderSide: BorderSide(
//                                             color: Color(0xFFEAECF0),
//                                           ),
//                                         ),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderRadius: BorderRadius.circular(8.r),
//                                           borderSide: BorderSide(
//                                             color: Color(0xFFEAECF0),
//                                           ),
//                                         ),
//                                         contentPadding: EdgeInsets.symmetric(
//                                           vertical: isTablet ? 4.h : 8.h,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   IntrinsicHeight(
//                                     child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.start,
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment.stretch,
//                                       children: [
//                                         Container(
//                                           decoration: BoxDecoration(
//                                             color: Color(0xFFFAFAFA),
//                                             border: Border.all(
//                                               color: Color(0xFFEAECF0),
//                                             ),
//                                             borderRadius: BorderRadius.circular(
//                                               isTablet ? 4.r : 8.r,
//                                             ),
//                                           ),
//                                           height: isTablet ? 30.h : 33.h,
//                                           child: IconButton(
//                                             padding: EdgeInsets.zero,
//                                             onPressed: _previousDay,
//                                             icon: Icon(
//                                               Icons.arrow_back,
//                                               size: isTablet ? 8.sp : 15.sp,
//                                               color: Colors.black,
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(width: 8.w),
//                                         InkWell(
//                                           onTap: () => _selectDate(context),
//                                           child: Container(
//                                             padding: EdgeInsets.symmetric(
//                                               horizontal: 10.w,
//                                             ),
//                                             decoration: BoxDecoration(
//                                               border: Border.all(
//                                                 color: Color(0xFFEAECF0),
//                                               ),
//                                               color: Color(0xFFFAFAFA),
//                                               borderRadius: BorderRadius.circular(
//                                                 isTablet ? 4.r : 8.r,
//                                               ),
//                                             ),
//                                             height: 30.h,
//                                             child: Row(
//                                               children: [
//                                                 Image.asset(
//                                                   'assets/images/calendar.png',
//                                                   width: isTablet ? 10.w : 13.w,
//                                                   height: isTablet ? 10.h : 13.h,
//                                                   color: Colors.black,
//                                                 ),
//                                                 SizedBox(width: 4.w),
//                                                 Text(
//                                                   DateFormat(
//                                                     'MMM d, yyyy',
//                                                   ).format(_selectedDate),
//                                                   style: TextStyle(
//                                                     fontWeight: FontWeight.w600,
//                                                     fontSize: isTablet
//                                                         ? 7.sp
//                                                         : 11.sp,
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(width: 8.w),
//                                         Container(
//                                           decoration: BoxDecoration(
//                                             color: Color(0xFFFAFAFA),
//                                             border: Border.all(
//                                               color: Color(0xFFEAECF0),
//                                             ),
//                                             borderRadius: BorderRadius.circular(
//                                               isTablet ? 4.r : 8.r,
//                                             ),
//                                           ),
//                                           height: isTablet ? 30.h : 33.h,
//                                           child: IconButton(
//                                             padding: EdgeInsets.zero,
//                                             onPressed: _nextDay,
//                                             icon: Icon(
//                                               Icons.arrow_forward,
//                                               color: Colors.black,
//                                               size: isTablet ? 8.sp : 15.sp,
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(width: 10.w),
//
//                                         SizedBox(
//                                           width: 90.w,
//                                           child: DropdownButtonHideUnderline(
//                                             child: DropdownButton2<String?>(
//                                               value: effectiveSelectedRoomStatus,
//                                               hint: Text(
//                                                 'Status by',
//                                                 style: TextStyle(
//                                                   fontSize: isTablet ? 7.sp : 10.sp,
//                                                   color: Colors.black,
//                                                 ),
//                                               ),
//                                               onChanged: (String? newValue) {
//                                                 setState(() {
//                                                   _selectedRoomStatus = newValue;
//                                                 });
//                                               },
//                                               customButton: Container(
//                                                 padding: EdgeInsets.symmetric(
//                                                   horizontal: 8.w,
//                                                 ),
//                                                 height: isTablet ? 28.h : 33.h,
//                                                 decoration: BoxDecoration(
//                                                   color: const Color(0xFFFAFAFA),
//                                                   border: Border.all(
//                                                     color: const Color(0xFFEAECF0),
//                                                   ),
//                                                   borderRadius:
//                                                   BorderRadius.circular(
//                                                     isTablet ? 4.r : 8.r,
//                                                   ),
//                                                 ),
//                                                 child: Row(
//                                                   children: [
//                                                     Expanded(
//                                                       child: Text(
//                                                         effectiveSelectedRoomStatus ??
//                                                             'Status by',
//                                                         style: TextStyle(
//                                                           fontSize: isTablet
//                                                               ? 7.sp
//                                                               : 10.sp,
//                                                           color: Colors.black,
//                                                         ),
//                                                         overflow:
//                                                         TextOverflow.ellipsis,
//                                                       ),
//                                                     ),
//                                                     const Icon(
//                                                       Icons.keyboard_arrow_down,
//                                                       size: 16,
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               items:widget.fromOccupancy?[]: [DropdownMenuItem<String?>(
//                                                 value: null,
//                                                 child: Text(
//                                                   'All Status',
//                                                   style: TextStyle(
//                                                     color: Colors.black,
//                                                     fontSize: isTablet
//                                                         ? 7.sp
//                                                         : 10.sp,
//                                                   ),
//                                                 ),
//                                               ),
//                                                 ...uniqueRoomStatuses.map<DropdownMenuItem<String?>>((String value) {
//                                                   return DropdownMenuItem<String?>(
//                                                     value: value,
//                                                     child: Text(
//                                                       value,
//                                                       style: TextStyle(
//                                                         color: Colors.black,
//                                                         fontSize: isTablet
//                                                             ? 7.sp
//                                                             : 11.sp,
//                                                       ),
//                                                     ),
//                                                   );
//                                                 }).toList(),
//                                               ],
//                                               dropdownStyleData: DropdownStyleData(
//                                                 maxHeight: 250.h,
//                                                 width: 140.w,
//                                                 decoration: BoxDecoration(
//                                                   borderRadius:
//                                                   BorderRadius.circular(
//                                                     isTablet ? 4.r : 5.r,
//                                                   ),
//                                                   color: Colors.white,
//                                                 ),
//                                                 offset: const Offset(0, -5),
//                                                 elevation: 8,
//                                                 scrollbarTheme: ScrollbarThemeData(
//                                                   radius: const Radius.circular(40),
//                                                   thickness: MaterialStateProperty.all<double>(6),
//                                                   thumbVisibility: MaterialStateProperty.all<bool>(true),
//                                                 ),
//                                               ),
//                                               menuItemStyleData:
//                                               const MenuItemStyleData(height: 40,),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   SizedBox(height: 2.h),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           if (provider.roomTypes != null &&
//                               provider.roomTypes!.isNotEmpty )
//                             SliverToBoxAdapter(
//                               child:   Padding(
//                                 padding: EdgeInsets.symmetric(
//                                   horizontal: 10.w,
//                                   vertical: 3.h,
//                                 ),
//                                 child: SingleChildScrollView(
//                                   scrollDirection: Axis.horizontal,
//                                   child: Row(
//                                     children: [
//                                       Padding(
//                                         padding: EdgeInsets.only(right: 8.w),
//                                         child: ChoiceChip(
//                                           label: Text(
//                                             'All',
//                                             style: TextStyle(
//                                               color: _selectedRoomType == null
//                                                   ? Colors.white
//                                                   : Colors.black,
//                                               fontSize: isTablet ? 8.sp : 12.sp,
//                                             ),
//                                           ),
//                                           selected: _selectedRoomType == null,
//                                           showCheckmark: false,
//                                           onSelected: (selected) {
//                                             if (selected) {
//                                               setState(() {
//                                                 _selectedRoomType = null;
//                                                 _isExpanded.keys.forEach((key) {
//                                                   _isExpanded[key] = true;
//                                                 });
//                                               });
//                                             }
//                                           },
//                                           selectedColor: Color(0xFFE26628),
//                                           backgroundColor: Colors.white,
//                                           shape: StadiumBorder(
//                                             side: BorderSide(color: Colors.white),
//                                           ),
//                                         ),
//                                       ),
//                                       ...provider.roomTypes!.map((roomType) {
//                                         final roomTypeName = roomType.roomTypeName;
//                                         return Padding(
//                                           padding: EdgeInsets.only(right: 8.w),
//                                           child: ChoiceChip(
//                                             showCheckmark: false,
//                                             label: Text(
//                                               roomTypeName,
//                                               style: TextStyle(
//                                                 color:
//                                                 _selectedRoomType ==
//                                                     roomTypeName
//                                                     ? Colors.white
//                                                     : Colors.black,
//                                                 fontSize: isTablet ? 8.sp : 12.sp,
//                                               ),
//                                             ),
//                                             selected:
//                                             _selectedRoomType == roomTypeName,
//                                             onSelected: (selected) {
//                                               setState(() {
//                                                 if (selected) {
//                                                   _selectedRoomType = roomTypeName;
//                                                   _isExpanded.keys.forEach((key) {
//                                                     _isExpanded[key] =
//                                                         key == roomTypeName;
//                                                   });
//                                                 }
//                                               });
//                                             },
//                                             selectedColor: Color(0xFFE26628),
//                                             backgroundColor: Colors.white,
//                                             shape: StadiumBorder(
//                                               side: BorderSide(color: Colors.white),
//                                             ),
//                                           ),
//                                         );
//                                       }).toList(),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           if (provider.isLoading)
//                           SliverToBoxAdapter(
//                             child: Padding(
//                               padding: EdgeInsets.symmetric(vertical: 24.h),
//                               child: Center(
//                                 child: SizedBox(
//                                   width: 28.w,
//                                   height: 28.w,
//                                   child: const CircularProgressIndicator(),
//                                 ),
//                               ),
//                             )
//                           )
//                           else if (provider.roomTypes == null || provider.roomTypes!.isEmpty)
//                           SliverToBoxAdapter(
//                             child:  Padding(
//                               padding: EdgeInsets.symmetric(vertical: 24.h),
//                               child: Center(
//                                 child: Text(
//                                   'No data available for ${DateFormat('MMM d, yyyy').format(_selectedDate)}',
//                                   style: TextStyle(
//                                     fontSize: isTablet ? 8.sp : 14.sp,
//                                     color: Colors.black54,
//                                   ),
//                                 ),
//                               ),
//                             )
//                           )
//                           else if (widget.fromOccupancy && occupiedCount == 0)
//                             SliverToBoxAdapter(
//                               child: Padding(
//                                 padding: EdgeInsets.symmetric(vertical: 40.h),
//                                 child: Center(
//                                   child: Text(
//                                     'No occupied rooms for this date',
//                                     style: TextStyle(
//                                       fontSize: isTablet ? 9.sp : 14.sp,
//                                       fontWeight: FontWeight.w500,
//                                       color: Colors.black54,
//                                     ),
//                                   ),
//                                 ),
//                               )
//                             )
//                             else if (widget.fromOccupancy) ...[
//                                 Builder(
//                                   builder: (context) {
//                                     final dashboardProvider =
//                                     Provider.of<DashboardProvider>(context, listen: false);
//
//                                     final int reservedCount =
//                                         dashboardProvider.dashboardData?.details.stayDetails?.reserved ?? 0;
//
//                                     final stayoverRooms = <(RoomDetail, RoomType)>[];
//                                     final todayCheckinRooms = <(RoomDetail, RoomType)>[];
//
//                                     for (final roomType in provider.roomTypes!) {
//                                       if (_selectedRoomType != null &&
//                                           roomType.roomTypeName != _selectedRoomType) {
//                                         continue;
//                                       }
//
//                                       for (final room in roomType.styViwRoomDetails) {
//                                         final status = room.roomStatus.trim().toLowerCase();
//                                         if (!status.contains('occupied')) continue;
//
//                                         final query = _searchQuery.toLowerCase();
//                                         final roomNumber = room.roomNumber.toLowerCase();
//                                         final guestName =
//                                             room.reservation?.customerDetailDto.customerName?.toLowerCase() ?? '';
//
//                                         final searchMatch =
//                                             _searchQuery.isEmpty ||
//                                                 roomNumber.contains(query) ||
//                                                 roomType.roomTypeName.toLowerCase().contains(query) ||
//                                                 guestName.contains(query);
//
//                                         if (!searchMatch) continue;
//
//                                         final group = _getOccupancyGroup(room);
//
//                                         if (group == 'Today Checked In') {
//                                           todayCheckinRooms.add((room, roomType));
//                                         } else if (group == 'Stayover') {
//                                           stayoverRooms.add((room, roomType));
//                                         }
//                                       }
//                                     }
//
//                                     return Column(
//                                       children: [
//                                         if (reservedCount > 0)
//                                           SliverToBoxAdapter(
//                                             child: Padding(
//                                               padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
//                                               child: Row(
//                                                 children: [
//                                                   Text(
//                                                     'Reserved',
//                                                     style: TextStyle(
//                                                       fontSize: isTablet ? 9.sp : 13.sp,
//                                                       fontWeight: FontWeight.w800,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//
//                                         if (todayCheckinRooms.isNotEmpty)
//                                           SliverToBoxAdapter(
//                                             child: Padding(
//                                               padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
//                                               child: Text(
//                                                 'Today Checked In',
//                                                 style: TextStyle(
//                                                   fontSize: isTablet ? 9.sp : 13.sp,
//                                                   fontWeight: FontWeight.w800,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//
//                                         if (todayCheckinRooms.isNotEmpty)
//                                           SliverPadding(
//                                             padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                             sliver: SliverGrid(
//                                               delegate: SliverChildBuilderDelegate(
//                                                     (context, index) {
//                                                   final (room, roomType) = todayCheckinRooms[index];
//                                                   return _buildRoomCard(room, roomType);
//                                                 },
//                                                 childCount: todayCheckinRooms.length,
//                                               ),
//                                               gridDelegate:
//                                               SliverGridDelegateWithFixedCrossAxisCount(
//                                                 crossAxisCount: 2,
//                                                 crossAxisSpacing: 8.w,
//                                                 mainAxisSpacing: 8.h,
//                                                 childAspectRatio: 2.02,
//                                               ),
//                                             ),
//                                           ),
//
//                                         if (stayoverRooms.isNotEmpty)
//                                           SliverToBoxAdapter(
//                                             child: Padding(
//                                               padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
//                                               child: Text(
//                                                 'Stayover',
//                                                 style: TextStyle(
//                                                   fontSize: isTablet ? 9.sp : 13.sp,
//                                                   fontWeight: FontWeight.w800,
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//
//                                         if (stayoverRooms.isNotEmpty)
//                                           SliverPadding(
//                                             padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                             sliver: SliverGrid(
//                                               delegate: SliverChildBuilderDelegate(
//                                                     (context, index) {
//                                                   final (room, roomType) = stayoverRooms[index];
//                                                   return _buildRoomCard(room, roomType);
//                                                 },
//                                                 childCount: stayoverRooms.length,
//                                               ),
//                                               gridDelegate:
//                                               SliverGridDelegateWithFixedCrossAxisCount(
//                                                 crossAxisCount: 2,
//                                                 crossAxisSpacing: 8.w,
//                                                 mainAxisSpacing: 8.h,
//                                                 childAspectRatio: 2.02,
//                                               ),
//                                             ),
//                                           ),
//                                       ],
//                                     );
//                                   },
//                                 ),
//                               ]
//                               else if (showCheckoutGrouping) ...[
//                                   Builder(
//                                     builder: (context) {
//                                       final todayRooms = <(RoomDetail, RoomType)>[];
//                                       final tomorrowRooms = <(RoomDetail, RoomType)>[];
//                                       final laterRooms = <(RoomDetail, RoomType)>[];
//
//                                       for (final roomType in provider.roomTypes!) {
//                                         if (_selectedRoomType != null &&
//                                             roomType.roomTypeName != _selectedRoomType) {
//                                           continue;
//                                         }
//
//                                         for (final room in roomType.styViwRoomDetails) {
//                                           final statusMatch =
//                                               room.roomStatus.trim().toLowerCase() == 'occupied';
//                                           if (!statusMatch) continue;
//
//                                           final query = _searchQuery.toLowerCase();
//                                           final roomNumber = room.roomNumber.toLowerCase();
//                                           final guestName =
//                                               room.reservation?.customerDetailDto.customerName
//                                                   .toLowerCase() ??
//                                                   '';
//
//                                           final searchMatch =
//                                               _searchQuery.isEmpty ||
//                                                   roomNumber.contains(query) ||
//                                                   roomType.roomTypeName.toLowerCase().contains(query) ||
//                                                   guestName.contains(query);
//
//                                           if (!searchMatch) continue;
//
//                                           final group = _getCheckoutGroup(room);
//
//                                           if (group == 'Today Checkout') {
//                                             todayRooms.add((room, roomType));
//                                           } else if (group == 'Tomorrow Checkout') {
//                                             tomorrowRooms.add((room, roomType));
//                                           } else {
//                                             laterRooms.add((room, roomType));
//                                           }
//                                         }
//                                       }
//
//                                       return Column(
//                                         children: [
//
//                                           if (todayRooms.isNotEmpty)
//                                             SliverToBoxAdapter(
//                                               child: Padding(
//                                                 padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
//                                                 child: Text(
//                                                   'Today Checkout',
//                                                   style: TextStyle(
//                                                     fontSize: isTablet ? 9.sp : 13.sp,
//                                                     fontWeight: FontWeight.w800,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//
//                                           if (todayRooms.isNotEmpty)
//                                             SliverPadding(
//                                               padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                               sliver: SliverGrid(
//                                                 delegate: SliverChildBuilderDelegate(
//                                                       (context, index) {
//                                                     final (room, roomType) = todayRooms[index];
//                                                     return _buildRoomCard(room, roomType);
//                                                   },
//                                                   childCount: todayRooms.length,
//                                                 ),
//                                                 gridDelegate:
//                                                 SliverGridDelegateWithFixedCrossAxisCount(
//                                                   crossAxisCount: 2,
//                                                   crossAxisSpacing: 8.w,
//                                                   mainAxisSpacing: 8.h,
//                                                   childAspectRatio: 2.02,
//                                                 ),
//                                               ),
//                                             ),
//
//                                           if (tomorrowRooms.isNotEmpty)
//                                             SliverToBoxAdapter(
//                                               child: Padding(
//                                                 padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
//                                                 child: Text(
//                                                   'Tomorrow Checkout',
//                                                   style: TextStyle(
//                                                     fontSize: isTablet ? 9.sp : 13.sp,
//                                                     fontWeight: FontWeight.w800,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//
//                                           if (tomorrowRooms.isNotEmpty)
//                                             SliverPadding(
//                                               padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                               sliver: SliverGrid(
//                                                 delegate: SliverChildBuilderDelegate(
//                                                       (context, index) {
//                                                     final (room, roomType) = tomorrowRooms[index];
//                                                     return _buildRoomCard(room, roomType);
//                                                   },
//                                                   childCount: tomorrowRooms.length,
//                                                 ),
//                                                 gridDelegate:
//                                                 SliverGridDelegateWithFixedCrossAxisCount(
//                                                   crossAxisCount: 2,
//                                                   crossAxisSpacing: 8.w,
//                                                   mainAxisSpacing: 8.h,
//                                                   childAspectRatio: 2.02,
//                                                 ),
//                                               ),
//                                             ),
//
//                                           if (laterRooms.isNotEmpty)
//                                             SliverToBoxAdapter(
//                                               child: Padding(
//                                                 padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
//                                                 child: Text(
//                                                   'Later Checkout',
//                                                   style: TextStyle(
//                                                     fontSize: isTablet ? 9.sp : 13.sp,
//                                                     fontWeight: FontWeight.w800,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//
//                                           if (laterRooms.isNotEmpty)
//                                             SliverPadding(
//                                               padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                               sliver: SliverGrid(
//                                                 delegate: SliverChildBuilderDelegate(
//                                                       (context, index) {
//                                                     final (room, roomType) = laterRooms[index];
//                                                     return _buildRoomCard(room, roomType);
//                                                   },
//                                                   childCount: laterRooms.length,
//                                                 ),
//                                                 gridDelegate:
//                                                 SliverGridDelegateWithFixedCrossAxisCount(
//                                                   crossAxisCount: 2,
//                                                   crossAxisSpacing: 8.w,
//                                                   mainAxisSpacing: 8.h,
//                                                   childAspectRatio: 2.02,
//                                                 ),
//                                               ),
//                                             ),
//                                         ],
//                                       );
//                                     },
//                                   ),
//                                 ]
//                                 else
//                                   ...provider.roomTypes!.expand((roomType) {
//                                     if (_selectedRoomType != null &&
//                                         roomType.roomTypeName != _selectedRoomType) {
//                                       return <Widget>[];
//                                     }
//
//                                     final filteredRooms = roomType.styViwRoomDetails.where((room) {
//                                       final statusMatch =
//                                           effectiveSelectedRoomStatus == null ||
//                                               room.roomStatus.trim() == effectiveSelectedRoomStatus;
//
//                                       final query = _searchQuery.toLowerCase();
//                                       final roomNumber = room.roomNumber.toLowerCase();
//                                       final guestName =
//                                       (room.reservation?.customerDetailDto.customerName ?? '')
//                                           .toLowerCase();
//
//                                       final searchMatch =
//                                           _searchQuery.isEmpty ||
//                                               roomNumber.contains(query) ||
//                                               roomType.roomTypeName.toLowerCase().contains(query) ||
//                                               guestName.contains(query);
//
//                                       final isVipGuest =
//                                           room.reservation?.overAllBookingDetails.isVipGuest == true;
//
//                                       final vipMatch =
//                                           widget.initialFilter != 'VIP' || isVipGuest;
//
//                                       bool occupiedStayMatch = true;
//
//                                       if (widget.initialDate != null &&
//                                           effectiveSelectedRoomStatus == 'Occupied') {
//
//                                         final roomDetail = room.reservation?.roomDetail;
//                                         if (roomDetail == null) return false;
//
//                                         final selectedDate = DateTime(
//                                           _selectedDate.year,
//                                           _selectedDate.month,
//                                           _selectedDate.day,
//                                         );
//
//                                         final checkInDate = DateTime(
//                                           roomDetail.checkInDate.year,
//                                           roomDetail.checkInDate.month,
//                                           roomDetail.checkInDate.day,
//                                         );
//
//                                         final checkOutDate = DateTime(
//                                           roomDetail.checkOutDate.year,
//                                           roomDetail.checkOutDate.month,
//                                           roomDetail.checkOutDate.day,
//                                         );
//
//                                         occupiedStayMatch =
//                                             checkInDate.isBefore(selectedDate) &&
//                                                 checkOutDate.isAfter(selectedDate);
//                                       }
//
//                                       return statusMatch &&
//                                           searchMatch &&
//                                           vipMatch &&
//                                           occupiedStayMatch;
//                                     }).toList();
//
//                                     if (filteredRooms.isEmpty) {
//                                       return <Widget>[];
//                                     }
//
//                                     final isExpanded =
//                                         _isExpanded[roomType.roomTypeName] ?? true;
//
//                                     if (!isExpanded) {
//                                       return <Widget>[];
//                                     }
//
//                                     if (!_shouldGroupByCheckout) {
//                                       return [
//                                         SliverPadding(
//                                           padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                           sliver: SliverGrid(
//                                             delegate: SliverChildBuilderDelegate(
//                                                   (context, index) {
//                                                 return _buildRoomCard(
//                                                   filteredRooms[index],
//                                                   roomType,
//                                                 );
//                                               },
//                                               childCount: filteredRooms.length,
//                                             ),
//                                             gridDelegate:
//                                             SliverGridDelegateWithFixedCrossAxisCount(
//                                               crossAxisCount: 2,
//                                               crossAxisSpacing: 8.w,
//                                               mainAxisSpacing: 8.h,
//                                               childAspectRatio: 2.02,
//                                             ),
//                                           ),
//                                         ),
//                                       ];
//                                     }
//
//                                     final todayRooms = <RoomDetail>[];
//                                     final tomorrowRooms = <RoomDetail>[];
//
//                                     for (final room in filteredRooms) {
//                                       final group = _getCheckoutGroup(room);
//                                       if (group == 'Today Checkout') {
//                                         todayRooms.add(room);
//                                       } else if (group == 'Tomorrow Checkout') {
//                                         tomorrowRooms.add(room);
//                                       }
//                                     }
//
//                                     return [
//
//                                       if (todayRooms.isNotEmpty)
//                                         SliverToBoxAdapter(
//                                           child: Padding(
//                                             padding:
//                                             EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
//                                             child: Text(
//                                               'Today Checkout',
//                                               style: TextStyle(
//                                                 fontSize: isTablet ? 8.sp : 12.sp,
//                                                 fontWeight: FontWeight.w700,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//
//                                       if (todayRooms.isNotEmpty)
//                                         SliverPadding(
//                                           padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                           sliver: SliverGrid(
//                                             delegate: SliverChildBuilderDelegate(
//                                                   (context, index) {
//                                                 return _buildRoomCard(
//                                                   todayRooms[index],
//                                                   roomType,
//                                                 );
//                                               },
//                                               childCount: todayRooms.length,
//                                             ),
//                                             gridDelegate:
//                                             SliverGridDelegateWithFixedCrossAxisCount(
//                                               crossAxisCount: 2,
//                                               crossAxisSpacing: 8.w,
//                                               mainAxisSpacing: 8.h,
//                                               childAspectRatio: 2.02,
//                                             ),
//                                           ),
//                                         ),
//
//                                       if (tomorrowRooms.isNotEmpty)
//                                         SliverToBoxAdapter(
//                                           child: Padding(
//                                             padding:
//                                             EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
//                                             child: Text(
//                                               'Tomorrow Checkout',
//                                               style: TextStyle(
//                                                 fontSize: isTablet ? 8.sp : 12.sp,
//                                                 fontWeight: FontWeight.w700,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//
//                                       if (tomorrowRooms.isNotEmpty)
//                                         SliverPadding(
//                                           padding: EdgeInsets.symmetric(horizontal: 10.w),
//                                           sliver: SliverGrid(
//                                             delegate: SliverChildBuilderDelegate(
//                                                   (context, index) {
//                                                 return _buildRoomCard(
//                                                   tomorrowRooms[index],
//                                                   roomType,
//                                                 );
//                                               },
//                                               childCount: tomorrowRooms.length,
//                                             ),
//                                             gridDelegate:
//                                             SliverGridDelegateWithFixedCrossAxisCount(
//                                               crossAxisCount: 2,
//                                               crossAxisSpacing: 8.w,
//                                               mainAxisSpacing: 8.h,
//                                               childAspectRatio: 2.02,
//                                             ),
//                                           ),
//                                         ),
//                                     ];
//                                   }).toList(),
//                         ],
//                       ))
//                 );
//               },
//             ),
//             bottomNavigationBar:
//             Provider.of<StayViewProvider>(context).roomTypes != null
//                 ? RoomStatusBar(
//               roomStatusCounts: Provider.of<StayViewProvider>(
//                 context,
//               ).getRoomStatusCounts(),
//             )
//                 : null,
//           ),
//         );
//       },
//     );
//   }
// }
//
// class RoomStatusBar extends StatelessWidget {
//   final Map<String, int> roomStatusCounts;
//   const RoomStatusBar({Key? key, required this.roomStatusCounts})
//       : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//
//     final statusWidgets = roomStatusCounts.entries.map((entry) {
//       final status = entry.key;
//       final count = entry.value;
//       final color = _getStatusColor(status);
//       return _buildStatusItem(color, status, count);
//     }).toList();
//
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Color(0x1F000000),
//             blurRadius: 36.1,
//             offset: Offset(0, 0),
//           ),
//         ],
//       ),
//       child: BottomAppBar(
//         color: Colors.transparent,
//         elevation: 0,
//         child: Padding(
//           padding: EdgeInsets.only(bottom: 10.h),
//           child: Wrap(
//             spacing: 16.w,
//             runSpacing: 8.h,
//             alignment: WrapAlignment.center,
//             children: statusWidgets,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Color _getStatusColor(String status) {
//     final statusLower = status.toLowerCase().trim();
//     if (statusLower.contains('clean')) {
//       return const Color(0xFF2E7D32);
//     } else if (statusLower.contains('occupied')) {
//       return const Color(0xFF0066CC);
//     } else if (statusLower.contains('maintenance')) {
//       return const Color(0xFFCC8500);
//     } else if (statusLower.contains('dirty')) {
//       return const Color(0xFFD32F2F);
//     } else if (statusLower.contains('reserved')) {
//       return const Color(0xFF792BDE);
//     }
//     return Colors.grey;
//   }
//
//   Widget _buildStatusItem(Color color, String label, int count) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     return IntrinsicWidth(
//       child: Row(
//         children: [
//           Container(
//             width: 8.w,
//             height: 8.h,
//             decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//           ),
//           SizedBox(width: 4.w),
//           Text(
//             "$label - $count",
//             style: TextStyle(
//               color: Colors.black,
//               fontSize: isTablet ? 8.sp : 11.sp,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// void showReservationBottomSheet(
//     BuildContext context, {
//       required RoomDetail room,
//       required RoomType roomType,
//       required bool canCreate,
//     }) {
//   final bookingId = room.reservation?.roomDetail.bookingId;
//   final status = room.roomStatus.trim().toLowerCase();
//   final bool isOccupiedOrReserved =
//       status.contains('occupied') || status.contains('reserved');
//   if (isOccupiedOrReserved) {
//     debugPrint(
//       'SELECTED ROOM => ${room.roomId} | ${room.roomNumber} | ${room.roomStatus}',
//     );
//     debugPrint(
//       'ROOM TYPE => ${roomType.roomTypeId} | ${roomType.roomTypeName}',
//     );
//     debugPrint('FULL ROOM OBJECT => $room');
//     debugPrint('FULL ROOMTYPE OBJECT => $roomType');
//     pushFast(
//       context,
//       StayViewDetailsScreen(room: room, roomType: roomType),
//       ms: 100,
//       useRootNavigator: true,
//     );
//     return;
//   }
//   final bool isAvailable =
//       status.contains('available') || status.contains('clean');
//
//   showModalBottomSheet(
//     context: context,
//     constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
//     isScrollControlled: true,
//     useRootNavigator: true,
//     shape: const RoundedRectangleBorder(
//       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//     ),
//     backgroundColor: Color(0xffFFFFFF),
//     builder: (context) {
//       return Padding(
//         padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 18.w),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _buildBottomSheetItem(
//               icon: 'assets/images/view_reservation.png',
//               color: Color(0xffEB5569),
//               label: 'View Room Status',
//               onTap: () {
//                 debugPrint('---------------- SELECTED ROOM ----------------');
//                 debugPrint(room.toString());
//                 debugPrint(
//                   '---------------- SELECTED ROOM TYPE ----------------',
//                 );
//                 debugPrint(roomType.toString());
//                 pushFast(
//                   context,
//                   StayViewDetailsScreen(room: room, roomType: roomType),
//                   ms: 100,
//                   useRootNavigator: true,
//                 );
//               },
//             ),
//             if (isAvailable && canCreate) ...[
//               _buildBottomSheetItem(
//                 icon: 'assets/images/view_reservation.png',
//                 color: Color(0xff475CB2),
//                 label: 'Create Reservation',
//                 onTap: () {
//                   pushFast(
//                     context,
//                     DirectWalkInScreen(
//                       roomId: room.roomId,
//                       roomTypeId: roomType.roomTypeId,
//                       initialRoomTypeName: roomType.roomTypeName,
//                       initialRoomNo: room.roomNumber,
//                       isReservation: true,
//                     ),
//                     ms: 100,
//                     useRootNavigator: true,
//                   );
//                 },
//               ),
//
//               _buildBottomSheetItem(
//                 icon: 'assets/images/check_in.png',
//                 color: Color(0xff1FA155),
//                 label: 'Direct-Walk-In',
//                 onTap: () {
//                   pushFast(
//                     context,
//                     DirectWalkInScreen(
//                       roomId: room.roomId,
//                       roomTypeId: roomType.roomTypeId,
//                       initialRoomTypeName: roomType.roomTypeName,
//                       initialRoomNo: room.roomNumber,
//                       isReservation: false,
//                     ),
//                     ms: 100,
//                     useRootNavigator: true,
//                   );
//                 },
//               ),
//             ],
//           ],
//         ),
//       );
//     },
//   );
// }
//
// Widget _buildBottomSheetItem({
//   required String icon,
//   required String label,
//   required VoidCallback onTap,
//   required Color color,
// }) {
//   final bool isTablet = ScreenUtil().screenWidth > 600;
//   return GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 9.w),
//       margin: EdgeInsets.symmetric(vertical: 4.h),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0x0D000000),
//             blurRadius: 32,
//             spreadRadius: 0,
//             offset: const Offset(0, 0),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Image.asset(
//             icon,
//             color: color,
//             width: isTablet ? 14.w : 19.w,
//             height: isTablet ? 14.h : 19.h,
//           ),
//           SizedBox(width: 8.w),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: isTablet ? 8.sp : 14.sp,
//               fontWeight: FontWeight.w500,
//               color: Color(0xff3B3B3B),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
//
// Color _getSideColorByStatus(String status) {
//   final normalizedStatus = status.trim().toLowerCase();
//
//   if (normalizedStatus.contains('dirty')) {
//     return const Color(0xFFFF1F23);
//   } else if (normalizedStatus.contains('occupied')) {
//     return const Color(0xFF3A71FF);
//   } else if (normalizedStatus.contains('clean')) {
//     return const Color(0xFF1FA155);
//   } else if (normalizedStatus.contains('reserved')) {
//     return const Color(0xFF7B1FA2);
//   } else if (normalizedStatus.contains('maintenance')) {
//     return const Color(0xFFF39F29);
//   } else {
//     return const Color(0xFF9E9E9E);
//   }
// }
//
// class PartialLeftBorderPainter extends CustomPainter {
//   final Color color;
//   final double strokeWidth;
//   final double borderRadius;
//
//   PartialLeftBorderPainter({
//     required this.color,
//     this.strokeWidth = 1.5,
//     this.borderRadius = 8,
//   });
//   final bool isTablet = ScreenUtil().screenWidth > 600;
//   @override
//   void paint(Canvas canvas, Size size) {
//     final rect = Rect.fromLTWH(0, 0, size.width, size.height);
//
//     final gradient = LinearGradient(
//       begin: Alignment.centerLeft,
//       end: Alignment.centerRight,
//       colors: [
//         color.withOpacity(1),
//         color.withOpacity(0.6),
//         color.withOpacity(0.2),
//         color.withOpacity(0.0),
//         color.withOpacity(0.0),
//       ],
//       stops: const [0.0, 0.5, 0.65, 0.8, 1.0],
//     ).createShader(rect);
//
//     final paint = Paint()
//       ..shader = gradient
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth;
//
//     final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
//
//     canvas.drawRRect(rrect, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
