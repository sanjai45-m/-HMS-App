import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:hms_backoffice/views/reservation_management/reservation_management_screen.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../models/booking/new_getall_booking_response_model.dart';
import '../../providers/booking/cancel_booking_provider.dart';
import '../../providers/booking/getall_booking_provider.dart';
import '../../providers/booking/no_show_booking_provider.dart';
import '../../providers/booking/void_booking_provider.dart';
import '../../widgets/custom/custom_navbar.dart';
import '../../widgets/reservation/reservation_card.dart';
import '../housekeeping/housekeeping_screen.dart';
import '../housekeeping/new_housekeeping_screen.dart';
import '../new_reservation/direct_walk_in_screen.dart';
import '../restaurent/restaurent_order_screen.dart';
import 'latest_reservation/new_reservation_details_screen.dart';

class ReservedBookingsScreen extends StatefulWidget {
  const ReservedBookingsScreen({super.key});

  @override
  State<ReservedBookingsScreen> createState() => _ReservedBookingsScreenState();
}

class _ReservedBookingsScreenState extends State<ReservedBookingsScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String _searchQuery = '';
  int? _customerId;

  bool _isFilterActive = false;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;
  String? _filterStatus;
  DateTime? _lastBackPressed;

  List<dynamic> _allBookings = [];

  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    _loadCustomerAndFetchBookings();
  }

  Future<void> _loadCustomerAndFetchBookings() async {
    final idString = await _secureStorage.read(key: 'user_id');
    if (idString != null && idString.isNotEmpty) {
      _customerId = int.tryParse(idString);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<BookingProvider>(context, listen: false);
      provider.fetchAllBookingsWithoutFilter().then((_) {
        if (mounted) {
          setState(() {
            _allBookings = provider.bookings;
          });
        }
      });
    });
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
    _clearFilters();
  }

  void _applyFilters({DateTime? startDate, DateTime? endDate, String? status}) {
    setState(() {
      _filterStartDate = startDate;
      _filterEndDate = endDate;
      _filterStatus = status;
      _isFilterActive = startDate != null || endDate != null || status != null;
    });
  }

  void _clearFilters() {
    setState(() {
      _filterStartDate = null;
      _filterEndDate = null;
      _filterStatus = null;
      _isFilterActive = false;
      _searchQuery = ''; // Also clear search on filter clear
    });
    // Refetch all bookings
    Provider.of<BookingProvider>(
      context,
      listen: false,
    ).fetchAllBookingsWithoutFilter();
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
    return Consumer<BookingProvider>(
      builder: (context, provider, _) {
        final all = provider.bookings;
        List<dynamic> filtered = all.where((b) {
          final isReserved =
              (b.bookingStatus?.toLowerCase() ?? '') == 'reserved';
          final room = b.roomDetails.isNotEmpty
              ? b.roomDetails.first.roomNo?.toLowerCase() ?? ''
              : '';
          final matchesSearch =
              (_searchQuery.isEmpty) ||
                  (b.primaryGuest?.name?.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) ??
                      false) ||
                  (b.bookingCode?.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) ??
                      false) ||
                  (room.contains(_searchQuery.toLowerCase()) ?? false);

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

              return PopScope(
                canPop: false,
                onPopInvoked: (didPop) async {
                  if (!didPop) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                    pushFast(context, DashboardScreen(), ms: 100);
                    //await _handleRootBack();
                  }
                },
                child: Scaffold(
                  backgroundColor: Colors.white,
                  appBar: PreferredSize(
                    preferredSize: Size.fromHeight(kToolbarHeight),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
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
                        surfaceTintColor: Colors.white,
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        leading: IconButton(
                          onPressed: () =>
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => const DashboardScreen(),
                                ),
                                    (Route<dynamic> route) => route.isFirst,
                              ),
                          icon: Image.asset(
                            'assets/images/white_back_button.png',
                            width: 28.w,
                            height: 28.h,
                          ),
                        ),
                        centerTitle: true,
                        title: Text(
                          'Reserved Bookings',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  body: Stack(
                    children: [
                      Column(
                        children: [
                          _buildHeader(isTablet),
                          _buildCountHeader(
                            isTablet,
                            filtered.length,
                            "Today's Reservations",
                          ),
                          if (provider.isLoading)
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
                                onRefresh: _refresh,
                                child: ListView.separated(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 8.h,
                                  ),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) => SizedBox(height: 10.h),
                                  itemBuilder: (_, i) {
                                    // final booking = filtered[i];
                                    // return ReservationCard(
                                    //   isTablet: isTablet,
                                    //   booking: booking,
                                    //   onMore: () => showReservationBottomSheet(
                                    //     context,
                                    //     booking,
                                    //   ),
                                    // );
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                      Positioned(
                        bottom: isTablet ? 46.h : 20.h,
                        right: isTablet ? 38.w : 20.w,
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
                  bottomNavigationBar: SafeArea(
                    child: CustomBottomNavbar(
                      currentIndex: _selectedIndex,
                      onItemSelected: (index) {
                        setState(() {
                          _selectedIndex = index;
                        });

                        // handle navigation or refresh
                        switch (index) {
                          case 0:
                          // Home — navigate to Dashboard (replace stack)
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DashboardScreen(),
                              ),
                                  (route) => false,
                            );
                            break;
                          case 1:
                            Provider.of<BookingProvider>(
                              context,
                              listen: false,
                            ).fetchAllBookingsWithoutFilter();
                            break;
                          case 2:
                          // // Navigate to restaurant screen
                            if (ModalRoute.of(context)?.settings.name !=
                                '/restaurant') {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const RestaurantOrdersScreen(),
                                ),
                                    (route) => false,
                              );
                            }
                            break;
                          case 3:
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const NewHousekeepingScreen(
                                  showBackButton: false,
                                ),
                              ),
                            );
                            break;
                          default:
                            break;
                        }
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isTablet) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
    decoration: const BoxDecoration(
      // gradient: LinearGradient(
      //   colors: [Color(0xFFDEE7D6), Colors.white],
      //   begin: Alignment.topCenter,
      //   end: Alignment.bottomCenter,
      // ),
    ),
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
                    height: isTablet ? 36.h : 32.h,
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
                  onTap: () async {
                    // Wait for filter results
                    await showFilterBottomSheet(context, (filterData) {
                      // Handle the filter result here
                      _applyFilters(
                        startDate: filterData['startDate'],
                        endDate: filterData['endDate'],
                        status: filterData['status'],
                      );
                    });
                  },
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

  bool matchesDate(dynamic booking, DateTime? start, DateTime? end) {
    if (start == null && end == null) return true;

    if (booking.roomDetails == null || booking.roomDetails.isEmpty)
      return false;

    final checkIn = booking.roomDetails.first.checkInDate;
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

  bool matchesStatus(dynamic booking, String? status) {
    if (status == null) return true;
    return (booking.bookingStatus?.toLowerCase() ?? '') == status.toLowerCase();
  }
}

void showReservationBottomSheet(
    BuildContext context,
    NewBookingRoomMapItem booking,
    ) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    backgroundColor: Colors.white.withOpacity(0.96),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildBottomSheetItem(
              icon: 'assets/images/view_reservation.png',
              color: Colors.blueAccent,
              label: 'View Reservation',
              onTap: () {

              },
            ),
            _buildBottomSheetItem(
              icon: 'assets/images/Cancel_Reservation.png',
              color: Colors.redAccent,
              label: 'Cancel Reservation',
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet first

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
                  actualBookingId: booking.bookingId,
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
            _buildBottomSheetItem(
              icon: 'assets/images/check_in.png',
              color: Colors.green,
              label: 'Check - In',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        DirectWalkInScreen(isReservation: false),
                  ),
                );
              },
            ),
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
                  actualBookingId: booking.bookingId,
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
                  actualBookingId: booking.bookingId,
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
    Function(Map<String, dynamic>) onApplyFilter,
    ) {
  final width = MediaQuery.of(context).size.width;
  final height = MediaQuery.of(context).size.height;
  final isTablet = width > 600;

  DateTime? startDate;
  DateTime? endDate;
  String? selectedStatus;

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
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: isTablet ? width * 0.15 : 16,
          right: isTablet ? width * 0.15 : 16,
          top: 20,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Consumer<NoShowBookingProvider>(
              builder: (context, provider, _) {
                final statusNames = provider.getStatusNames();

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              "assets/images/filter.png",
                              height: 18.h,
                              width: 18.w,
                            ),
                            SizedBox(width: 5.w),
                            const Text(
                              'Filter',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: isTablet ? 18.w : 30.w,
                            height: isTablet ? 18.w : 30.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.sp),
                              border: Border.all(color: Colors.grey.shade300),
                              color: Colors.white,
                              shape: BoxShape.rectangle,
                            ),
                            child: Icon(Icons.close, size: isTablet ? 18 : 20),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Date Pickers
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                                useRootNavigator: false,

                              );
                              if (picked != null) {
                                setState(() {
                                  startDate = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Image.asset(
                                    'assets/images/calendar.png',
                                    height: 18,
                                    width: 18,
                                    color: Color(0xFF2E7D32),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Arrival Date",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color(
                                            0xFF2E7D32,
                                          ), // Green text
                                        ),
                                      ),
                                      const SizedBox(height: 4),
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
                                          fontSize: 14,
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

                    const SizedBox(height: 18),

                    // Status Dropdown
                    const Text(
                      "Status",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (provider.isLoading)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF75985E),
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Loading statuses...',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (provider.errorMessage != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.red.shade300),
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.red.shade50,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Failed to load statuses',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            hint: Text(
                              "Select Booking Status",
                              style: TextStyle(
                                fontSize: isTablet ? 10.sp : 12.sp,
                              ),
                            ),

                            value: selectedStatus,
                            items: statusNames.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedStatus = value;
                              });
                            },
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Apply Filter Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF75985E),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          final filterData = {
                            'startDate': startDate,
                            'endDate': endDate,
                            'status': selectedStatus,
                          };

                          debugPrint('Filter applied: $filterData');

                          // Call the callback function with filter data
                          onApplyFilter(filterData);

                          // Close the bottom sheet
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Apply Filter',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    // Clear Filters Button (optional)
                    if (startDate != null ||
                        endDate != null ||
                        selectedStatus != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              side: BorderSide(color: Colors.grey.shade300),
                            ),
                            onPressed: () {
                              setState(() {
                                startDate = null;
                                endDate = null;
                                selectedStatus = null;
                              });
                            },
                            child: const Text(
                              'Clear Filters',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 10),
                  ],
                );
              },
            );
          },
        ),
      );
    },
  );
}
