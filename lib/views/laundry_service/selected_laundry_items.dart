import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';

class SelectedLaundryItemsWidget extends StatelessWidget {
  final List<Map<String, dynamic>> selectedItems;
  final Function(int) onIncrease;
  final Function(int) onDecrease;
  final Function() onAddMore;
  final double total;

   SelectedLaundryItemsWidget({
    super.key,
    required this.selectedItems,
    required this.onIncrease,
    required this.onDecrease,
    required this.onAddMore,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffE3E3E3)),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        children: [
          Column(
            children: List.generate(selectedItems.length, (index) {
              final item = selectedItems[index];

              final double price =
                  (item["price"] as num?)?.toDouble() ?? 0.0;

              final int quantity =
              (item["quantity"] ?? 1).toInt();
              final double total = price * quantity;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 8.h,
                      horizontal: 10.w,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item["productName"] ?? "",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              "₹ ${total.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: isTablet ? 8.sp : 13.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "₹ ${price.toStringAsFixed(2)} × $quantity",
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 11.sp,
                                color: const Color(0xff7B7B7B),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xff2F9A48),
                                ),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => onDecrease(index),
                                    child: Icon(
                                      Icons.remove,
                                      size: isTablet ? 12.sp : 16.sp,
                                      color: const Color(0xff2F9A48),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                                    child: Text(
                                      quantity.toString().padLeft(2, '0'),
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => onIncrease(index),
                                    child: Icon(
                                      Icons.add,
                                      size: isTablet ? 12.sp : 16.sp,
                                      color: const Color(0xff2F9A48),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    )

                  ),
                  if (index != selectedItems.length - 1)
                    const Divider(
                      color: Color(0xffE1E5E1),
                      height: 1,
                    ),
                ],
              );
            }),
          ),

          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: onAddMore,
              child: Container(
                margin: EdgeInsets.all(10.w),
                padding: EdgeInsets.symmetric(
                  vertical: 8.h,
                  horizontal: 12.w,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffF0F6F0),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
            margin: EdgeInsets.only(top: 6.h),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xffF9F9F9),
              border: Border(
                top: BorderSide(color: const Color(0xffE3E3E3)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "₹ ${total.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),


        ],
      ),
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

}
