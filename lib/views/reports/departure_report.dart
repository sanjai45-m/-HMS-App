import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/utils/helpers.dart';
import '../../../providers/reports/bookings_report_provider.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../models/reports_model/bookings_report_model.dart';
import '../../models/reports_model/bookings_report_request_model.dart';
import '../../providers/reports/bookings_bytes_report_provider.dart';
import '../menu/menu_screen.dart';


class DepartureReportScreen extends StatefulWidget {
  const DepartureReportScreen({super.key});

  @override
  State<DepartureReportScreen> createState() => _DepartureReportScreenState();
}

class _DepartureReportScreenState extends State<DepartureReportScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _isFilterActive = false;
  List<dynamic> _allBookings = [];
  late final ScrollController _scrollController;
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  String _headerMonthLabel = "";
  String _headerRangeLabel = "";
  String? _selectedPaymentStatus;
  Uint8List? _reportPdfBytes;
  bool _isSharing = false;
  late BookingsBytesReportProvider _pdfProvider;


  @override
  void initState() {
    super.initState();
    _pdfProvider = BookingsBytesReportProvider();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);


    _selectedDateRange = DateTimeRange(start: start, end: end);
    _fromDate = _formatDate(start);
    _toDate = _formatDate(end);

    _updateHeaderLabels();

    _fetchBookings();
  }

  String? _mapPaymentStatusForApi(String? uiStatus) {
    if (uiStatus == null) return null;
    switch (uiStatus) {
      case "Paid":
        return "paid";
      case "Not Paid":
        return "pending";
      case "Pending":
        return "partial";
      default:
        return null;
    }
  }


  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String get _paymentStatusLabel {
    if (_selectedPaymentStatus == null) return "Payment Status";
    return _selectedPaymentStatus!;
  }


  void _updateHeaderLabels() {
    final range = _selectedDateRange!;
    _headerMonthLabel = DateFormat.yMMMM().format(range.start);
    _headerRangeLabel =
    "${DateFormat('dd/MM/yyyy').format(range.start)} - ${DateFormat('dd/MM/yyyy').format(range.end)}";
  }

  Future<void> _fetchBookings() async {

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<BookingsReportProvider>(context, listen: false,);

      final int checkedInStatusIds = 2;

      provider.setFilters(
        bookingStatusId: checkedInStatusIds,
        departureDateFilter: DateRangeFilter(
          fromDate: _fromDate,
          toDate: _toDate,
        ),reportType: 'Departure Report',
      );

      await provider.fetchBookingsReport();
      if (mounted) {
        setState(() {
          _allBookings = provider.bookings;
        });
      }
    });
  }

  Future<void> _fetchPdf() async {
    _syncPdfFilters();

    final bytes = await _pdfProvider.fetchBookingBytesReportPdf();
    if (!mounted) return;

    setState(() {
      _reportPdfBytes = bytes;
    });
  }

  void _syncPdfFilters() {
    _pdfProvider.setFilters(
      bookingStatusId: 2,
      departureDateFilter: DateRangeFilter(
        fromDate: _fromDate,
        toDate: _toDate,
      ),reportType: 'Departure Report',
      paymentStatus: _mapPaymentStatusForApi(_selectedPaymentStatus),
    );
  }

  void _onScroll() {
    final provider = Provider.of<BookingsReportProvider>(
      context,
      listen: false,
    );
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    const threshold = 200.0;

    if (currentScroll >= (maxScroll - threshold)) {
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchBookingsReport(loadMore: true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final provider = Provider.of<BookingsReportProvider>(context, listen: false,);
    final int checkedInStatusIds = 2;

    provider.setFilters(
      bookingStatusId: checkedInStatusIds,
      departureDateFilter: DateRangeFilter(
        fromDate: _fromDate,
        toDate: _toDate,
      ),reportType: 'Departure Report',
    );

    await provider.fetchBookingsReport();
    if (mounted) {
      setState(() {
        _allBookings = provider.bookings;
        _isFilterActive = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingsReportProvider>(
      builder: (context, provider, _) {
        final isTablet = ScreenUtil().screenWidth > 600;

        return GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Scaffold(
              backgroundColor: Color(0xffF3F3F3),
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
                        onTap: () => pushAndRemoveUntilFast(context, MenuScreen(), (route) => route.isFirst, ms: 100,),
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
                          'Departure Report',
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
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  final picked = await _showCustomDatePicker(
                                    context,
                                    _selectedDateRange,
                                  );

                                  if (picked != null) {
                                    setState(() {
                                      _selectedDateRange = picked;
                                      _fromDate = _formatDate(picked.start);
                                      _toDate = _formatDate(picked.end);
                                      _updateHeaderLabels();
                                    });

                                    final provider = context.read<BookingsReportProvider>();
                                    provider.setFilters(
                                      bookingStatusId: 2,
                                      departureDateFilter: DateRangeFilter(
                                        fromDate: _fromDate,
                                        toDate: _toDate,
                                      ),reportType: 'Departure Report',
                                    );

                                    await provider.fetchBookingsReport();
                                  }
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          _headerMonthLabel,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Icon(Icons.keyboard_arrow_down_rounded, size: isTablet ? 14.sp : 18.sp),
                                      ],
                                    ),
                                    Text(
                                      _headerRangeLabel,
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 10.sp,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _showStatusFilterBottomSheet(context),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 8.w : 10.w,
                                      vertical: isTablet ? 5.h : 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6.r),
                                      border: Border.all(color: Colors.grey.shade300),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          _paymentStatusLabel,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: _selectedPaymentStatus == null
                                                ? Colors.grey
                                                : Colors.black,
                                          ),
                                        ),
                                        Icon(Icons.keyboard_arrow_down_rounded, size: isTablet ? 14.sp : 18.sp),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "Departure List",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.5.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Text(
                                        "Total:",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 11.5.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      SizedBox(width: 6.w),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 7.w,
                                          vertical: 2.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF75985E),
                                          borderRadius: BorderRadius.circular(10.r),
                                        ),
                                        child: Text(
                                          (provider.pagination?.total ?? provider.bookings.length).toString(),
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 10.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (provider.bookings.isNotEmpty) ...[
                                SizedBox(height: 5.h),
                                SizedBox(
                                  width: double.infinity,
                                  height: isTablet ? 30.h : 34.h,
                                  child: ElevatedButton.icon(
                                    onPressed: _isSharing ? null : () async {
                                      setState(() => _isSharing = true);

                                      await _fetchPdf();

                                      if (_reportPdfBytes == null) {
                                        setState(() => _isSharing = false);
                                        ToastService.showError(context, "Failed to generate report");
                                        return;
                                      }

                                      final tempDir = await getTemporaryDirectory();
                                      final file = File("${tempDir.path}/Departure_Report.pdf");
                                      await file.writeAsBytes(_reportPdfBytes!);

                                      await Share.shareXFiles(
                                        [XFile(file.path)],
                                        text: "Departure Report ($_headerRangeLabel)",
                                      );

                                      setState(() => _isSharing = false);
                                    },
                                    icon: Icon(Icons.download, size: isTablet ? 14.sp : 18.sp, color: Colors.white),
                                    label: Text(
                                      'Export Invoice',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF75985E),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5.r),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 5.h),
                              ],
                              SizedBox(height: 5.h),
                              Expanded(
                                child: provider.isLoading && provider.bookings.isEmpty
                                    ? const Center(child: CircularProgressIndicator())
                                    : provider.bookings.isEmpty
                                    ? _emptyState("No Departure List found")
                                    : ListView.separated(
                                  controller: _scrollController,
                                  itemCount: provider.bookings.length,
                                  separatorBuilder: (_, __) => SizedBox(height: 4.h),
                                  itemBuilder: (context, index) {
                                    final booking = provider.bookings[index];
                                    return CommonReportCard(
                                      isTablet: isTablet,
                                      booking: booking,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 7.h,)
                    ],
                  )

                ],
              ),
            ));
      },
    );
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
        ],
      ),
    ),
  );

  void _showStatusFilterBottomSheet(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    String? tempStatus = _selectedPaymentStatus;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (modalContext) {
        return SafeArea(
          top: false,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 15.w : 18.w,
              vertical: isTablet ? 12.h : 15.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(14.r),
              ),
            ),
            child: StatefulBuilder(
              builder: (context, setModalState) {

                Widget _statusTile(String label) {
                  final bool isSelected = tempStatus == label;

                  return GestureDetector(
                    onTap: () async {
                      setModalState(() {
                        tempStatus = label;
                      });

                      setState(() {
                        _selectedPaymentStatus = label;
                      });

                      final provider = context.read<BookingsReportProvider>();

                      final apiStatus = _mapPaymentStatusForApi(label);

                      provider.setFilters(
                        bookingStatusId: 2,
                        departureDateFilter: DateRangeFilter(
                          fromDate: _fromDate,
                          toDate: _toDate,
                        ),reportType: 'Departure Report',
                        paymentStatus: apiStatus,
                      );


                      await provider.fetchBookingsReport();

                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: isTablet ? 5.h : 8.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 8.w : 12.w,
                        vertical: isTablet ? 6.h : 12.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6.r),
                        border: isSelected
                            ? Border.all(color: const Color(0xFF75985E))
                            : null,
                        color: isSelected
                            ? const Color(0xFF75985E).withOpacity(0.08)
                            : Colors.transparent,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: const Color(0xFF75985E),
                              size: isTablet ? 14.sp : 18.sp,
                            ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Payment Status",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: isTablet ? 4.h : 6.h),
                    _statusTile("Paid"),
                    _statusTile("Not Paid"),
                    _statusTile("Pending"),
                    SizedBox(height: isTablet ? 2.h : 4.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(modalContext),
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        SizedBox(width: 20.w),
                        GestureDetector(
                          onTap: () async {
                            setState(() {
                              _selectedPaymentStatus = tempStatus;
                            });

                            final provider = context.read<BookingsReportProvider>();

                            provider.setFilters(
                              bookingStatusId: 2,
                              departureDateFilter: DateRangeFilter(
                                fromDate: _fromDate,
                                toDate: _toDate,
                              ),reportType: 'Departure Report',
                              paymentStatus: _mapPaymentStatusForApi(_selectedPaymentStatus),

                            );

                            await provider.fetchBookingsReport();
                            Navigator.pop(modalContext);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 15.w : 18.w,
                              vertical: isTablet ? 6.h : 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF75985E),
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child: Text(
                              "Apply",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                              ),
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
        );
      },
    );
  }
}

Future<DateTimeRange?> _showCustomDatePicker(
    BuildContext context,
    DateTimeRange? selectedDateRange,
    ) async {
  DateTime? rangeStart = selectedDateRange?.start != null
      ? DateTime(selectedDateRange!.start.year, selectedDateRange!.start.month, selectedDateRange!.start.day)
      : null;
  DateTime? rangeEnd = selectedDateRange?.end != null
      ? DateTime(selectedDateRange!.end.year, selectedDateRange!.end.month, selectedDateRange!.end.day)
      : null;

  DateTime displayedMonth = DateTime(
    selectedDateRange?.start?.year ?? DateTime.now().year,
    selectedDateRange?.start?.month ?? DateTime.now().month,
    1,
  );

  final isTablet = ScreenUtil().screenWidth > 600;
  final headerColor = const Color(0xff75985E);
  final rangeFillColor = const Color(0x1AE85829);

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  return await showDialog<DateTimeRange>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        child: StatefulBuilder(builder: (context, setState) {
          final year = displayedMonth.year;
          final month = displayedMonth.month;
          final firstOfMonth = DateTime(year, month, 1);
          final firstWeekdayIndex = firstOfMonth.weekday % 7;
          final daysInMonth = DateTime(year, month + 1, 1).subtract(const Duration(days: 1)).day;

          final totalCells = (() {
            final raw = firstWeekdayIndex + daysInMonth;
            final rows = (raw / 7).ceil();
            return rows * 7;
          })();
          final rows = (totalCells / 7).ceil();
          final calendarHeight = isTablet ? 240.h : 210.h;
          final weekdayRowHeight = isTablet ? 40.h : 28.h;
          final dayGridHeight = calendarHeight - weekdayRowHeight;
          final cellHeight = dayGridHeight / rows;

          void _onDayTap(DateTime tapped) {
            final t = _dateOnly(tapped);
            setState(() {
              if (rangeStart == null) {
                rangeStart = t;
                rangeEnd = null;
              } else if (rangeStart != null && rangeEnd == null) {
                if (t.isBefore(rangeStart!)) {
                  rangeEnd = rangeStart;
                  rangeStart = t;
                } else {
                  rangeEnd = t;
                }
              } else {
                rangeStart = t;
                rangeEnd = null;
              }
            });
          }

          return Container(
            width: isTablet ? 220.w : 85.w,
            padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.chevron_left, size: isTablet ? 18.sp : 22),
                      onPressed: () {
                        setState(() {
                          displayedMonth = DateTime(displayedMonth.year, displayedMonth.month - 1, 1);
                        });
                      },
                    ),
                    Text(
                      DateFormat.yMMMM().format(displayedMonth),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.chevron_right, size: isTablet ? 18.sp : 22),
                      onPressed: () {
                        setState(() {
                          displayedMonth = DateTime(displayedMonth.year, displayedMonth.month + 1, 1);
                        });
                      },
                    ),
                  ],
                ),

                SizedBox(height: isTablet ? 4.h : 6.h),
                Container(
                  height: weekdayRowHeight,
                  child: Row(
                    children: List.generate(7, (i) {
                      const weekdayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                      return Expanded(
                        child: Center(
                          child: Text(
                            weekdayNames[i],
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(
                  height: calendarHeight - weekdayRowHeight,
                  child: Column(
                    children: List.generate(rows, (row) {
                      return SizedBox(
                        height: cellHeight,
                        child: Row(
                          children: List.generate(7, (col) {
                            final cellIndex = row * 7 + col;
                            final dayNumber = cellIndex - firstWeekdayIndex + 1;
                            if (cellIndex < firstWeekdayIndex || dayNumber > daysInMonth) {
                              return Expanded(child: SizedBox());
                            }
                            final dayDate = DateTime(year, month, dayNumber);
                            final today = _dateOnly(DateTime.now());
                            final isToday = _isSameDay(dayDate, today);
                            final start = rangeStart;
                            final end = rangeEnd;
                            final inRange = start != null && end != null && (dayDate.isAfter(start) && dayDate.isBefore(end));
                            final isStart = start != null && _isSameDay(dayDate, start);
                            final isEnd = end != null && _isSameDay(dayDate, end);

                            Widget cellChild;
                            if (isStart || isEnd) {
                              cellChild = Container(
                                width: isTablet ? 30.w : 36.w,
                                height: isTablet ? 30.w : 36.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: headerColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                              );
                            } else if (inRange) {
                              cellChild = Container(
                                width: isTablet ? 30.w : 36.w,
                                height: isTablet ? 30.w : 36.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: rangeFillColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                              );
                            } else if (isToday) {
                              cellChild = Container(
                                width: isTablet ? 30.w : 36.w,
                                height: isTablet ? 30.w : 36.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: headerColor, width: 1.4),
                                ),
                                child: Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            } else {
                              cellChild = Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              );
                            }
                            return Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18.r),
                                onTap: () => _onDayTap(dayDate),
                                child: Center(child: cellChild),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                  ),
                ),

                SizedBox(height: isTablet ? 14.h : 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: headerColor,
                          fontWeight: FontWeight.w500,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: isTablet ? 18.w : 12.w),
                    TextButton(
                      onPressed: () {
                        if (rangeStart == null) {
                          Navigator.of(dialogContext).pop(null);
                        } else {
                          final result = DateTimeRange(
                            start: _dateOnly(rangeStart!),
                            end: _dateOnly(rangeEnd ?? rangeStart!),
                          );
                          Navigator.of(dialogContext).pop(result);
                        }
                      },
                      child: Text(
                        'OK',
                        style: TextStyle(
                          color: headerColor,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      );
    },
  );
}

class CommonReportCard extends StatelessWidget {
  final bool isTablet;
  final BookingsReportModelItem booking;
  final VoidCallback? onMore;

  const CommonReportCard({
    super.key,
    required this.isTablet,
    required this.booking,
    this.onMore,
  });

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $ampm';
  }

  // String _formatCheckInDate(DateTime dt) {
  //   final now = DateTime.now();
  //   final today = DateTime(now.year, now.month, now.day);
  //   final checkInDay = DateTime(dt.year, dt.month, dt.day);
  //
  //   if (checkInDay == today) {
  //     return _formatTime(dt);
  //   } else {
  //     return _formatDateShort(dt);
  //   }
  // }

  String _formatCheckInDate(DateTime dt) {
    return DateFormat('dd MMM yyyy').format(dt);
  }


  String _formatDateShort(DateTime dt) {
    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final m = monthNames[dt.month - 1];
    final y = dt.year;
    return '$d $m $y';
  }

  String get _primaryGuestName {
    final name = booking.customerDetailDto.name ?? booking.customerDetailDto.customerName;
    if (name == null || name.trim().isEmpty) return 'N/A';
    return name;
  }

  double get _totalBill => booking.grandTotal;

  double get _balanceDue {
    final bal = booking.grandTotal - booking.totalPaid;
    return bal < 0 ? 0 : bal;
  }

  String get _paymentStatus {
    if (booking.totalPaid <= 0) return "Unpaid";
    if (_balanceDue > 0) return "Pending";
    return "Paid";
  }

  Color get _paymentStatusBg {
    switch (_paymentStatus) {
      case "Paid":
        return const Color(0xFFF3FFF8);
      case "Pending":
        return const Color(0xFFFFF8F3);
      default:
        return const Color(0xFFFFF3F3);
    }
  }

  Color get _paymentStatusTextColor {
    switch (_paymentStatus) {
      case "Paid":
        return const Color(0xFF1FA155);
      case "Pending":
        return const Color(0xFFFF7224);
      default:
        return const Color(0xFFE5425E);
    }
  }


  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'checkedin':
        return const Color(0xFFC0F5E6);
      case 'checkedout':
        return const Color(0xFFE1EBFF);
      case 'reserved':
        return const Color(0xFF97E7FF);
      case 'cancelled':
        return const Color(0xFFFFF4F4);
      case 'noshow':
        return const Color(0xFF737373);
      default:
        return const Color(0xFF737373);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'checkedin':
        return const Color(0xFF222222);
      case 'checkedout':
        return const Color(0xFF1D68FF);
      case 'reserved':
        return Color(0xFF222222);
      case 'cancelled':
        return const Color(0xFFE13535);
      default:
        return Colors.white;
    }
  }

  Widget _dottedSeparator() {
    return SizedBox(
      height: 2.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 8.0;
          const dashSpace = 5.0;
          final count = (constraints.maxWidth / (dashWidth + dashSpace))
              .floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.max,
            children: List.generate(count, (_) {
              return Container(
                width: dashWidth,
                height: 1.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  List<MapEntry<String, List<int>>> _groupRoomDetails() {
    final Map<String, List<int>> grouped = {};
    final key = booking.roomTypeName.trim();
    grouped.putIfAbsent(key, () => []).add(1);
    return grouped.entries.toList();
  }


  @override
  Widget build(BuildContext context) {
    final double containerRadius = 8.r;
    final groupedRooms = _groupRoomDetails();


    String getInitials(String name) {
      final parts = name.trim().split(RegExp(r'\s+'));
      if (parts.isEmpty) return '';
      if (parts.length == 1) return parts.first[0].toUpperCase();
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }

    Widget buildAvatar({
      required String name,
      required bool isTablet,
    }) {
      final initials = getInitials(name);
      final color = pickAvatarColor(name);

      return Container(
        width: isTablet ? 26.w : 32.w,
        height: isTablet ? 26.w : 32.w,
        decoration: BoxDecoration(
          color: color.bg,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          initials,
          style: TextStyle(
            fontSize: isTablet ? 9.sp : 12.sp,
            fontWeight: FontWeight.w700,
            color: color.text,
          ),
        ),
      );
    }


    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7.r),

        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  buildAvatar(
                    name: _primaryGuestName,
                    isTablet: isTablet,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            text: 'Res ID: #${booking.bookingCode} - ',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF737373),
                            ),
                            children: [
                              TextSpan(
                                text: '${booking.priority} ⭐',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          _primaryGuestName,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: _paymentStatusBg,
                      borderRadius: BorderRadius.circular(5.r),
                      border: Border.all(
                        color: _paymentStatusTextColor,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _paymentStatus,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 9.sp,
                        color: _paymentStatusTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 7.h),
              _dottedSeparator(),
              SizedBox(height: 3.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total Bill",
                          style: TextStyle(
                            fontSize: isTablet ? 7.5.sp : 11.sp,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "₹ ${_totalBill.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Balance Due",
                          style: TextStyle(
                            fontSize: isTablet ? 7.5.sp : 11.sp,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "₹ ${_balanceDue.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 3.h),
              _dottedSeparator(),
              SizedBox(height: 7.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check In',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff737373),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/tim.png',
                              width: isTablet ? 11.sp : 13.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              _formatCheckInDate(booking.checkInDate),
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check Out',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff737373),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/tim.png',
                              width: isTablet ? 11.sp : 13.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              _formatDateShort(booking.checkOutDate),
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Stay Duration',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff737373),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          '${booking.noOfDays} NIGHTS',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF475CB2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
            ],
          ),
        ),
      ),
    );
  }

}


class AvatarColor {
  final Color bg;
  final Color text;
  const AvatarColor(this.bg, this.text);
}

final avatarColors = [
  AvatarColor(Color(0xFFE3F2FD), Color(0xFF1E88E5)),
  AvatarColor(Color(0xFFE8F5E9), Color(0xFF43A047)),
  AvatarColor(Color(0xFFFFF3E0), Color(0xFFFB8C00)),
  AvatarColor(Color(0xFFFCE4EC), Color(0xFFD81B60)),
  AvatarColor(Color(0xFFF9FFEA), Color(0xFF9ECD2A)),
  AvatarColor(Color(0xFFEDE7F6), Color(0xFF5E35B1)),
];

AvatarColor pickAvatarColor(String key) {
  final index = key.hashCode.abs() % avatarColors.length;
  return avatarColors[index];
}
