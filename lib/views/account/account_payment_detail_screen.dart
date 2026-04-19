import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/views/account/account_list_screen.dart';
import 'package:hms_backoffice/views/account/update_account_screen.dart';
import 'package:provider/provider.dart';

import '../../models/account/account_list_model.dart';
import '../../models/account/bank_transaction_model.dart';
import '../../providers/account/bank_transaction_provider.dart';
import '../../widgets/new_label_fields.dart';

class AccountPaymentDetailScreen extends StatefulWidget {
  final AccountModel bank;
  final String? balancetext;
  final DateTime? selectedDate;
  final bool canEditAndDelete;

  const AccountPaymentDetailScreen({
    super.key,
    required this.bank,
    this.balancetext,
    this.selectedDate,
    required this.canEditAndDelete,
  });

  @override
  State<AccountPaymentDetailScreen> createState() =>
      _AccountPaymentDetailScreenState();
}

class _AccountPaymentDetailScreenState extends State<AccountPaymentDetailScreen> {
  TransactionType _selectedFilter = TransactionType.all;

  bool get isTablet => ScreenUtil().screenWidth > 600;
  final ScrollController _scrollController = ScrollController();
  bool _isDateSelected = false;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();

    if (widget.selectedDate != null) {
      final d = _dateOnly(widget.selectedDate!);
      _selectedDateRange = DateTimeRange(start: d, end: d);
      _isDateSelected = true;
    }

