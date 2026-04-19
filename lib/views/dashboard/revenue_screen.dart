import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/dashboard/revenue_details_model.dart';
import '../../providers/dashboard/revenue_details_provider.dart';
import '../../widgets/reports/filter_chip.dart';

class RevenueScreen extends StatefulWidget {
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final String? initialType;
  final String? initialSource;

  const RevenueScreen({
    super.key,
    this.initialStartDate,
    this.initialEndDate,
    this.initialType,
    this.initialSource,
  });

  @override
  State<RevenueScreen> createState() => _RevenueScreenState();
}


class _RevenueScreenState extends State<RevenueScreen> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _selectedBookingSource = 'All Sources';
  RevenueDetailsModel? _selectedBooking;
  DateTime? _startDate;
  DateTime? _endDate;
  String _dateRangeLabel = "Date Range";
  String? _initialSource;


  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);

    _endDate = widget.initialEndDate ?? DateTime.now();
    _startDate =
        widget.initialStartDate ?? _endDate!.subtract(const Duration(days: 1));

    _initialSource = widget.initialSource;

    _updateDateRangeLabel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RevenueDetailsProvider>();

      if (widget.initialType != null) {
        provider.updateSelectedType(widget.initialType!);
      }

      _fetchInitialData();
    });
  }


  void _fetchInitialData() {
    final provider = context.read<RevenueDetailsProvider>();
    if (_startDate != null && _endDate != null) {
      provider.fetchRevenueDetails(
        fromDate: _startDate!,
        toDate: _endDate!,
        type: provider.selectedType,
        source: _initialSource,
      );
    }
  }


  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {}
  }

  void _handleSearch(String query) {
    setState(() {});
  }

  void _updateDateRangeLabel() {
    if (_startDate != null && _endDate != null) {
      final startFormat = DateFormat('dd MMM yyyy').format(_startDate!);
      final endFormat = DateFormat('dd MMM yyyy').format(_endDate!);
      setState(() {
        _dateRangeLabel = "$startFormat - $endFormat";
      });
    } else {
      setState(() {
        _dateRangeLabel = "Date Range";
      });
    }
  }

  Future<void> _openCustomCalendarDialog() async {
    final provider = context.read<RevenueDetailsProvider>();
    final isTablet = ScreenUtil().screenWidth > 600;

    List<DateTime?> initialDates = [];
    if (_startDate != null) initialDates.add(_startDate);
    if (_endDate != null) initialDates.add(_endDate);

    final config = CalendarDatePicker2Config(
      calendarType: CalendarDatePicker2Type.range,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      currentDate: DateTime.now(),
      controlsTextStyle: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: isTablet ? 7.sp : 14.sp,
      ),
      selectedRangeHighlightColor: const Color(0xFF75985E).withOpacity(0.15),
      selectedRangeDayTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      selectedDayHighlightColor: const Color(0xFF75985E),
      dayTextStyle: const TextStyle(color: Colors.black),
      weekdayLabelTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
    );

    final result = await showDialog<List<DateTime?>>(
      context: context,
      builder: (ctx) {
        List<DateTime?> selectedDates = List.from(initialDates);

        return Theme(
          data: Theme.of(ctx).copyWith(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            hoverColor: Colors.transparent,
            colorScheme: const ColorScheme.light(primary: Color(0xFF75985E)),
          ),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Material(
                elevation: 10,
                color: Colors.white,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? 300.w : 340.w,
                    maxHeight: isTablet ? 250.h : 320.h,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 12.h,
                    ),
                    child: StatefulBuilder(
                      builder: (contextSB, setStateSB) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: CalendarDatePicker2(
                                  config: config,
                                  value: selectedDates,
                                  onValueChanged: (dates) => setStateSB(
                                    () => selectedDates = List.from(dates),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(null),
                                  child: Text(
                                    'CANCEL',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[700],
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                TextButton(
                                  onPressed: () {
                                    if (selectedDates.isEmpty) {
                                      Navigator.of(ctx).pop(null);
                                      return;
                                    }

                                    DateTime? start = selectedDates[0];
                                    DateTime? end = selectedDates.length > 1
                                        ? selectedDates[1]
                                        : null;

                                    if (start != null) {
                                      start = DateTime(
                                        start.year,
                                        start.month,
                                        start.day,
                                      );
                                    }
                                    if (end != null) {
                                      end = DateTime(
                                        end.year,
                                        end.month,
                                        end.day,
                                      );
                                    } else if (selectedDates.length < 2) {
                                      ToastService.showError(context, "Please select a check-out date");

                                      return;
                                    }
                                    Navigator.of(ctx).pop([start, end]);
                                  },
                                  child: Text(
                                    'OK',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF75985E),
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _startDate = result[0];
        _endDate = result.length > 1 ? result[1] : null;
        _updateDateRangeLabel();
      });

      if (_startDate != null && _endDate != null) {
        provider.fetchRevenueDetails(
          fromDate: _startDate!,
          toDate: _endDate!,
          type: provider.selectedType,
          source: _initialSource,
        );

      }
    }
  }

  Widget _buildBookingCardSummary(
    BuildContext context,
    RevenueDetailsModel booking,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedBooking = booking;
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xffEDEDED)),
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.customerName,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF101828),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: _getSourceColor(booking.bookingSource),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    booking.bookingSource.toUpperCase(),
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 10.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking ID',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xFF667085),
                      ),
                    ),
                    Text(
                      booking.bookingId.toString(),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF101828),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rooms',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xFF667085),
                      ),
                    ),
                    Text(
                      booking.totalNoOfRooms.toString(),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF101828),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Check-in',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xFF667085),
                      ),
                    ),
                    Text(
                      DateFormat('dd MMM yyyy').format(booking.checkinDate),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF101828),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12.h),

            Divider(height: 1.h, color: Colors.grey[300]),
            SizedBox(height: 12.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grand Total',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xFF667085),
                      ),
                    ),
                    Text(
                      '₹ ${booking.grandTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF101828),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paid Amount',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xFF667085),
                      ),
                    ),
                    Text(
                      '₹ ${booking.paidAmount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pending Amount',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xFF667085),
                      ),
                    ),
                    Text(
                      '₹ ${booking.pendingAmount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFEF5350),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.keyboard_arrow_down,
                  size: isTablet ? 12.sp : 16.sp,
                  color: const Color(0xFF75985E),
                ),
                Text(
                  'Tap to view details',
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    color: const Color(0xFF75985E),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingDetails(
    BuildContext context,
    RevenueDetailsModel booking,
  ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('hh:mm a');

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF75985E), Color(0xFF75985E)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: isTablet
              ? EdgeInsets.only(top: 45.h, left: 12.w, right: 12.w, bottom: 5.h)
              : EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 10.h,
                  left: 16.w,
                  right: 16.w,
                  bottom: 10.h,
                ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedBooking = null;
                  });
                },
                child: Image.asset(
                  'assets/images/white_back_button.png',
                  width: isTablet ? 20.w : 26.w,
                  height: isTablet ? 20.h : 26.h,
                ),
              ),
              Expanded(
                child: Text(
                  "Booking Details",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                ),
              ),
              SizedBox(width: isTablet ? 20.w : 26.w),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
        child: Container(
          padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xffEDEDED)),
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      booking.customerName,
                      style: TextStyle(
                        fontSize: isTablet ? 9.sp : 13.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF101828),
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 8.w : 12.w,
                      vertical: isTablet ? 4.h : 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: _getSourceColor(booking.bookingSource),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      booking.bookingSource.toUpperCase(),
                      style: TextStyle(
                        fontSize: isTablet ? 6.sp : 11.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 12.h : 16.h),

              Row(
                children: [
                  _buildDetailItem(
                    icon: Icons.confirmation_number,
                    label: 'Booking ID',
                    value: booking.bookingId.toString(),
                    isTablet: isTablet,
                  ),
                  SizedBox(width: isTablet ? 12.w : 16.w),
                  _buildDetailItem(
                    icon: Icons.code,
                    label: 'Booking Code',
                    value: booking.bookingCode,
                    isTablet: isTablet,
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 12.h : 16.h),

              Row(
                children: [
                  _buildDetailItem(
                    icon: Icons.phone,
                    label: 'Phone Number',
                    value:
                        booking.phoneNumber.isEmpty ||
                            booking.phoneNumber == '0'
                        ? 'N/A'
                        : booking.phoneNumber,
                    isTablet: isTablet,
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 12.h : 16.h),

              Row(
                children: [
                  _buildDetailItem(
                    icon: Icons.meeting_room,
                    label: 'Total Rooms',
                    value: booking.totalNoOfRooms.toString(),
                    isTablet: isTablet,
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 12.h : 16.h),

              Text(
                'Check-in Details',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF101828),
                ),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  _buildDetailItem(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value: dateFormat.format(booking.checkinDate),
                    isTablet: isTablet,
                  ),
                  SizedBox(width: isTablet ? 12.w : 16.w),
                  _buildDetailItem(
                    icon: Icons.access_time,
                    label: 'Time',
                    value: timeFormat.format(booking.checkinDate),
                    isTablet: isTablet,
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 12.h : 16.h),

              Text(
                'Check-out Details',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF101828),
                ),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  _buildDetailItem(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value: dateFormat.format(booking.checkoutDate),
                    isTablet: isTablet,
                  ),
                  SizedBox(width: isTablet ? 12.w : 16.w),
                  _buildDetailItem(
                    icon: Icons.access_time,
                    label: 'Time',
                    value: timeFormat.format(booking.checkoutDate),
                    isTablet: isTablet,
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 16.h : 24.h),

              Container(
                padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xffEDEDED)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Financial Summary',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF101828),
                      ),
                    ),
                    SizedBox(height: isTablet ? 12.h : 16.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Grand Total',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF667085),
                          ),
                        ),
                        Text(
                          '₹ ${booking.grandTotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF101828),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Paid Amount',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF667085),
                          ),
                        ),
                        Text(
                          '₹ ${booking.paidAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4CAF50),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pending Amount',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF667085),
                          ),
                        ),
                        Text(
                          '₹ ${booking.pendingAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFEF5350),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Icon(
              //       Icons.hotel,
              //       size: isTablet ? 10.sp : 14.sp,
              //       color: const Color(0xFF75985E),
              //     ),
              //     SizedBox(width: 8.w),
              //     Text(
              //       '${booking.checkoutDate.difference(booking.checkinDate).inDays} nights stay',
              //       style: TextStyle(
              //         fontSize: isTablet ? 8.sp : 12.sp,
              //         color: const Color(0xFF75985E),
              //         fontStyle: FontStyle.italic,
              //       ),
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isTablet,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: isTablet ? 8.sp : 14.sp,
                color: const Color(0xFF667085),
              ),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: const Color(0xFF667085),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Padding(
            padding: EdgeInsets.only(left: isTablet ? 18.sp : 22.sp),
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF101828),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSelector({
    required String title,
    required DateTime? date,
    required TimeOfDay time,
    required bool isTablet,
    required VoidCallback onTimeTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          date != null
              ? '$title: ${DateFormat('dd MMM').format(date)}'
              : '$title: -',
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 4.h),
        GestureDetector(
          onTap: onTimeTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.access_time,
                size: isTablet ? 12.sp : 14.sp,
                color: const Color(0xFF75985E),
              ),
              SizedBox(width: 4.w),
              Text(
                time.format(context),
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getSourceColor(String source) {
    switch (source.toLowerCase()) {
      case 'agoda':
        return const Color(0xFF4CAF50);
      case 'makemytrip':
        return const Color(0xFF2196F3);
      case 'direct walk-in':
        return const Color(0xFFFF9800);
      case 'booking':
        return const Color(0xFF9C27B0);
      case 'expedia':
        return const Color(0xFFE91E63);
      case 'goibibo':
        return const Color(0xFF00BCD4);
      case 'check-in':
        return const Color(0xFF795548);
      case 'web':
        return const Color(0xFF607D8B);
      default:
        return const Color(0xFF9C27B0);
    }
  }

  Widget _filters(RevenueDetailsProvider provider) {
    return Container(
      padding: EdgeInsets.all(14.r),
      color: Colors.white,
      child: Row(
        children: [
          FilterChipWidget(
            label: _dateRangeLabel,
            onTap: _openCustomCalendarDialog,
          ),
          SizedBox(width: 12.w),
          _buildTypeFilter(provider),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }

  Widget _buildTypeFilter(RevenueDetailsProvider provider) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final types = ['Revenue', 'Pending', 'Collected'];

    return SizedBox(
      width: 120.w,
      child: IgnorePointer(
        ignoring: true,
        child: PopupMenuButton<String>(
          offset: const Offset(0, 35),
          constraints: BoxConstraints(minWidth: 120.w, maxWidth: 120.w),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
          color: Colors.white,
          elevation: 2,
          padding: EdgeInsets.zero,
          itemBuilder: (BuildContext context) {
            return types.map((type) {
              return PopupMenuItem(
                value: type,
                height: 35.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Text(
                  type,
                  style: TextStyle(fontSize: isTablet ? 8.sp : 11.sp),
                ),
              );
            }).toList();
          },
          onSelected: (value) {
            provider.updateSelectedType(value);
            if (_startDate != null && _endDate != null) {
              provider.fetchRevenueDetails(
                fromDate: _startDate!,
                toDate: _endDate!,
                type: value,
                source: _initialSource,
              );

            }
          },
          child: Container(
            height: 30.h,
            padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(15.r),
              border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    provider.selectedType,
                    style: TextStyle(
                      color: const Color(0xFF45474C),
                      fontSize: isTablet ? 8.sp : 11.sp,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF45474C),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    if (_selectedBooking != null) {
      return _buildBookingDetails(context, _selectedBooking!);
    }

    return ResponsiveBuilder(
      builder: (context, _) {
        return Consumer<RevenueDetailsProvider>(
          builder: (context, provider, child) {
            final bookings = provider.searchRevenueDetails(
              _searchController.text,
            );

            final filteredBookings = _selectedBookingSource == 'All Sources'
                ? bookings
                : bookings
                      .where(
                        (booking) =>
                            booking.bookingSource == _selectedBookingSource,
                      )
                      .toList();

            final groupedBookings = provider.groupByCheckinDate(
              filteredBookings,
            );

            return Scaffold(
              backgroundColor: const Color(0xFFF9FAFB),
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF75985E), Color(0xFF75985E)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  padding: isTablet
                      ? EdgeInsets.only(
                          top: 45.h,
                          left: 12.w,
                          right: 12.w,
                          bottom: 5.h,
                        )
                      : EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 10.h,
                          left: 16.w,
                          right: 16.w,
                          bottom: 10.h,
                        ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_showSearch) {
                            setState(() {
                              _showSearch = false;
                              _searchController.clear();
                              _handleSearch('');
                            });
                          } else {
                            handleBackAction(context, BackAction.pop);
                          }
                        },
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          width: isTablet ? 20.w : 26.w,
                          height: isTablet ? 20.h : 26.h,
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: _showSearch
                              ? Container(
                                  key: const ValueKey('search'),
                                  height: isTablet ? 28.h : 30.h,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: TextField(
                                    controller: _searchController,
                                    autofocus: true,
                                    cursorColor: Colors.white,
                                    textAlign: TextAlign.start,
                                    textAlignVertical: TextAlignVertical.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Search Bookings",
                                      hintStyle: TextStyle(
                                        color: Colors.white70,
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: Icon(
                                                Icons.close,
                                                color: Colors.white,
                                                size: isTablet ? 10.sp : 18,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                _handleSearch('');
                                              },
                                            )
                                          : null,
                                    ),
                                    onChanged: _handleSearch,
                                  ),
                                )
                              : Text(
                                  "Revenue Dashboard",
                                  key: const ValueKey('title'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                  ),
                                ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _showSearch = !_showSearch;
                            if (!_showSearch) {
                              _searchController.clear();
                              _handleSearch('');
                            }
                          });
                        },
                        child: Image.asset(
                          'assets/images/header_search.png',
                          height: isTablet ? 20.h : 26.h,
                          width: isTablet ? 20.w : 26.w,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              body: Column(
                children: [
                  _filters(provider),
                  // if (bookings.isNotEmpty) ...[
                  //   Container(
                  //     padding: EdgeInsets.all(12.w),
                  //     color: Colors.white,
                  //     margin: EdgeInsets.only(bottom: 8.h),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.spaceAround,
                  //       children: [
                  //         _buildStatItem(
                  //           label: 'Total Revenue',
                  //           value:
                  //               '₹ ${provider.totalGrandTotal.toStringAsFixed(2)}',
                  //           color: const Color(0xFF101828),
                  //           isTablet: isTablet,
                  //         ),
                  //         _buildStatItem(
                  //           label: 'Collected',
                  //           value:
                  //               '₹ ${provider.totalPaidAmount.toStringAsFixed(2)}',
                  //           color: const Color(0xFF4CAF50),
                  //           isTablet: isTablet,
                  //         ),
                  //         _buildStatItem(
                  //           label: 'Pending',
                  //           value:
                  //               '₹ ${provider.totalPendingAmount.toStringAsFixed(2)}',
                  //           color: const Color(0xFFEF5350),
                  //           isTablet: isTablet,
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ],

                  if (provider.isLoading) ...[
                    Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: const Color(0xFF75985E),
                        ),
                      ),
                    ),
                  ] else if (provider.errorMessage != null) ...[
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 40.w,
                              color: Colors.red,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              provider.errorMessage!,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: Colors.red,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12.h),
                            ElevatedButton(
                              onPressed: _fetchInitialData,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF75985E),
                              ),
                              child: Text(
                                'Retry',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else if (bookings.isEmpty) ...[
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/no_feedback.png',
                              width: 200.w,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              "No Booking Records Found",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 16.h),
                        itemCount: groupedBookings.entries.length,
                        itemBuilder: (context, index) {
                          final entry = groupedBookings.entries.elementAt(
                            index,
                          );

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                  top: 16.h,
                                  bottom: 8.h,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: isTablet ? 10.sp : 16.sp,
                                      color: const Color(0xFF75985E),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF444444),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 4.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF75985E),
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                      ),
                                      child: Text(
                                        '${entry.value.length} bookings',
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 11.sp,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ...entry.value.map(
                                (booking) =>
                                    _buildBookingCardSummary(context, booking),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
    required bool isTablet,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 6.sp : 10.sp,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
