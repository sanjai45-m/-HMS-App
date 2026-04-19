import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/helpers.dart';
import '../../models/reports_model/stock_report_response_model.dart';
import '../../providers/item/item_list_provider.dart';
import '../../providers/reports/stock_bytes_report_provider.dart';
import '../../providers/reports/stock_report_provider.dart';

class ItemStockTimelineReportScreen extends StatefulWidget {
  const ItemStockTimelineReportScreen({super.key});

  @override
  State<ItemStockTimelineReportScreen> createState() =>
      _ItemStockTimelineReportScreenState();
}

class _ItemStockTimelineReportScreenState
    extends State<ItemStockTimelineReportScreen> {
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  String _headerMonthLabel = "";
  String _headerRangeLabel = "";
  String? _selectedPaymentStatus;
  late final ScrollController _scrollController;
  bool _isSharing = false;
  String? _selectedItem;
  int? _selectedItemId;
  String? _selectedActivity;
  bool _isDateSelected = false;
  late ItemListProvider _itemListProvider;
  late StockReportProvider _stockProvider;
  late StockPdfReportProvider _pdfProvider;
  Uint8List? _reportPdfBytes;

  @override
  void initState() {
    super.initState();
    _pdfProvider = context.read<StockPdfReportProvider>();

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _selectedDateRange = DateTimeRange(start: start, end: end);
    _fromDate = _formatDate(start);
    _toDate = _formatDate(end);
    _isDateSelected = true;
    _updateHeaderLabels();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ItemListProvider>();
      provider.clear();
      provider.setGetAll(true);
      provider.fetchItems(context: context);
      _stockProvider = context.read<StockReportProvider>();
      _stockProvider.setFilters(
        itemId: _selectedItemId ?? 0,
        activity: _selectedActivity,
        fromDate: _fromDate,
        toDate: _toDate,
      );

      _stockProvider.fetchStockReport();
    });
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void _updateHeaderLabels() {
    if (_selectedDateRange == null) {
      _headerMonthLabel = "";
      _headerRangeLabel = "";
      return;
    }

    final range = _selectedDateRange!;

    if (_isSameDay(range.start, range.end)) {
      _headerMonthLabel = DateFormat.yMMMM().format(range.start);
      _headerRangeLabel = DateFormat('MMM dd').format(range.start);
    } else {
      if (range.start.year == range.end.year &&
          range.start.month == range.end.month) {
        _headerMonthLabel = DateFormat.yMMMM().format(range.start);
        _headerRangeLabel =
            "${DateFormat('MMM dd').format(range.start)} - ${DateFormat('dd').format(range.end)}";
      } else {
        if (range.start.year == range.end.year) {
          _headerMonthLabel =
              "${DateFormat('MMM').format(range.start)} - ${DateFormat('MMM').format(range.end)} ${range.start.year}";
        } else {
          _headerMonthLabel =
              "${DateFormat('MMM yyyy').format(range.start)} - ${DateFormat('MMM yyyy').format(range.end)}";
        }

        if (range.start.year == range.end.year) {
          _headerRangeLabel =
              "${DateFormat('MMM dd').format(range.start)} - ${DateFormat('MMM dd').format(range.end)}";
        } else {
          _headerRangeLabel =
              "${DateFormat('MMM dd, yyyy').format(range.start)} - ${DateFormat('MMM dd, yyyy').format(range.end)}";
        }
      }
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 200) {
      final provider = context.read<StockReportProvider>();
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchStockReport(loadMore: true);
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

    final bytes = await _pdfProvider.fetchStockPdfReport();
    if (!mounted) return;

    setState(() {
      _reportPdfBytes = bytes;
    });
  }

  void _syncPdfFilters() {
    _pdfProvider.setFilters(
      itemId: _selectedItemId ?? 0,
      activity: _selectedActivity,
      fromDate: _fromDate,
      toDate: _toDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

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
                        'Item Stock Timeline Report',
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
                      _buildFilterChip(
                        label: "Item",
                        isSelected: _selectedItem != null,
                        onTap: () => _showItemBottomSheet(context),
                        isTablet: isTablet,
                      ),
                      SizedBox(width: 10.w),
                      _buildFilterChip(
                        label: "Activity",
                        isSelected: _selectedActivity != null,
                        onTap: () => _showActivityBottomSheet(context),
                        isTablet: isTablet,
                      ),
                      SizedBox(width: 10.w),
                      _buildFilterChip(
                        label: _selectedDateRange != null
                            ? _headerRangeLabel
                            : "Date",
                        isSelected: _isDateSelected,
                        isTablet: isTablet,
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
                              _isDateSelected = true;
                              _updateHeaderLabels();
                            });

                            final provider = context
                                .read<StockReportProvider>();
                            provider.setFilters(
                              itemId: _selectedItemId ?? 0,
                              activity: _selectedActivity,
                              fromDate: _fromDate,
                              toDate: _toDate,
                            );

                            await provider.fetchStockReport();
                          }
                        },
                        onClear: () async {
                          setState(() {
                            _isDateSelected = false;
                            _selectedDateRange = null;
                            _updateHeaderLabels();
                          });

                          final provider = context.read<StockReportProvider>();
                          provider.setFilters(
                            itemId: _selectedItemId ?? 0,
                            activity: _selectedActivity,
                            fromDate: null,
                            toDate: null,
                          );

                          await provider.fetchStockReport();
                        },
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
                        Text(
                          "Item Timeline",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.5.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Expanded(
                          child: Consumer<StockReportProvider>(
                            builder: (context, provider, _) {
                              if (provider.isLoading &&
                                  provider.stocks.isEmpty) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              if (provider.stocks.isEmpty) {
                                return _emptyState("No stock activity found");
                              }

                              return Column(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    height: isTablet ? 30.h : 34.h,
                                    child: ElevatedButton.icon(
                                      onPressed: _isSharing
                                          ? null
                                          : () async {
                                              setState(() => _isSharing = true);

                                              await _fetchPdf();

                                              if (_reportPdfBytes == null) {
                                                setState(
                                                  () => _isSharing = false,
                                                );
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      "Failed to generate report",
                                                    ),
                                                  ),
                                                );
                                                return;
                                              }

                                              final tempDir =
                                                  await getTemporaryDirectory();
                                              final file = File(
                                                "${tempDir.path}/Item_Stock_Report.pdf",
                                              );
                                              await file.writeAsBytes(
                                                _reportPdfBytes!,
                                              );

                                              await Share.shareXFiles(
                                                [XFile(file.path)],
                                                text:
                                                    "Item Stock Report ($_headerRangeLabel)",
                                              );

                                              setState(
                                                () => _isSharing = false,
                                              );
                                            },
                                      icon: Icon(
                                        Icons.download,
                                        size: isTablet ? 14.sp : 18.sp,
                                        color: Colors.white,
                                      ),
                                      label: Text(
                                        'Export Invoice',
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF75985E,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            5.r,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Expanded(
                                    child: ListView.builder(
                                      controller: _scrollController,
                                      itemCount:
                                          provider.stocks.length +
                                          (provider.hasMore ? 1 : 0),
                                      itemBuilder: (context, index) {
                                        if (index >= provider.stocks.length) {
                                          return const Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          );
                                        }

                                        return ItemReportCard(
                                          isTablet: isTablet,
                                          timeline: provider.stocks[index],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
    VoidCallback? onClear,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minWidth: isTablet ? 40.w : 60.w),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 6.w : 10.w,
          vertical: isTablet ? 4.h : 6.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.grey.shade300,
            width: 1.5,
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
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFF75985E) : Colors.black,
              ),
            ),
            SizedBox(width: 4.w),

            if (isSelected && onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.close,
                  size: isTablet ? 10.sp : 14.sp,
                  color: const Color(0xFF75985E),
                ),
              )
            else
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: isTablet ? 10.sp : 18.sp,
                color: isSelected ? const Color(0xFF75985E) : Colors.black,
              ),
          ],
        ),
      ),
    );
  }

  void _showItemBottomSheet(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    String? tempSelected = _selectedItem;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) {
        return SafeArea(
          top: false,
          child: Consumer<ItemListProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return Container(
                  height: 200.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(14.r),
                    ),
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              final items = provider.items;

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
                child: items.isEmpty
                    ? SizedBox(
                        width: double.infinity,
                        height: 120.h,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: isTablet ? 26.sp : 34.sp,
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'No items found',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ...items.map(
                              (item) => _filterTile(
                                item.itemName,
                                tempSelected,
                                isTablet,
                                (v) async {
                                  setState(() {
                                    _selectedItem = item.itemName;
                                    _selectedItemId = item.itemId;
                                  });

                                  final provider = context
                                      .read<StockReportProvider>();
                                  provider.setFilters(
                                    itemId: item.itemId,
                                    activity: _selectedActivity,
                                    fromDate: _fromDate,
                                    toDate: _toDate,
                                  );

                                  await provider.fetchStockReport();
                                  Navigator.pop(context);
                                },
                              ),
                            ),
                            SizedBox(height: 8.h),
                            if (_selectedItem != null)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    setState(() {
                                      _selectedItem = null;
                                      _selectedItemId = null;
                                    });

                                    final provider = context
                                        .read<StockReportProvider>();
                                    provider.setFilters(
                                      itemId: 0,
                                      activity: _selectedActivity,
                                      fromDate: _fromDate,
                                      toDate: _toDate,
                                    );
                                    await provider.fetchStockReport();

                                    Navigator.pop(context);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.grey,
                                    side: BorderSide(
                                      color: Colors.grey.shade400,
                                    ),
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
                      ),
              );
            },
          ),
        );
      },
    );
  }

  void _showActivityBottomSheet(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    String? tempSelected = _selectedActivity;

    const activities = ["Stock In", "Stock Out"];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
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
                    ...activities.map(
                      (activity) => _filterTile(
                        activity,
                        tempSelected,
                        isTablet,
                        (v) async {
                          setState(() {
                            _selectedActivity = v;
                          });

                          final provider = context.read<StockReportProvider>();
                          provider.setFilters(
                            itemId: _selectedItemId ?? 0,
                            activity: v,
                            fromDate: _fromDate,
                            toDate: _toDate,
                          );

                          await provider.fetchStockReport();
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    SizedBox(height: 8.h),
                    if (_selectedActivity != null)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () async {
                            setState(() {
                              _selectedActivity = null;
                            });

                            final provider = context
                                .read<StockReportProvider>();
                            provider.setFilters(
                              itemId: _selectedItemId ?? 0,
                              activity: null,
                              fromDate: _fromDate,
                              toDate: _toDate,
                            );
                            await provider.fetchStockReport();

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
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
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

class ItemReportCard extends StatelessWidget {
  final bool isTablet;
  final ItemTimeline timeline;

  const ItemReportCard({
    super.key,
    required this.isTablet,
    required this.timeline,
  });

  @override
  Widget build(BuildContext context) {
    final type = timeline.transcationType.toLowerCase();

    final isStockIn = type.contains('stock in');
    final isStockOut = type.contains('stock out');
    final isOpening = type.contains('opening');

    final bgColor = isStockIn
        ? const Color(0xFF1FA155)
        : isOpening
        ? const Color(0xFFEB9C25)
        : const Color(0xFFF16262);

    final iconAsset = isStockOut
        ? 'assets/images/arrup.png'
        : 'assets/images/arrdown.png';

    final showVendorAndCost = isStockIn;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isTablet ? 24.w : 30.w,
                height: isTablet ? 24.w : 30.w,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  iconAsset,
                  width: isTablet ? 14.w : 16.w,
                  height: isTablet ? 14.h : 16.h,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeline.transcationType,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      DateFormat('dd MMM yyyy').format(timeline.date),
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        color: const Color(0xFF8A8A8A),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    timeline.quantity.toStringAsFixed(2),
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    timeline.measurementName,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      color: const Color(0xFF8A8A8A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (showVendorAndCost) ...[
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: 'VENDOR : ',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xFF64748B),
                      ),
                      children: [
                        TextSpan(
                          text:
                              (timeline.vendorName == null ||
                                  timeline.vendorName!.trim().isEmpty)
                              ? 'NA'
                              : timeline.vendorName!,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xFF181A1C),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    timeline.purchaseNo,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
                Text(
                  timeline.unitCost.toStringAsFixed(2),
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
