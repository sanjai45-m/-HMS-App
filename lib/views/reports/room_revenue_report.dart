import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/utils/helpers.dart';
import '../../providers/reports/revenue_report_provider.dart';
import '../../providers/reports/room_revenue_bytes_report_provider.dart';


class RoomRevenueReportScreen extends StatefulWidget {
  const RoomRevenueReportScreen({super.key});

  @override
  State<RoomRevenueReportScreen> createState() => _RoomRevenueReportScreenState();
}

class _RoomRevenueReportScreenState extends State<RoomRevenueReportScreen> {
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  String _headerMonthLabel = "";
  String _headerRangeLabel = "";
  String? _selectedPaymentStatus;
  bool _isSharing = false;
  String? _selectedItem;
  late final ScrollController _scrollController;
  String? _selectedStatus;
  bool _isDateSelected = false;
  late RoomRevenueBytesReportProvider _pdfProvider;
  Uint8List? _reportPdfBytes;

  @override
  void initState() {
    super.initState();
    _pdfProvider = context.read<RoomRevenueBytesReportProvider>();

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _selectedDateRange = DateTimeRange(start: start, end: end);
    _fromDate = _formatDate(start);
    _toDate = _formatDate(end);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RevenueReportProvider>();
      provider.setFilters(
        status: mapUiStatusToApi(_selectedStatus),
        fromDate: _fromDate,
        toDate: _toDate,
      );
      provider.fetchRevenueReport();
    });

    _updateHeaderLabels();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 200) {
      final provider = context.read<RevenueReportProvider>();
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchRevenueReport(loadMore: true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchPdf() async {
    _syncPdfFilters();

    final bytes = await _pdfProvider.fetchRoomRevenuePdfReport();
    if (!mounted) return;

    setState(() {
      _reportPdfBytes = bytes;
    });
  }

  void _syncPdfFilters() {
    _pdfProvider.setFilters(
      status: mapUiStatusToApi(_selectedStatus),
      fromDate: _fromDate,
      toDate: _toDate,
    );


  }


  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String? mapUiStatusToApi(String? uiStatus) {
    switch (uiStatus) {
      case 'Paid':
        return 'paid';
      case 'Unpaid':
        return 'unpaid';
      case 'Pending':
        return 'partial';
      default:
        return null;
    }
  }

  void _updateHeaderLabels() {
    final range = _selectedDateRange!;
    _headerMonthLabel = DateFormat.yMMMM().format(range.start);
    _headerRangeLabel =
    "${DateFormat('dd/MM/yyyy').format(range.start)} - ${DateFormat('dd/MM/yyyy').format(range.end)}";
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet = sizingInfo.deviceScreenType ==
              DeviceScreenType.tablet;

          return GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Scaffold(
              backgroundColor: const Color(0xffF3F3F3),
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
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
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
                          'Room Revenue Report',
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
              body: Column(
                children: [
                  Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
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
                        _buildFilterChip(
                          label: "Date Range",
                          isSelected: _isDateSelected,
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
                                _isDateSelected = true;
                              });

                              final provider = context.read<RevenueReportProvider>();
                              provider.setFilters(
                                status: mapUiStatusToApi(_selectedStatus),
                                fromDate: _fromDate,
                                toDate: _toDate,
                              );
                              provider.fetchRevenueReport();
                            }

                          },
                          isTablet: isTablet,
                        ),
                        SizedBox(width: 10.w),
                        _buildFilterChip(
                          label:  "Status",
                          isSelected: _selectedStatus != null,
                          onTap: () => _showStatusBottomSheet(context),
                          isTablet: isTablet,
                        ),
                      ],
                    ),

                  ),
                  SizedBox(height: 6.h),
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.w, 2.h, 18.w, 1.h),
                    child: Consumer<RevenueReportProvider>(
                      builder: (_, provider, __) {
                        final totalRevenue = provider.revenue.fold<double>(0,
                              (sum, e) => sum + e.revenue,
                        );

                        final totalBill = provider.revenue.length;

                        return Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                          decoration: BoxDecoration(
                            color: const Color(0xffFCFCFC),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(color: const Color(0xffE0E4F2)),
                          ),
                          child: Row(
                            children: [
                              Image.asset("assets/images/roomrev.png",
                                  width: isTablet ? 29.w : 34.w),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                     Text("ROOM REVENUE", style: TextStyle(
                                      fontSize: isTablet ? 7.4.sp : 11.sp,
                                      color: Color(0xff37474F),
                                    ),),
                                    Text("₹ ${totalRevenue.toStringAsFixed(2)}",
                                      style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xff000000),
                                    ),),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                   Text("Total Bill", style: TextStyle(
                                    fontSize: isTablet ? 7.4.sp : 11.sp,
                                    color: Color(0xff37474F),
                                  ),),
                                  Text(totalBill.toString(),
                                    style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xff000000),
                                  ),),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                  ),

                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Bill List",
                            style: TextStyle(
                              fontSize:
                              isTablet ? 8.sp : 13.5.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Consumer<RevenueReportProvider>(
                            builder: (_, provider, __) {
                              if (provider.revenue.isEmpty) {
                                return const SizedBox();
                              }

                              return SizedBox(
                                width: double.infinity,
                                height: isTablet ? 30.h : 34.h,
                                child: ElevatedButton.icon(
                                  onPressed: _isSharing ? null : () async {
                                    setState(() => _isSharing = true);

                                    await _fetchPdf();

                                    if (_reportPdfBytes == null) {
                                      setState(() => _isSharing = false);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Failed to generate report")),
                                      );
                                      return;
                                    }

                                    final tempDir = await getTemporaryDirectory();
                                    final file =
                                    File("${tempDir.path}/Room_Revenue_Report.pdf");
                                    await file.writeAsBytes(_reportPdfBytes!);

                                    await Share.shareXFiles(
                                      [XFile(file.path)],
                                      text: "Room Revenue Report ($_headerRangeLabel)",
                                    );

                                    setState(() => _isSharing = false);
                                  },
                                  icon: Icon(Icons.download,
                                      size: isTablet ? 14.sp : 18.sp, color: Colors.white),
                                  label: Text(
                                    'Export',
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
                              );
                            },
                          ),

                          SizedBox(height: 4.h),
                          Expanded(
                            child: Consumer<RevenueReportProvider>(
                              builder: (_, provider, __) {
                                if (provider.isLoading) {
                                  return const Center(child: CircularProgressIndicator());
                                }

                                if (provider.revenue.isEmpty) {
                                  return _emptyState("No bills found");
                                }

                                return ListView.builder(
                                  itemCount: provider.revenue.length,
                                  itemBuilder: (_, index) {
                                    final item = provider.revenue[index];
                                    return ItemReportCard(
                                      isTablet: isTablet,
                                      roomNo: item.roomNo,
                                      guestName: item.guestName,
                                      roomType: item.roomType,
                                      bookingCode: item.bookingCode,
                                      amount: item.revenue,
                                      paymentStatus: item.status,
                                    );

                                  },
                                );
                              },
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 7.h),
                ],
              ),
            ),
          );
        });
  }

  Widget _emptyState(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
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
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isTablet,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minWidth: 60.w),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 10.w : 12.w,
          vertical: isTablet ? 5.h : 6.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF75985E)
                : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
          color: isSelected
              ? const Color(0xFF75985E).withOpacity(0.12)
              : Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? const Color(0xFF75985E)
                    : Colors.black,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: isTablet ? 14.sp : 18.sp,
              color: isSelected
                  ? const Color(0xFF75985E)
                  : Colors.black,
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusBottomSheet(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    String? tempSelected = _selectedStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (_) {
        return SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Container(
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _filterTile(
                      "Paid",
                      tempSelected,
                      isTablet,
                          (v) {
                        setModalState(() {
                          tempSelected = v;
                        });
                        setState(() {
                          _selectedStatus = v;
                        });

                        final provider = context.read<RevenueReportProvider>();
                        provider.setFilters(
                          status: mapUiStatusToApi(v),
                          fromDate: _fromDate,
                          toDate: _toDate,
                        );
                        provider.fetchRevenueReport();

                        Navigator.pop(context);
                      },
                    ),

                    _filterTile(
                      "Unpaid",
                      tempSelected,
                      isTablet,
                          (v) {
                        setModalState(() {
                          tempSelected = v;
                        });
                        setState(() {
                          _selectedStatus = v;
                        });

                        final provider = context.read<RevenueReportProvider>();
                        provider.setFilters(
                          status: mapUiStatusToApi(v),
                          fromDate: _fromDate,
                          toDate: _toDate,
                        );
                        provider.fetchRevenueReport();

                        Navigator.pop(context);
                      },
                    ),

                    _filterTile(
                      "Pending",
                      tempSelected,
                      isTablet,
                          (v) {
                        setModalState(() {
                          tempSelected = v;
                        });
                        setState(() {
                          _selectedStatus = v;
                        });

                        final provider = context.read<RevenueReportProvider>();
                        provider.setFilters(
                          status: mapUiStatusToApi(v),
                          fromDate: _fromDate,
                          toDate: _toDate,
                        );
                        provider.fetchRevenueReport();

                        Navigator.pop(context);
                      },
                    ),

                    SizedBox(height: 8.h),

                    if (_selectedStatus != null)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              tempSelected = null;
                            });
                            setState(() {
                              _selectedStatus = null;
                            });

                            final provider =
                            context.read<RevenueReportProvider>();
                            provider.setFilters(
                              status: null,
                              fromDate: _fromDate,
                              toDate: _toDate,
                            );
                            provider.fetchRevenueReport();

                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.grey,
                            side: BorderSide(color: Colors.grey.shade400),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                          child: Text(
                            'Clear',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }


  Widget _filterTile(
      String label,
      String? selected,
      bool isTablet,
      ValueChanged<String> onTap,
      ) {
    final isSelected = selected == label;
    return GestureDetector(
      onTap: () => onTap(label),
      child: Container(
        margin: EdgeInsets.only(bottom: isTablet ? 5.h : 6.h),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 10.w : 12.w,
          vertical: isTablet ? 10.h : 12.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.r),
          color: isSelected
              ? const Color(0xFF75985E).withOpacity(0.1)
              : Colors.transparent,
          border: isSelected
              ? Border.all(color: const Color(0xFF75985E))
              : null,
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

class ItemReportCard extends StatelessWidget {
  final bool isTablet;
  final String roomNo;
  final String guestName;
  final String roomType;
  final String bookingCode;
  final double amount;
  final String paymentStatus;

  const ItemReportCard({
    super.key,
    required this.isTablet,
    required this.roomNo,
    required this.guestName,
    required this.roomType,
    required this.bookingCode,
    required this.amount,
    required this.paymentStatus,
  });


  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;
    Color textColor;
    String label;

    final status = paymentStatus.toLowerCase();

    switch (status) {
      case 'paid':
        bgColor = const Color(0xFFF3FFF8);
        borderColor = const Color(0xFF1FA155);
        textColor = const Color(0xFF1FA155);
        label = 'Paid';
        break;

      case 'unpaid':
        bgColor = const Color(0xFFFFF3F3);
        borderColor = const Color(0xFFE53935);
        textColor = const Color(0xFFE53935);
        label = 'Unpaid';
        break;

      default:
        bgColor = const Color(0xFFFFFBF0);
        borderColor = const Color(0xFFF9A825);
        textColor = const Color(0xFFF9A825);
        label = 'Pending';
    }


    return Container(
      margin: EdgeInsets.symmetric(horizontal: 1.w, vertical: 4.h),
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9.r),

      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16.r,
                backgroundColor: const Color(0xFFFFFAF2),
                child: Text(
                  roomNo,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFD89838),
                  ),
                ),
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guestName,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      roomType,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.5.sp,
                        color: const Color(0xFF737373),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),

            ],
          ),

          SizedBox(height: 6.h),
          const DashedDivider(color: Color(0xffE1E5E1), dashSpace: 8, dashWidth: 8,),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookingCode,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF505C78),
                      ),
                    ),
                    SizedBox(height: 2.h),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "₹ ${amount.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

}

