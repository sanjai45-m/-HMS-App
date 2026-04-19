import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/utils/helpers.dart';
import '../../../providers/reports/bookings_report_provider.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../models/reports_model/bookings_report_model.dart';
import '../../models/reports_model/bookings_report_request_model.dart';
import '../../models/reports_model/ota_settlement_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/reports/bookings_bytes_report_provider.dart';
import '../../providers/reports/ota_settlement_provider.dart';
import '../../providers/reports/pending_ota_payment_list.dart';
import '../../providers/reports/pending_ota_payment_summary_provider.dart';
import '../../widgets/new_label_fields.dart';
import 'ota_booking_revenue_pending_payment_screen.dart';

class OtaBookingPaymentPage extends StatefulWidget {
  final String source;
  final String totalAmount;

  const OtaBookingPaymentPage({
    super.key,
    required this.source,
    required this.totalAmount,
  });

  @override
  State<OtaBookingPaymentPage> createState() => _OtaBookingPaymentPageState();
}

class _OtaBookingPaymentPageState extends State<OtaBookingPaymentPage> {
  late final ScrollController _scrollController;
  late String _fromDate;
  late String _toDate;
  DateTimeRange? _selectedDateRange;
  bool _selectionMode = false;
  final Set<int> _selectedBookingIds = {};


  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    _selectedDateRange = DateTimeRange(start: start, end: end);
    _fromDate = _formatDate(start);
    _toDate = _formatDate(end);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PendingOtaSettlementProvider>();
      _clearSelection();
      provider.setFilters(
        source: widget.source,
        fromDate: _fromDate,
        toDate: _toDate,
      );
      provider.fetch();
    });
  }

  void _clearSelection() {
    if (_selectedBookingIds.isNotEmpty) {
      setState(() {
        _selectedBookingIds.clear();
      });
    }
  }

  String _getOtaLogo(String source) {
    final s = source.toLowerCase();

    if (s.contains("agoda")) return "assets/images/ago.png";
    if (s.contains("booking")) return "assets/images/boo.png";
    if (s.contains("expedia")) return "assets/images/exep.png";
    if (s.contains("goibibo")) return "assets/images/go.png";
    if (s.contains("makemytrip")) return "assets/images/mmt.png";

    return "assets/images/default.png";
  }


  String safeInitials(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return "?";

    final parts = cleaned.split(RegExp(r'\s+'));

    final letters = parts
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .toList();

    if (letters.isEmpty) return "?";

    return letters.take(2).join();
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String otaInitials(String source) {
    final cleaned = source.replaceAll(RegExp(r'[^A-Za-z ]'), '').trim();
    if (cleaned.isEmpty) return '?';

    final parts = cleaned.split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }

    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _onScroll() {
    final provider = context.read<PendingOtaSettlementProvider>();

    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 200) {
      if (!provider.isLoading && provider.hasMore) {
        provider.fetch(loadMore: true);
      }
    }
  }


  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PendingOtaSettlementProvider>(
      builder: (context, provider, _) {
        final isTablet = ScreenUtil().screenWidth > 600;
        final bool canPay = _selectionMode && _selectedBookingIds.isNotEmpty;
        return GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Scaffold(
              backgroundColor: Color(0xffF3F3F3),
              bottomNavigationBar: SafeArea(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: isTablet ? 8.h : 10.h,
                    horizontal: 16.w,
                  ),
                  color: Colors.white,
                  child: ElevatedButton(
                    onPressed: canPay ? () => showConfirmPaymentSheet(context, parentContext: context) : null,
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, isTablet ? 28.h : 33.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ).copyWith(
                      backgroundColor: MaterialStateProperty.resolveWith((states) {
                        if (states.contains(MaterialState.disabled)) {
                          return const Color(0xffD3D3D3);
                        }
                        return const Color(0xff75985E);
                      }),
                    ),
                    child: Text(
                      'Mark as Paid',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                ),
              ),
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
                          widget.source,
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
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: isTablet ? 30.h : 34.h,
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(isTablet ? 7.r : 10.r),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search_outlined, color: Colors.grey, size: isTablet ? 15.sp : 20.sp),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: "Search by Name or ID",
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    hintStyle: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Color(0xff868686),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final provider = context.read<PendingOtaSettlementProvider>();
                                    _clearSelection();
                                    provider.setFilters(
                                      source: widget.source,
                                      search: val,
                                      fromDate: _fromDate,
                                      toDate: _toDate,
                                    );
                                    provider.fetch();
                                  },

                                ),

                              ),

                            ],
                          ),
                        ),

                        SizedBox(height: isTablet ? 7.5.h :5.h),

                        /// DATE CHIP
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 10.w : 14.w,
                            vertical: isTablet ? 5.h : 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  final picked = await _showCustomDatePicker(context, _selectedDateRange);
                                  if (picked == null) return;

                                  setState(() {
                                    _selectedDateRange = picked;
                                    _fromDate = _formatDate(picked.start);
                                    _toDate = _formatDate(picked.end);
                                  });
                                  _clearSelection();
                                  final provider = context.read<PendingOtaSettlementProvider>();
                                  _clearSelection();
                                  provider.setFilters(
                                    source: widget.source,
                                    fromDate: _fromDate,
                                    toDate: _toDate,
                                  );
                                  provider.fetch();
                                },
                                child: Text(
                                  "${DateFormat('dd MMM yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.end)}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.5.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),

                              SizedBox(width: 8.w),
                              Icon(
                                Icons.calendar_month_sharp,
                                size: isTablet ? 12.sp : 16.sp,
                                color: Colors.black87,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(14.w, 7.h, 14.w, 0),
                    child: Row(
                      children: [
                        Text(
                          'Pending Payment',
                          style: TextStyle(
                              fontSize: isTablet ? 9.5.sp : 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectionMode = !_selectionMode;
                              _selectedBookingIds.clear();
                            });
                          },

                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 10.w : 14.w,
                              vertical:  6.h,
                            ),

                            decoration: BoxDecoration(
                              color: _selectionMode ? const Color(0xFF787D74) : const Color(0xFF75985E),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              _selectionMode ? "Cancel" : "Select Payment",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 7.5.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.fromLTRB(14.w, 7.h, 14.w, 0),
                    child: Container(
                      padding: EdgeInsets.all(isTablet ? 7.w : 10.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: isTablet ? 30.w : 44.w,
                            height: isTablet ? 30.w : 44.w,
                            child: Image.asset(
                              _getOtaLogo(widget.source),
                              fit: BoxFit.contain,
                            ),
                          ),


                          SizedBox(width:isTablet ? 6.w : 12.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.source,
                                style: TextStyle(  fontSize: isTablet ? 8.5.sp : 13.sp, fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                widget.totalAmount,
                                style: TextStyle(   fontSize: isTablet ? 9.5.sp : 15.sp,fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 5.h),

                  Expanded(
                    child: Consumer<PendingOtaSettlementProvider>(
                      builder: (context, provider, _) {
                        if (provider.isLoading && provider.settlements.isEmpty) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (provider.errorMessage != null) {
                          return _emptyState(provider.errorMessage!);
                        }

                        if (provider.settlements.isEmpty) {
                          return _emptyState("No pending OTA payments found");
                        }

                        final list = provider.settlements;

                        return ListView.builder(
                          controller: _scrollController,
                          itemCount: list.length + (provider.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= list.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }

                            final item = list[index];

                            final isSelected = _selectedBookingIds.contains(item.bookingId);

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_selectionMode)
                                  Padding(
                                    padding: EdgeInsets.only(top: 28.h, left: 12.w, right: 3.w),
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          if (isSelected) {
                                            _selectedBookingIds.remove(item.bookingId);
                                          } else {
                                            _selectedBookingIds.add(item.bookingId);
                                          }
                                        });
                                      },
                                      child: Container(
                                        width: isTablet ? 18.w : 23.w,
                                        height: isTablet ? 18.w : 23.w,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6.r),
                                          border: Border.all(
                                            color: isSelected
                                                ? const Color(0xff75985E)
                                                : Color(0xffD3D3D3),
                                            width: 1.5,
                                          ),
                                          color: isSelected
                                              ? const Color(0xff75985E)
                                              : Colors.white,
                                        ),
                                        child: isSelected
                                            ? Icon(Icons.check_outlined, color: Colors.white, size: isTablet ? 8.sp : 16.sp)
                                            : null,
                                      ),
                                    ),
                                  ),

                                Expanded(
                                  child: BookingCard(
                                    initials: safeInitials(item.guestName),
                                    resId: item.bookingCode,
                                    name: item.guestName,
                                    amount: "₹ ${item.pendingAmount.toStringAsFixed(2)}",
                                    date:
                                    "${DateFormat('dd MMM yyyy').format(item.checkInDate)} - ${DateFormat('dd MMM yyyy').format(item.checkOutDate)}",
                                  ),
                                ),
                              ],
                            );


                          },
                        );

                      },
                    ),
                  ),

                ],
              ),
            ));
      },
    );
  }

  Future<void> showConfirmPaymentSheet(
      BuildContext context, {
        required BuildContext parentContext,
      }) async {

    final isTablet = ScreenUtil().screenWidth > 600;
    int? selectedAccountId;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(14.r),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Confirm Payment',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Icon(Icons.close, size: isTablet ? 19.sp : 22.sp),
                          ),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      /// BANK ACCOUNT DROPDOWN
                      Consumer<AccountsListProvider>(
                        builder: (context, accountProvider, _) {
                          final activeAccounts = accountProvider.accounts
                              .where((a) => a.status == true)
                              .toList();

                          return buildNewDropdown<int>(
                            label: 'Select Bank Account',
                            hint: 'Choose account',
                            value: selectedAccountId,
                            items: activeAccounts
                                .map((a) => a.accountId)
                                .toList(),
                            onChanged: (val) {
                              setState(() => selectedAccountId = val);
                            },
                            getItemLabel: (id) => activeAccounts
                                .firstWhere((a) => a.accountId == id)
                                .bankName,
                          );
                        },
                      ),

                      SizedBox(height: 20.h),

                      /// CONFIRM BUTTON
                      ElevatedButton(
                        onPressed: selectedAccountId == null
                            ? null
                            : () async {
                          final bottomSheetContext = context;
                          final rootContext = parentContext;

                          final settlementProvider = rootContext.read<PendingOtaSettlementProvider>();
                          final markProvider = rootContext.read<MarkOtaSettlementProvider>();

                          final selectedItems = settlementProvider.settlements
                              .where((e) => _selectedBookingIds.contains(e.bookingId))
                              .toList();

                          final double totalAmount =
                          selectedItems.fold(0.0, (sum, e) => sum + e.pendingAmount);

                          final List<int> bookingIds =
                          selectedItems.map((e) => e.bookingId).toList();

                          final String paymentType =
                          widget.source.toLowerCase() == "booking" ? "Debit" : "Credit";

                          Navigator.pop(bottomSheetContext);

                          final success = await markProvider.markAsDone(
                            MarkOtaSettlementRequest(
                              accountId: selectedAccountId!,
                              source: widget.source,
                              paymentDate: DateTime.now(),
                              amount: totalAmount,
                              paymentType: paymentType,
                              remarks: "OTA settlement",
                              bookingIds: bookingIds,
                            ),
                          );

                          if (!rootContext.mounted) return;

                          if (success) {
                            ToastService.showSuccess(rootContext, "Payment marked as paid");

                            rootContext.read<PendingOtaSourceSummaryProvider>().fetchPendingOtaSourceSummary();

                            pushAndRemoveUntilFast(
                              rootContext,
                              const OtaBookingRevenuePendingPaymentScreen(), (route) => route.isFirst,
                              ms: 120,
                            );
                          } else {
                            ToastService.showError(
                              rootContext,
                              markProvider.errorMessage ?? "Failed",
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff75985E),
                          minimumSize: Size(
                            double.infinity,
                            isTablet ? 28.h : 38.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text(
                          'Confirm Payment',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      SizedBox(height: 10.h),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _emptyState(String message) {
    return Center(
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
  }


}

class BookingCard extends StatelessWidget {
  final String initials;
  final String resId;
  final String name;
  final String amount;
  final String date;

  const BookingCard({
    super.key,
    required this.initials,
    required this.resId,
    required this.name,
    required this.amount,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 0.h, 12.w, 0.w),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// HEADER
            Row(
              children: [
                Container(
                  width: isTablet ? 30.w : 40.w,
                  height: isTablet ? 30.w : 40.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE9F0FF),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: isTablet ? 8.3.sp : 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4B7BE5),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Res ID: #$resId',
                      style: TextStyle(
                        fontSize: isTablet ? 8.5.sp : 11.sp,
                        fontWeight: FontWeight.w700,
                        color: Color(0xff737373),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: isTablet ? 9.5.sp : 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 9.h),
            _dottedSeparator(),
            SizedBox(height: 9.h),

            /// FOOTER
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pending Amount',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Color(0xff737373),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      amount,
                      style: TextStyle(
                        fontSize: isTablet ? 9.sp : 14.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Check-In & Check-Out',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      date,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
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

  const CommonReportCard({
    super.key,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    /// 🔒 HARD-CODED VALUES
    const String resId = '384757574758549';
    const String guestName = 'Sita Kapoor';
    const String pendingAmount = '₹ 30,000.00';
    const String dateRange = '28 Sep 2025 - 30 Sep 2025';

    String initials() {
      final parts = guestName.split(' ');
      if (parts.length == 1) return parts.first[0];
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 6.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE9F0FF),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials(),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4B7BE5),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Res ID: #$resId',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      guestName,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          /// DOTTED SEPARATOR
          LayoutBuilder(
            builder: (_, constraints) {
              const dashWidth = 6.0;
              const dashSpace = 4.0;
              final count =
              (constraints.maxWidth / (dashWidth + dashSpace)).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  count,
                      (_) => Container(
                    width: dashWidth,
                    height: 1,
                    color: const Color(0xFFE5E7EB),
                  ),
                ),
              );
            },
          ),

          SizedBox(height: 12.h),

          /// BOTTOM INFO
          Row(
            children: [
              /// Pending Amount
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pending Amount',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      pendingAmount,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              /// Check-in / Check-out
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Check-In & Check-Out',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      dateRange,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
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
