import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/utils/helpers.dart';
import '../../widgets/new_label_fields.dart';

class OtherDetailsTab extends StatefulWidget {
  final String initialDescription;
  final ValueChanged<String> onDescriptionChanged;
  final double subtotal;
  final double discountAmount;
  final double gstAmount;
  final double totalAmount;

  const OtherDetailsTab({
    super.key,
    required this.initialDescription,
    required this.onDescriptionChanged,
    required this.subtotal,
    required this.discountAmount,
    required this.gstAmount,
    required this.totalAmount,
  });

  @override
  State<OtherDetailsTab> createState() => _OtherDetailsTabState();
}

class _OtherDetailsTabState extends State<OtherDetailsTab> {
  final TextEditingController descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    descriptionController.text = widget.initialDescription;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildCommonDescriptionField(
          controller: descriptionController,
          onChanged: (v) => widget.onDescriptionChanged(v),
        ),
        SizedBox(height: 20.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xffE1E5E1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              summaryRow(
                "Tax Exclusive Price *qty",
                "₹ ${widget.subtotal.toStringAsFixed(2)}",
              ),
              summaryRow(
                "Discount",
                "₹ ${widget.discountAmount.toStringAsFixed(2)}",
              ),
              summaryRow(
                "Tax Rate",
                "₹ ${widget.gstAmount.toStringAsFixed(2)}",
              ),
              SizedBox(height: 3.h),
              const DashedDivider(
                color: Color(0xffE1E5E1),
                dashSpace: 8,
                dashWidth: 8,
              ),
              SizedBox(height: 3.h),
              summaryRow(
                "Total",
                "₹ ${widget.totalAmount.toStringAsFixed(2)}",
                bold: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget summaryRow(
    String title,
    String value, {
    String? rate,
    bool bold = false,
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title + (rate != null ? " (${rate}%)" : ""),
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: Colors.black,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? Colors.black : const Color(0xff8D8D8D),
            ),
          ),
        ],
      ),
    );
  }
}
