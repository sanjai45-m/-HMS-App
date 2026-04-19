import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';

class SelectedItemsWidget extends StatefulWidget {
  final List<Map<String, dynamic>> selectedItems;
  final Function(int) onIncrease;
  final Function(int) onDecrease;
  final Function() onAddMore;
  final double subtotal;
  final TextEditingController discountController;
  final TextEditingController payableController;
  final double total;
  final double balance;

  const SelectedItemsWidget({
    super.key,
    required this.selectedItems,
    required this.onIncrease,
    required this.onDecrease,
    required this.onAddMore,
    required this.subtotal,
    required this.discountController,
    required this.payableController,
    required this.total,
    required this.balance,
  });

  @override
  State<SelectedItemsWidget> createState() => _SelectedItemsWidgetState();
}

class _SelectedItemsWidgetState extends State<SelectedItemsWidget> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xffE3E3E3)),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Column(
            children: [
              Column(
                children: List.generate(widget.selectedItems.length, (index) {
                  final item = widget.selectedItems[index];

                  final double gst =
                  (item["taxPercentage"] ?? item["gst"] ?? 0.0).toDouble();
                  final double rate = (item["rate"] ?? 0.0).toDouble();
                  final int qty = (item["count"] ?? 1).toInt();
                  final double discount = (item["discount"] ?? 0.0).toDouble();
                  final bool isDiscountPercentage =
                      item["isDiscountPercentage"] ?? true;

                  final double base = rate * qty;
                  final double discountAmt = isDiscountPercentage
                      ? base * (discount / 100)
                      : discount;
                  final double subtotal = base - discountAmt;
                  final double taxAmount = subtotal * (gst / 100);
                  final double totalAfterTax = subtotal + taxAmount;

                  return StatefulBuilder(
                    builder: (context, setInnerState) {
                      return Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 6.h,
                              horizontal: 10.w,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 🔹 Top row: Image + details
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 🖼 Image
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6.r),
                                      child:
                                      (item["image"] != null &&
                                          item["image"]
                                              .toString()
                                              .isNotEmpty)
                                          ? Image.network(
                                        BaseUrl.imageUrl + item["image"],
                                        width: isTablet ? 30.sp : 45.w,
                                        height: isTablet ? 30.sp : 44.w,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (
                                            context,
                                            error,
                                            stackTrace,
                                            ) => Container(
                                          width: isTablet
                                              ? 30.sp
                                              : 45.w,
                                          height: isTablet
                                              ? 30.sp
                                              : 44.w,
                                          color: Colors.grey.shade300,
                                          child: Icon(
                                            Icons.broken_image,
                                            size: isTablet
                                                ? 14.w
                                                : 28.sp,
                                          ),
                                        ),
                                      )
                                          : Container(
                                        width: isTablet ? 30.sp : 45.w,
                                        height: isTablet ? 30.sp : 44.w,
                                        color: Colors.grey.shade300,
                                        child: Icon(
                                          Icons.broken_image,
                                          size: isTablet ? 14.w : 28.sp,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),

                                    // 📦 Item name, rate, qty, etc.
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          // Item name and price
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item["name"],
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 13.sp,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "₹ ${totalAfterTax.toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 13.sp,
                                                ),
                                              ),
                                            ],
                                          ),

                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 2.h,
                                                  ),
                                                  child: GestureDetector(
                                                    behavior:
                                                    HitTestBehavior.opaque,
                                                    onTap: () {
                                                      if ((gst > 0) ||
                                                          (discount > 0)) {
                                                        setInnerState(() {
                                                          item["isExpanded"] =
                                                          !(item["isExpanded"] ??
                                                              false);
                                                        });
                                                      }
                                                    },
                                                    child: Row(
                                                      children: [
                                                        Text(
                                                          "${item["rate"]} × ${item["count"]} ${item["measurement"]}",
                                                          style: TextStyle(
                                                            fontSize: isTablet
                                                                ? 7.sp
                                                                : 11.sp,
                                                            color: const Color(
                                                              0xff7B7B7B,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(width: 4.w),

                                                        if ((gst > 0) ||
                                                            (discount > 0))
                                                          Icon(
                                                            (item["isExpanded"] ??
                                                                false)
                                                                ? Icons
                                                                .keyboard_arrow_up
                                                                : Icons
                                                                .keyboard_arrow_down,
                                                            size: isTablet
                                                                ? 14.sp
                                                                : 18.sp,
                                                            color: const Color(
                                                              0xff2F9A48,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: isTablet
                                                      ? 4.w
                                                      : 6.w,
                                                  vertical: isTablet
                                                      ? 2.h
                                                      : 3.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xff2F9A48,
                                                    ),
                                                  ),
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                    6.r,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                  MainAxisSize.min,
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () => widget
                                                          .onDecrease(index),
                                                      child: Icon(
                                                        Icons.remove,
                                                        size: isTablet
                                                            ? 12.sp
                                                            : 15.sp,
                                                        color: const Color(
                                                          0xff2F9A48,
                                                        ),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                      EdgeInsets.symmetric(
                                                        horizontal: 6.w,
                                                      ),
                                                      child: Text(
                                                        item["count"]
                                                            .toString()
                                                            .padLeft(2, '0'),
                                                        style: TextStyle(
                                                          fontSize: isTablet
                                                              ? 8.sp
                                                              : 13.sp,
                                                          fontWeight:
                                                          FontWeight.w600,
                                                          color: const Color(
                                                            0xff64748B,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                      onTap: () => widget
                                                          .onIncrease(index),
                                                      child: Icon(
                                                        Icons.add,
                                                        size: isTablet
                                                            ? 12.sp
                                                            : 15.sp,
                                                        color: const Color(
                                                          0xff2F9A48,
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
                                    ),
                                  ],
                                ),
                                if (item["isExpanded"] == true)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: 55.w,
                                      top: 4.h,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        if ((item["discount"] ?? 0) > 0)
                                          Row(
                                            children: [
                                              Image.asset(
                                                'assets/images/purdiscount.png',
                                                width: isTablet ? 13.w : 17.w,
                                                height: isTablet ? 13.h : 17.h,
                                              ),
                                              SizedBox(width: 2.w),
                                              Text(
                                                item["isDiscountPercentage"] ==
                                                    true
                                                    ? "(${(item["discount"] ?? 0).toStringAsFixed(0)}%) ₹${discountAmt.toStringAsFixed(2)}"
                                                    : "₹${discountAmt.toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 12.sp,
                                                  color: const Color(
                                                    0xff64748B,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (gst > 0)
                                          Padding(
                                            padding: EdgeInsets.only(top: 2.h),
                                            child: Row(
                                              children: [
                                                Text(
                                                  "Tax (${gst.toStringAsFixed(0)}%) ₹${taxAmount.toStringAsFixed(2)}",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 7.sp
                                                        : 12.sp,
                                                    color: const Color(
                                                      0xff64748B,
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
                          const Divider(
                            color: Color(0xffE1E5E1),
                            thickness: 1,
                            height: 1,
                          ),
                        ],
                      );
                    },
                  );
                }),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: widget.onAddMore,
                  child: Container(
                    margin: EdgeInsets.only(top: 8.h, left: 10.w),
                    width: isTablet ? 80.w : 140.w,
                    padding: EdgeInsets.symmetric(
                      vertical: isTablet ? 5.h : 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xffF0F6F0),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(width: 10.w),
                        Icon(
                          Icons.add,
                          color: const Color(0xff2F9A48),
                          size: isTablet ? 12.sp : 18.sp,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          "Add Items",
                          style: TextStyle(
                            color: const Color(0xff2F9A48),
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Container(
                width: double.infinity,
                margin: EdgeInsets.only(top: 10.h),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: const Color(0xffF9F9F9),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(10.r),
                    bottomRight: Radius.circular(10.r),
                  ),
                  border: Border(
                    top: BorderSide(color: const Color(0xffE3E3E3)),
                  ),
                ),
                child: Column(
                  children: [
                    _buildRow(
                      "Subtotal(incl. Tax)",
                      "₹ ${widget.subtotal.toStringAsFixed(2)}",
                    ),

                    SizedBox(height: 8.h),
                    _buildDiscountField(),
                    SizedBox(height: 12.h),
                    const DashedDivider(
                      color: Color(0xffE1E5E1),
                      dashSpace: 8,
                      dashWidth: 8,
                    ),
                    SizedBox(height: 12.h),
                    _buildRow(
                      "Total",
                      "₹ ${(widget.total).toStringAsFixed(2)}",
                      isBold: true,
                      valueColor: const Color(0xff000000),
                    ),
                    SizedBox(height: 8.h),
                    _buildPayableField(),
                    SizedBox(height: 8.h),
                    _buildRow(
                      "Balance Amount",
                      "₹ ${(widget.balance).toStringAsFixed(2)}",
                      isBold: true,
                      valueColor: const Color(0xff000000),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(
      String title,
      String value, {
        bool isBold = false,
        Color? valueColor,
      }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 13.sp,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 13.sp,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildDiscountField() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Discount", style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp)),
        SizedBox(
          width: 80.w,
          height: 26.h,
          child: TextField(
            controller: widget.discountController,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              hintText: "eg: 18%",
              hintStyle: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: Colors.grey,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 8.w,
                vertical: 2.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: const BorderSide(
                  color: Color(0xffE2E8F0),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: const BorderSide(
                  color: Color(0xff2F9A48),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPayableField() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Payable Amount",
          style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
        ),
        SizedBox(
          width: 80.w,
          height: 26.h,
          child: TextField(
            controller: widget.payableController,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              hintText: "₹ 0.00",
              hintStyle: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.grey,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 8.w,
                vertical: 4.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: const BorderSide(
                  color: Color(0xffE2E8F0),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: const BorderSide(
                  color: Color(0xff2F9A48),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
