import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../core/utils/navigation_helper.dart';
import '../../../core/utils/permission_helper.dart';
import '../../../models/booking/new_getall_booking_response_model.dart';
import '../../../providers/booking/new_getall_booking_provider.dart';
import '../../../widgets/reservation/reservation_card.dart';
import 'new_reservation_details_screen.dart';

class TodaysCheckoutScreen extends StatefulWidget {
  final DateTime? initialDate;

  const TodaysCheckoutScreen({super.key, this.initialDate});

  @override
  State<TodaysCheckoutScreen> createState() => _TodaysCheckoutScreenState();
}

class _TodaysCheckoutScreenState extends State<TodaysCheckoutScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String _searchQuery = '';
  int? _customerId;
  int? completecheckout;
  bool _isFilterActive = false;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;
  String? _filterStatus;
  DateTime? _lastBackPressed;
  bool _canCreate = false;

  List<dynamic> _allBookings = [];

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _loadCustomerAndFetchBookings();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("checkout");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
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

      final List<int> statusIds = [2, 3];
      final date = widget.initialDate ?? DateTime.now();
      final todayFormatted = DateFormat('yyyy-MM-dd').format(date);
      provider.setFilters(
        bookingStatusId: statusIds,
        departureDate: todayFormatted,
      );

      await provider.fetchBookings();
      if (mounted) {
        setState(() {
          _allBookings = provider.bookings;
        });
      }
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

    final List<int> statusIds = [2, 3];
    final today = DateTime.now();
    final todayFormatted = DateFormat('yyyy-MM-dd').format(today);
    provider.setFilters(
      bookingStatusId: statusIds,
      departureDate: todayFormatted,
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

    final List<int> statusIds = [2, 3];
    final today = DateTime.now();
    final todayFormatted = DateFormat('yyyy-MM-dd').format(today);
    provider.setFilters(
      bookingStatusId: statusIds,
      departureDate: todayFormatted,
    );
    provider.fetchBookings();
  }

  void _applyFilters({DateTime? startDate, String? status}) {
    setState(() {
      _filterStartDate = startDate;
      _filterEndDate = null;
      _filterStatus = status;
      _isFilterActive = startDate != null || status != null;
    });

    final provider = Provider.of<RoomSeparatedBookingProvider>(
      context,
      listen: false,
    );

    final departureDate = startDate != null
        ? DateFormat('yyyy-MM-dd').format(startDate)
        : null;
    final List<int> statusIds = status != null
        ? [status == 'checkedin' ? 2 : 3]
        : [2, 3];

    provider.setFilters(
      departureDate: departureDate,
      bookingStatusId: statusIds,
    );

    provider.fetchBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RoomSeparatedBookingProvider>(
      builder: (context, provider, _) {
        final all = provider.bookings;
        final targetStatus = 'checkedin';
        final isTablet = ScreenUtil().screenWidth > 600;
        List<dynamic> filtered = all.where((b) {
          final bookingStatus = (b.bookingStatus ?? '')
              .toString()
              .toLowerCase();
          final matchesTarget =
              bookingStatus == 'checkedin' || bookingStatus == 'checkedout';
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
          return (matchesTarget || _isFilterActive) &&
              matchesSearch &&
              matchesFilters;
        }).toList();
        final int totalCount = (provider.pagination?.total ?? filtered.length);
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: PopScope(
            canPop: false,
            onPopInvoked: (didPop) async {
              if (!didPop) {
                await NavigationHelpers.navigateToDashboardByRole(context);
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
                        onTap: () async {
                          await NavigationHelpers.navigateToDashboardByRole(
                            context,
                          );
                        },
                        child: SizedBox(
                          height: isTablet ? 20.h : 28.h,
                          width: isTablet ? 20.w : 28.w,
                          child: Image.asset(
                            'assets/images/white_back_button.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Check-Out List',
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
                        onTap: provider.isLoading
                            ? null
                            : () async {
                                await showDateOnlyFilterBottomSheet(context, (
                                  filterData,
                                ) {
                                  _applyFilters(
                                    startDate:
                                        filterData['startDate'] as DateTime?,
                                    status: filterData['status'] as String?,
                                  );
                                });
                              },
                        child: _buildCountHeader(
                          totalCount,
                          "Today's Check-Out",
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
                        _emptyState("No Check-Out Bookings List found")
                      else
                        Expanded(
                          child: RefreshIndicator(
                            color: const Color(0xFF75985E),
                            onRefresh: _refresh,
                            child: ListView.separated(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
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
                                    isTablet:
                                        MediaQuery.of(context).size.width > 600,
                                    booking: booking,
                                    onMore: () =>
                                        showCheckInReservationBottomSheet(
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isTablet, RoomSeparatedBookingProvider provider) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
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
                        height: MediaQuery.of(context).size.width > 600
                            ? 28.h
                            : 32.h,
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
                              fontSize: MediaQuery.of(context).size.width > 600
                                  ? 6.sp
                                  : 11.sp,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: MediaQuery.of(context).size.width > 600
                                  ? 8.h
                                  : 6.h,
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
                              await showDateOnlyFilterBottomSheet(context, (
                                filterData,
                              ) {
                                _applyFilters(
                                  startDate:
                                      filterData['startDate'] as DateTime?,
                                  status: filterData['status'] as String?,
                                );
                              });
                            },
                      child: Opacity(
                        opacity: provider.isLoading ? 0.5 : 1.0,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.of(context).size.width > 600
                                ? 6.w
                                : 7.w,
                            vertical: MediaQuery.of(context).size.width > 600
                                ? 6.h
                                : 7.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF75985E),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Image.asset(
                            'assets/images/calendar.png',
                            width: MediaQuery.of(context).size.width > 600
                                ? 14.w
                                : 18.w,
                            height: MediaQuery.of(context).size.width > 600
                                ? 14.h
                                : 18.h,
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

  Widget _buildCountHeader(int count, String title) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _isFilterActive ? "Filtered Results" : title,
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width > 600
                    ? 8.sp
                    : 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 8.w),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: _isFilterActive
                        ? Colors.orange
                        : const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    children: [
                      Text(
                        count.toString(),
                        style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width > 600
                              ? 7.sp
                              : 10.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
                        size: MediaQuery.of(context).size.width > 600
                            ? 8.sp
                            : 12.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Clear',
                        style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width > 600
                              ? 6.sp
                              : 10.sp,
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
            fontSize: MediaQuery.of(context).size.width > 600 ? 7.sp : 11.sp,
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
        'Departure: ${DateFormat('dd MMM yyyy').format(_filterStartDate!)}',
      );
    }

    if (_filterStatus != null) {
      filters.add(
        'Status: ${_filterStatus == 'checkedin' ? 'Checked In' : 'Checked Out'}',
      );
    }

    return filters.isNotEmpty ? filters.join(' • ') : 'Filters applied';
  }

  Widget _emptyState(String message) => Expanded(
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hotel_outlined,
            color: const Color(0xFF9D9D9D),
            size: MediaQuery.of(context).size.width > 600 ? 50.sp : 70.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            message,
            style: TextStyle(
              fontSize: MediaQuery.of(context).size.width > 600 ? 8.sp : 14.sp,
              color: const Color(0xFF737373),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'No bookings found for this category',
            style: TextStyle(
              fontSize: MediaQuery.of(context).size.width > 600 ? 7.sp : 11.sp,
              color: const Color(0xFF989898),
            ),
          ),
        ],
      ),
    ),
  );

  bool matchesDate(dynamic booking, DateTime? start, DateTime? end) {
    if (start == null && end == null) return true;

    final date = booking.checkOutDate ?? booking.departureDate;
    if (date == null) return false;

    final d = DateTime(date.year, date.month, date.day);

    if (start != null && end != null) {
      return !d.isBefore(start) && !d.isAfter(end);
    }
    if (start != null) {
      return !d.isBefore(start);
    }
    if (end != null) {
      return !d.isAfter(end);
    }
    return true;
  }

  bool matchesStatus(dynamic booking, String? status) {
    if (status == null) return true;
    return (booking.bookingStatus?.toLowerCase() ?? '') == status.toLowerCase();
  }
}

Future<dynamic> showDateOnlyFilterBottomSheet(
  BuildContext context,
  Function(Map<String, dynamic>) onApplyFilter,
) {
  DateTime? startDate;
  String? selectedStatus;

  final width = MediaQuery.of(context).size.width;
  final isTablet = width > 600;

  // Status options
  final List<Map<String, dynamic>> statusOptions = [
    {'label': 'Checked In', 'value': 'checkedin'},
    {'label': 'Checked Out', 'value': 'checkedout'},
    {'label': 'Both', 'value': null},
  ];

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
          left: isTablet ? 0 : 16,
          right: isTablet ? 0 : 16,
          top: 20,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: isTablet ? 16.w : 0),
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
                            borderRadius: BorderRadius.circular(8.sp),
                            border: Border.all(color: Colors.grey.shade300),
                            color: Colors.white,
                            shape: BoxShape.rectangle,
                          ),
                          child: Icon(Icons.close, size: isTablet ? 14 : 20),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),

                  // Departure Date Filter
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final DateTime? picked = await showDialog<DateTime>(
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
                                      borderRadius: BorderRadius.circular(12.r),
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
                                                  startDate ?? DateTime.now(),
                                              firstDate: DateTime(2020),
                                              lastDate: DateTime(2030),
                                              onDateChanged: (date) {
                                                Navigator.pop(context, date);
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
                              horizontal: isTablet ? 10.w : 14.w,
                              vertical: isTablet ? 8.h : 12.h,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.asset(
                                  'assets/images/calendar.png',
                                  height: isTablet ? 12.h : 18.h,
                                  width: isTablet ? 12.w : 18.w,
                                  color: Color(0xFF75985E),
                                ),
                                SizedBox(width: 8.w),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Departure Date",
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

                  SizedBox(height: isTablet ? 12.h : 18.h),

                  // Status Filter
                  Text(
                    'Status',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  // Status options as horizontal chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: statusOptions.map((status) {
                        final bool isSelected =
                            selectedStatus == status['value'];
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedStatus = status['value'] as String?;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 12.w : 16.w,
                                vertical: isTablet ? 6.h : 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Color(0xFF75985E)
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: isSelected
                                      ? Color(0xFF75985E)
                                      : Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                status['label'],
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  SizedBox(height: isTablet ? 20.h : 24.h),

                  // Apply Filter Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF75985E),
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 8.h : 8.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        final filterData = {
                          'startDate': startDate,
                          'status': selectedStatus,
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

                  // Clear Filters Button
                  if (startDate != null || selectedStatus != null)
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: isTablet ? 8.h : 8.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          onPressed: () {
                            setState(() {
                              startDate = null;
                              selectedStatus = null;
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
            );
          },
        ),
      );
    },
  );
}

void showCheckInReservationBottomSheet(
  BuildContext context,
  NewBookingRoomMapItem booking,
  final bool canEditAndDelete,
) {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    constraints: isTablet
        ? BoxConstraints(maxWidth: MediaQuery.of(context).size.width)
        : null,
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
            SizedBox(height: 8.h),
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
