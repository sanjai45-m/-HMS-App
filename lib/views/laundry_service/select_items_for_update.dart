import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../providers/laundry_service/laundry_service_product/list_laundry_service_product_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class SelectedLaundryItemsForUpdateWidget extends StatefulWidget {
  final List<Map<String, dynamic>> selectedItems;
  final Function(int) onIncrease;
  final Function(int) onDecrease;
  final Function(int, int) onQuantityChanged;
  final Function() onAddMore;
  final double total;

  SelectedLaundryItemsForUpdateWidget({
    super.key,
    required this.selectedItems,
    required this.onIncrease,
    required this.onDecrease,
    required this.onQuantityChanged,
    required this.onAddMore,
    required this.total,
  });

  @override
  State<SelectedLaundryItemsForUpdateWidget> createState() => _SelectedLaundryItemsForUpdateWidgetState();
}

class _SelectedLaundryItemsForUpdateWidgetState extends State<SelectedLaundryItemsForUpdateWidget> {

  final Map<int, TextEditingController> _controllers = {};
  final Map<int, FocusNode> _focusNodes = {};

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focusNodes.values) {
      f.dispose();
    }
    super.dispose();
  }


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
            children: List.generate(widget.selectedItems.length, (index) {
              final item = widget.selectedItems[index];

              final double price =
                  (item["price"] as num?)?.toDouble() ?? 0.0;

              final int quantity =
              (item["quantity"] ?? 1).toInt();
              final double total = price * quantity;

              final controller = _controllers.putIfAbsent(
                index,
                    () => TextEditingController(
                  text: quantity.toString(),
                ),
              );

              final focusNode = _focusNodes.putIfAbsent(
                index,
                    () {
                  final node = FocusNode();
                  node.addListener(() {
                    if (!node.hasFocus) {
                      int value = int.tryParse(controller.text) ?? 1;
                      if (value < 1) value = 1;

                      controller.text = value.toString();
                      widget.onQuantityChanged(index, value);
                    }
                  });
                  return node;
                },
              );

              if (!focusNode.hasFocus &&
                  controller.text != quantity.toString()) {
                controller.text = quantity.toString();
              }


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
                                      onTap: () => widget.onDecrease(index),
                                      child: Icon(
                                        Icons.remove,
                                        size: isTablet ? 12.sp : 16.sp,
                                        color: const Color(0xff2F9A48),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                                      child: SizedBox(
                                        width: isTablet ? 30.w : 36.w,
                                        child: SizedBox(
                                          width: isTablet ? 30.w : 36.w,
                                          child: TextFormField(
                                            controller: controller,
                                            focusNode: focusNode,
                                            textAlign: TextAlign.center,
                                            keyboardType: const TextInputType.numberWithOptions(
                                              decimal: false,
                                            ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.digitsOnly,
                                            ],
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                            onChanged: (value) {
                                              final qty = int.tryParse(value);
                                              if (qty == null || qty < 1) return;
                                              widget.onQuantityChanged(index, qty);
                                            },
                                          ),
                                        ),

                                      ),
                                    ),

                                    GestureDetector(
                                      onTap: () => widget.onIncrease(index),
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
                  if (index != widget.selectedItems.length - 1)
                    const Divider(
                      color: Color(0xffE1E5E1),
                      height: 1,
                    ),
                ],
              );
            }),
          ),

          // Align(
          //   alignment: Alignment.centerLeft,
          //   child: GestureDetector(
          //     onTap: onAddMore,
          //     child: Container(
          //       margin: EdgeInsets.all(10.w),
          //       padding: EdgeInsets.symmetric(
          //         vertical: 8.h,
          //         horizontal: 12.w,
          //       ),
          //       decoration: BoxDecoration(
          //         color: const Color(0xffF0F6F0),
          //         borderRadius: BorderRadius.circular(8.r),
          //       ),
          //       child: Row(
          //         mainAxisSize: MainAxisSize.min,
          //         children: [
          //           Icon(
          //             Icons.add,
          //             color: const Color(0xff2F9A48),
          //             size: isTablet ? 12.sp : 18.sp,
          //           ),
          //           SizedBox(width: 6.w),
          //           Text(
          //             "Add Items",
          //             style: TextStyle(
          //               color: const Color(0xff2F9A48),
          //               fontSize: isTablet ? 8.sp : 13.sp,
          //               fontWeight: FontWeight.w600,
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),
          // Container(
          //   width: double.infinity,
          //   margin: EdgeInsets.only(top: 6.h),
          //   padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          //   decoration: BoxDecoration(
          //     color: const Color(0xffF9F9F9),
          //     border: Border(
          //       top: BorderSide(color: const Color(0xffE3E3E3)),
          //     ),
          //   ),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //     children: [
          //       Text(
          //         "Total",
          //         style: TextStyle(
          //           fontSize: isTablet ? 8.sp : 13.sp,
          //           fontWeight: FontWeight.w600,
          //         ),
          //       ),
          //       Text(
          //         "₹ ${total.toStringAsFixed(2)}",
          //         style: TextStyle(
          //           fontSize: isTablet ? 8.sp : 13.sp,
          //           fontWeight: FontWeight.w700,
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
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

