import 'dart:io';
import 'dart:typed_data';

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/reports_model/ota_report_request.dart';
import '../../providers/reports/ota_bytes_report_provider.dart';
import '../../providers/reports/ota_provider.dart';
import '../../providers/reports/ota_report_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/reports/filter_chip.dart';
import '../../widgets/reports/ota_card.dart';
import '../../widgets/reports/summary_card.dart';

class OtaBookingAndRevenueReportView extends StatefulWidget {
  const OtaBookingAndRevenueReportView({
    super.key,
    this.initialOtaName,
    this.initialStartDate,
    this.initialEndDate,
    this.initialOtaId,
  });

  factory OtaBookingAndRevenueReportView.withFilter({
    required int? initialOtaId,
    required String initialOtaName,
    required DateTime? initialStartDate,
    required DateTime? initialEndDate,
  }) {
    return OtaBookingAndRevenueReportView(
      initialOtaId: initialOtaId,
      initialOtaName: initialOtaName,
      initialStartDate: initialStartDate,
      initialEndDate: initialEndDate,
    );
  }

  final int? initialOtaId;
  final String? initialOtaName;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;

  @override
  State<OtaBookingAndRevenueReportView> createState() =>
      _OtaBookingAndRevenueReportViewState();
}

class _OtaBookingAndRevenueReportViewState
    extends State<OtaBookingAndRevenueReportView> {
  DateTime? _startDate;
  DateTime? _endDate;
  String _dateRangeLabel = "Date Range";
  OverlayEntry? _dropdownOverlayEntry;
  final GlobalKey _sourceKey = GlobalKey();
  bool _isSharing = false;
  bool _isInitialFilterApplied = false;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();

    if (widget.initialStartDate != null && widget.initialEndDate != null) {
      _startDate = widget.initialStartDate;
      _endDate = widget.initialEndDate;
      _isInitialFilterApplied = true;
    } else {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      _startDate = today;
      _endDate = today;

    }

    _updateDateRangeLabel();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final otaProvider = Provider.of<OtaProvider>(context, listen: false);

      await otaProvider.fetchOtaDropdown();

      if (!mounted) return;

      if (widget.initialOtaId != null) {
        try {
          final matchingOta = otaProvider.otas.firstWhere(
                (ota) => ota.otaId == widget.initialOtaId,
          );
          otaProvider.selectOta(matchingOta);
        } catch (_) {
          otaProvider.clearSelection();
        }
      } else {
        otaProvider.clearSelection();
      }

      if (!mounted) return;
      _fetchReport(otaProvider.selectedOta?.otaName);

    });

  }

  @override
  void dispose() {
    _closeDropdown();
    super.dispose();
  }

  void _closeDropdown() {
    if (_dropdownOverlayEntry != null) {
      _dropdownOverlayEntry?.remove();
      _dropdownOverlayEntry = null;
    }
  }

  void _fetchReport(String? otaName) async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a date range first")),
      );
      return;
    }

    final reportProvider = Provider.of<OtaReportProvider>(
      context,
      listen: false,
    );

    final success = await reportProvider.fetchOtaReport(
      fromDate: _startDate!,
      toDate: _endDate!,
      otaName: otaName,
    );
    if (!mounted) return;

    if (!success && reportProvider.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reportProvider.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _exportPdfReport() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a date range first")),
      );
      return;
    }

    setState(() => _isSharing = true);

    try {
      final otaProvider = Provider.of<OtaProvider>(context, listen: false);
      final pdfProvider = Provider.of<OtaReportPdfProvider>(
        context,
        listen: false,
      );

      final range = _selectedDateRange ??
          DateTimeRange(start: _startDate!, end: _endDate!);

      final Uint8List? bytes = await pdfProvider.fetchOtaReportPdf(
        fromDate: range.start,
        toDate: range.end,
        otaName: otaProvider.selectedOta?.otaName,
      );

      if (bytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                pdfProvider.errorMessage ?? "Failed to generate report",
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // 2. Save File
      final tempDir = await getTemporaryDirectory();
      final String otaNamePart =
          otaProvider.selectedOta?.otaName.replaceAll(' ', '_') ?? "All";
      final fileName = "OTA_Report_$otaNamePart.pdf";
      final file = File("${tempDir.path}/$fileName");
      await file.writeAsBytes(bytes);

      // 3. Share File
      if (mounted) {
        final startStr = DateFormat('dd MMM').format(_startDate!);
        final endStr = DateFormat('dd MMM').format(_endDate!);

        await Share.shareXFiles([
          XFile(file.path),
        ], text: "OTA Booking Revenue Report ($startStr - $endStr)");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error sharing report: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  void _showOtaDropdown() {
    _closeDropdown();
    final bool isTablet = ScreenUtil().screenWidth > 600;

    final otaProvider = Provider.of<OtaProvider>(context, listen: false);
    final reportProvider = Provider.of<OtaReportProvider>(
      context,
      listen: false,
    );
    final otas = otaProvider.otas;

    if (_sourceKey.currentContext == null) return;

    final RenderBox renderBox =
    _sourceKey.currentContext?.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    _dropdownOverlayEntry = OverlayEntry(
      builder: (context) {
        return GestureDetector(
          onTap: _closeDropdown,
          behavior: HitTestBehavior.translucent,
          child: Material(
            color: Colors.transparent,
            child: Stack(
              children: [
                Positioned(
                  left: offset.dx,
                  top: offset.dy + size.height + 5,
                  width: size.width < (isTablet ? 130.w : 200.w) ? (isTablet ? 130.w : 200.w) : size.width,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    constraints: BoxConstraints(maxHeight: isTablet ? 150.h : 180.h),
                    child: Consumer<OtaProvider>(
                      builder: (context, provider, child) {
                        if (provider.isLoading) {
                          return Padding(
                            padding: EdgeInsets.all(isTablet ? 12.r : 16.r),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  const Color(0xFF75985E),
                                ),
                              ),
                            ),
                          );
                        }

                        final itemCount = otas.isEmpty ? 1 : otas.length + 1;

                        return ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: itemCount,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    provider.clearSelection();
                                    reportProvider.clearSelection();
                                    _closeDropdown();
                                    _fetchReport(null);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 4.w : 5.w,
                                      vertical: isTablet ? 6.h : 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: provider.selectedOta == null
                                          ? const Color(0xFF75985E).withOpacity(0.1)
                                          : Colors.transparent,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          provider.selectedOta == null
                                              ? Icons.check
                                              : null,
                                          size: isTablet ? 14.sp : 18.sp,
                                          color: const Color(0xFF75985E),
                                        ),
                                        SizedBox(width: isTablet ? 6.w : 8.w),
                                        Text(
                                          "Source",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight:
                                            provider.selectedOta == null
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: provider.selectedOta == null
                                                ? const Color(0xFF75985E)
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }

                            if (otas.isEmpty) return const SizedBox();

                            final ota = otas[index - 1];
                            final isSelected =
                                provider.selectedOta?.otaId == ota.otaId;

                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  provider.selectOta(ota);
                                  reportProvider.selectOta(ota.otaName);
                                  _closeDropdown();
                                  _fetchReport(ota.otaName);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 4.w : 5.w,
                                    vertical: isTablet ? 6.h : 8.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFF75985E).withOpacity(0.1)
                                        : Colors.transparent,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected ? Icons.check : null,
                                        size: isTablet ? 14.sp : 18.sp,
                                        color: const Color(0xFF75985E),
                                      ),
                                      SizedBox(width: isTablet ? 6.w : 8.w),
                                      Expanded(
                                        child: Text(
                                          ota.otaName,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: isSelected
                                                ? const Color(0xFF75985E)
                                                : Colors.black,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_dropdownOverlayEntry!);
  }

  String _formatCompact(double amount) {
    if (amount >= 1000000000) {
      return "₹ ${(amount / 1000000000).toStringAsFixed(2)}B";
    } else if (amount >= 1000000) {
      return "₹ ${(amount / 1000000).toStringAsFixed(2)}M";
    } else if (amount >= 100000) {
      return "₹ ${(amount / 100000).toStringAsFixed(2)}L";
    }  else {
      return "₹ ${amount.toStringAsFixed(2)}";
    }
  }

  Widget _moneyWithTooltip(
      double value,
      Color color,
      bool isTablet, {
        double? fontSize,
        FontWeight? fontWeight,
      }) {
    final bool shouldFormat = value >= 100000;

    final displayText = shouldFormat
        ? _formatCompact(value)
        : "₹ ${value.toStringAsFixed(2)}";

    final full = "₹ ${value.toStringAsFixed(2)}";

    final text = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        displayText,
        style: TextStyle(
          fontSize: fontSize ?? (isTablet ? 8.5.sp : 14.sp),
          fontWeight: fontWeight ?? FontWeight.w500,
          color: color,
        ),
      ),
    );

    if (!shouldFormat) {
      return text;
    }

    return Tooltip(
      message: full,
      triggerMode: TooltipTriggerMode.tap,
      preferBelow: false,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(6.r),
      ),
      textStyle: TextStyle(
        color: Colors.white,
        fontSize: isTablet ? 7.sp : 11.sp,
        fontWeight: FontWeight.w600,
      ),
      child: text,
    );
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: const GradientAppBar(title: "OTA Booking & Revenue Report"),
      body: Consumer2<OtaProvider, OtaReportProvider>(
        builder: (context, otaProvider, reportProvider, child) {
          Widget content;

          if (reportProvider.isReportLoading || reportProvider.otaReport == null) {
            content = _loadingView();
          } else {
            content = _reportContent(reportProvider.otaReport!);
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _filters(otaProvider, reportProvider),
                content,
                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),

    );
  }

  Widget _loadingView() {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.all(10.w),
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                height: isTablet ? 40.h : 60.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: isTablet ? 35.h : 50.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Container(
                      height: isTablet ? 35.h : 50.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        SizedBox(height: 30.h),

        Center(
          child: Column(
            children: [
              CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(const Color(0xFF75985E)),
              ),
              SizedBox(height: 10.h),
              Text(
                "Fetching OTA report...",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: isTablet ? 8.sp : 12.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filters(OtaProvider otaProvider, OtaReportProvider reportProvider) {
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
          Consumer<OtaProvider>(
            builder: (context, provider, child) {
              return FilterChipWidget(
                key: _sourceKey,
                label: provider.selectedOta?.otaName ?? "Source",
                onTap: _showOtaDropdown,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _reportContent(OtaReportResponse report) {
    final hasData = report.details.isNotEmpty;
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (report.summary != null) summaryDashboard(report.summary!),
        _otaHeader(report.details.length),
        _exportButton(hasData),

        SizedBox(height: 5.h),
        if (report.details.isNotEmpty)
        // ...report.details.map(
        //       (detail) => OtaCard(
        //     name: detail.otaName,
        //     bookings: detail.totalBookings.toInt(),
        //     nights: detail.roomNights.toInt(),
        //     revenue: _formatCurrency(detail.grossRevenue.toDouble()),
        //     commissionPercent: "${detail.commissionPercentage}%",
        //     gross: _formatCurrency(detail.grossRevenue.toDouble()),
        //     commissionAmount: _formatCurrency(detail.commissionAmount.toDouble(),),
        //     net: _formatCurrency(detail.netRevenue.toDouble()),
        //   ),
        // ).toList()
          ...report.details.map(
                (detail) => OtaCard(
              name: detail.otaName,
                  revenue: _moneyWithTooltip(
                    detail.grossRevenue.toDouble(),
                    Colors.black,
                    isTablet,
                    fontSize: isTablet ? 8.5.sp : 15.sp,
                    fontWeight: FontWeight.w600
                  ),
                  net: _moneyWithTooltip(
                    detail.netRevenue.toDouble(),
                    Color(0xff000000),
                    isTablet,
                    fontSize: isTablet ? 8.sp : 12.5.sp,
                  ),
                  rooms: detail.roomNights,
                  collected: _moneyWithTooltip(
                    detail.paidAmount.toDouble(),
                    Color(0xff000000),
                    isTablet,
                    fontSize: isTablet ? 8.sp : 12.5.sp,
                  ),
                  pending: _moneyWithTooltip(
                    detail.pendingAmount.toDouble(),
                    Color(0xff000000),
                    isTablet,
                    fontSize: isTablet ? 8.sp : 12.5.sp,
                  ),
                  commission: _moneyWithTooltip(
                    detail.commissionAmount.toDouble(),
                    Color(0xff000000),
                    isTablet,
                    fontSize: isTablet ? 8.sp : 12.5.sp,
                  ),
                  gst: _moneyWithTooltip(
                    detail.gstAmount.toDouble(),
                    Color(0xff000000),
                    isTablet,
                    fontSize: isTablet ? 8.sp : 12.5.sp,
                  ),
            ),
          ).toList()
        else
          _noDataWidget(),
      ],
    );
  }

  Widget summaryDashboard(OtaReportSummary summary) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      margin: EdgeInsets.all(10.w),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        children: [
          _totalRevenueCard(summary),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  color: const Color(0xFF1FA155),
                  title: "COLLECTED",
                  value: _moneyWithTooltip(
                    summary.paidAmount.toDouble(),
                    Colors.black,
                    isTablet,
                      fontWeight: FontWeight.w600
                  ),
                ),

              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _statCard(
                  color: const Color(0xFFD89838),
                  title: "PENDING",
                  value: _moneyWithTooltip(
                    summary.pendingAmount.toDouble(),
                    Colors.black,
                    isTablet,
                      fontWeight: FontWeight.w600
                  ),

                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  color: const Color(0xFFE5425E),
                  title: "OTA COMMISSION",
                  value: _moneyWithTooltip(
                    summary.totalCommission.toDouble(),
                    Colors.black,
                    isTablet,
                      fontWeight: FontWeight.w600
                  ),

                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _statCard(
                  color: const Color(0xFFA29797),
                  title: "GST",
                  value: _moneyWithTooltip(
                    summary.gstAmount.toDouble(),
                    Colors.black,
                    isTablet,
                      fontWeight: FontWeight.w600
                  ),

                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  color: const Color(0xFFA29797),
                  title: "NET PAYOUT",
                  value: _moneyWithTooltip(
                    summary.netRevenue.toDouble(),
                    Colors.black,
                    isTablet,
                      fontWeight: FontWeight.w600
                  ),

                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalRevenueCard(OtaReportSummary summary) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 10.w, 10.w),
      decoration: BoxDecoration(
        color: const Color(0xFF75985E),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "${summary.totalOTABookings} Rooms",
            style: TextStyle(
              color: Colors.white,
              fontSize: isTablet ? 7.7.sp : 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            "TOTAL REVENUE",
            style: TextStyle(
              color: Color(0xffE1EDD9),
              fontSize: isTablet ? 8.5.sp : 13.sp,
              letterSpacing:isTablet ? 0.3 :  0.6,
              fontWeight: isTablet ? FontWeight.w600 :FontWeight.w700,
            ),
          ),
          SizedBox(height: 2.h),
          _moneyWithTooltip(
            summary.grossRevenue.toDouble(),
            Colors.white,
            isTablet,
              fontWeight: FontWeight.w600
          ),

        ],
      ),
    );
  }


  Widget _statCard({
    required Color color,
    required String title,
    required Widget value,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5F4),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width:isTablet ? 7.sp : 9.w,
                height:isTablet ? 7.sp : 9.w,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width:isTablet ? 4.sp : 6.w),
              Text(
                title,
                style: TextStyle(
                  color: Color(0xff6E6B6B),
                  fontSize: isTablet ? 7.4.sp : 11.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          value,
        ],
      ),
    );
  }


  Widget _otaHeader(int count) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Consumer<OtaProvider>(
      builder: (context, otaProvider, child) {
        return Container(
          padding: EdgeInsets.only(
            top: 1.r,
            left: isTablet ? 10.r : 14.r,
            right: isTablet ? 10.r : 14.r,
            bottom: isTablet ? 4.r : 5.r,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "OTA BREAKDOWN",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: isTablet ? 8.sp : 12.sp),
              ),
              Text(
                otaProvider.selectedOta != null
                    ? "FILTERED: ${otaProvider.selectedOta!.otaName}"
                    : "$count CHANNELS",
                style: TextStyle(
                  color: otaProvider.selectedOta != null
                      ? const Color(0xFF75985E)
                      : const Color(0xFF37474F),
                  fontSize: isTablet ? 7.sp : 10.sp,
                  fontWeight: otaProvider.selectedOta != null
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _exportButton(bool hasData) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.only(left: isTablet ? 10.r : 14.r, right: isTablet ? 10.r : 14.r, top: 1.r, bottom: 1.r),
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF7DA15D),
          padding: EdgeInsets.symmetric(vertical: isTablet ? 7.h : 9.h, horizontal: isTablet ? 6.w : 10.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        icon: _isSharing
            ? SizedBox(
          width: isTablet ? 13.sp : 20.sp,
          height: isTablet ? 13.sp : 20.sp,
          child: const CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
            : Icon(Icons.download, color: Colors.white, size: isTablet ? 13.sp : 23.sp),
        label: Text(
          _isSharing ? "Generating..." : "Export Invoice",
          style: TextStyle(color: Colors.white, fontSize: isTablet ? 7.sp : 12.5.sp),
        ),
        onPressed: _isSharing || !hasData ? null : _exportPdfReport,
      ),
    );
  }

  Widget _noDataWidget() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 10.r : 14.r, vertical: isTablet ? 8.r : 10.r),
      padding: EdgeInsets.all(isTablet ? 16.r : 20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Center(
        child: Text(
          "No OTA data found for the selected criteria",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.grey[600],
          ),
        ),
      ),
    );
  }

  void _updateDateRangeLabel() {
    if (_startDate != null && _endDate != null) {
      final startFormat = DateFormat('dd MMM').format(_startDate!);
      final endFormat = DateFormat('dd MMM').format(_endDate!);
      setState(() {
        _dateRangeLabel = "$startFormat - $endFormat";
      });
    }
  }

  Future<void> _openCustomCalendarDialog() async {
    final picked = await _showCustomDatePicker(context, _selectedDateRange);

    if (picked == null) return;

    setState(() {
      _selectedDateRange = picked;
      _startDate = DateTime(picked.start.year, picked.start.month, picked.start.day);
      _endDate = DateTime(picked.end.year, picked.end.month, picked.end.day);
      _updateDateRangeLabel();
      _isInitialFilterApplied = false;
    });

    if (_startDate != null && _endDate != null) {
      final otaProvider = Provider.of<OtaProvider>(context, listen: false);
      _fetchReport(otaProvider.selectedOta?.otaName);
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

  Widget _buildTimeSelector({
    required BuildContext context,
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
}