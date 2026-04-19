import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/account_payment_tracker/account_payment_tracker_model.dart';
import 'package:intl/intl.dart';

import 'account_payment_detail_screen.dart';

Widget paymenthistorycard(AccountPaymentTrackModel payment) {
  return Container(
    height: 46.h,
    width: 367.w,
    margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8.r),
      border: Border.all(color: Color(0xFFF0F0F0)),
    ),
    child: Column(
      children: [
        Container(
          padding: EdgeInsets.only(left: 10.w, right: 10.w, top: 5.h),

          child: Row(
            children: [
              Container(
                height: 32.h,
                width: 32.w,
                decoration: BoxDecoration(
                  color: payment.paymentType == 'Credit'
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Center(
                  child: SizedBox(
                    height: 14.h,
                    width: 14.w,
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
                      payment.from,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF091736),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      payment.paymentDate != null
                          ? DateFormat('hh:mm a').format(payment.paymentDate!)
                          : 'N/A',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: const Color(0xFF37474F),

                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹ ${payment.amount}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: payment.paymentType == 'Credit'
                          ? const Color(0xFF36B05A)
                          : const Color(0xFFC62828),
                    ),
                  ),
                  Text(
                    'Balance : ₹ ${payment.amount}',
                    style: TextStyle(
                      fontSize: 10.sp,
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
        // Container(
        //   height: 25.h,
        //   padding: EdgeInsets.symmetric(horizontal: 10.w),
        //   decoration: BoxDecoration(
        //     color: Color(0xFFFAFCF8),
        //     borderRadius: BorderRadius.only(
        //       bottomLeft: Radius.circular(4.r),
        //       bottomRight: Radius.circular(4.r),
        //     ),
        //     border: Border.all(color: Color(0xFFF0F0F0)),
        //   ),
        //   child: Row(
        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //     children: [
        //       Text(
        //         'Balance',
        //         style: TextStyle(
        //           fontSize: 10.sp,
        //           color: Colors.black,
        //           fontWeight: FontWeight.w500,
        //         ),
        //       ),
        //
        //       Text(
        //         '₹ ${payment.}',
        //         style: TextStyle(
        //           fontSize: 12.sp,
        //           color: Color(0xFF091736),
        //           fontWeight: FontWeight.w600,
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
      ],
    ),
  );
}
