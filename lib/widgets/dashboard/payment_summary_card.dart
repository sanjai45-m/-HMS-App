import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/revenue/payment_type_provider.dart';

class PaymentSummaryCard extends StatefulWidget {
  final bool isTablet;
  final String branchId;

  const PaymentSummaryCard({
    super.key,
    required this.isTablet,
    required this.branchId,
  });

  @override
  State<PaymentSummaryCard> createState() => _PaymentSummaryCardState();
}

class _PaymentSummaryCardState extends State<PaymentSummaryCard> {
  String _lastBranchId = '';
  DateTime? _lastStart;
  DateTime? _lastEnd;
  final ScrollController _scrollController = ScrollController();
  double _maxScrollExtent = 0.0;
  bool _isAtEnd = false;
  String? _selectedPaymentType;

  final LayerLink _cashLink = LayerLink();
  final LayerLink _cardLink = LayerLink();
  final LayerLink _posLink = LayerLink();
  final LayerLink _upiLink = LayerLink();
  final LayerLink _otaLink = LayerLink();
  final LayerLink _posIndianLink = LayerLink();
  final LayerLink _paytmLink = LayerLink();
  final LayerLink _prepaidOtaLink = LayerLink();

  final GlobalKey _cashKey = GlobalKey();
  final GlobalKey _cardKey = GlobalKey();
  final GlobalKey _posKey = GlobalKey();
  final GlobalKey _upiKey = GlobalKey();
  final GlobalKey _otaKey = GlobalKey();
  final GlobalKey _posIndianKey = GlobalKey();
  final GlobalKey _paytmKey = GlobalKey();
  final GlobalKey _prepaidOtaKey = GlobalKey();

  final Map<String, LayerLink> _dynamicLinks = {};
  final Map<String, GlobalKey> _dynamicKeys = {};
  final Map<String, double> _dynamicPercentages = {};

  double _cashPercent = 0.0;
  double _cardPercent = 0.0;
  double _posPercent = 0.0;
  double _upiPercent = 0.0;
  double _otaPercent = 0.0;
  double _posIndianPercent = 0.0;
  double _paytmPercent = 0.0;
  double _prepaidOtaPercent = 0.0;

  String selectedFilter = 'Today';
  String? fromDate;
  String? toDate;
  String? customDateLabel;