    _initializeData();
    _scrollController.addListener(() {
      final provider = context.read<BankTransactionProvider>();

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          provider.hasMore &&
          !provider.isLoading) {
        provider.fetchBankTransactions(loadMore: true);
      }
    });
  }

  bool get _isTodaySelected {
    if (_selectedDateRange == null) return true;

    final today = _dateOnly(DateTime.now());
    final start = _dateOnly(_selectedDateRange!.start);
    final end = _dateOnly(_selectedDateRange!.end);

    return start == today && end == today;
  }

  void _initializeData() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BankTransactionProvider>();

      provider.clearData();
      provider.updateAccountId(widget.bank.accountId);
      provider.updateStatusFilter(true);

      if (_selectedDateRange != null) {
        provider.updateDateRange(
          _selectedDateRange!.start,
          _selectedDateRange!.end,
        );
      }

      provider.fetchBankTransactions();
    });
  }

  String _formatDateRangeDisplay(DateTime start, DateTime end) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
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

  String _formatDate(DateTime date) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  // Add this method - Date format for display
  String _formatDateForDisplay(DateTime date) {
    final months = [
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
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  Widget buildFilterChip({
    required String label,
    required bool isSelected,
    required bool isTablet,
    String? customLabelText,
    required VoidCallback onTap,
    VoidCallback? onClear,
    bool showDropdown = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isTablet ? 22.h : 30.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF75985E) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF75985E)
                : const Color(0xFFF4F4F6),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              customLabelText ?? label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF45474C),
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),

            if (showDropdown)
              Padding(
                padding: EdgeInsets.only(left: 4.w),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 16.sp,
                  color: isSelected ? Colors.white : Colors.grey[700],
                ),
              ),

            if (isSelected && onClear != null)
              Padding(
                padding: EdgeInsets.only(left: 6.w),
                child: GestureDetector(
                  onTap: onClear,
                  child: Icon(Icons.close, size: 14.sp, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Add this method to fix the GestureDetector issue
  DateTime _dateOnly(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  // Add this method - Group payments by date
  Map<String, List<BankTransactionModel>> _groupPaymentsByDate(
    List<BankTransactionModel> payments,
  ) {
    final Map<String, List<BankTransactionModel>> grouped = {};

    for (final payment in payments) {
      final normalizedDate = _dateOnly(payment.paymentDate);
      final dateKey = _formatDate(normalizedDate);
      grouped.putIfAbsent(dateKey, () => []).add(payment);
    }

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final dateA = _parseFormattedDate(a.key);
        final dateB = _parseFormattedDate(b.key);
        return dateB.compareTo(dateA);
      });

    return Map.fromEntries(sortedEntries);
  }

  // Add this method - Parse formatted date
  DateTime _parseFormattedDate(String formattedDate) {
    final months = {
      "Jan": 1,
      "Feb": 2,
      "Mar": 3,
      "Apr": 4,
      "May": 5,
      "Jun": 6,
      "Jul": 7,
      "Aug": 8,
      "Sep": 9,
      "Oct": 10,
      "Nov": 11,
      "Dec": 12,
    };

    final parts = formattedDate.split(' ');
    final day = int.parse(parts[0]);
    final month = months[parts[1]]!;
    final year = int.parse(parts[2]);

    return DateTime(year, month, day);
  }

  // Add method to filter by payment type
  List<BankTransactionModel> _filterPaymentsByType(
    List<BankTransactionModel> allPayments,
  ) {
    switch (_selectedFilter) {
      case TransactionType.credit:
        return allPayments
            .where((payment) => payment.paymentType == "Credit")
            .toList();
      case TransactionType.debit:
        return allPayments
            .where((payment) => payment.paymentType == "Debit")
            .toList();
      case TransactionType.all:
      default:
        return allPayments;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankTransactionProvider>();
    final allPayments = provider.transactions;
    final filteredPayments = allPayments;
    final groupedPayments = _groupPaymentsByDate(filteredPayments);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AccountListScreen()),
          );
        }
      },
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              height: 208.h,
              width: MediaQuery.sizeOf(context).width,
              color: const Color(0xFFEFF1EE),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: 20.h,
                        left: 10.w,
                        right: 10.w,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(width: 15.w),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AccountListScreen(),
                                  ),
                                ),
                                child: Container(
                                  height: isTablet ? 20.h : 33.h,
                                  width: isTablet ? 20.w : 33.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.r),
                                    color: Colors.white,
                                  ),
                                  child: SizedBox(
                                    height: isTablet ? 10.h : 15.h,
                                    width: isTablet ? 10.w : 15.w,
                                    child: Icon(
                                      Icons.arrow_back_ios,
                                      color: Colors.black,
                                      size: isTablet ? 10.r : 15.r,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 40.w),

                              Container(
                                width: 175.w,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 22.h,
                                      width: 24.w,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          5.r,
                                        ),
                                        color: Colors.white,
                                        border: Border.all(
                                            color: Color(0xFFE0E4F2)
                                        ),
                                      ),
                                      child: Center(
                                        child:
                                            (widget.bank.bankImagePath.isNotEmpty)
                                            ? Image.network(
                                                width: isTablet ? 8.w : 15.w,
                                                height: isTablet ? 10.h : 15.h,
                                                '${BaseUrl.imageUrl}${widget.bank.bankImagePath}',
                                                fit: BoxFit.contain,
                                              errorBuilder: (_, __, ___) =>
                                                  Image.asset(
                                                    'assets/images/bank_logo.png',
                                                    width: isTablet ? 8.w : 15.w,
                                                    height: isTablet ? 10.h : 15.h,
                                                    color:Colors.grey.withOpacity(0.6),
                                                  ),
                                              )
                                            : Image.asset(
                                                'assets/images/bank_logo.png',
                                                width: isTablet ? 8.w : 15.w,
                                                height: isTablet ? 10.h : 15.h,
                                              color:Colors.grey.withOpacity(0.6),
                                              ),
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    Text(
                                      widget.bank.bankName,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(width: 25.w),
                              if (widget.canEditAndDelete)
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => UpdateAccountScreen(
                                        account: widget.bank,
                                      ),
                                    ),
                                  ),
                                  child: Container(
                                    height: isTablet ? 20.h : 36.h,
                                    width: isTablet ? 20.w : 36.w,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5.r),
                                      color: Colors.white,
                                    ),
                                    alignment: Alignment.center,
                                    child: Image.asset(
                                      "assets/images/edit.png",
                                      height: isTablet ? 10.h : 15.h,
                                      width: isTablet ? 10.w : 15.w,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 12.0),
                            child: Text(
                              'BANK ACCOUNT DETAILS',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF414141),
                              ),
                            ),
                          ),
                          SizedBox(height: 5.h),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Padding(
                      padding: EdgeInsets.only(left: 25.w, right: 25.w),
                      child: SizedBox(
                        height: 81.h,
                        width: 365.w,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BalanceCard(
                              iconPath: 'assets/images/opening_balance.png',
                              title: 'OPENING BALANCE',
                              amount: provider.openingBalance,
                              isTablet: isTablet,
                            ),
                            SizedBox(width: 12.w),
                            BalanceCard(
                              iconPath: 'assets/images/closing_balance.png',
                              title: _isTodaySelected
                                  ? 'CURRENT BALANCE'
                                  : 'CLOSING BALANCE',
                              amount: provider.closingBalance,
                              isTablet: isTablet,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: Container(
                width: MediaQuery.sizeOf(context).width,
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Transactions',
                            style: TextStyle(
                              fontSize: isTablet ? 10.sp : 16.sp,
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const Spacer(),

                          buildFilterChip(
                            label: "Date",
                            isSelected: _isDateSelected,
                            isTablet: isTablet,
                            showDropdown: true,
                            customLabelText:
                                _isDateSelected && _selectedDateRange != null
                                ? _formatDateRangeDisplay(
                                    _selectedDateRange!.start,
                                    _selectedDateRange!.end,
                                  )
                                : "Date",
                            onTap: () async {
                              final picked = await showCustomDatePicker(
                                context,
                                _selectedDateRange,
                              );
                              if (picked != null) {
                                setState(() {
                                  _selectedDateRange = picked;
                                  _isDateSelected = true;
                                });

                                final provider = context.read<BankTransactionProvider>();
                                provider.updateDateRange(
                                  picked.start,
                                  picked.end,
                                );
                                provider.fetchBankTransactions();
                              }
                            },
                            onClear: _isDateSelected
                                ? () {
                                    setState(() {
                                      _isDateSelected = false;
                                      _selectedDateRange = null;
                                    });

                                    final provider = context
                                        .read<BankTransactionProvider>();
                                    provider.updateDateRange(null, null);
                                    provider.fetchBankTransactions();
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(
                      height: isTablet ? 22.h : 30.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        children: [
                          _FilterChip(
                            label: 'All',
                            isSelected: _selectedFilter == TransactionType.all,
                            onTap: () {
                              setState(() {
                                _selectedFilter = TransactionType.all;
                              });

                              provider.updatePaymentType(null);
                              provider.fetchBankTransactions();
                            },
                          ),
                          SizedBox(width: 8.w),
                          _FilterChip(
                            label: 'Credit',
                            isSelected: _selectedFilter == TransactionType.credit,
                            onTap: () {
                              setState(() {
                                _selectedFilter = TransactionType.credit;
                              });

                              provider.updatePaymentType("Credit");
                              provider.fetchBankTransactions();
                            },
                          ),
                          SizedBox(width: 8.w),
                          _FilterChip(
                            label: 'Debit',
                            isSelected: _selectedFilter == TransactionType.debit,
                            onTap: () {
                              setState(() {
                                _selectedFilter = TransactionType.debit;
                              });

                              provider.updatePaymentType("Debit");
                              provider.fetchBankTransactions();
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 8.h),

                    Expanded(
                      child: provider.isLoading && provider.transactions.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : provider.transactions.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.receipt_long,
                                    size: isTablet ? 30.r : 48.r,
                                    color: Colors.grey[400],
                                  ),
                                  SizedBox(height: 16.h),
                                  Text(
                                    'No transactions found',
                                    style: TextStyle(
                                      fontSize: isTablet ? 9.sp : 14.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                               controller: _scrollController,
                              padding: EdgeInsets.zero,
                              itemCount: groupedPayments.length + (provider.hasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= groupedPayments.length) {
                                  return Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16.h),
                                    child: const Center(child: CircularProgressIndicator()),
                                  );
                                }
                                final entry = groupedPayments.entries.elementAt(
                                  index,
                                );

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: 16.w,
                                        top: 8.h,
                                        bottom: 4.h,
                                      ),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/calender.png',
                                            width: isTablet ? 10.w : 16.w,
                                            height: isTablet ? 10.h : 16.h,
                                          ),
                                          SizedBox(width: 6.w),
                                          Text(
                                            entry.key,
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF444444),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ...entry.value
                                        .map(
                                          (payment) => BankTransactionCard(
                                            payment: payment,
                                          ),
                                        )
                                        .toList(),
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
  }
}

class BankTransactionCard extends StatelessWidget {
  final BankTransactionModel payment;

  const BankTransactionCard({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    String displayName =
        (payment.from != null && payment.from!.trim().isNotEmpty)
        ? payment.from!
        : (payment.to != null && payment.to!.trim().isNotEmpty)
        ? payment.to!
        : (payment.reference ?? '');

    return Container(
      height: 46.h,
      width: 367.w,
      margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 5.h),
            child: Row(
              children: [
                Container(
                  height: isTablet ? 22.h : 32.h,
                  width: isTablet ? 22.w : 32.w,
                  decoration: BoxDecoration(
                    color: payment.paymentType == 'Credit'
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Center(
                    child: SizedBox(
                      height: isTablet ? 10.h : 14.h,
                      width: isTablet ? 10.w : 14.w,
                      child: Image.asset(
                        payment.paymentType == 'Credit'
                            ? 'assets/images/arrow_opening_balance.png'
                            : 'assets/images/arrow_closing_balance.png',
                        color: payment.paymentType == 'Credit'
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFC62828),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF091736),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Text(
                      //   DateFormat('hh:mm a').format(payment.paymentDate),
                      //   style: TextStyle(
                      //     fontSize: 10.sp,
                      //     color: const Color(0xFF37474F),
                      //     fontWeight: FontWeight.w400,
                      //   ),
                      // ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹ ${payment.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: isTablet ? 9.sp : 14.sp,
                        fontWeight: FontWeight.w500,
                        color: payment.paymentType == 'Credit'
                            ? const Color(0xFF36B05A)
                            : const Color(0xFFC62828),
                      ),
                    ),
                    // Text(
                    //   payment.paymentType,
                    //   style: TextStyle(
                    //     fontSize: 10.sp,
                    //     color: const Color(0xFF37474F),
                    //     fontWeight: FontWeight.w400,
                    //   ),
                    // ),
                    Text(
                      'Balance:${payment.accountBalance.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        color: const Color(0xFF37474F),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 6.3.h),
        ],
      ),
    );
  }
}

class BalanceCard extends StatelessWidget {
  final String iconPath;
  final String title;
  final double amount;
  final bool isTablet;

  const BalanceCard({
    super.key,
    required this.iconPath,
    required this.title,
    required this.amount,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 81.h,
      width: 147.5.w,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(iconPath, height: 16.h, width: 16.w),
              SizedBox(width: 8.w),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 11.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF37474F),
            ),
          ),
          Text(
            '₹ ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 16.sp,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 12.w : 16.w,
          vertical: isTablet ? 4.h : 8.h,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF75985E) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
      ),
    );
  }
}

enum TransactionType {
  credit,
  debit,
  all;

  String get name {
    switch (this) {
      case TransactionType.credit:
        return 'credit';
      case TransactionType.debit:
        return 'debit';
      case TransactionType.all:
        return 'all';
    }
  }
}
