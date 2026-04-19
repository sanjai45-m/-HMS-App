import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../models/tax/get_all_tax_model.dart';

import '../../core/utils/helpers.dart';
import '../../providers/tax/tax_provider.dart';
import '../../widgets/new_label_fields.dart';

class PriceAndDiscountTab extends StatefulWidget {
  final Map<String, dynamic> currentData;
  final String measurementName;
  final ValueChanged<Map<String, dynamic>> onDataChanged;

  const PriceAndDiscountTab({
    super.key,
    required this.measurementName,
    required this.currentData,
    required this.onDataChanged,
  });

  @override
  State<PriceAndDiscountTab> createState() => _PriceAndDiscountTabState();
}

class _PriceAndDiscountTabState extends State<PriceAndDiscountTab> {
  final TextEditingController priceController = TextEditingController(
    text: "2",
  );
  final TextEditingController qtyController = TextEditingController(text: "10");
  final TextEditingController discountController = TextEditingController(
    text: "10",
  );

  bool isPercentage = true;
  double gstRate = 0.0;

  double total = 0.0;
  double taxAmount = 0.0;
  double discountAmount = 0.0;
  double subtotal = 0.0;

  @override
  void initState() {
    super.initState();

    priceController.text = widget.currentData["rate"]?.toString() ?? "0";
    discountController.text = widget.currentData["discount"]?.toString() ?? "0";
    qtyController.text = widget.currentData["count"]?.toString() ?? "1";

    final hasTax =
        widget.currentData["taxId"] != null && widget.currentData["taxId"] != 0;
    gstRate = hasTax ? (widget.currentData["gst"] ?? 0).toDouble() : 0.0;

    isPercentage = widget.currentData["isDiscountPercentage"] ?? true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recalculate();
      Provider.of<GetAllTaxProvider>(context, listen: false).fetchAllTaxes();
    });
  }

  void _recalculate() {
    final rate = double.tryParse(priceController.text) ?? 0;
    final discount = double.tryParse(discountController.text) ?? 0;
    final qty = int.tryParse(qtyController.text) ?? 1;

    gstRate = (gstRate.isNaN || gstRate < 0) ? 0.0 : gstRate;

    final double base = rate * qty;
    discountAmount = isPercentage ? base * (discount / 100) : discount;
    subtotal = base - discountAmount;
    taxAmount = gstRate > 0 ? subtotal * (gstRate / 100) : 0.0;
    total = subtotal + taxAmount;

    widget.onDataChanged({
      "rate": rate,
      "discount": discount,
      "count": qty,
      "isDiscountPercentage": isPercentage,
      "gst": gstRate,
      "subtotal": subtotal,
      "taxAmount": taxAmount,
      "totalAmount": total,
    });

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildLabelField(
            label: "Item Price",
            hint: "0.00",
            controller: priceController,
            keyboardType: TextInputType.number,
            onChanged: (_) => _recalculate(),
            // prefixIcon: Padding(
            //   padding: EdgeInsets.only(left: 10.w, right: 2.w, top: 2.h),
            //   child: Text(
            //     "₹",
            //     style: TextStyle(
            //       fontSize: 13.sp,
            //       fontWeight: FontWeight.w600,
            //       color: Colors.black,
            //     ),
            //   ),
            // ),
            prefixImage: "assets/images/purmoney.png",
            prefixImageWidth: 18.w,
            prefixImageHeight: 18.h,
          ),
          SizedBox(height: 14.h),

          buildLabelField(
            label: "Quantity",
            hint: "0",
            controller: qtyController,
            keyboardType: TextInputType.number,
            onChanged: (_) => _recalculate(),
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: 10.w, top: 4.h),
              child: Text(
                "Unit : ${widget.measurementName}",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: const Color(0xff727A84),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Discount",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              Container(
                height: 23.h,
                width: 150.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            isPercentage = true;
                            _recalculate();
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isPercentage
                                ? const Color(0xFF75985E)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "Percentage",
                            style: TextStyle(
                              color: isPercentage ? Colors.white : Colors.black,
                              fontSize: isTablet ? 7.sp : 11.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            isPercentage = false;
                            _recalculate();
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: !isPercentage
                                ? const Color(0xFF75985E)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "Amount",
                            style: TextStyle(
                              color: !isPercentage
                                  ? Colors.white
                                  : Colors.black,
                              fontSize: isTablet ? 7.sp : 11.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          buildLabelField(
            hint: "0",
            controller: discountController,
            keyboardType: TextInputType.number,
            onChanged: (_) => _recalculate(),
            isRequired: false,
          ),
          SizedBox(height: 14.h),
          Consumer<GetAllTaxProvider>(
            builder: (context, taxProvider, _) {
              final taxes = taxProvider.activeTaxes;

              if (taxProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (taxProvider.errorMessage != null) {
                return Text(
                  taxProvider.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                );
              }

              if (taxes.isEmpty) {
                return const Text(
                  "No tax rates available",
                  style: TextStyle(color: Colors.grey),
                );
              }

              final int? currentTaxId = widget.currentData["taxId"];
              Tax? selectedTax;

              if (currentTaxId != null) {
                try {
                  selectedTax = taxes.firstWhere(
                    (t) => t.taxId == currentTaxId,
                  );
                } catch (_) {
                  selectedTax = null;
                }
              } else {}

              return buildCommonDropdown<Tax>(
                label: "Tax Rate",
                hint: "Select Tax Rate",
                value: selectedTax,
                items: taxes,
                context: context,
                getItemLabel: (tax) =>
                    "${tax.taxName} @ ${tax.percentage.toStringAsFixed(0)}%",
                onChanged: (selectedTax) {
                  if (selectedTax != null) {
                    gstRate = selectedTax.percentage;

                    widget.onDataChanged({
                      "taxId": selectedTax.taxId,
                      "taxPercentage": selectedTax.percentage,
                      "taxName": selectedTax.taxName,
                    });
                    _recalculate();
                  } else {
                    gstRate = 0;
                    widget.onDataChanged({
                      "taxId": null,
                      "taxPercentage": 0.0,
                      "taxName": '',
                    });
                  }
                  _recalculate();
                },
              );
            },
          ),

          SizedBox(height: 16.h),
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
                  "₹ ${subtotal.toStringAsFixed(2)}",
                ),
                summaryRow(
                  "Discount",
                  "₹ ${discountAmount.toStringAsFixed(2)}",
                  rate: isPercentage ? discountController.text : null,
                ),
                if (gstRate > 0)
                  summaryRow(
                    "Tax Rate",
                    "₹ ${taxAmount.toStringAsFixed(2)}",
                    rate: gstRate.toStringAsFixed(2),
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
                  "₹ ${total.toStringAsFixed(2)}",
                  bold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryRow(
    String title,
    String value, {
    String? rate,
    bool bold = false,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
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
