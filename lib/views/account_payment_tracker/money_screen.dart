import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:number_to_words_english/number_to_words_english.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/account_payment_tracker/account_payment_tracker_model.dart';
import '../reservation_management/all_list_screen.dart';
import 'edit_payment_tracker_screen.dart';

class MoneySentScreen extends StatefulWidget {
  final AccountPaymentTrackModel payment;
  final AccountSummaryModel? accountSummary;
  final bool canEditAndDelete;

  const MoneySentScreen({
    super.key,
    required this.payment,
    this.accountSummary,
    required this.canEditAndDelete,
  });

  @override
  State<MoneySentScreen> createState() => _MoneySentScreenState();
}

class _MoneySentScreenState extends State<MoneySentScreen> {
  late AccountPaymentTrackModel _payment;
  bool get isTablet => ScreenUtil().screenWidth > 600;

  @override
  void initState() {
    super.initState();
    _payment = widget.payment;
    print("Bank Image Path from payment: ${_payment.bankImagePath}");
    print("Is bankImagePath empty? ${_payment.bankImagePath.isEmpty}");
    print("BaseUrl.imageUrl: ${BaseUrl.imageUrl}");
    if (_payment.bankImagePath.isNotEmpty) {
      print("Full URL: ${BaseUrl.imageUrl}${_payment.bankImagePath}");
    }
  }

  String _getAmountInWords(double amount) {
    if (amount == 0) return "Zero Rupees Only";

    int rupees = amount.floor();
    int paise = ((amount - rupees) * 100).round();

    String words = NumberToWordsEnglish.convert(rupees);

    words = "${words[0].toUpperCase()}${words.substring(1)} Rupees";

    if (paise > 0) {
      String paiseWords = NumberToWordsEnglish.convert(paise);
      words += " and $paiseWords Paise";
    }

    return '$words Only';
  }

  String _getFormattedDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateToCheck = DateTime(date.year, date.month, date.day);

    String dateString;
    if (dateToCheck == today) {
      dateString = "today";
    } else {
      dateString = DateFormat('MMM d').format(date);
    }

    String timeString = DateFormat('h:mm a').format(date).toLowerCase();

    return "Sent on $dateString at $timeString";
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isCredit = _payment.paymentType.toLowerCase() == 'credit';
    final screenTitle = isCredit ? 'Money Received' : 'Money Sent';
    final amountColor = isCredit ? const Color(0xFF4CAF50) : Colors.red;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: GradientAppBar(title: screenTitle),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.canEditAndDelete)
              Row(
                children: [
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      pushFast(context, EditPaymentTrackerScreen(payment: _payment,
                        onUpdateSuccess: () {
                          setState(() {});
                        },), ms: 100);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.025,
                        vertical: width * 0.008,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF0FF),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            "assets/images/edit_purple.png",
                            height: isTablet ? 10.w : 14.w,
                            width: isTablet ? 10.w : 14.w,
                          ),
                          SizedBox(width: width * 0.01),
                          Text(
                            "Edit",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              color: const Color(0xFF475CB2),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              _amountCard(width, amountColor),
              SizedBox(height: 16.h),
              _infoCard(
                title: isCredit ? "From" : "To",
                value: isCredit
                    ? (_payment.from.isNotEmpty ? _payment.from : "N/A")
                    : (_payment.to.isNotEmpty ? _payment.to : "N/A"),
                trailing: _getFormattedDate(_payment.createdDate),
                accountNo: _payment.bankAccountNo,
              ),
              SizedBox(height: 12.h),
              _bankDetailsCard(isCredit),
            ],
          ),
        ),
      ),
    );
  }

  Widget _amountCard(double width, Color amountColor) {
    return Container(
      width: width,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Amount",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "₹ ${_payment.amount.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: isTablet ? 12.sp : 28.sp,
                    fontWeight: FontWeight.bold,
                    color: amountColor,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  _getAmountInWords(_payment.amount),
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 11.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                if(_payment.paymentPurpose.isNotEmpty)...[
                  SizedBox(height: 10.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      _payment.paymentPurpose,
                      style: TextStyle(
                        fontSize: isTablet ? 6.sp : 11.sp,
                        color: const Color(0xFF6473A3),
                      ),
                    ),
                  ),
                ]
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Image.asset(
            "assets/images/money_sent.png",
            width: 80.w,
            errorBuilder: (context, error, stackTrace) => Icon(
              _payment.paymentType.toLowerCase() == 'credit'
                  ? Icons.south_west
                  : Icons.north_east,
              size: 50.w,
              color: amountColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String value,
    String? subtitle,
    String? trailing,
    bool showAccountDetails = false,
    String? accountNo,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 13.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (showAccountDetails && accountNo != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    "Acc No: $accountNo",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                if (subtitle != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null)
            Text(
              trailing,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: Colors.grey.shade600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _bankDetailsCard(bool isCredit) {
    final bool hasBankImage = _payment.bankImagePath.isNotEmpty;
    final String? bankImageUrl = hasBankImage
        ? '${BaseUrl.imageUrl}${_payment.bankImagePath}'
        : null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCredit ? "To" : "From",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 13.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Container(
                          width: 24.w,
                          height: 24.w,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: hasBankImage && bankImageUrl != null
                              ? Image.network(
                            bankImageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(
                                  Icons.account_balance,
                                  size: 16.w,
                                  color: Colors.grey.shade400,
                                ),
                            loadingBuilder:
                                (context, child, loadingProgress) {
                              if (loadingProgress == null)
                                return child;
                              return Center(
                                child: SizedBox(
                                  width: 12.w,
                                  height: 12.w,
                                  child:
                                  const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                          )
                              : Icon(
                            Icons.account_balance,
                            size: 16.w,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          _payment.bankName,
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: isTablet ? 4.h : 6.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        "Acc No: ${_payment.bankAccountNo}",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          color: const Color(0xFF6473A3),
                        ),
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
