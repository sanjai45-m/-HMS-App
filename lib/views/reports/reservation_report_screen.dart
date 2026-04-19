import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/helpers.dart';
import '../../../providers/reports/arrival_report_provider.dart';
import '../../models/arrival_report/arrival_report_request_model.dart';
import '../../providers/reports/arrival_report_pdf.dart';
import '../menu/menu_screen.dart';

class ReservationReportScreen extends StatefulWidget {
  const ReservationReportScreen({super.key});

  @override
  State<ReservationReportScreen> createState() =>
      _ReservationReportScreenState();
}

class _ReservationReportScreenState extends State<ReservationReportScreen>
    with SingleTickerProviderStateMixin {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _isFilterActive = false;
  List<BookingItem> _arrivalBookings = [];
  List<BookingItem> _stayOverBookings = [];
  late final ScrollController _scrollController;
  late final ScrollController _stayOverScrollController;
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  String _headerMonthLabel = "";
  String _headerRangeLabel = "";
  String? _selectedPaymentStatus;
  Uint8List? _reportPdfBytes;
  bool _isSharing = false;
  late TabController _tabController;
  int _currentTabIndex = 0;
  late ArrivalReportPdf _pdfProvider;

  @override
  void initState() {
    super.initState();

    _pdfProvider = ArrivalReportPdf();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _stayOverScrollController = ScrollController();
    _stayOverScrollController.addListener(_onStayOverScroll);

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    _selectedDateRange = DateTimeRange(start: start, end: end);
    _fromDate = formatToIsoUtc(start);
    _toDate = formatToIsoUtc(end);

    _updateHeaderLabels();

    _fetchArrivalReport();
  }

  Future<void> _fetchPdf() async {
    _syncPdfFilters();

    final bytes = await _pdfProvider.fetchArrivalReportReportPdf();
    if (!mounted) return;

    setState(() {
      _reportPdfBytes = bytes;
    });
  }

  void _syncPdfFilters() {
    _pdfProvider.setFilters(
      bookingStatusId: 1,
      fromDate: _fromDate,
      toDate: _toDate,
      paymentStatus: _mapPaymentStatusForApi(_selectedPaymentStatus),
      reportType: 'Arrival Report',
    );
  }

  String formatToIsoUtc(DateTime dateTime) {
    return dateTime.toUtc().toIso8601String();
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

  Widget _buildTabs() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(left: 16.w, top: 8.h, bottom: 14.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          height: isTablet ? 30.h : 35.h,
          width: isTablet ? 200.w : 240.w,
          padding: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F2F2),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: const Color(0xFF303030),
            labelStyle: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              fontWeight: FontWeight.w600,
            ),
            indicator: BoxDecoration(
              color: const Color(0xFF75985E),
              borderRadius: BorderRadius.circular(8.r),
            ),
            indicatorPadding: EdgeInsets.symmetric(
              horizontal: 2.w,
              vertical: 2.h,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            tabs: const [
              Tab(text: "Arrival"),
              Tab(text: "Stay"),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _fetchArrivalReport({bool loadMore = false}) async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ArrivalReportProvider>(
        context,
        listen: false,
      );

      final int checkedInStatusIds = 1;

      provider.setFilters(
        bookingStatusId: checkedInStatusIds,
        fromDate: _fromDate,
        toDate: _toDate,
        reportType: _currentTabIndex == 0 ? "Arrival" : "StayOver",
        paymentStatus: _mapPaymentStatusForApi(_selectedPaymentStatus),
      );

      await provider.fetchArrivalReport(loadMore: loadMore);
      if (mounted) {
        setState(() {
          _arrivalBookings = provider.arrivalReports;
          _stayOverBookings = provider.stayOverReports;
        });
      }
    });
  }

  void _onScroll() {
    final provider = Provider.of<ArrivalReportProvider>(context, listen: false);
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    const threshold = 200.0;

    if (currentScroll >= (maxScroll - threshold)) {
      if (!provider.isLoading && provider.hasMoreArrival) {
        _fetchArrivalReport(loadMore: true);
      }
    }
  }

  void _onStayOverScroll() {
    final provider = Provider.of<ArrivalReportProvider>(context, listen: false);
    if (!_stayOverScrollController.hasClients) return;

    final maxScroll = _stayOverScrollController.position.maxScrollExtent;
    final currentScroll = _stayOverScrollController.position.pixels;
    const threshold = 200.0;

    if (currentScroll >= (maxScroll - threshold)) {
      if (!provider.isLoading && provider.hasMoreStayOver) {
        _fetchArrivalReport(loadMore: true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _stayOverScrollController.removeListener(_onStayOverScroll);
    _stayOverScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final provider = Provider.of<ArrivalReportProvider>(context, listen: false);
    final int checkedInStatusIds = 1;

    provider.setFilters(
      bookingStatusId: checkedInStatusIds,
      fromDate: _fromDate,
      toDate: _toDate,
      reportType: _currentTabIndex == 0 ? "Arrival" : "StayOver",
      paymentStatus: _mapPaymentStatusForApi(_selectedPaymentStatus),
    );

    await provider.fetchArrivalReport();
    if (mounted) {
      setState(() {
        _arrivalBookings = provider.arrivalReports;
        _stayOverBookings = provider.stayOverReports;
        _isFilterActive = false;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    return Consumer<ArrivalReportProvider>(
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
                      onTap: () => pushAndRemoveUntilFast(
                        context,
                        MenuScreen(),
                        (route) => route.isFirst,
                        ms: 100,
                      ),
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
                        'Arrival Report',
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
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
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
                                    _fromDate = formatToIsoUtc(picked.start);
                                    _toDate = formatToIsoUtc(
                                      DateTime(
                                        picked.end.year,
                                        picked.end.month,
                                        picked.end.day,
                                        23,
                                        59,
                                        59,
                                        999,
                                      ),
                                    );
                                    _updateHeaderLabels();
                                  });

                                  final provider = context
                                      .read<ArrivalReportProvider>();
                                  provider.setFilters(
                                    bookingStatusId: 1,
                                    fromDate: _fromDate,
                                    toDate: _toDate,
                                    reportType: _currentTabIndex == 0
                                        ? "Arrival"
                                        : "StayOver",
                                    paymentStatus: _mapPaymentStatusForApi(
                                      _selectedPaymentStatus,
                                    ),
                                  );

                                  await provider.fetchArrivalReport();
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
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 18.sp,
                                      ),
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
                                onTap: () =>
                                    _showStatusFilterBottomSheet(context),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 6.w : 10.w,
                                    vertical: isTablet ? 4.h : 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6.r),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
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
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: isTablet ? 14.sp : 18.sp,
                                      ),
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

                    // Tab Bar
                    _buildTabs(),
                    SizedBox(height: 8.h),

                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildArrivalTab(provider, isTablet),
                            _buildStayOverTab(provider, isTablet),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 7.h),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildArrivalTab(ArrivalReportProvider provider, bool isTablet) {
    final currentBookings = provider.arrivalReports;
    final currentPagination = provider.arrivalPagination;
    final currentTotal = currentPagination?.total ?? currentBookings.length;
    final currentListTitle = _currentTabIndex == 0
        ? "Recent Arrivals"
        : "Stay Over Guests";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              currentListTitle,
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
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    currentTotal.toString(),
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
        if (currentBookings.isNotEmpty) ...[
          SizedBox(height: 5.h),
          SizedBox(
            width: double.infinity,
            height: 34.h,
            child: ElevatedButton.icon(
              onPressed: _isSharing
                  ? null
                  : () async {
                      setState(() => _isSharing = true);

                      await _fetchPdf();

                      if (_reportPdfBytes == null) {
                        setState(() => _isSharing = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to generate report"),
                          ),
                        );
                        return;
                      }

                      final tempDir = await getTemporaryDirectory();
                      final file = File("${tempDir.path}/Arrival_Report.pdf");
                      await file.writeAsBytes(_reportPdfBytes!);

                      await Share.shareXFiles([
                        XFile(file.path),
                      ], text: "Arrival Report ($_headerRangeLabel)");

                      setState(() => _isSharing = false);
                    },
              icon: Icon(
                Icons.download,
                size: isTablet ? 13.sp : 18.sp,
                color: Colors.white,
              ),
              label: Text(
                'Export Invoice',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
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
          child: provider.isLoading && currentBookings.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : currentBookings.isEmpty
              ? _emptyState(
                  _currentTabIndex == 0
                      ? "No Arrivals found"
                      : "No Stay Over guests found",
                )
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    controller: _scrollController,
                    itemCount: currentBookings.length,
                    separatorBuilder: (_, __) => SizedBox(height: 4.h),
                    itemBuilder: (context, index) {
                      final booking = currentBookings[index];
                      return CommonReportCard(
                        isTablet: isTablet,
                        booking: booking,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStayOverTab(ArrivalReportProvider provider, bool isTablet) {
    final currentBookings = provider.stayOverReports;
    final currentPagination = provider.stayOverPagination;
    final currentTotal = currentPagination?.total ?? currentBookings.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Stay Over Guests",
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
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    currentTotal.toString(),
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
        if (currentBookings.isNotEmpty) ...[
          SizedBox(height: 5.h),
          SizedBox(
            width: double.infinity,
            height: 34.h,
            child: ElevatedButton.icon(
              onPressed: _isSharing
                  ? null
                  : () async {
                      setState(() => _isSharing = true);

                      await _fetchPdf();

                      if (_reportPdfBytes == null) {
                        setState(() => _isSharing = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to generate report"),
                          ),
                        );
                        return;
                      }

                      final tempDir = await getTemporaryDirectory();
                      final file = File("${tempDir.path}/Arrival_Report.pdf");
                      await file.writeAsBytes(_reportPdfBytes!);

                      await Share.shareXFiles([
                        XFile(file.path),
                      ], text: "Arrival Report ($_headerRangeLabel)");

                      setState(() => _isSharing = false);
                    },
              icon: Icon(
                Icons.download,
                size: isTablet ? 13.sp : 18.sp,
                color: Colors.white,
              ),
              label: Text(
                'Export Invoice',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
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
          child: provider.isLoading && currentBookings.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : currentBookings.isEmpty
              ? _emptyState("No Stay Over guests found")
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    controller: _stayOverScrollController,
                    itemCount: currentBookings.length,
                    separatorBuilder: (_, __) => SizedBox(height: 4.h),
                    itemBuilder: (context, index) {
                      final booking = currentBookings[index];
                      return CommonReportCard(
                        isTablet: isTablet,
                        booking: booking,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _emptyState(String message) => Center(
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
  );

  void _showStatusFilterBottomSheet(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    String? tempStatus = _selectedPaymentStatus;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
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
              borderRadius: BorderRadius.vertical(top: Radius.circular(14.r)),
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
                        _selectedPaymentStatus = label == 'All' ? null : label;
                      });

                      final provider = context.read<ArrivalReportProvider>();

                      final apiStatus = _mapPaymentStatusForApi(label);

                      provider.setFilters(
                        bookingStatusId: 1,
                        fromDate: _fromDate,
                        toDate: _toDate,
                        paymentStatus: apiStatus,
                        reportType: _currentTabIndex == 0
                            ? "Arrival"
                            : "StayOver",
                      );

                      await provider.fetchArrivalReport();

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
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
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
                    _statusTile("All"),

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

                            final provider = context
                                .read<ArrivalReportProvider>();

                            provider.setFilters(
                              bookingStatusId: 1,
                              fromDate: _fromDate,
                              toDate: _toDate,
                              paymentStatus: _mapPaymentStatusForApi(
                                _selectedPaymentStatus,
                              ),
                              reportType: _currentTabIndex == 0
                                  ? "Arrival"
                                  : "StayOver",
                            );

                            await provider.fetchArrivalReport();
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
      ? DateTime(
          selectedDateRange!.start.year,
          selectedDateRange!.start.month,
          selectedDateRange!.start.day,
        )
      : null;
  DateTime? rangeEnd = selectedDateRange?.end != null
      ? DateTime(
          selectedDateRange!.end.year,
          selectedDateRange!.end.month,
          selectedDateRange!.end.day,
        )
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            final year = displayedMonth.year;
            final month = displayedMonth.month;
            final firstOfMonth = DateTime(year, month, 1);
            final firstWeekdayIndex = firstOfMonth.weekday % 7;
            final daysInMonth = DateTime(
              year,
              month + 1,
              1,
            ).subtract(const Duration(days: 1)).day;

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
                        icon: Icon(
                          Icons.chevron_left,
                          size: isTablet ? 18.sp : 22,
                        ),
                        onPressed: () {
                          setState(() {
                            displayedMonth = DateTime(
                              displayedMonth.year,
                              displayedMonth.month - 1,
                              1,
                            );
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
                        icon: Icon(
                          Icons.chevron_right,
                          size: isTablet ? 18.sp : 22,
                        ),
                        onPressed: () {
                          setState(() {
                            displayedMonth = DateTime(
                              displayedMonth.year,
                              displayedMonth.month + 1,
                              1,
                            );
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
                        const weekdayNames = [
                          'Sun',
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                        ];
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
                              final dayNumber =
                                  cellIndex - firstWeekdayIndex + 1;
                              if (cellIndex < firstWeekdayIndex ||
                                  dayNumber > daysInMonth) {
                                return Expanded(child: SizedBox());
                              }
                              final dayDate = DateTime(year, month, dayNumber);
                              final today = _dateOnly(DateTime.now());
                              final isToday = _isSameDay(dayDate, today);
                              final start = rangeStart;
                              final end = rangeEnd;
                              final inRange =
                                  start != null &&
                                  end != null &&
                                  (dayDate.isAfter(start) &&
                                      dayDate.isBefore(end));
                              final isStart =
                                  start != null && _isSameDay(dayDate, start);
                              final isEnd =
                                  end != null && _isSameDay(dayDate, end);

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
                                    border: Border.all(
                                      color: headerColor,
                                      width: 1.4,
                                    ),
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
          },
        ),
      );
    },
  );
}

class CommonReportCard extends StatelessWidget {
  final bool isTablet;
  final BookingItem booking;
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

  String _formatCheckInDate(String dateString) {
    try {
      final dt = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (e) {
      return dateString; // Fallback to original string if parsing fails
    }
  }

  String _formatAnyDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      DateTime dt;
      if (date is String) {
        dt = DateTime.parse(date);
      } else if (date is DateTime) {
        dt = date;
      } else {
        return date.toString();
      }
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (e) {
      return date.toString();
    }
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
    final name = booking.customerDetailDto.name;
    if (name == null || name.trim().isEmpty) return 'N/A';
    return name;
  }

  num get _totalBill => booking.grandTotal;

  num get _balanceDue {
    final totalPaid = booking.overAllBookingDetails.totalPaidAmount;
    final bal = _totalBill - totalPaid;
    return bal < 0 ? 0 : bal;
  }

  String get _paymentStatus {
    final totalPaid = booking.overAllBookingDetails.totalPaidAmount;
    if (totalPaid <= 0) return "Unpaid";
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

    Widget buildAvatar({required String name, required bool isTablet}) {
      final initials = getInitials(name);
      final color = pickAvatarColor(name);

      return Container(
        width: isTablet ? 26.w : 32.w,
        height: isTablet ? 26.w : 32.w,
        decoration: BoxDecoration(color: color.bg, shape: BoxShape.circle),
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
                  buildAvatar(name: _primaryGuestName, isTablet: isTablet),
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
                            // children: [
                            //   TextSpan(
                            //     text: '${booking.overAllBookingDetails.} ⭐',
                            //     style: TextStyle(
                            //       fontWeight: FontWeight.w800,
                            //       color: Colors.black,
                            //     ),
                            //   ),
                            // ],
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
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(booking.bookingStatus),
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                    child: Text(
                      booking.bookingStatus.isEmpty
                          ? 'No Status'
                          : booking.bookingStatus,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 8.sp,
                        color: _getStatusTextColor(booking.bookingStatus),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 7.h),
              _dottedSeparator(),
              SizedBox(height: 3.h),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: groupedRooms.length,
                separatorBuilder: (_, __) => SizedBox(height: 6.h),
                itemBuilder: (context, idx) {
                  final entry = groupedRooms[idx];
                  final count = entry.value.length;
                  final roomTypeName = entry.key;
                  return Row(
                    children: [
                      Image.asset(
                        'assets/images/roomtype.png',
                        width: isTablet ? 10.w : 13.w,
                        height: isTablet ? 10.h : 20.h,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$count x $roomTypeName',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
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
                              _formatAnyDate(
                                booking.checkInDate,
                              ), // No cast needed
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
                              _formatAnyDate(booking.checkOutDate),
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
