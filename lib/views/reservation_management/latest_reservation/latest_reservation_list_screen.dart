import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:hms_backoffice/views/reservation_management/reservation_management_screen.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../core/utils/helpers.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/utils/permission_helper.dart';
import '../../../models/booking/new_getall_booking_response_model.dart';
import '../../../providers/booking/cancel_booking_provider.dart';
import '../../../providers/booking/new_getall_booking_provider.dart';
import '../../../providers/booking/no_show_booking_provider.dart';
import '../../../providers/booking/void_booking_provider.dart';
import '../../../widgets/custom/custom_navbar.dart';
import '../../../widgets/reservation/reservation_card.dart';
import '../../housekeeping/new_housekeeping_screen.dart';
import '../../menu/menu_screen.dart';
import '../../new_reservation/direct_walk_in_screen.dart';
import '../../restaurent/restaurent_order_screen.dart';
import 'new_reservation_details_screen.dart';

class LatestReservationListScreen extends StatefulWidget {
  final bool isFromNavbar;

  const LatestReservationListScreen({super.key, this.isFromNavbar = false});

  @override
  State<LatestReservationListScreen> createState() =>
      _LatestReservationListScreenState();
}

class _LatestReservationListScreenState extends State<LatestReservationListScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String _searchQuery = '';
  int? _customerId;

  bool _isFilterActive = false;
  int? _filterstatusid;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;
  String? _filterStatus;
  DateTime? _lastBackPressed;
  String _role = '';
  List<dynamic> _allBookings = [];

  int _selectedIndex = 1;
  int? _reservedStatusId;
  late final ScrollController _scrollController;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
    _loadCustomerAndFetchBookings();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _loadPermissions();
  }

  Future<void> _loadCustomerAndFetchBookings() async {
    final idString = await _secureStorage.read(key: 'user_id');
    if (idString != null && idString.isNotEmpty) {
      _customerId = int.tryParse(idString);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<RoomSeparatedBookingProvider>(
        context,
        listen: false,
      );

      final List<int> initialStatusIds = [1];

      final today = DateTime.now();
      final todayFormatted = DateFormat('yyyy-MM-dd').format(today);

      provider.setFilters(
        arrivalDate: todayFormatted,
        bookingStatusId: initialStatusIds,
      );

      await provider.fetchBookings();
      if (mounted) {
        setState(() {
          _allBookings = provider.bookings;
        });
      }
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("reservation");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  Future<void> _loadRole() async {
    final storage = FlutterSecureStorage();
    final savedRole = await storage.read(key: 'role') ?? '';
    setState(() {
      _role = savedRole.trim().toLowerCase().replaceAll(' ', '');
    });
  }

  void _onScroll() {
    final provider = Provider.of<RoomSeparatedBookingProvider>(
      context,
      listen: false,
    );
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    const threshold = 200.0;

    if (currentScroll >= (maxScroll - threshold)) {
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchBookings(loadMore: true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _handleRootBack() async {
    final now = DateTime.now();

    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;

      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Press again to exit the app'),
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }
    try {
      await SystemNavigator.pop();
    } catch (_) {}
    return true;
  }

  Future<void> _refresh() async {
    final provider = Provider.of<RoomSeparatedBookingProvider>(
      context,
      listen: false,
    );

    final todayFormatted = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final List<int> initialStatusIds = [1];

    provider.setFilters(
      arrivalDate: todayFormatted,
      bookingStatusId: initialStatusIds,
    );

    await provider.fetchBookings();
    if (mounted) {
      setState(() {
        _allBookings = provider.bookings;
        _isFilterActive = false;
        _filterStartDate = null;
        _filterEndDate = null;
        _filterStatus = null;
        _searchQuery = '';
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _filterStartDate = null;
      _filterEndDate = null;
      _filterStatus = null;
      _isFilterActive = false;
      _searchQuery = '';
    });

    final provider = Provider.of<RoomSeparatedBookingProvider>(
      context,
      listen: false,
    );

    final List<int> initialStatusIds = [1];

    provider.setFilters(
      arrivalDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      bookingStatusId: initialStatusIds,
    );
    provider.fetchBookings();
  }

  void _applyFilters({DateTime? startDate, DateTime? endDate, int? statusId}) {
    setState(() {
      _filterStartDate = startDate;
      _filterEndDate = endDate;
      _filterStatus = null;
      _filterstatusid = statusId;
      _isFilterActive =
          startDate != null || endDate != null || statusId != null;
    });

    final provider = Provider.of<RoomSeparatedBookingProvider>(
      context,
      listen: false,
    );
    final arrivalDate = startDate != null
        ? DateFormat('yyyy-MM-dd').format(startDate)
        : null;

    final List<int> initialStatusIds = [1];
    final List<int>? finalStatusIds = statusId != null
        ? [statusId]
        : initialStatusIds;

    provider.setFilters(
      arrivalDate: arrivalDate,
      bookingStatusId: finalStatusIds,
    );

    provider.fetchBookings();
  }

  List<dynamic> _filterReserved(List<dynamic> bookings) {
    return bookings.where((booking) {
      if (_isFilterActive && _filterStatus != null) {
        return booking.bookingStatus?.toLowerCase() ==
            _filterStatus!.toLowerCase();
      }
      final status = booking.bookingStatus?.toLowerCase() ?? '';
      return status == 'reserved';
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RoomSeparatedBookingProvider>(
      builder: (context, provider, _) {
        final all = provider.bookings;
        final excludedStatuses = {'checkedin', 'checkedout'};
        List<dynamic> filtered = all.where((b) {
          final bookingStatus = (b.bookingStatus ?? '')
              .toString()
              .toLowerCase();
          if (excludedStatuses.contains(bookingStatus)) return false;
          final isReserved = bookingStatus == 'reserved';
          final room = b.roomNo?.toLowerCase() ?? '';
          final guestName =
              (b.customerDetailDto?.name ??
                      b.customerDetailDto?.customerName ??
                      '')
                  .toString()
                  .toLowerCase();
          final matchesSearch =
              (_searchQuery.isEmpty) ||
              (guestName.contains(_searchQuery.toLowerCase())) ||
              (b.bookingCode?.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) ??
                  false) ||
              (room.contains(_searchQuery.toLowerCase()));
          final matchesFilters =
              !_isFilterActive ||
              (matchesDate(b, _filterStartDate, _filterEndDate) &&
                  matchesStatus(b, _filterStatus));
          return (isReserved || _isFilterActive) &&
              matchesSearch &&
              matchesFilters;
        }).toList();

        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: ResponsiveBuilder(
            builder: (context, sizing) {
              final isTablet =
                  sizing.deviceScreenType == DeviceScreenType.tablet;
              final int totalCount =
                  (provider.pagination?.total ?? filtered.length);
              return PopScope(
                canPop: false,
                onPopInvoked: (didPop) async {
                  if (!didPop) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                    await NavigationHelpers.navigateToDashboardByRole(context);
                    //await _handleRootBack();
                  }
                },
                child: Scaffold(
                  backgroundColor: Colors.white,
                  appBar: PreferredSize(
                    preferredSize: Size.fromHeight(120.h),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF75985E), Color(0xFF75985E)],
                        ),
                      ),
                      padding: EdgeInsets.only(
                        top: 45.h,
                        left: 12.w,
                        right: 12.w,
                        bottom: 5.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: widget.isFromNavbar
                                ? () {
                                    pushFast(
                                      context,
                                      MenuScreen(),
                                      ms: 100,
                                      useRootNavigator: true,
                                    );
                                  }
                                : () async {
                                    await NavigationHelpers.navigateToDashboardByRole(
                                      context,
                                      replace: true,
                                    );
                                  },
                            child: SizedBox(
                              height: isTablet ? 20.h : 32.h,
                              width: isTablet ? 20.w : 32.w,
                              child: Image.asset(
                                widget.isFromNavbar
                                    ? "assets/images/menu.png"
                                    : 'assets/images/white_back_button.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Reserved Bookings',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: isTablet ? 20.h : 28.h,
                            width: isTablet ? 20.w : 28.w,
                          ),
                        ],
                      ),
                    ),
                  ),
                  body: Stack(
                    children: [
                      Column(
                        children: [
                          _buildHeader(isTablet, provider),
                          GestureDetector(
                            onTap: () async {
                              await showFilterBottomSheet(
                                context,
                                (filterData) {
                                  _applyFilters(
                                    startDate:
                                        filterData['startDate'] as DateTime?,
                                    endDate: filterData['endDate'] as DateTime?,
                                    statusId: filterData['statusId'] as int?,
                                  );
                                },
                                initialstartdate: _filterStartDate,
                                initialendDate: _filterEndDate,
                                statusId: _filterstatusid,
                              );
                            },

                            child: _buildCountHeader(
                              isTablet,
                              totalCount,
                              "Today's Reservations",
                            ),
                          ),
                          if (provider.isLoading && provider.bookings.isEmpty)
                            const Expanded(
                              child: Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFF75985E),
                                  ),
                                ),
                              ),
                            )
                          else if (filtered.isEmpty && !_isFilterActive)
                            _emptyState(isTablet, "No reserved bookings found")
                          else
                            Expanded(
                              child: RefreshIndicator(
                                color: const Color(0xFF75985E),
                                onRefresh: _refresh,
                                child: ListView.separated(
                                  controller: _scrollController,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 8.h,
                                  ),
                                  itemCount:
                                      filtered.length +
                                      (provider.isLoading && provider.hasMore
                                          ? 1
                                          : 0),
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 10.h),
                                  itemBuilder: (_, i) {
                                    if (i < filtered.length) {
                                      final booking = filtered[i];
                                      return ReservationCard(
                                        isTablet: isTablet,
                                        booking: booking,
                                        onMore: () =>
                                            showReservationBottomSheet(
                                              context,
                                              booking,
                                              _canCreate,
                                            ),
                                        canEditAndDelete: _canCreate,
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                        child: Center(
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Color(0xFF75985E),
                                                  ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (_canCreate)
                        Positioned(
                          bottom: isTablet ? 25.h : 20.h,
                          right: isTablet ? 16.w : 20.w,
                          child: FloatingActionButton(
                            heroTag: null,
                            onPressed: () {
                              pushFast(
                                context,
                                DirectWalkInScreen(isReservation: true),
                                ms: 100,
                              );
                            },
                            backgroundColor: const Color(0xFF75985E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28.r),
                            ),
                            child: const Icon(Icons.add, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                  bottomNavigationBar:
                      (_role == 'superadmin' || _role == 'supervisor')
                      ? SafeArea(
                          child: CustomBottomNavbar(
                            currentIndex: _selectedIndex,
                            onItemSelected: (index) {
                              setState(() {
                                _selectedIndex = index;
                              });
                              switch (index) {
                                case 0:
                                  // Navigator.pushAndRemoveUntil(context,
                                  //   MaterialPageRoute(builder: (_) => const DashboardScreen(),),
                                  //   (route) => false,
                                  // );
                                  pushAndRemoveUntilFast(
                                    context,
                                    DashboardScreen(),
                                    (route) => false,
                                    ms: 100,
                                  );
                                  break;
                                case 1:
                                  Provider.of<RoomSeparatedBookingProvider>(
                                    context,
                                    listen: false,
                                  ).fetchBookings();
                                  break;
                                case 2:
                                  if (ModalRoute.of(context)?.settings.name !=
                                      '/restaurant') {
                                    pushAndRemoveUntilFast(
                                      context,
                                      RestaurantOrdersScreen(
                                        isFromNavbar: true,
                                      ),
                                      (route) => false,
                                      ms: 100,
                                    );
                                  }
                                  break;
                                case 3:
                                  pushAndRemoveUntilFast(
                                    context,
                                    NewHousekeepingScreen(
                                      showBackButton: false,
                                    ),
                                    (route) => false,
                                    ms: 100,
                                  );
                                  break;
                                default:
                                  break;
                              }
                            },
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isTablet, RoomSeparatedBookingProvider provider) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: const BoxDecoration(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: isTablet ? 28.h : 32.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F6F6),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            isCollapsed: true,
                            fillColor: const Color(0xFFF6F6F6),
                            hintText: 'Search by Name or Booking ID',
                            hintStyle: TextStyle(
                              color: const Color(0xFF737373),
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 11.sp,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: isTablet ? 8.h : 6.h,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 5.w),
                    GestureDetector(
                      onTap: provider.isLoading
                          ? null
                          : () async {
                              await showFilterBottomSheet(
                                context,
                                (filterData) {
                                  _applyFilters(
                                    startDate:
                                        filterData['startDate'] as DateTime?,
                                    endDate: filterData['endDate'] as DateTime?,
                                    statusId: filterData['statusId'] as int?,
                                  );
                                },
                                initialstartdate: _filterStartDate,
                                initialendDate: _filterEndDate,
                                statusId: _filterstatusid,
                              );
                            },
                      child: Opacity(
                        opacity: provider.isLoading ? 0.5 : 1.0,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 6.w : 7.w,
                            vertical: isTablet ? 4.h : 7.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF75985E),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Image.asset(
                            'assets/images/calendar.png',
                            width: isTablet ? 16.w : 18.w,
                            height: isTablet ? 16.h : 18.h,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildCountHeader(bool isTablet, int count, String title) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _isFilterActive ? "Filtered Results" : title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: _isFilterActive
                    ? Colors.orange
                    : const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            if (_isFilterActive) ...[
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: _clearFilters,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.clear,
                        color: Colors.grey.shade600,
                        size: isTablet ? 8.sp : 12.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Clear',
                        style: TextStyle(
                          fontSize: isTablet ? 6.sp : 10.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        Text(
          _isFilterActive
              ? _buildFilterDescription()
              : DateFormat('EEEE, MMMM d, y').format(DateTime.now()),
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
        ),
      ],
    ),
  );

  String _buildFilterDescription() {
    List<String> filters = [];

    if (_filterStartDate != null) {
      filters.add(
        'Arrival: ${DateFormat('dd MMM yyyy').format(_filterStartDate!)}',
      );
    }

    if (_filterEndDate != null) {
      filters.add(
        'Departure: ${DateFormat('dd MMM yyyy').format(_filterEndDate!)}',
      );
    }

    if (_filterStatus != null) {
      filters.add('Status: $_filterStatus');
    }

    return filters.isNotEmpty ? filters.join(' • ') : 'Filters applied';
  }

  Widget _emptyState(bool isTablet, String message) => Expanded(
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hotel_outlined,
            color: const Color(0xFF9D9D9D),
            size: isTablet ? 50.sp : 70.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            message,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: const Color(0xFF737373),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'No bookings found for this category',
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF989898),
            ),
          ),
        ],
      ),
    ),
  );

  bool matchesDate(
    NewBookingRoomMapItem booking,
    DateTime? start,
    DateTime? end,
  ) {
    if (start == null && end == null) return true;

    final checkIn = booking.checkInDate;
    if (checkIn == null) return false;

    final checkInDate = DateTime(checkIn.year, checkIn.month, checkIn.day);

    if (start != null && end != null) {
      return !checkInDate.isBefore(start) && !checkInDate.isAfter(end);
    }
    if (start != null) {
      return !checkInDate.isBefore(start);
    }
    if (end != null) {
      return !checkInDate.isAfter(end);
    }
    return true;
  }

  bool matchesStatus(NewBookingRoomMapItem booking, String? status) {
    if (status == null) return true;
    return (booking.bookingStatus.toLowerCase()) == status.toLowerCase();
  }
}

void showReservationBottomSheet(
  BuildContext context,
  NewBookingRoomMapItem booking,
  final bool canEditAndDelete,
) {
  showModalBottomSheet(
    context: context,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    backgroundColor: Colors.white.withOpacity(0.96),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildBottomSheetItem(
              icon: 'assets/images/view_reservation.png',
              color: Colors.blueAccent,
              label: 'View Reservation',
              onTap: () {
                pushFast(
                  context,
                  NewReservationDetailsScreen(
                    booking: booking,
                    canEditAndDelete: canEditAndDelete,
                  ),
                  ms: 100,
                );
              },
            ),
            _buildBottomSheetItem(
              icon: 'assets/images/Cancel_Reservation.png',
              color: Colors.redAccent,
              label: 'Cancel Reservation',
              onTap: () {
                Navigator.pop(context);
                Provider.of<CancelBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                Provider.of<VoidBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                showConfirmationDialog(
                  context: context,
                  title: "Confirm Cancellation",
                  icon: 'assets/images/Cancel_Reservation.png',
                  iconBackgroundColor: Color(0xFFFFF4F4),
                  description:
                      "Are you sure you want to cancel this reservation? The status will be updated to 'Cancelled,' and all assigned rooms will be released.",
                  reasonLabel: "Reason For Cancellation",
                  confirmButtonText: "Yes, Cancel Reservation",
                  confirmButtonColor: Color(0xFFFF5353),
                  actualBookingId: booking.bookRoomMapId,
                  checkInDate: booking.checkInDate != null
                      ? DateFormat('MMM dd, yyyy').format(booking.checkInDate)
                      : "N/A",
                  checkOutDate: booking.checkOutDate != null
                      ? DateFormat('MMM dd, yyyy').format(booking.checkOutDate)
                      : "N/A",
                  bookingId: booking.bookingCode ?? "N/A",
                  actionType: 'cancel',
                  onConfirm: () {},
                );
              },
            ),
            //
            // _buildBottomSheetItem(
            //   icon: 'assets/images/check_in.png',
            //   color: Colors.green,
            //   label: 'Check - In',
            //   onTap: () {
            //     pushFast(
            //       context,
            //       DirectWalkInScreen(isReservation: false),
            //       ms: 100,
            //     );
            //   },
            // ),
            _buildBottomSheetItem(
              icon: 'assets/images/No_Show_Reservation.png',
              color: Colors.grey,
              label: 'No Show Reservation',
              onTap: () {
                Navigator.pop(context);

                Provider.of<CancelBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                Provider.of<VoidBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                Provider.of<NoShowBookingProvider>(
                  context,
                  listen: false,
                ).resetState();

                showConfirmationDialog(
                  context: context,
                  title: "Confirm No Show",
                  icon: 'assets/images/No_Show_Reservation.png',
                  iconBackgroundColor: Color(0xFFF5F5F5),
                  description:
                      "Are you sure you want to mark this reservation as 'No Show'? This will release the rooms and cannot be undone.",
                  reasonLabel: "Reason For No Show",
                  confirmButtonText: "Yes, Confirm No Show",
                  confirmButtonColor: Colors.blueGrey,
                  actualBookingId: booking.bookRoomMapId,
                  checkInDate: booking.checkInDate != null
                      ? DateFormat('MMM dd, yyyy').format(booking.checkInDate)
                      : "N/A",
                  checkOutDate: booking.checkOutDate != null
                      ? DateFormat('MMM dd, yyyy').format(booking.checkOutDate)
                      : "N/A",
                  bookingId: booking.bookingCode ?? "N/A",
                  actionType: 'noShow',
                  onConfirm: () {},
                );
              },
            ),
            _buildBottomSheetItem(
              icon: 'assets/images/void_reservation.png',
              color: Colors.orange,
              label: 'Void Reservation',
              onTap: () {
                Navigator.pop(context);

                Provider.of<CancelBookingProvider>(
                  context,
                  listen: false,
                ).resetState();
                Provider.of<VoidBookingProvider>(
                  context,
                  listen: false,
                ).resetState();

                showConfirmationDialog(
                  context: context,
                  title: "Confirm Void",
                  icon: 'assets/images/void_reservation.png',
                  iconBackgroundColor: Color(0xFFFFF8EC),
                  description:
                      "Are you sure you want to void this reservation? This action is permanent and will remove the booking from active records.",
                  reasonLabel: "Reason For Void",
                  confirmButtonText: "Yes, Void Reservation",
                  confirmButtonColor: Colors.orange,
                  onConfirm: () {},
                  actualBookingId: booking.bookRoomMapId,
                  checkInDate: booking.checkInDate != null
                      ? DateFormat('MMM dd, yyyy').format(booking.checkInDate)
                      : "N/A",
                  checkOutDate: booking.checkOutDate != null
                      ? DateFormat('MMM dd, yyyy').format(booking.checkOutDate)
                      : "N/A",
                  bookingId: booking.bookingCode ?? "N/A",
                  actionType: 'void',
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

Widget _buildBottomSheetItem({
  required String icon,
  required String label,
  required VoidCallback onTap,
  required Color color,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.asset(icon, color: color, width: 24, height: 24),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    ),
  );
}

Future<dynamic> showFilterBottomSheet(
  BuildContext context,
  Function(Map<String, dynamic>) onApplyFilter, {
  DateTime? initialstartdate,
  DateTime? initialendDate,
  int? statusId,
}) {
  int? selectedStatusId = statusId;
  DateTime? startDate = initialstartdate;
  DateTime? endDate = initialendDate;

  final width = MediaQuery.of(context).size.width;
  final isTablet = width > 600;

  final noShowProvider = Provider.of<NoShowBookingProvider>(
    context,
    listen: false,
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (noShowProvider.bookingStatuses.isEmpty) {
      noShowProvider.fetchBookingStatuses();
    }
  });

  return showModalBottomSheet(
    backgroundColor: Colors.white,
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    useSafeArea: !isTablet,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: isTablet ? 0 : 16.w,
          right: isTablet ? 0 : 16.w,
          top: 20.h,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Consumer<NoShowBookingProvider>(
              builder: (context, provider, _) {
                final statuses = provider.bookingStatuses.where((s) {
                  final name = s.statusName.toLowerCase();
                  return name != 'checkedin' && name != 'checkedout';
                }).toList();

                return Container(
                  width: isTablet ? double.infinity : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 16.w : 0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/filter.png",
                                  height: isTablet ? 14.h : 18.h,
                                  width: isTablet ? 14.w : 18.w,
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  'Filter',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: isTablet ? 18.w : 29.w,
                                height: isTablet ? 18.w : 29.w,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                  color: Colors.white,
                                ),
                                child: Icon(
                                  Icons.close,
                                  size: isTablet ? 10.sp : 20.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  final DateTime?
                                  picked = await showDialog<DateTime>(
                                    context: context,
                                    builder: (context) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: const ColorScheme.light(
                                            primary: Color(0xFF75985E),
                                            onPrimary: Colors.white,
                                            onSurface: Colors.black,
                                          ),
                                        ),
                                        child: Dialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                          insetPadding: EdgeInsets.symmetric(
                                            horizontal: 20.w,
                                          ),
                                          child: SizedBox(
                                            height: isTablet ? 260.h : 330.h,
                                            child: Column(
                                              children: [
                                                SizedBox(height: 8.h),
                                                Expanded(
                                                  child: CalendarDatePicker(
                                                    initialDate:
                                                        startDate ??
                                                        DateTime.now(),
                                                    firstDate: DateTime(2020),
                                                    lastDate: DateTime(2030),
                                                    onDateChanged: (date) {
                                                      Navigator.pop(
                                                        context,
                                                        date,
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );

                                  if (picked != null) {
                                    setState(() {
                                      startDate = picked;
                                    });
                                  }
                                },

                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 12.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12.withOpacity(0.05),
                                        blurRadius: 4.r,
                                        offset: Offset(0, 2.h),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Image.asset(
                                        'assets/images/calendar.png',
                                        height: isTablet ? 12.h : 18.h,
                                        width: isTablet ? 12.w : 18.w,
                                        color: Color(0xFF75985E),
                                      ),
                                      SizedBox(width: 8.w),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Arrival Date",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 14.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF75985E),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            startDate == null
                                                ? 'Select Date'
                                                : DateFormat(
                                                    'dd MMM yyyy',
                                                  ).format(startDate!),
                                            style: TextStyle(
                                              color: startDate == null
                                                  ? Colors.grey.shade600
                                                  : Colors.black87,
                                              fontSize: isTablet ? 8.sp : 14.sp,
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
                        SizedBox(height: 18.h),
                        Text(
                          "Status",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        if (provider.isLoading)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 8.w : 12.w,
                              vertical: isTablet ? 8.h : 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: isTablet ? 12.w : 20.w,
                                  height: isTablet ? 12.h : 20.h,
                                  child: CircularProgressIndicator(
                                    strokeWidth: isTablet ? 1.5 : 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF75985E),
                                    ),
                                  ),
                                ),
                                SizedBox(width: isTablet ? 6.w : 8.w),
                                Text(
                                  'Loading statuses...',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTablet ? 7.sp : 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (provider.errorMessage != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 8.w : 12.w,
                              vertical: isTablet ? 8.h : 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.red.shade300),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: isTablet ? 12.sp : 20.sp,
                                ),
                                SizedBox(width: isTablet ? 6.w : 8.w),
                                Expanded(
                                  child: Text(
                                    'Failed to load statuses',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: isTablet ? 7.sp : 13.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Theme(
                            data: Theme.of(
                              context,
                            ).copyWith(canvasColor: Colors.white),
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    dropdownColor: Colors.white,
                                    isExpanded: true,
                                    hint: Text(
                                      "Select Booking Status",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                      ),
                                    ),
                                    value: selectedStatusId,
                                    items: statuses.map<DropdownMenuItem<int>>((
                                      s,
                                    ) {
                                      return DropdownMenuItem<int>(
                                        value: s.bookingStatusId,
                                        child: Text(
                                          s.statusName,
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        selectedStatusId = value;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        SizedBox(height: 20.h),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF75985E),
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            onPressed: () {
                              final filterData = {
                                'startDate': startDate,
                                'endDate': endDate,
                                'statusId': selectedStatusId,
                              };
                              onApplyFilter(filterData);
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Apply Filter',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 8.sp : 15.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (startDate != null ||
                            endDate != null ||
                            selectedStatusId != null)
                          Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                onPressed: () {
                                  setState(() {
                                    startDate = null;
                                    endDate = null;
                                    selectedStatusId = null;
                                  });
                                },
                                child: Text(
                                  'Clear Filters',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTablet ? 8.sp : 15.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
    },
  );
}
