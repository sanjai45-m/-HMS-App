import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/helpers.dart';
import '../../models/reports_model/ota_booking_pdf_model.dart';
import '../../providers/reports/ota_booking_report_provider.dart';
import '../../providers/reports/ota_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/dashboard/dashboard_card.dart';

class RevenueAndExpenseReport extends StatefulWidget {
  const RevenueAndExpenseReport({super.key});

  @override
  State<RevenueAndExpenseReport> createState() =>
      _RevenueAndExpenseReportState();
}

class _RevenueAndExpenseReportState extends State<RevenueAndExpenseReport> {
  late OTABookingReportProvider _provider;
  late String _fromDate;
  late String _toDate;
  String _selectedDateRange = "Last 7 Days";
  String? _customDateLabel;
  OverlayEntry? _dropdownOverlayEntry;
  final GlobalKey _sourceKey = GlobalKey();
  String? _selectedOtaName;

  final List<String> _dateRangeOptions = [
    "Today",
    "Last 7 Days",
    "This Month",
    "Last Month",
    "This Year",
    "Custom Date",
  ];

  @override
  void initState() {
    super.initState();

    final range = getDateRange(_selectedDateRange);
    _fromDate = range["fromDate"]!;
    _toDate = range["toDate"]!;

    _provider = OTABookingReportProvider();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OtaProvider>().fetchOtaDropdown();
    });

    Future.microtask(() async {
      await _refetchPdf();
    });
  }

  @override
  void dispose() {
    _closeDropdown();
    super.dispose();
  }

  Map<String, String> getDateRange(String category) {
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;

    switch (category) {

      case "Yesterday":
        final yesterday = now.subtract(const Duration(days: 1));
        start = DateTime(yesterday.year, yesterday.month, yesterday.day);
        end = start;
        break;
      case "Today":
        start = DateTime(now.year, now.month, now.day);
        end = start;
        break;
      case "Last 7 Days":
        start = now.subtract(const Duration(days: 6));
        end = now;
        break;
      case "This Month":
        start = DateTime(now.year, now.month, 1);
        end = now;
        break;
      case "Last Month":
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        start = lastMonth;
        end = DateTime(lastMonth.year, lastMonth.month + 1, 0);
        break;
      case "This Year":
        start = DateTime(now.year, 1, 1);
        end = now;
        break;
      default:
        start = now;
        end = now;
    }

    String formatDate(DateTime date) =>
        "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    return {"fromDate": formatDate(start), "toDate": formatDate(end)};
  }

  Future<void> _onDateRangeChanged(String? newValue) async {
    if (newValue == null) return;

    setState(() => _selectedDateRange = newValue);

    if (newValue == "Custom Date") {
      final result = await showDateRangeFilterSheet(
        context,
        currentFromDate: _fromDate,
        currentToDate: _toDate,
      );

      if (result != null &&
          result["fromDate"] != null &&
          result["toDate"] != null) {
        final from = DateTime.parse(result["fromDate"]!);
        final to = DateTime.parse(result["toDate"]!);

        final fromFormatted = DateFormat('MMM dd').format(from);
        final toFormatted = DateFormat('MMM dd').format(to);

        String formattedLabel;
        if (from.year == to.year) {
          formattedLabel = '$fromFormatted - $toFormatted';
        } else {
          final fromFormattedWithYear = DateFormat('MMM dd, yyyy').format(from);
          final toFormattedWithYear = DateFormat('MMM dd, yyyy').format(to);
          formattedLabel = '$fromFormattedWithYear - $toFormattedWithYear';
        }

        setState(() {
          _fromDate = result["fromDate"]!;
          _toDate = result["toDate"]!;
          // _selectedDateRange = formattedLabel;
          _selectedDateRange = newValue;
          _customDateLabel=formattedLabel;
        });
      } else {
        return;
      }
    } else {
      final range = getDateRange(newValue);
      setState(() {
        _customDateLabel = null;
        _fromDate = range["fromDate"]!;
        _toDate = range["toDate"]!;
        _selectedDateRange = newValue;
      });
    }

    await _refetchPdf();
  }

  bool _isFormattedDate(String value) {
    return value.contains(' - ') &&
        (value.contains('Jan') ||
            value.contains('Feb') ||
            value.contains('Mar') ||
            value.contains('Apr') ||
            value.contains('May') ||
            value.contains('Jun') ||
            value.contains('Jul') ||
            value.contains('Aug') ||
            value.contains('Sep') ||
            value.contains('Oct') ||
            value.contains('Nov') ||
            value.contains('Dec'));
  }

  Future<void> _refetchPdf() async {
    await _provider.fetchRevenueAndExpenseReport(
      RevenueAndExpenseReportModel(fromDate: _fromDate, toDate: _toDate),
    );
  }

  void _showOtaDropdown() {
    _closeDropdown();
    final bool isTablet = ScreenUtil().screenWidth > 600;

    final otaProvider = Provider.of<OtaProvider>(context, listen: false);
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
                  width: size.width < 200.w ? 200.w : size.width,
                  child: Container(
                    height: 100.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: otas.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return ListTile(
                            title: const Text("All OTAs"),
                            onTap: () {
                              otaProvider.clearSelection();
                              _selectedOtaName = null;
                              _closeDropdown();
                              _refetchPdf();
                            },
                          );
                        }

                        final ota = otas[index - 1];

                        return ListTile(
                          title: Text(ota.otaName),
                          onTap: () {
                            otaProvider.selectOta(ota);
                            _selectedOtaName = ota.otaName;
                            _closeDropdown();
                            _refetchPdf();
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

  void _closeDropdown() {
    _dropdownOverlayEntry?.remove();
    _dropdownOverlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<OTABookingReportProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Scaffold(
                  backgroundColor: Colors.white,
                  appBar: GradientAppBar(title: "Revenue and Expense Report"),
                  body: SafeArea(
                    bottom: false,
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xffF9F9F9),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(12.0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Color(0xffF9F9F9),
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(12.0),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                      top: Radius.circular(
                                                        12.r,
                                                      ),
                                                    ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.fromLTRB(
                                                          24.w,
                                                          10.h,
                                                          16.w,
                                                          8.h,
                                                        ),
                                                    child: Row(
                                                      children: [
                                                        Text(
                                                          'Revenue and Expense Report',
                                                          style: AppTextStyles.baseTextStyle()
                                                              .copyWith(
                                                                color: Colors
                                                                    .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize:
                                                                    isTablet
                                                                    ? 8.sp
                                                                    : 12.sp,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.fromLTRB(
                                                          20.w,
                                                          0,
                                                          16.w,
                                                          10.h,
                                                        ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        SizedBox(
                                                          width: isTablet
                                                              ? 125.w
                                                              : 115.w,
                                                          child: buildReportsDropdown(
                                                            label:
                                                                "Select Date Range",
                                                            hint:
                                                                "Choose Date Range",
                                                            value:
                                                                _selectedDateRange,
                                                            items: [
                                                              "Yesterday",
                                                              "Today",
                                                              "Last 7 Days",
                                                              "This Month",
                                                              "Last Month",
                                                              "This Year",
                                                              "Custom Date",
                                                            ],
                                                            onChanged:
                                                                _onDateRangeChanged,
                                                            context: context,
                                                            isRequired: false,
                                                          ),
                                                        ), // Consumer<OtaProvider>(
                                                        //   builder:
                                                        //       (
                                                        //         context,
                                                        //         provider,
                                                        //         child,
                                                        //       ) {
                                                        //         final List<
                                                        //           String
                                                        //         >
                                                        //         otaOptions = provider
                                                        //             .otas
                                                        //             .map(
                                                        //               (
                                                        //                 ota,
                                                        //               ) => ota
                                                        //                   .otaName,
                                                        //             )
                                                        //             .toList();
                                                        //
                                                        //         final List<
                                                        //           String
                                                        //         >
                                                        //         allOptions = [
                                                        //           "All OTAs",
                                                        //           ...otaOptions,
                                                        //         ];
                                                        //
                                                        //         return SizedBox(
                                                        //           width:
                                                        //               isTablet
                                                        //               ? 125.w
                                                        //               : 110.w,
                                                        //           child: buildReportsDropdown(
                                                        //             label:
                                                        //                 "Select OTA",
                                                        //             hint:
                                                        //                 "Choose OTA",
                                                        //             value:
                                                        //                 _selectedOtaName,
                                                        //             items:
                                                        //                 allOptions,
                                                        //             onChanged:
                                                        //                 (
                                                        //                   String?
                                                        //                   newValue,
                                                        //                 ) async {
                                                        //                   if (newValue ==
                                                        //                       null)
                                                        //                     return;
                                                        //
                                                        //                   if (newValue ==
                                                        //                       "All OTAs") {
                                                        //                     provider.clearSelection();
                                                        //                     _selectedOtaName =
                                                        //                         null;
                                                        //                   } else {
                                                        //                     final selectedOta = provider.otas.firstWhere(
                                                        //                       (
                                                        //                         ota,
                                                        //                       ) =>
                                                        //                           ota.otaName ==
                                                        //                           newValue,
                                                        //                       orElse: () => provider.otas.first,
                                                        //                     );
                                                        //                     provider.selectOta(
                                                        //                       selectedOta,
                                                        //                     );
                                                        //                     _selectedOtaName =
                                                        //                         selectedOta.otaName;
                                                        //                   }
                                                        //
                                                        //                   await _refetchPdf();
                                                        //                 },
                                                        //             context:
                                                        //                 context,
                                                        //             isRequired:
                                                        //                 false,
                                                        //           ),
                                                        //         );
                                                        //       },
                                                        // ),
                                                        if (provider.pdfBytes !=
                                                            null) ...[
                                                          Padding(
                                                            padding:
                                                                EdgeInsets.fromLTRB(
                                                                  2.w,
                                                                  isTablet
                                                                      ? 4.h
                                                                      : 2.h,
                                                                  0,
                                                                  0,
                                                                ),
                                                            child: Align(
                                                              alignment: Alignment
                                                                  .centerRight,
                                                              child: ElevatedButton.icon(
                                                                onPressed: () async {
                                                                  final tempDir =
                                                                      await getTemporaryDirectory();
                                                                  final tempFile =
                                                                      File(
                                                                        "${tempDir.path}/OTA_Booking_Report.pdf",
                                                                      );
                                                                  await tempFile
                                                                      .writeAsBytes(
                                                                        provider
                                                                            .pdfBytes!,
                                                                      );
                                                                  await Share.shareXFiles(
                                                                    [
                                                                      XFile(
                                                                        tempFile
                                                                            .path,
                                                                      ),
                                                                    ],
                                                                    text:
                                                                        'OTA Booking Report',
                                                                  );
                                                                },
                                                                icon: Icon(
                                                                  Icons.share,
                                                                  color: Colors
                                                                      .white,
                                                                  size: isTablet
                                                                      ? 10.sp
                                                                      : 18.sp,
                                                                ),
                                                                label: Text(
                                                                  "Share",
                                                                  style: TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        isTablet
                                                                        ? 9.sp
                                                                        : 13.sp,
                                                                  ),
                                                                ),
                                                                style: ElevatedButton.styleFrom(
                                                                  elevation: 0,
                                                                  backgroundColor:
                                                                      const Color(
                                                                        0xff75985E,
                                                                      ),
                                                                  shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          6,
                                                                        ),
                                                                  ),
                                                                  padding: EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        8.w,
                                                                    vertical:
                                                                        isTablet
                                                                        ? 3.h
                                                                        : 8.h,
                                                                  ),
                                                                  minimumSize: Size(
                                                                    isTablet
                                                                        ? 50.w
                                                                        : 80.w,
                                                                    isTablet
                                                                        ? 24.h
                                                                        : 34.h,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                  bottom: 22.h,
                                                  top: 22.h,
                                                ),
                                                child: provider.isLoading
                                                    ? const Center(
                                                        child:
                                                            CircularProgressIndicator(
                                                              color: Color(
                                                                0xff75985E,
                                                              ),
                                                            ),
                                                      )
                                                    : provider.errorMessage !=
                                                          null
                                                    ? Center(
                                                        child: Text(
                                                          provider
                                                              .errorMessage!,
                                                          style:
                                                              const TextStyle(
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                        ),
                                                      )
                                                    : provider.pdfBytes != null
                                                    ? PDFView(
                                                        pdfData:
                                                            provider.pdfBytes!,
                                                        backgroundColor:
                                                            Colors.transparent,
                                                        fitPolicy:
                                                            FitPolicy.BOTH,
                                                        autoSpacing: false,
                                                        pageFling: true,
                                                        enableSwipe: true,
                                                      )
                                                    : buildEmptyState(
                                                        title:
                                                            "No OTA Booking Report",
                                                        description:
                                                            'Your search returned no results for the selected time frame and filters.'
                                                            ' Try adjusting your filters or expanding the date range.',
                                                        imagePath:
                                                            "assets/images/expense.png",
                                                      ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Future<Map<String, dynamic>?> showDateRangeFilterSheet(
  BuildContext context, {
  String? currentSearch,
  String? currentFromDate,
  String? currentToDate,
  bool? currentStatus,
}) async {
  DateTimeRange? selectedDateRange;

  return await showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final isTablet = ScreenUtil().screenWidth > 600;
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 16.h),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Filter by",
                        style: AppTextStyles.baseTextStyle().copyWith(
                          fontSize: isTablet ? 8.sp : 17.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff1E2022),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Image.asset(
                          'assets/images/close.png',
                          width: 20.w,
                          height: 20.h,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  GestureDetector(
                    onTap: () async {
                      final range = await _showCustomDatePicker(
                        context,
                        selectedDateRange,
                      );

                      if (range != null) {
                        setModalState(() {
                          selectedDateRange = range;
                        });
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 10.w : 12.w,
                        vertical: isTablet ? 8.h : 14.h,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(
                          isTablet ? 5.r : 10.r,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDateRange != null
                                ? "${selectedDateRange!.start.day}-${selectedDateRange!.start.month}-${selectedDateRange!.start.year} → ${selectedDateRange!.end.day}-${selectedDateRange!.end.month}-${selectedDateRange!.end.year}"
                                : "Select Date Range",
                            style: AppTextStyles.baseTextStyle().copyWith(
                              fontSize: isTablet ? 8.sp : 14.sp,
                              color: Colors.black87,
                            ),
                          ),
                          Icon(
                            Icons.edit_calendar_rounded,
                            size: isTablet ? 10.sp : 18,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        "fromDate": selectedDateRange?.start.toIso8601String(),
                        "toDate": selectedDateRange?.end.toIso8601String(),
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff75985E),
                      minimumSize: Size(
                        double.infinity,
                        isTablet ? 29.h : 40.h,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'Generate Report',
                      style: AppTextStyles.baseTextStyle().copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isTablet ? 8.sp : 14.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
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
                        style: AppTextStyles.baseTextStyle().copyWith(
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
                              style: AppTextStyles.baseTextStyle().copyWith(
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
                                    style: AppTextStyles.baseTextStyle()
                                        .copyWith(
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
                                    style: AppTextStyles.baseTextStyle()
                                        .copyWith(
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
                                    style: AppTextStyles.baseTextStyle()
                                        .copyWith(
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                );
                              } else {
                                cellChild = Text(
                                  '$dayNumber',
                                  style: AppTextStyles.baseTextStyle().copyWith(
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
                          style: AppTextStyles.baseTextStyle().copyWith(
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
                          style: AppTextStyles.baseTextStyle().copyWith(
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

Widget buildReportsDropdown({
  required String label,
  required String hint,
  required String? value,
  required List<String> items,
  required ValueChanged<String?> onChanged,
  required BuildContext context,
  bool isRequired = true,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;

  // Check if the value is a formatted date
  bool isFormattedDate =
      value != null &&
      (value.contains('Jan') ||
          value.contains('Feb') ||
          value.contains('Mar') ||
          value.contains('Apr') ||
          value.contains('May') ||
          value.contains('Jun') ||
          value.contains('Jul') ||
          value.contains('Aug') ||
          value.contains('Sep') ||
          value.contains('Oct') ||
          value.contains('Nov') ||
          value.contains('Dec'));

  return DropdownButtonHideUnderline(
    child: DropdownButtonFormField2<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 2.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: const BorderSide(color: Color(0xffE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: const BorderSide(color: Color(0xffE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: const BorderSide(color: Color(0xFF1B7243), width: 1.2),
        ),
        labelText: label,
        labelStyle: AppTextStyles.baseTextStyle().copyWith(
          fontSize: isTablet ? 7.sp : 12.sp,
          color: const Color(0xff727A84),
        ),
      ),
      hint: Text(
        hint,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.baseTextStyle().copyWith(
          fontSize: isTablet ? 7.sp : 10.sp,
          color: const Color(0xff727A84),
        ),
      ),
      style: AppTextStyles.baseTextStyle().copyWith(
        fontSize: isTablet ? 8.sp : 12.sp,
        color: Colors.black,
      ),
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down_rounded),
        iconEnabledColor: Color(0xff727A84),
      ),
      items: [
        DropdownMenuItem<String>(
          value: "Yesterday",
          child: Text(
            "Yesterday",
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),

        DropdownMenuItem<String>(
          value: "Today",
          child: Text(
            "Today",
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
        DropdownMenuItem<String>(
          value: "Last 7 Days",
          child: Text(
            "Last 7 Days",
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
        DropdownMenuItem<String>(
          value: "This Month",
          child: Text(
            "This Month",
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
        DropdownMenuItem<String>(
          value: "Last Month",
          child: Text(
            "Last Month",
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
        DropdownMenuItem<String>(
          value: "This Year",
          child: Text(
            "This Year",
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
        DropdownMenuItem<String>(
          value: isFormattedDate ? value : "Custom Date",
          child: Text(
            isFormattedDate ? value! : "Custom Date",
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
      ],
      onChanged: (String? newValue) {
        if (newValue != null) {
          if (newValue.contains(' - ') &&
              (newValue.contains('Jan') ||
                  newValue.contains('Feb') ||
                  newValue.contains('Mar') ||
                  newValue.contains('Apr') ||
                  newValue.contains('May') ||
                  newValue.contains('Jun') ||
                  newValue.contains('Jul') ||
                  newValue.contains('Aug') ||
                  newValue.contains('Sep') ||
                  newValue.contains('Oct') ||
                  newValue.contains('Nov') ||
                  newValue.contains('Dec'))) {
            onChanged(newValue);
          } else {
            onChanged(newValue);
          }
        }
      },
      buttonStyleData: ButtonStyleData(
        padding: EdgeInsets.symmetric(horizontal: 2.w),
        height: isTablet ? 26.h : 32.h,
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 180.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          color: Colors.white,
        ),
      ),
      menuItemStyleData: MenuItemStyleData(height: isTablet ? 26.h : 34.h),
    ),
  );
}