  String _dataLoadId = DateTime.now().millisecondsSinceEpoch.toString();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeLoadPaymentData();
    });
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        setState(() {
          _maxScrollExtent = _scrollController.position.maxScrollExtent;
          _isAtEnd = _scrollController.offset >= _maxScrollExtent - 5.0;
        });
      }
    });
  }

  void _fetchInitialData() async {
    final dates = _getDateRangeForFilter('Today');
    _loadPaymentData(
      widget.branchId,
      DateTime.parse(dates['startDate']!),
      DateTime.parse(dates['endDate']!),
    );
  }

  Map<String, String> _getDateRangeForFilter(String filter) {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd');

    switch (filter) {
      case 'Yesterday':
        final yesterday = now.subtract(const Duration(days: 1));
        return {
          'startDate': formatter.format(yesterday),
          'endDate': formatter.format(yesterday),
        };
      case 'This Week':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return {
          'startDate': formatter.format(startOfWeek),
          'endDate': formatter.format(now),
        };
      case 'This Month':
        final startOfMonth = DateTime(now.year, now.month, 1);
        return {
          'startDate': formatter.format(startOfMonth),
          'endDate': formatter.format(now),
        };
      case 'Custom Date':
        if (fromDate != null && toDate != null) {
          try {
            final from = DateTime.parse(fromDate!);
            final to = DateTime.parse(toDate!);
            return {
              'startDate': formatter.format(from),
              'endDate': formatter.format(to),
            };
          } catch (e) {
            return {
              'startDate': formatter.format(now),
              'endDate': formatter.format(now),
            };
          }
        }
        return {
          'startDate': formatter.format(now),
          'endDate': formatter.format(now),
        };
      default:
        return {
          'startDate': formatter.format(now),
          'endDate': formatter.format(now),
        };
    }
  }

  String _formatDateRange(String? fromDate, String? toDate) {
    if (fromDate == null || toDate == null) {
      return 'Custom Date';
    }

    try {
      final from = DateTime.parse(fromDate);
      final to = DateTime.parse(toDate);

      final fromFormatted = DateFormat('MMM d').format(from);
      final toFormatted = DateFormat('MMM d').format(to);

      if (from.year == to.year) {
        return '$fromFormatted - $toFormatted';
      } else {
        final fromFormattedWithYear = DateFormat('MMM d, yyyy').format(from);
        final toFormattedWithYear = DateFormat('MMM d, yyyy').format(to);
        return '$fromFormattedWithYear - $toFormattedWithYear';
      }
    } catch (e) {
      return 'Custom Date';
    }
  }

  String formatWesternCompact(double value) {
    final abs = value.abs();

    if (abs >= 1000000000000) {
      return '₹${(value / 1000000000000).toStringAsFixed(2)} T';
    }
    if (abs >= 1000000000) {
      return '₹${(value / 1000000000).toStringAsFixed(2)} B';
    }
    if (abs >= 1000000) {
      return '₹${(value / 1000000).toStringAsFixed(2)} M';
    }
    return '₹${value.toStringAsFixed(0)}';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _dynamicKeys.clear();
    _dynamicLinks.clear();
    _dynamicPercentages.clear();
    super.dispose();
  }

  void _scrollLeft() {
    setState(() {
      _selectedPaymentType = null;
    });
    _scrollController.animateTo(
      _scrollController.offset - 200,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollRight() {
    setState(() {
      _selectedPaymentType = null;
    });
    _scrollController.animateTo(
      _scrollController.offset + 200,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(covariant PaymentSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.branchId != widget.branchId) {
      _clearDynamicData();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _maybeLoadPaymentData();
        _updateMaxScrollExtent();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeLoadPaymentData();
      _updateMaxScrollExtent();
    });
  }

  void _clearDynamicData() {
    _dynamicKeys.clear();
    _dynamicLinks.clear();
    _dynamicPercentages.clear();
    _dataLoadId = DateTime.now().millisecondsSinceEpoch.toString();
  }

  void _updateMaxScrollExtent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && mounted) {
        setState(() {
          _maxScrollExtent = _scrollController.position.maxScrollExtent;
          _isAtEnd = _scrollController.offset >= _maxScrollExtent - 5.0;
        });
      }
    });
  }

  void _maybeLoadPaymentData() {
    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    final rawWidgetBranch = widget.branchId.trim();
    final isWidgetBranchValid =
        rawWidgetBranch.isNotEmpty &&
        rawWidgetBranch != '0' &&
        rawWidgetBranch.toLowerCase() != 'null';
    final effectiveBranch = isWidgetBranchValid
        ? rawWidgetBranch
        : (selectedBranchProvider.selectedBranchId ?? '0');

    if (effectiveBranch == '0' || effectiveBranch.isEmpty) return;

    final dates = _getDateRangeForFilter(selectedFilter);
    final start = DateTime.parse(dates['startDate']!);
    final end = DateTime.parse(dates['endDate']!);

    final branchChanged = effectiveBranch != _lastBranchId;
    final dateChanged =
        _lastStart == null ||
        _lastEnd == null ||
        _lastStart != start ||
        _lastEnd != end;

    if (branchChanged || dateChanged) {
      _lastBranchId = effectiveBranch;
      _lastStart = start;
      _lastEnd = end;
      _loadPaymentData(effectiveBranch, start, end);
    }
  }

  void _loadPaymentData(String branchId, DateTime startDate, DateTime endDate) {
    final provider = Provider.of<PaymentTypeRevenueProvider>(
      context,
      listen: false,
    );
    provider
        .getPaymentTypeRevenueWithDates(
          startDate: startDate,
          endDate: endDate,
          branchId: branchId,
          context: context,
        )
        .then((_) {
          if (mounted) {
            setState(() {
              _dataLoadId = DateTime.now().millisecondsSinceEpoch.toString();
              _dynamicKeys.clear();
              _dynamicLinks.clear();
              _dynamicPercentages.clear();
            });
          }
        });
  }

  Future<void> _refreshData() async {
    final dates = _getDateRangeForFilter(selectedFilter);
    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );

    final rawWidgetBranch = widget.branchId.trim();
    final isWidgetBranchValid =
        rawWidgetBranch.isNotEmpty &&
        rawWidgetBranch != '0' &&
        rawWidgetBranch.toLowerCase() != 'null';
    final effectiveBranch = isWidgetBranchValid
        ? rawWidgetBranch
        : (selectedBranchProvider.selectedBranchId ?? '0');

    if (effectiveBranch == '0' || effectiveBranch.isEmpty) return;

    _loadPaymentData(
      effectiveBranch,
      DateTime.parse(dates['startDate']!),
      DateTime.parse(dates['endDate']!),
    );
  }

  LayerLink _getLayerLink(String paymentType) {
    final key = '$paymentType-${_dataLoadId}';
    if (!_dynamicLinks.containsKey(key)) {
      _dynamicLinks[key] = LayerLink();
    }
    return _dynamicLinks[key]!;
  }

  GlobalKey _getGlobalKey(String paymentType) {
    final key = '$paymentType-${_dataLoadId}';
    if (!_dynamicKeys.containsKey(key)) {
      _dynamicKeys[key] = GlobalKey();
    }
    return _dynamicKeys[key]!;
  }

  String _getPercentageKey(String paymentType) {
    return '$paymentType-${_dataLoadId}';
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<PaymentTypeRevenueProvider>(
      builder: (context, paymentProvider, child) {
        final data = paymentProvider.getPaymentTypeAmounts();
        final total = paymentProvider.totalRevenue;
        final percentages = paymentProvider.getPaymentTypePercentages();
        final paymentTypes = paymentProvider.getPaymentTypes();

        _cashPercent = percentages['Cash'] ?? percentages['cash'] ?? 0.0;
        _posPercent = percentages['POS'] ?? percentages['pos'] ?? 0.0;
        _upiPercent = percentages['UPI'] ?? percentages['upi'] ?? 0.0;
        _otaPercent = percentages['OTA'] ?? percentages['ota'] ?? 0.0;
        _posIndianPercent =
            percentages['POS - Indian Bank'] ??
            percentages['pos - indian bank'] ??
            0.0;
        _paytmPercent = percentages['Paytm'] ?? percentages['paytm'] ?? 0.0;
        _prepaidOtaPercent =
            percentages['PrepaidWithOTA'] ??
            percentages['prepaidwithota'] ??
            0.0;

        for (final type in paymentTypes) {
          _dynamicPercentages[_getPercentageKey(type)] =
              percentages[type] ?? 0.0;
        }

        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(11.w, 11.h, 8.w, 11.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: [
              BoxShadow(
                color: const Color(0x0F000000),
                offset: const Offset(0, 6),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Summary',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'Breakdown by Payment Method',
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: const Color(0xFF171725),
                        ),
                      ),
                    ],
                  ),
                  FilterDropdownsPaymentTracker(
                    hint: "Filter",
                    selectedValue:
                        selectedFilter == 'Custom Date' &&
                            customDateLabel != null
                        ? customDateLabel
                        : selectedFilter,
                    width: 120.w,
                    options: const [
                      'Today',
                      'Yesterday',
                      'This Week',
                      'This Month',
                      'Custom Date',
                    ],
                    onChanged: (value) async {
                      if (value == null) return;

                      if (value == 'Custom Date') {
                        final result = await _showCustomDatePicker(
                          context,
                          (fromDate != null && toDate != null)
                              ? DateTimeRange(
                                  start: DateTime.parse(fromDate!),
                                  end: DateTime.parse(toDate!),
                                )
                              : null,
                        );

                        if (result != null) {
                          final formatter = DateFormat('yyyy-MM-dd');

                          setState(() {
                            fromDate = formatter.format(result.start);
                            toDate = formatter.format(result.end);
                            customDateLabel = _formatDateRange(
                              fromDate,
                              toDate,
                            );
                            selectedFilter = 'Custom Date';
                            _selectedPaymentType = null;
                          });

                          _lastStart = null;
                          _lastEnd = null;

                          await _refreshData();
                        }
                      } else {
                        setState(() {
                          selectedFilter = value;
                          customDateLabel = null;
                          fromDate = null;
                          toDate = null;
                          _selectedPaymentType = null;
                        });

                        _lastStart = null;
                        _lastEnd = null;

                        await _refreshData();
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'Total Collected',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1C1C),
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                '₹${total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1C1C),
                ),
              ),
              SizedBox(height: 12.h),
              if (paymentProvider.errorMessage != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Text(
                    'Error: ${paymentProvider.errorMessage}',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: Colors.red,
                    ),
                  ),
                ),
              Stack(
                children: [
                  Row(
                    children: [
                      if (_scrollController.hasClients &&
                          _scrollController.offset > 0)
                        GestureDetector(
                          onTap: _scrollLeft,
                          child: CircleAvatar(
                            radius: 12.r,
                            backgroundColor: Colors.grey[200],
                            child: Icon(
                              Icons.arrow_back_ios,
                              size: 12.r,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(width: 4.w),
                              ...paymentTypes.asMap().entries.map((entry) {
                                final index = entry.key;
                                final paymentType = entry.value;
                                final amount = data[paymentType] ?? 0.0;
                                final percentage =
                                    percentages[paymentType] ?? 0.0;
                                final color = paymentProvider
                                    .getPaymentTypeColor(paymentType);

                                final link = _getLayerLink(paymentType);
                                final key = _getGlobalKey(paymentType);

                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: isTablet ? 16.w : 20.w,
                                  ),
                                  child: _PaymentItemDot(
                                    key: ValueKey(
                                      '$paymentType-${_dataLoadId}-$index',
                                    ),
                                    title: paymentType,
                                    amount: formatWesternCompact(amount),
                                    color: color,
                                    isTablet: isTablet,
                                    isSelected:
                                        _selectedPaymentType == paymentType,
                                    percentage: percentage,
                                    link: link,
                                    globalKey: key,
                                    onTap: () {
                                      setState(() {
                                        _selectedPaymentType =
                                            _selectedPaymentType == paymentType
                                            ? null
                                            : paymentType;
                                      });
                                    },
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                      if (_scrollController.hasClients && !_isAtEnd)
                        GestureDetector(
                          onTap: _scrollRight,
                          child: CircleAvatar(
                            radius: 12.r,
                            backgroundColor: Colors.grey[200],
                            child: Icon(
                              Icons.arrow_forward_ios,
                              size: 12.r,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                    ],
                  ),

                  if (_selectedPaymentType != null)
                    ...paymentTypes
                        .where((type) => type == _selectedPaymentType)
                        .map((type) {
                          final link = _getLayerLink(type);
                          final percentage =
                              _dynamicPercentages[_getPercentageKey(type)] ??
                              0.0;
                          final color = paymentProvider.getPaymentTypeColor(
                            type,
                          );

                          return CompositedTransformFollower(
                            key: ValueKey('tooltip-$type-${_dataLoadId}'),
                            link: link,
                            showWhenUnlinked: false,
                            offset: Offset(0, -40.h),
                            child: Material(
                              color: Colors.transparent,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 8.w : 12.w,
                                  vertical: isTablet ? 4.h : 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(6.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '${percentage.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 7.sp : 10.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(),
                ],
              ),
              SizedBox(height: 16.h),

              if (total > 0)
                _buildPercentageBar(paymentProvider, paymentTypes, isTablet)
              else
                Container(
                  padding: EdgeInsets.all(isTablet ? 6.w : 12.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey[300]!),
                    color: Colors.grey[50],
                  ),
                  child: Center(
                    child: Text(
                      'No payment data available',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 8.sp,
                        color: const Color(0xFF1C1C1C),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPercentageBar(
    PaymentTypeRevenueProvider provider,
    List<String> paymentTypes,
    bool isTablet,
  ) {
    final segments = <_BarSegment>[];

    for (final paymentType in paymentTypes) {
      final percentage =
          _dynamicPercentages[_getPercentageKey(paymentType)] ?? 0.0;
      if (percentage > 0) {
        segments.add(_BarSegment(paymentType, percentage));
      }
    }

    if (segments.isEmpty) {
      return Container(
        height: isTablet ? 20.h : 24.h,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8.r),
        ),
        alignment: Alignment.center,
        child: Text(
          'No payment data',
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            color: Colors.grey[600],
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xffEEEEEE), width: 1.3),
        color: Colors.white,
      ),
      child: Row(
        children: List.generate(segments.length, (i) {
          final seg = segments[i];
          return Expanded(
            flex: seg.percent.round(),
            child: Container(
              height: isTablet ? 20.h : 24.h,
              decoration: BoxDecoration(
                color: provider.getPaymentTypeColor(seg.colorKey),
                borderRadius: BorderRadius.only(
                  topLeft: i == 0 ? Radius.circular(8.r) : Radius.zero,
                  bottomLeft: i == 0 ? Radius.circular(8.r) : Radius.zero,
                  topRight: i == segments.length - 1
                      ? Radius.circular(8.r)
                      : Radius.zero,
                  bottomRight: i == segments.length - 1
                      ? Radius.circular(8.r)
                      : Radius.zero,
                ),
              ),
              alignment: Alignment.center,
              child: seg.percent > 8
                  ? Text(
                      '${seg.percent.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          );
        }),
      ),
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
                                final dayDate = DateTime(
                                  year,
                                  month,
                                  dayNumber,
                                );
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
}

class _BarSegment {
  final String colorKey;
  final double percent;

  _BarSegment(this.colorKey, this.percent);
}

class _PaymentItemDot extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;
  final bool isTablet;
  final bool isSelected;
  final double percentage;
  final LayerLink link;
  final GlobalKey globalKey;
  final VoidCallback? onTap;

  const _PaymentItemDot({
    required Key key,
    required this.title,
    required this.amount,
    required this.color,
    required this.isTablet,
    required this.isSelected,
    required this.percentage,
    required this.link,
    required this.globalKey,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: link,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          key: globalKey,
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8.r),
            border: isSelected
                ? Border.all(color: color.withOpacity(0.5), width: 1)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 4.r, backgroundColor: color),
                  SizedBox(width: 6.w),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? color : const Color(0xFF1C1C1C),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(top: 4.h, left: 14.w),
                child: Text(
                  amount,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? color : const Color(0xFF1C1C1C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FilterDropdownsPaymentTracker extends StatelessWidget {
  final String hint;
  final String? selectedValue;
  final Function(String?) onChanged;
  final double width;
  final List<String> options;

  const FilterDropdownsPaymentTracker({
    super.key,
    required this.hint,
    required this.selectedValue,
    required this.onChanged,
    required this.width,
    required this.options,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return SizedBox(
      width: width,
      child: PopupMenuButton<String>(
        offset: const Offset(0, 35),
        constraints: BoxConstraints(minWidth: width, maxWidth: width),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
        color: Colors.white,
        elevation: 2,
        padding: EdgeInsets.zero,
        itemBuilder: (BuildContext context) {
          return options.map((option) {
            return PopupMenuItem(
              value: option,
              height: 35.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(option),
            );
          }).toList();
        },
        onSelected: onChanged,
        child: Container(
          height: 25.h,
          padding: EdgeInsets.fromLTRB(6.w, 5.h, 6.w, 5.h),
          decoration: BoxDecoration(
            color: Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFEAECF0), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedValue ?? hint,
                  style: TextStyle(
                    color: Color(0xFF45474C),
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
    );
  }
}
