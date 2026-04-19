import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../providers/laundry_service/laundry_service_product/list_laundry_service_product_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class LaundryItemsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> existingItems;
  const LaundryItemsScreen({super.key, this.existingItems = const []});

  @override
  State<LaundryItemsScreen> createState() =>
      _LaundryItemsScreenState();
}

class _LaundryItemsScreenState extends State<LaundryItemsScreen> {
  final Map<int, int> itemCounts = {};
  final ScrollController _scrollController = ScrollController();
  final Map<int, TextEditingController> _controllers = {};
  final Map<int, FocusNode> _focusNodes = {};


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LaundryProductPaginationProvider>();
      provider.reset();
      provider.setFilters(getAll: true,  status: true,);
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
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Consumer<LaundryProductPaginationProvider>(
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
                    provider.setFilters(getAll: true,  status: true,);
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
                              final controller = _controllers.putIfAbsent(
                                item.laundryProductId,
                                    () => TextEditingController(text: count.toString()),
                              );

                              final node = _focusNodes.putIfAbsent(
                                item.laundryProductId,
                                    () {
                                  final n = FocusNode();
                                  n.addListener(() {
                                    if (!n.hasFocus) {
                                      final qty = int.tryParse(controller.text) ?? 0;
                                      setState(() {
                                        if (qty <= 0) {
                                          itemCounts.remove(item.laundryProductId);
                                        } else {
                                          itemCounts[item.laundryProductId] = qty;
                                        }
                                      });
                                    }
                                  });
                                  return n;
                                },
                              );

                              if (!node.hasFocus && controller.text != count.toString()) {
                                controller.text = count.toString();
                              }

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
                                              horizontal: isTablet ? 2.w : 5.w,
                                              vertical: isTablet ? 1.h : 3.5.h,
                                            ),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: const Color(
                                                  0xff2F9A48,
                                                ),
                                              ),
                                              borderRadius: BorderRadius.circular(6.r,),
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
                                                    size: isTablet ? 12.sp : 18.sp,
                                                    color: const Color(
                                                      0xff2F9A48,
                                                    ),
                                                  ),
                                                ),
                                                Padding(padding: EdgeInsets.symmetric(horizontal: isTablet ? 4.w : 8.w,),
                                                    child: SizedBox(
                                                      width: isTablet ? 30.w : 40.w,
                                                      child: TextFormField(
                                                        controller: controller,
                                                        focusNode: node,
                                                        textAlign: TextAlign.center,
                                                        keyboardType: TextInputType.number,
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter.digitsOnly,
                                                        ],
                                                        decoration: const InputDecoration(
                                                          isDense: true,
                                                          border: InputBorder.none,
                                                          contentPadding: EdgeInsets.zero,
                                                        ),
                                                        onChanged: (value) {},
                                                      )
                                                    )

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
                                                    size: isTablet ? 12.sp : 18.sp,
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
          )
        );
      },
    );
  }
}