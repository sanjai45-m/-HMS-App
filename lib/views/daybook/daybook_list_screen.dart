import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/daybook/daybook_list_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/daybook/daybook_list_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../account_payment_tracker/account_payment_tracker_screen.dart';

class UnifiedTransactionsScreen extends StatefulWidget {
  const UnifiedTransactionsScreen({super.key});

  @override
  State<UnifiedTransactionsScreen> createState() =>
      _UnifiedTransactionsScreenState();
}

class _UnifiedTransactionsScreenState extends State<UnifiedTransactionsScreen> {
  String? _selectedSource;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  DateTimeRange? _selectedDateRange;
  String? _selectedpayment;
  bool get isTablet => ScreenUtil().screenWidth > 600;
  final paymentOptions = ["All","Credit","Debit"];
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    _selectedDateRange = DateTimeRange(start: startOfToday, end: startOfToday);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<DayCashBookProvider>();
      provider.clear();
      provider.updateDate(startOfToday, startOfToday);
      provider.fetchDayCashBook();
    });

    _scrollController.addListener(() {
      final provider = context.read<DayCashBookProvider>();

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          provider.hasMore &&
          !provider.isLoading) {
        provider.fetchDayCashBook(loadMore: true);
      }
    });
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("daybook");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  List<Map<String, dynamic>> _buildUnified(
      List<CashBookModel> cash,
      List<DayBookModel> day,
      ) {
    final List<Map<String, dynamic>> all = [];

    for (final c in cash) {
      all.add({
        "type": "Cash",
        "source": "Cash",
        "title": c.purpose,
        "date": c.enteredDate,
        "amount": c.amount,
        "isCredit": c.paymentType.toLowerCase() == "credit",
      });
    }

    for (final d in day) {
      all.add({
        "type": "Bank",
        "source": d.bankName,
        "title": d.paymentPurpose,
        "date": d.paymentDate,
        "amount": d.amount,
        "isCredit": d.paymentType.toLowerCase() == "credit",
      });
    }

    all.sort((a, b) => b["date"].compareTo(a["date"]));
    return all;
  }

  String _formatDateRangeDisplay(DateTime start, DateTime end) {
    final months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];

    final startMonth = months[start.month - 1];
    final endMonth = months[end.month - 1];

    if (start.month == end.month && start.year == end.year) {
      return "$startMonth ${start.day} - ${end.day}";
    }

    if (start.year == end.year) {
      return "$startMonth ${start.day} - $endMonth ${end.day}";
    }

    return "${startMonth} ${start.day}, ${start.year} - ${endMonth} ${end.day}, ${end.year}";
  }

  String _formatDateRange(DateTimeRange range) {
    return _formatDateRangeDisplay(range.start, range.end);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AccountsListProvider>(
      builder: (context, accountProvider, child) {
        final activeAccounts = accountProvider.accounts.where((a) => a.status == true).toList();
        final bankNameToId = {
          for (var acc in activeAccounts) acc.bankName!: acc.accountId
        };

        final filterOptions = [
          "All",
          "Cash",
          // "Bank",
          ...activeAccounts.map((e) => e.bankName),
        ];


        final dayProvider = context.watch<DayCashBookProvider>();
        final unified = _buildUnified(dayProvider.cashBook, dayProvider.dayBook);

        final query = _searchController.text.trim().toLowerCase();

        final filtered = unified.where((e) {
          final matchesSource =
              _selectedSource == null ||
                  _selectedSource == "All" ||
                  e["source"].toString().toLowerCase() ==
                      _selectedSource!.toLowerCase();

          final matchesSearch = query.isEmpty ||
              e["title"].toString().toLowerCase().contains(query) ||
              e["source"].toString().toLowerCase().contains(query);

          return matchesSource && matchesSearch;
        }).toList();


        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(isTablet ? 110.h : 80.h),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF75985E), Color(0xFF75985E)],
                ),
              ),
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 10.h,
                left: 16.w,
                right: 16.w,
                bottom: 10.h,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Image.asset(
                      'assets/images/white_back_button.png',
                      width: isTablet ? 18.w : 26.w,
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _showSearch
                          ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        cursorColor: Colors.white,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Search transactions",
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => setState(() {}),
                      )
                          : Text(
                        "All Transactions",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) _searchController.clear();
                      });
                    },
                    child: Image.asset(
                      'assets/images/header_search.png',
                      width: isTablet ? 18.w : 26.w,
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 6.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        FilterDropdownsPaymentTracker(
                          hint: "Source",
                          selectedValue: _selectedSource,
                          width: isTablet ? 90.w : 100.w,
                          options: filterOptions,
                          onChanged: (val) {
                            setState(() => _selectedSource = val);

                            final provider = context.read<DayCashBookProvider>();

                            if (val == null || val == "All") {
                              provider.updateSource(null, null);
                            }
                            else if (val == "Cash") {
                              provider.updateSource("CASH", null);
                            }
                            // else if (val == "Bank") {
                            //   provider.updateSource("BANK", null);
                            // }
                            else if (bankNameToId.containsKey(val)) {
                              provider.updateSource(null, bankNameToId[val]);
                            }

                            provider.fetchDayCashBook();
                          },

                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                          onTap: () async {
                            final selectedRange = await showCustomDatePicker(
                              context,
                              _selectedDateRange,
                              allowFutureDates: false,
                            );

                            if (selectedRange != null) {
                              setState(() {
                                _selectedDateRange = selectedRange;
                              });

                              final provider = context.read<DayCashBookProvider>();
                              provider.updateDate(
                                selectedRange.start,
                                selectedRange.end,
                              );
                              provider.fetchDayCashBook();
                            }
                          },
                          child: Container(
                            height: 30.h,
                            width: isTablet ? 110.w : 100.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(100.r),
                              border: Border.all(
                                color: const Color(0xFFF4F4F6),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: _selectedDateRange != null ? 5.w : 10.w,
                                ),
                                Text(
                                  _selectedDateRange == null
                                      ? "Date Range"
                                      : _formatDateRange(_selectedDateRange!),
                                  style: TextStyle(
                                    color: const Color(0xFF45474C),
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                  ),
                                ),
                                const Spacer(),
                                if (_selectedDateRange != null)
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedDateRange = null;
                                      });
                                      final provider = context.read<DayCashBookProvider>();
                                      provider.updateDate(null, null);
                                      provider.fetchDayCashBook();
                                    },
                                    child: Icon(
                                      Icons.close,
                                      size: 14.sp,
                                      color: Colors.grey,
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.calendar_month,
                                    size: 15.r,
                                    color: Colors.black,
                                  ),
                                SizedBox(width: 10.w),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 5.w),
                        FilterDropdownsPaymentTracker(
                          hint: "Payment Type",
                          selectedValue: _selectedpayment,
                          width: isTablet ? 90.w : 100.w,
                          options: paymentOptions,
                          onChanged: (val) {
                            setState(() => _selectedpayment = val);
                            final provider = context.read<DayCashBookProvider>();
                            if (val == null || val == "All") {
                              provider.updateTransactionType(null,null);
                            } else {
                              provider.updateTransactionType(val,null);
                            }
                            provider.fetchDayCashBook();
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: _balanceCard(
                            "Opening Balance",
                            dayProvider.openingBalance,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _balanceCard(
                            "Closing Balance",
                            dayProvider.closingBalance,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      "Transactions",
                      style: TextStyle(
                        fontSize: isTablet ? 10.sp : 16.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF444444),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Divider(color: const Color(0xFFEDEDED), height: 1),
                  ],
                ),
              ),
              Expanded(
                child: dayProvider.isLoading && filtered.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/no_feedback.png',
                        width: 200.w,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        "No transactions found",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(15.w, 8.h, 15.w, 20.h),
                  itemCount: filtered.length +
                      (dayProvider.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == filtered.length) {
                      return const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final tx = filtered[index];
                    return _unifiedCard(tx);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _balanceCard(String title, double value) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2DE),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFDFDAD2)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF6B6B6B),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            "₹ ${value.toStringAsFixed(0)}",
            style: TextStyle(
              fontSize: isTablet ? 11.sp : 16.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF101828),
            ),
          ),
        ],
      ),
    );
  }

  Widget _unifiedCard(Map<String, dynamic> tx) {
    final bool isCredit = tx["isCredit"] as bool;

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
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
          Container(
            width: isTablet ? 28.w : 38.w,
            height: isTablet ? 28.w : 38.w,
            decoration: BoxDecoration(
              color: isCredit
                  ? const Color(0xFFEDF7ED)
                  : const Color(0xFFFDECEA),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.south_west : Icons.north_east,
              color: isCredit ? const Color(0xFF4CAF50) : const Color(0xFFEF5350),
              size: isTablet ? 14.sp : 18.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: LayoutBuilder(  builder: (context, constraints) {
              return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx["title"],
                        style: TextStyle(
                          fontSize: isTablet ? 9.sp : 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isTablet ? 120.w : 100.w,
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: tx["source"] == "Cash"
                                    ? const Color(0xFFFFF2DE)
                                    : const Color(0xFFEFF4FF),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                tx["source"],
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 9.sp,
                                  fontWeight: FontWeight.w600,
                                  color: tx["source"] == "Cash"
                                      ? const Color(0xFFB26A00)
                                      : const Color(0xFF475CB2),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              DateFormat('dd MMM | hh:mm a').format(tx["date"]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 11.sp,
                                color: const Color(0xFF667085),
                              ),
                            ),
                          ),

                        ],
                      ),
                    ],
                  ));
            }),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 110.w : 85.w,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isCredit
                    ? const Color(0xFFEDF7ED)
                    : const Color(0xFFFDECEA),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                "${isCredit ? '+' : '-'}₹ ${tx["amount"].toStringAsFixed(0)}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: isTablet ? 9.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                  color: isCredit ? const Color(0xFF4CAF50) : Colors.red,
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}