class SelectedLaundryItemsReadOnlyWidget extends StatelessWidget {
  final List<Map<String, dynamic>> selectedItems;
  final double total;

  const SelectedLaundryItemsReadOnlyWidget({
    super.key,
    required this.selectedItems,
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

              final double itemTotal = price * quantity;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item["productName"] ?? "",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "₹ ${price.toStringAsFixed(2)} × $quantity",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 11.sp,
                                  color: const Color(0xff6B7280),
                                ),
                              ),
                            ),
                            Text(
                              "₹ ${itemTotal.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (index != selectedItems.length - 1)
                    const Divider(
                      height: 1,
                      color: Color(0xffE1E5E1),
                    ),
                ],
              );
            }),
          ),

          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 12.h,
            ),
            decoration: const BoxDecoration(
              color: Color(0xffF9F9F9),
              border: Border(
                top: BorderSide(color: Color(0xffE3E3E3)),
              ),
            ),
            child: Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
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
                    fontSize: isTablet ? 8.sp : 14.sp,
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
}

class LaundryItemsScreenForUpdate extends StatefulWidget {
  final List<Map<String, dynamic>> existingItems;
  const LaundryItemsScreenForUpdate({super.key, this.existingItems = const []});

  @override
  State<LaundryItemsScreenForUpdate> createState() =>
      _LaundryItemsScreenForUpdateState();
}

class _LaundryItemsScreenForUpdateState extends State<LaundryItemsScreenForUpdate> {
  final Map<int, int> itemCounts = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LaundryProductPaginationProvider>();
      provider.reset();
      provider.setFilters(getAll: true);
      provider.fetchLaundryServiceProducts();

