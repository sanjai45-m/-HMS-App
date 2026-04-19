import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/purchase_management/price_and_discount_tab.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/item/item_response_model.dart';
import '../../providers/item/item_list_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import 'other_details_tab.dart';

class ItemsListInPurchasePage extends StatefulWidget {
  final List<Map<String, dynamic>> existingItems;
  const ItemsListInPurchasePage({super.key, this.existingItems = const []});

  @override
  State<ItemsListInPurchasePage> createState() =>
      _ItemsListInPurchasePageState();
}

class _ItemsListInPurchasePageState extends State<ItemsListInPurchasePage> {
  final Map<int, int> itemCounts = {};
  final ScrollController _scrollController = ScrollController();
  final Map<int, Map<String, dynamic>> _editedItemDetails = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final itemProvider = Provider.of<ItemListProvider>(
        context,
        listen: false,
      );
      itemProvider.fetchItems(context: context);

      _scrollController.addListener(() {
        if (_scrollController.position.pixels >=
                _scrollController.position.maxScrollExtent - 200 &&
            !itemProvider.isLoadingMore &&
            itemProvider.hasMore) {
          itemProvider.loadMoreItems();
        }
      });
    });
    for (var item in widget.existingItems) {
      itemCounts[item["id"]] = item["count"];
      _editedItemDetails[item["id"]] = {
        "rate": item["rate"],
        "gst": item["gst"],
        "discount": item["discount"],
        "isDiscountPercentage": item["isDiscountPercentage"],
        "description": item["description"],
        "taxId": item["taxId"],
        "taxPercentage": item["taxPercentage"],
        "taxName": item["taxName"] ?? '',
      };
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

                    final provider = context.read<ItemListProvider>();
                    final itemMap = {for (var i in provider.items) i.itemId: i};

                    itemCounts.forEach((itemId, count) {
                      final item = itemMap[itemId];
                      if (item != null) {
                        final edited = _editedItemDetails[itemId] ?? {};
                        final double rate =
                            (edited["rate"] ?? item.purchaseRate)?.toDouble() ??
                            0.0;
                        final double gst =
                            (edited["gst"] ?? item.gstpercentage)?.toDouble() ??
                            0.0;
                        final double discount =
                            (edited["discount"] ?? 0.0)?.toDouble() ?? 0.0;
                        final bool isDiscountPercentage =
                            edited["isDiscountPercentage"] ?? true;
                        final int qty = count;

                        double base = rate * qty;
                        double discountAmount = isDiscountPercentage
                            ? base * (discount / 100)
                            : discount;
                        double subtotal = base - discountAmount;

                        final int? rawTaxId = edited["taxId"] ?? item.taxId;
                        final int? taxId = (rawTaxId == 0) ? null : rawTaxId;
                        final double taxPercentage = taxId != null && taxId != 0
                            ? (edited["taxPercentage"] ??
                                  item.gstpercentage ??
                                  0.0)
                            : 0.0;

                        final double taxAmount =
                            subtotal * (taxPercentage / 100);
                        final double totalWithTax = subtotal + taxAmount;

                        selectedItems.add({
                          "id": item.itemId,
                          "name": item.itemName,
                          "rate": rate,
                          "measurementId": item.measurementId,
                          "measurement": item.measurementName,
                          "count": qty,
                          "gst": gst,
                          "discount": discount,
                          "isDiscountPercentage": isDiscountPercentage,
                          "description":
                              edited["description"] ?? item.description,
                          "image": item.itemImage,

                          "subtotal": subtotal,
                          "taxAmount": taxAmount,
                          "totalAmount": totalWithTax,
                          "taxId": taxId,
                          "taxPercentage": taxPercentage,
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
          body: Consumer<ItemListProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading && provider.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.errorMessage != null) {
                return Center(child: Text(provider.errorMessage!));
              }

              if (provider.activeItems.isEmpty) {
                return const Center(child: Text("No items found"));
              }

              return RefreshIndicator(
                onRefresh: () async => provider.fetchItems(context: context),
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
                          children: List.generate(provider.activeItems.length, (
                            index,
                          ) {
                            final item = provider.items[index];
                            final count = itemCounts[item.itemId] ?? 0;
                            final edited = _editedItemDetails[item.itemId];
                            final displayRate =
                                edited?["rate"] ?? item.purchaseRate;
                            final displayGst =
                                edited?["gst"] ?? item.gstpercentage;
                            final displayDiscount = edited?["discount"] ?? 0.0;

                            return Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6.r),
                                      child: item.itemImage.isNotEmpty
                                          ? Image.network(
                                              BaseUrl.imageUrl + item.itemImage,
                                              width: isTablet ? 30.sp : 45.w,
                                              height: isTablet ? 30.sp : 44.w,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return Container(
                                                      width: isTablet
                                                          ? 30.sp
                                                          : 45.w,
                                                      height: isTablet
                                                          ? 30.sp
                                                          : 44.w,
                                                      color:
                                                          Colors.grey.shade300,
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        size: isTablet
                                                            ? 14.w
                                                            : 28.sp,
                                                        color: Colors
                                                            .grey
                                                            .shade600,
                                                      ),
                                                    );
                                                  },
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
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.itemName,
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Text(
                                            "₹ $displayRate/${item.measurementName}",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            "Stock: ${item.openingStock}",
                                            style: TextStyle(
                                              fontSize: isTablet ? 7.sp : 12.sp,
                                              color: const Color(0xff7B7B7B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          height: isTablet ? 16.h : 20.h,
                                          width: isTablet ? 55.w : 70.w,
                                          child: count > 0
                                              ? Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: GestureDetector(
                                                    onTap: () async {
                                                      final editedData =
                                                          _editedItemDetails[item
                                                              .itemId];
                                                      final result = await showEditItemSheet(
                                                        context,
                                                        item,
                                                        {
                                                          ...?_editedItemDetails[item
                                                              .itemId],
                                                          "count":
                                                              itemCounts[item
                                                                  .itemId] ??
                                                              1,
                                                          "taxId":
                                                              _editedItemDetails[item
                                                                  .itemId]?["taxId"] ??
                                                              item.taxId,
                                                          "taxPercentage":
                                                              _editedItemDetails[item
                                                                  .itemId]?["taxPercentage"] ??
                                                              item.gstpercentage,
                                                          "taxName":
                                                              _editedItemDetails[item
                                                                  .itemId]?["taxName"] ??
                                                              "",
                                                        },
                                                      );

                                                      if (result != null) {
                                                        if (result["deleteItem"] ==
                                                            true) {
                                                          setState(() {
                                                            _editedItemDetails
                                                                .remove(
                                                                  item.itemId,
                                                                );
                                                            itemCounts.remove(
                                                              item.itemId,
                                                            );
                                                          });
                                                        } else {
                                                          setState(() {
                                                            _editedItemDetails[item
                                                                .itemId] = {
                                                              ..._editedItemDetails[item
                                                                      .itemId] ??
                                                                  {},
                                                              ...result,
                                                            };
                                                            itemCounts[item
                                                                    .itemId] =
                                                                result["count"] ??
                                                                itemCounts[item
                                                                    .itemId] ??
                                                                1;
                                                          });
                                                        }
                                                      }
                                                    },
                                                    child: Text(
                                                      "Edit",
                                                      style: TextStyle(
                                                        color: const Color(
                                                          0xff4D90F1,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: isTablet
                                                            ? 7.sp
                                                            : 12.sp,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : const SizedBox(),
                                        ),
                                        count == 0
                                            ? GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    itemCounts[item.itemId] = 1;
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
                                                          if (itemCounts[item
                                                                  .itemId]! >
                                                              1) {
                                                            itemCounts[item
                                                                    .itemId] =
                                                                itemCounts[item
                                                                    .itemId]! -
                                                                1;
                                                          } else {
                                                            itemCounts.remove(
                                                              item.itemId,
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
                                                        "${itemCounts[item.itemId] ?? 0}",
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
                                                                  .itemId] =
                                                              itemCounts[item
                                                                  .itemId]! +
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
                                if (index != provider.items.length - 1) ...[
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
                      if (provider.isLoadingMore)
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

Future<Map<String, dynamic>?> showEditItemSheet(
  BuildContext context,
  Item item,
  Map<String, dynamic>? existingEdit,
) async {
  final itemEditStateNotifier = ValueNotifier<Map<String, dynamic>>({
    "rate": existingEdit?["rate"] ?? item.purchaseRate,
    "gst": existingEdit?["gst"] ?? item.gstpercentage,
    "discount": existingEdit?["discount"] ?? 0.0,
    "isDiscountPercentage": existingEdit?["isDiscountPercentage"] ?? true,
    "description": existingEdit?["description"] ?? item.description,
    "count": existingEdit?["count"] ?? 1,
    "taxId": existingEdit?["taxId"] ?? item.taxId ?? 0,
    "taxPercentage":
        existingEdit?["taxPercentage"] ?? item.gstpercentage ?? 0.0,
    "taxName": existingEdit?["taxName"] ?? "",
  });

  final ValueNotifier<Map<String, double>> totalsNotifier = ValueNotifier({
    "subtotal": 0.0,
    "discountAmount": 0.0,
    "gstAmount": 0.0,
    "totalAmount": 0.0,
  });

  return await showModalBottomSheet<Map<String, dynamic>?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final media = MediaQuery.of(context);
          final isTablet = ScreenUtil().screenWidth > 600;

          void recalcTotals() {
            final data = itemEditStateNotifier.value;

            // FIX: Cast as nullable num (num?) first, then default to 0.0 if null
            final rate = (data["rate"] as num?)?.toDouble() ?? 0.0;
            final gst = (data["gst"] as num?)?.toDouble() ?? 0.0;
            final discount = (data["discount"] as num?)?.toDouble() ?? 0.0;
            final qty = (data["count"] as num?)?.toDouble() ?? 0.0;

            // FIX: Handle boolean null safety as well
            final isDiscountPercentage =
                (data["isDiscountPercentage"] as bool?) ?? false;
            double base = rate * qty;
            double discountAmount = isDiscountPercentage
                ? base * (discount / 100)
                : discount;
            double subtotal = base - discountAmount;
            double gstAmount = subtotal * (gst / 100);
            double totalAmount = subtotal + gstAmount;

            totalsNotifier.value = {
              "subtotal": subtotal,
              "discountAmount": discountAmount,
              "gstAmount": gstAmount,
              "totalAmount": totalAmount,
            };
          }

          recalcTotals();

          return AnimatedPadding(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
            child: Container(
              width: double.infinity,
              height: media.size.height * 0.75,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              ),
              child: DefaultTabController(
                length: 2,
                child: Builder(
                  builder: (tabContext) {
                    final tabController = DefaultTabController.of(tabContext);

                    return Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 4.h,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.itemName,
                                style: TextStyle(
                                  fontSize: isTablet ? 9.sp : 15.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              InkWell(
                                onTap: () async {
                                  final shouldDelete = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => Center(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: 360.w,
                                        ),
                                        child: AlertDialog(
                                          backgroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                          titlePadding: EdgeInsets.fromLTRB(
                                            20.w,
                                            16.h,
                                            20.w,
                                            8.h,
                                          ),
                                          contentPadding: EdgeInsets.fromLTRB(
                                            20.w,
                                            0,
                                            20.w,
                                            8.h,
                                          ),
                                          actionsPadding: EdgeInsets.fromLTRB(
                                            16.w,
                                            0,
                                            16.w,
                                            16.h,
                                          ),
                                          title: Text(
                                            "Delete Item",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xff1E2022),
                                            ),
                                          ),
                                          content: Text(
                                            "Are you sure you want to delete this item?",
                                            style: TextStyle(
                                              fontSize: isTablet
                                                  ? 7.sp
                                                  : 12.5.sp,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xff4B4B4B),
                                            ),
                                          ),
                                          actionsAlignment:
                                              MainAxisAlignment.end,
                                          actions: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                SizedBox(
                                                  height: 34.h,
                                                  width: 70.w,
                                                  child: ElevatedButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          false,
                                                        ),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          const Color(
                                                            0xffEDEDED,
                                                          ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6.r,
                                                            ),
                                                      ),
                                                      elevation: 0,
                                                      padding: EdgeInsets.zero,
                                                    ),
                                                    child: Text(
                                                      "Cancel",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 13.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 12.w),
                                                SizedBox(
                                                  height: 32.h,
                                                  width: 70.w,
                                                  child: ElevatedButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          true,
                                                        ),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          const Color(
                                                            0xFF75985E,
                                                          ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6.r,
                                                            ),
                                                      ),
                                                      elevation: 0,
                                                      padding: EdgeInsets.zero,
                                                    ),
                                                    child: Text(
                                                      "Delete",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 13.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );

                                  if (shouldDelete == true) {
                                    Navigator.pop(context, {
                                      "deleteItem": true,
                                    });
                                  }
                                },
                                child: Container(
                                  height: 30.h,
                                  width: 30.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xffFEF3F4),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      "assets/images/delete_icon.png",
                                      height: 16.h,
                                      width: 16.h,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 🔹 Tabs
                        TabBar(
                          labelColor: const Color(0xff2670DF),
                          indicatorColor: const Color(0xff2670DF),
                          unselectedLabelColor: Colors.black,
                          tabs: const [
                            Tab(text: "Price & Discount"),
                            Tab(text: "Other Details"),
                          ],
                        ),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => FocusScope.of(context).unfocus(),
                            child: TabBarView(
                              children: [
                                SingleChildScrollView(
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  padding: EdgeInsets.all(13.w),
                                  child: PriceAndDiscountTab(
                                    currentData: itemEditStateNotifier.value,
                                    measurementName: item.measurementName,
                                    onDataChanged: (newData) {
                                      itemEditStateNotifier.value = {
                                        ...itemEditStateNotifier.value,
                                        ...newData,
                                      };
                                      recalcTotals();
                                    },
                                  ),
                                ),

                                ValueListenableBuilder<Map<String, double>>(
                                  valueListenable: totalsNotifier,
                                  builder: (context, totals, _) {
                                    return ValueListenableBuilder<
                                      Map<String, dynamic>
                                    >(
                                      valueListenable: itemEditStateNotifier,
                                      builder: (context, data, _) {
                                        return SingleChildScrollView(
                                          keyboardDismissBehavior:
                                              ScrollViewKeyboardDismissBehavior
                                                  .onDrag,
                                          padding: EdgeInsets.all(16.w),
                                          child: OtherDetailsTab(
                                            initialDescription:
                                                data["description"],
                                            subtotal: totals["subtotal"]!,
                                            discountAmount:
                                                totals["discountAmount"]!,
                                            gstAmount: totals["gstAmount"]!,
                                            totalAmount: totals["totalAmount"]!,
                                            onDescriptionChanged: (desc) {
                                              itemEditStateNotifier.value = {
                                                ...itemEditStateNotifier.value,
                                                "description": desc,
                                              };
                                            },
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          color: Colors.white,
                          child: SafeArea(
                            child: Builder(
                              builder: (innerContext) => SizedBox(
                                width: double.infinity,
                                height: isTablet ? 30.h : 37.h,

                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF75985E),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                  ),
                                  onPressed: () {
                                    if (tabController != null &&
                                        tabController.index == 0) {
                                      tabController.animateTo(1);
                                    } else {
                                      final result = {
                                        ...itemEditStateNotifier.value,
                                        "subtotal":
                                            totalsNotifier.value["subtotal"],
                                        "taxAmount":
                                            totalsNotifier.value["gstAmount"],
                                        "totalAmount":
                                            totalsNotifier.value["totalAmount"],
                                      };
                                      Navigator.pop(context, result);
                                    }
                                  },
                                  child: Text(
                                    "Save",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
