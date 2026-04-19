import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/billing_address.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/detailsfield.dart';

Widget carddetails(Vendor data) {
  bool isTablet = ScreenUtil().screenWidth > 600;

  final bool hasGST = data.gstIn?.trim().isNotEmpty ?? false;
  final bool hasPAN = data.panNumber?.trim().isNotEmpty ?? false;
  final bool hasMSME = data.isMsmeRegistered == true;
  final bool hasPaymentTerms =
      data.paymentTerms?.trim().isNotEmpty ?? false;
  final bool hasOpeningBalance =
      data.openingBalance != null && data.openingBalance! > 0;
  final bool hasAddress =
      data.addressDetails?.trim().isNotEmpty ?? false;
  final bool hasCreatedDate =
      data.createdDate?.trim().isNotEmpty ?? false;
  final bool hasUpdatedDate =
      data.updatedDate?.trim().isNotEmpty ?? false;

  final String address = hasAddress
      ? data.addressDetails!
      .replaceAll(RegExp(r'[\r\n]+'), ' ')
      .trim()
      : '';

  /// ---------- Dynamic Height ----------
  double containerHeight = 65.h;

  if (hasGST || hasOpeningBalance) containerHeight += 40.h;
  if (hasPAN || hasMSME) containerHeight += 40.h;
  if (hasPaymentTerms) containerHeight += 30.h;
  if (hasAddress) containerHeight += 50.h;
  if (hasCreatedDate || hasUpdatedDate) containerHeight += 40.h;

  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 15.w),
    child: Container(
      height: isTablet ? 300.h : 268.h,
      width: isTablet ? 340.w : 368.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      padding: EdgeInsets.fromLTRB(8.w, isTablet ? 8.h : 8.h, 8.w, isTablet ? 8.h : 8.h),
      child: Column(
        mainAxisSize: isTablet ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Other Details',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 6.h),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  detailsfield('GST Number', data.gstIn!),
                SizedBox(width: 55.w),
                  detailsfield(
                    'Opening Balance',
                    data.openingBalance!.toString(),
                  ),
              ],
            ),

           SizedBox(height: 6.h),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  detailsfield('PAN Details', data.panNumber!),
                SizedBox(width: 55.w),
                  detailsfield(
                    'MSME Registered',
                    'Registered',
                  ),
              ],
            ),

           SizedBox(height: 6.h),

            detailsfield(
              'Payment Terms',
              data.paymentTerms!,
            ),

         SizedBox(height: 6.h),

            billingAddress(
              'Billing Address',
              address,
            ),


            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  detailsfield(
                    'Created On',
                    formatDateTime(data.createdDate),
                  ),
                  SizedBox(width: 50.w),
                  detailsfield(
                    'Last Updated On',
                    formatDateTime(data.updatedDate),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}
