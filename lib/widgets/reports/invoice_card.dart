import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InvoiceCard extends StatelessWidget {
  final String date;
  final String invoiceNo;
  final String guestName;
  final String taxableAmount;
  final String cgst;
  final String sgst;
  final String totalGst;

  const InvoiceCard({
    super.key,
    required this.date,
    required this.invoiceNo,
    required this.guestName,
    required this.taxableAmount,
    required this.cgst,
    required this.sgst,
    required this.totalGst,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_mutedText(date), _chip(invoiceNo)],
          ),

          SizedBox(height: 10.h),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _icon(),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ROOM",
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "GUEST: $guestName",
                      style: TextStyle(fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _mutedText("TAXABLE"),
                  SizedBox(height: 2.h),
                  Text(
                    taxableAmount,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 10.h),

          Divider(color: Colors.grey.shade300),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _gstChip("CGST: $cgst"),
                  SizedBox(width: 8.w),
                  _gstChip("SGST: $sgst"),
                ],
              ),
              Container(
                child: Column(
                  children: [
                    Text("TOTAL GST", style: TextStyle(fontSize: 11.sp)),
                    Text(
                      totalGst,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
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

  Widget _icon() {
    return CircleAvatar(
      radius: 16.r,
      backgroundColor: Colors.green.shade100,
      child: Icon(Icons.bed, size: 16.sp, color: Colors.green.shade700),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(text, style: TextStyle(fontSize: 10.sp)),
    );
  }

  Widget _gstChip(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6F8),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(text, style: TextStyle(fontSize: 11.sp)),
    );
  }

  Widget _mutedText(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
    );
  }
}
