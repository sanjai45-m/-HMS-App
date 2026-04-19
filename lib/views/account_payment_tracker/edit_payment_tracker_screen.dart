import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/account_payment_tracker/account_payment_tracker_model.dart';
import '../../models/account_payment_tracker/update_payment_tracker_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/account_payment_tracker/create_payment_tracker_provider.dart';
import 'account_payment_tracker_screen.dart';

class EditPaymentTrackerScreen extends StatefulWidget {
  final AccountPaymentTrackModel payment;
  final Function()? onUpdateSuccess;

  const EditPaymentTrackerScreen({
    super.key,
    required this.payment,
    this.onUpdateSuccess,
  });

  @override
  State<EditPaymentTrackerScreen> createState() =>
      _EditPaymentTrackerScreenState();
}

class _EditPaymentTrackerScreenState extends State<EditPaymentTrackerScreen> {
  final _amountController = TextEditingController();
  final _purposeController = TextEditingController();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();

  int? _selectedAccountId;
  String _selectedPaymentType = "Credit";
  DateTime? _selectedDate;
  bool _selectedStatus = true;

  bool get isTablet => ScreenUtil().screenWidth > 600;

  @override
  void initState() {
    super.initState();
    _initializeFormData();
    _fetchAccounts();
  }

  void _initializeFormData() {
    final payment = widget.payment;

    _selectedAccountId = payment.accountId;
    _selectedPaymentType = payment.paymentType;
    _selectedDate = payment.paymentDate;
    _selectedStatus = payment.status;

    _amountController.text = payment.amount.toStringAsFixed(2);
    _purposeController.text = payment.paymentPurpose;
    _fromController.text = payment.from;
    _toController.text = payment.to;
  }

  void _fetchAccounts() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountProvider = Provider.of<AccountsListProvider>(
        context,
        listen: false,
      );
      accountProvider.resetForGetAll();
      accountProvider.fetchAccounts();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _purposeController.dispose();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _updatePayment() async {
    if (_selectedAccountId == null) {
      ToastService.showError(context, "Please select an account");
      return;
    }

    if (_selectedDate == null) {
      ToastService.showError(context, "Please select payment date");
      return;
    }

    if (_amountController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter amount");
      return;
    }

    if (_purposeController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter payment purpose");
      return;
    }

    if (_selectedPaymentType == "Credit") {
      if (_fromController.text.trim().isEmpty) {
        ToastService.showError(context, "Please enter sender name");
        return;
      }
    } else {
      if (_toController.text.trim().isEmpty) {
        ToastService.showError(context, "Please enter receiver name");
        return;
      }
    }
    FocusScope.of(context).unfocus();

    final amountValue = double.tryParse(_amountController.text.trim());
    if (amountValue == null || amountValue <= 0) {
      ToastService.showError(context, "Please enter a valid amount");
      return;
    }
    final now = DateTime.now();
    final paymentDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      now.hour,
      now.minute,
      now.second,
    );
    final provider = Provider.of<CreatePaymentTrackerProvider>(
      context,
      listen: false,
    );
    final fromValue = _selectedPaymentType == "Credit"
        ? _fromController.text.trim()
        : "";

    final toValue = _selectedPaymentType == "Debit"
        ? _toController.text.trim()
        : "";