      _scrollController.addListener(() {
        final provider = context.read<LaundryProductPaginationProvider>();

        if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
            provider.hasMore &&
            !provider.isLoading) {
          provider.fetchLaundryServiceProducts(loadMore: true);
        }
      });

    });
    for (var item in widget.existingItems) {
      final id = item["laundryProductId"];
      final qty = item["quantity"] ?? 0;
      if (id != null && qty > 0) {
        itemCounts[id] = qty;
      }
    }

  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xffF9F9F9),
          bottomNavigationBar: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            color: Colors.white,
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: isTablet ? 33.h : 37.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(isTablet ? 5.r : 8.r),
                    ),
                  ),
                  onPressed: () {
                    final selectedItems = <Map<String, dynamic>>[];

                    final provider = context.read<LaundryProductPaginationProvider>();
                    final itemMap = {for (var i in provider.laundryProducts) i.laundryProductId: i};

                    itemCounts.forEach((itemId, count) {
                      final item = itemMap[itemId];
                      if (item != null) {
                        selectedItems.add({
                          "laundryProductId": item.laundryProductId,
                          "productName": item.productName,
                          "price": item.laundryPrice,
                          "quantity": count,
                          "totalAmount": item.laundryPrice * count,
                        });
                      }
                    });

                    Navigator.pop(context, selectedItems);
                  },
                  child: Text(
                    "Continue",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          appBar: GradientAppBar(
            title: "Add Items",
            onBack: () => Navigator.pop(context),
          ),
          body: Consumer<LaundryProductPaginationProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading && provider.laundryProducts.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.errorMessage != null) {
                return Center(child: Text(provider.errorMessage!));
              }

              if (provider.laundryProducts.isEmpty) {
                return const Center(child: Text("No items found"));
              }

              return RefreshIndicator(
                onRefresh: () async {
                  provider.reset();
                  provider.setFilters(getAll: true);
                  await provider.fetchLaundryServiceProducts();
                },

                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "List of All Items",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Column(
                          children: List.generate(provider.laundryProducts.length, (index,) {
                            final item = provider.laundryProducts[index];
                            final count = itemCounts[item.laundryProductId] ?? 0;

                            return Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productName,
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            "₹ ${item.laundryPrice.toStringAsFixed(2)}",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (item.description.isNotEmpty)
                                            Text(
                                              item.description,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: isTablet ? 7.sp : 11.sp,
                                                color: const Color(0xff7B7B7B),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),

                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        count == 0
                                            ? GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              itemCounts[item.laundryProductId] = 1;
                                            });
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: isTablet
                                                  ? 5.w
                                                  : 7.w,
                                              vertical: isTablet
                                                  ? 2.h
                                                  : 4.h,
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
                                            child: Text(
                                              "+ ADD",
                                              style: TextStyle(
                                                color: const Color(
                                                  0xff2F9A48,
                                                ),
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                                fontWeight:
                                                FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        )
                                            : Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet
                                                ? 2.w
                                                : 6.w,
                                            vertical: isTablet
                                                ? 1.h
                                                : 4.h,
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
                                                onTap: () {
                                                  setState(() {
                                                    if (itemCounts[item.laundryProductId]! > 1) {
                                                      itemCounts[item.laundryProductId] =
                                                          itemCounts[item.laundryProductId]! -
                                                              1;
                                                    } else {
                                                      itemCounts.remove(
                                                        item.laundryProductId,
                                                      );
                                                    }
                                                  });
                                                },
                                                child: Icon(
                                                  Icons.remove,
                                                  size: isTablet
                                                      ? 12.sp
                                                      : 18.sp,
                                                  color: const Color(
                                                    0xff2F9A48,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                EdgeInsets.symmetric(
                                                  horizontal: isTablet ? 4.w : 8.w,
                                                ),
                                                child: Text(
                                                  "${itemCounts[item.laundryProductId] ?? 0}",
                                                  style: TextStyle(
                                                    color: const Color(
                                                      0xff64748B,
                                                    ),
                                                    fontSize: isTablet
                                                        ? 7.sp
                                                        : 13.sp,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    itemCounts[item
                                                        .laundryProductId] =
                                                        itemCounts[item
                                                            .laundryProductId]! +
                                                            1;
                                                  });
                                                },

                                                child: Icon(
                                                  Icons.add,
                                                  size: isTablet
                                                      ? 12.sp
                                                      : 18.sp,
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
                                if (index != provider.laundryProducts.length - 1) ...[
                                  SizedBox(height: 10.h),
                                  const DashedDivider(
                                    color: Color(0xffE1E5E1),
                                    dashSpace: 8,
                                    dashWidth: 8,
                                  ),
                                  SizedBox(height: 10.h),
                                ],
                              ],
                            );
                          }),
                        ),
                      ),
                      if (provider.isLoading)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}