    try {
      final success = await provider.updatePayment(
        UpdatePaymentTrackerModel(
          accountPaymentTrackId: widget.payment.accountPaymentTrackId,
          paymentDate: paymentDateTime,
          paymentType: _selectedPaymentType,
          amount: amountValue,
          from: fromValue,
          to: toValue,
          paymentPurpose: _purposeController.text.trim(),
          status: _selectedStatus,
        ),
      );

      if (mounted) {
        if (success) {
          ToastService.showSuccess(
            context,
            provider.successMessage ?? 'Payment updated successfully',
          );

          if (widget.onUpdateSuccess != null) {
            widget.onUpdateSuccess!();
          }
          pushAndRemoveUntilFast(
            context,
            AccountPaymentTrackerScreen(),
            (route) => route.isFirst,
            ms: 100,
          );
        } else {
          ToastService.showError(
            context,
            provider.errorMessage ?? 'Failed to update payment',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(
          context,
          provider.errorMessage ?? 'An error occurred while updating payment',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CreatePaymentTrackerProvider, AccountsListProvider>(
      builder: (context, provider, accountProvider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final bool isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;
            return GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: const GradientAppBar(title: "Update Payment"),
                body: SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(10.w, 0.h, 10.w, 0.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Source Account",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Container(
                            height: isTablet ? 28.h : 40.h,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Consumer<AccountsListProvider>(
                              builder: (context, accountProvider, _) {
                                final activeAccounts = accountProvider.accounts
                                    .where((e) => e.status == true)
                                    .toList();

                                return Row(
                                  children: [
                                    Icon(
                                      Icons.account_balance,
                                      color: Colors.green,
                                      size: isTablet ? 10.sp : 19.sp,
                                    ),

                                    SizedBox(width: 2.w),

                                    Expanded(
                                      child: AbsorbPointer(
                                        child: Opacity(
                                          opacity: 0.6,
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton2<int>(
                                              isExpanded: true,
                                              value: _selectedAccountId,

                                              hint: Text(
                                                "Select Account",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 9.sp
                                                      : 14.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: const Color(
                                                    0xff9CA3AF,
                                                  ),
                                                ),
                                              ),

                                              items: activeAccounts.map((acc) {
                                                return DropdownMenuItem<int>(
                                                  value: acc.accountId,
                                                  child: Text(
                                                    "${acc.bankName} (${acc.bankAccountNo})",
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 9.sp
                                                          : 13.sp,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: null,
                                              iconStyleData:
                                                  const IconStyleData(
                                                    icon: SizedBox.shrink(),
                                                  ),

                                              buttonStyleData: ButtonStyleData(
                                                height: 40.h,
                                                padding: EdgeInsets.zero,
                                              ),

                                              dropdownStyleData:
                                                  DropdownStyleData(
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12.r,
                                                          ),
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          SizedBox(height: 14.h),
                          Container(
                            height: isTablet ? 24.h : 33.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(
                                        () => _selectedPaymentType = "Credit",
                                      );
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _selectedPaymentType == "Credit"
                                            ? const Color(0xFF7A9B5E)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: Text(
                                        "Credit",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              _selectedPaymentType == "Credit"
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(
                                        () => _selectedPaymentType = "Debit",
                                      );
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _selectedPaymentType == "Debit"
                                            ? const Color(0xFF7A9B5E)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: Text(
                                        "Debit",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: _selectedPaymentType == "Debit"
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 15.h),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "AMOUNT",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    "₹",
                                    style: TextStyle(
                                      fontSize: isTablet ? 14.sp : 27.sp,
                                      color: const Color(0xFF7A9B5E),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),

                                  Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      if (_amountController.text.isNotEmpty)
                                        Text(
                                          _amountController.text,
                                          style: TextStyle(
                                            fontSize: isTablet ? 14.sp : 27.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.transparent,
                                          ),
                                        ),

                                      SizedBox(
                                        width: _amountController.text.isEmpty
                                            ? (isTablet ? 40.w : 72.w)
                                            : (_amountController.text.length *
                                                  (isTablet ? 10.w : 18.w)),
                                        child: TextField(
                                          controller: _amountController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          textAlign: TextAlign.left,
                                          style: TextStyle(
                                            fontSize: isTablet ? 14.sp : 27.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            hintText: "0.00",
                                            isDense: true,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                          onChanged: (_) => setState(() {}),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            _selectedPaymentType == "Credit"
                                ? "From (Sender)"
                                : "To (Receiver)",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Color(0xff000000),
                            ),
                          ),

                          SizedBox(height: 6.h),
                          _iconTextField(
                            icon: 'assets/images/sender.png',
                            controller: _selectedPaymentType == "Credit"
                                ? _fromController
                                : _toController,
                            hint: _selectedPaymentType == "Credit"
                                ? "Enter Sender Name"
                                : "Enter Receiver Name",
                            iconBg: Colors.grey.shade200,
                          ),

                          SizedBox(height: 10.h),

                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(8.w),
                                  child: GestureDetector(
                                    onTap: () {
                                      _openDatePickerOnly(
                                        value: _selectedDate,
                                        allowFutureDates: false,
                                        onChanged: (date) {
                                          setState(() => _selectedDate = date);
                                        },
                                      );
                                    },
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: isTablet ? 10.r : 16.r,
                                          backgroundColor: const Color(
                                            0xFFE2F4FF,
                                          ),
                                          child: SizedBox(
                                            height: isTablet ? 14.h : 17.h,
                                            width: isTablet ? 14.w : 17.w,
                                            child: Image.asset(
                                              'assets/images/doc1.png',
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Date",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 11.sp,
                                                  color: Color(0xff9CA3AF),
                                                ),
                                              ),
                                              Text(
                                                _selectedDate == null
                                                    ? "Select date"
                                                    : DateFormat(
                                                        'EEE, MMM d',
                                                      ).format(_selectedDate!),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: isTablet
                                                      ? 9.sp
                                                      : 13.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right,
                                          color: Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                SizedBox(height: 4.h),
                                Divider(color: Colors.grey.shade300, height: 1),
                                SizedBox(height: 4.h),
                                Padding(
                                  padding: EdgeInsets.all(8.w),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: isTablet ? 10.r : 16.r,
                                        backgroundColor: const Color(
                                          0xFFFFE2E2,
                                        ),
                                        child: SizedBox(
                                          height: isTablet ? 14.h : 17.h,
                                          width: isTablet ? 14.w : 17.w,
                                          child: Image.asset(
                                            'assets/images/docs.png',
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Payment Purpose",
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 11.sp,
                                                color: Color(0xff9CA3AF),
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10.w,
                                              ),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: Color(0xffEDEDED),
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                              ),
                                              child: TextField(
                                                controller: _purposeController,
                                                maxLines: 3,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 13.sp,
                                                ),
                                                decoration: InputDecoration(
                                                  border: InputBorder.none,
                                                  hintText: "Write a purpose",
                                                  hintStyle: TextStyle(
                                                    color: Color(0xff9CA3AF),
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.5.sp,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                bottomNavigationBar: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      const BoxShadow(color: Color(0x12000000), blurRadius: 32),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
                      child: provider.isLoading
                          ? Container(
                              height: 35.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF75985E).withOpacity(0.7),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              alignment: Alignment.center,
                              child: SizedBox(
                                height: 20.h,
                                width: 20.h,
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : GestureDetector(
                              onTap: _updatePayment,
                              child: Container(
                                height: isTablet ? 30.h : 35.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Update Payment",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openDatePickerOnly({
    required DateTime? value,
    required bool allowFutureDates,
    required ValueChanged<DateTime> onChanged,
  }) async {
    final now = DateTime.now();
    final firstDate = DateTime(1900);
    final lastDate = allowFutureDates ? DateTime(now.year + 100) : now;

    final initialDate = value ?? now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      useRootNavigator: false,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            dialogBackgroundColor: Colors.white,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF75985E),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF75985E),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) return;

    onChanged(DateTime(pickedDate.year, pickedDate.month, pickedDate.day));
  }

  Widget buildFullWidthDropdown<T>({
    required T? value,
    required List<T> items,
    required String hint,
    required ValueChanged<T?> onChanged,
    required String Function(T) getItemLabel,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;

    Widget buildButtonChild(String text, {Color? textColor}) {
      return Row(
        children: [
          const Icon(Icons.account_balance, color: Colors.green),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w500,
                color: textColor ?? const Color(0xff383A41),
              ),
            ),
          ),
        ],
      );
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton2<T>(
        value: value,
        isExpanded: true,
        iconStyleData: const IconStyleData(
          icon: Icon(Icons.keyboard_arrow_down_rounded),
        ),
        buttonStyleData: ButtonStyleData(
          height: isTablet ? 30.h : 48.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
        ),
        dropdownStyleData: DropdownStyleData(
          maxHeight: 200.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(
              getItemLabel(item),
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        hint: buildButtonChild(hint, textColor: Colors.grey),
        selectedItemBuilder: (context) {
          return items.map((item) {
            return buildButtonChild(getItemLabel(item));
          }).toList();
        },
      ),
    );
  }

  Widget _iconTextField({
    required String icon,
    required TextEditingController controller,
    required String hint,
    required Color iconBg,
  }) {
    return Container(
      height: 36.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/sender.png',
            width: isTablet ? 14.sp : 20.sp,
            height: isTablet ? 14.sp : 20.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: isTablet ? 8.sp : 13.sp,
              ),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  color: Color(0xff9CA3AF),
                  fontSize: isTablet ? 8.sp : 12.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
