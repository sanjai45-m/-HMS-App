import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/purchase_management/purchase_history_screen.dart';
import 'package:hms_backoffice/views/purchase_management/record_payment_page.dart';
import 'package:hms_backoffice/views/purchase_management/update_purchase_page.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/purchase/purchase_adapter.dart';
import '../../models/purchase/purchase_list_response.dart';
import '../../providers/purchase/purchase_byid_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class PurchaseDetailsLoaderScreen extends StatefulWidget {
  final int purchaseId;

  const PurchaseDetailsLoaderScreen({
    super.key,
    required this.purchaseId,
  });

  @override
  State<PurchaseDetailsLoaderScreen> createState() =>
      _PurchaseDetailsLoaderScreenState();
}

class _PurchaseDetailsLoaderScreenState
    extends State<PurchaseDetailsLoaderScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPurchase();
    });
  }

  Future<void> _loadPurchase() async {
    final provider = context.read<PurchaseByIdProvider>();

    final success = await provider.fetchPurchaseById(widget.purchaseId);

    if (!mounted) return;

    if (success && provider.purchase != null) {
      final purchaseForDetails =
      mapPurchaseByIdToDetails(provider.purchase!);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PurchaseDetailsPage(
            purchaseItem: purchaseForDetails,
            canEditAndDelete: true,
          ),
        ),
      );
    } else {
      ToastService.showError(
        context,
        provider.errorMessage ?? "Purchase not found",
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF4F5F4),
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            Color(0xFF75985E),
          ),
        ),
      ),
    );
  }
}


class PurchaseDetailsPage extends StatefulWidget {
  final PurchaseItem purchaseItem;
  final bool canEditAndDelete;

  const PurchaseDetailsPage({super.key, required this.purchaseItem,required this.canEditAndDelete,});

  @override
  State<PurchaseDetailsPage> createState() => _PurchaseDetailsPageState();
}

class _PurchaseDetailsPageState extends State<PurchaseDetailsPage> {
  late PurchaseItem purchase;
  Map<int, bool> detailMap = {};

  @override
  void initState() {
    super.initState();
    purchase = widget.purchaseItem;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        Color _getPaymentStatusColor(String status) {
          final normalized = status.toLowerCase();
          if (normalized.contains('partially')) {
            return const Color(0xFFE05C1A);
          } else if (normalized == 'paid') {
            return const Color(0xFF1FA155);
          } else {
            return const Color(0xFFD96E6E);
          }
        }

        return Scaffold(
          backgroundColor: const Color(0xffF9F9F9),
          bottomNavigationBar:
           widget.canEditAndDelete &&  widget.purchaseItem.paymentStatus!.toLowerCase().replaceAll(' ', '',) != "paid"
              ? Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  color: Colors.white,
                  child: SafeArea(
                    child: SizedBox(
                      width: double.infinity,
                      height: isTablet ? 33.h : 37.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF75985E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              isTablet ? 5.r : 8.r,
                            ),
                          ),
                        ),
                        onPressed: () {
                          pushFast(
                            context,
                            RecordPaymentPage(
                              purchaseItem: widget.purchaseItem,
                            ),
                            ms: 100,
                          );
                        },
                        child: Text(
                          "Record Payment",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          appBar: GradientAppBar(
            title: "Purchase Details",
            onBack: () => Navigator.pop(context),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.w),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Bill Created for ₹ ${purchase.totalCost.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          if (widget.canEditAndDelete && widget.purchaseItem.paymentStatus!.toLowerCase().replaceAll(' ', '') != "paid")
                            InkWell(
                              onTap: () {
                                pushFast(
                                  context, UpdatePurchasePage(purchaseItem: widget.purchaseItem,),
                                  ms: 100,
                                  useRootNavigator: true,
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 7.w : 8.w,
                                  vertical: isTablet ? 4.h : 3.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xffECF0FF),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      "assets/images/puredit.png",
                                      height: isTablet ? 12.h : 17.h,
                                      width: isTablet ? 12.w : 17.w,
                                      fit: BoxFit.contain,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      "Edit",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xff475CB2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          SizedBox(width: 7.w),
                          InkWell(
                            onTap: () {},
                            child: Container(
                              height: 24.h,
                              width: 28.w,
                              decoration: BoxDecoration(
                                color: const Color(0xffF6F6F6),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.more_vert_rounded,
                                  size: isTablet ? 14.w : 18.w,
                                  color: Colors.black,
                                  weight: 12.w,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        formatDateTime(purchase.purchaseDate),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      InkWell(
                        onTap: () {
                          pushFast(
                            context,
                            PurchaseHistory(purchaseItem: widget.purchaseItem),
                            ms: 100,
                          );
                        },
                        child: Text(
                          "View History",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xFF1D7AFF),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.w),
                  color: Colors.white,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 11.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: _getPaymentStatusColor(
                            purchase.paymentStatus!,
                          ),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          purchase.paymentStatus!,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInvoiceInfoRow(
                            "Invoice #",
                            purchase.purchaseNumber,
                            isTablet: isTablet
                          ),
                          _buildInvoiceInfoRow(
                            "Date",
                            formatShortMonthDate(purchase.purchaseDate),
                            linkColor: true,
                              isTablet: isTablet
                          ),
                          _buildInvoiceInfoRow(
                            "Due Date",
                            formatShortMonthDate(purchase.dueDate ?? ""),
                            linkColor: true,
                              isTablet: isTablet
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  "Items List",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.w),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int i = 0; i < purchase.details.length; i++) ...[
                        StatefulBuilder(
                          builder: (context, setInnerState) {
                            final detail = purchase.details[i];

                            // handle expand state per item
                            detailMap ??= {};
                            bool isExpanded = detailMap[i] ?? false;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    if (detail.taxPercentage > 0 ||
                                        detail.discount > 0) {
                                      setInnerState(() {
                                        detailMap[i] = !(detailMap[i] ?? false);
                                      });
                                    }
                                  },
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Text(
                                              "${detail.quantity.toStringAsFixed(0)} × ${detail.itemName}",
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.black,
                                              ),
                                            ),
                                            SizedBox(width: 4.w),
                                            if (detail.taxPercentage > 0 ||
                                                detail.discount > 0)
                                              Icon(
                                                (detailMap[i] ?? false)
                                                    ? Icons.keyboard_arrow_up
                                                    : Icons.keyboard_arrow_down,
                                                size: 18.sp,
                                                color: const Color(0xff2F9A48),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        "₹ ${detail.totalCost.toStringAsFixed(2)}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: isTablet ? 8.sp : 12.5.sp,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Expanded Section
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeInOut,
                                  child: (detailMap[i] ?? false)
                                      ? Padding(
                                          padding: EdgeInsets.only(
                                            left: 20.w,
                                            top: 4.h,
                                            bottom: 4.h,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (detail.taxPercentage > 0)
                                                Text(
                                                  "Tax (${detail.taxPercentage.toStringAsFixed(0)}%) ₹${detail.taxAmount.toStringAsFixed(2)}",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.sp,
                                                    color: const Color(
                                                      0xFF64748B,
                                                    ),
                                                  ),
                                                ),
                                              if (detail.discount > 0)
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 2.h,
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Image.asset(
                                                        "assets/images/purdiscount.png",
                                                        height: 16.h,
                                                        width: 16.w,
                                                        fit: BoxFit.contain,
                                                      ),
                                                      SizedBox(width: 2.w),
                                                      Text(
                                                        detail.isDiscountPercentage
                                                            ? "(${detail.discount.toStringAsFixed(0)}%) ₹${((detail.unitCost * detail.quantity) * (detail.discount / 100)).toStringAsFixed(2)}"
                                                            : "₹${detail.discount.toStringAsFixed(2)}",
                                                        style: TextStyle(
                                                          fontSize: isTablet
                                                              ? 8.sp
                                                              : 12.sp,
                                                          color: const Color(
                                                            0xFF64748B,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                SizedBox(height: 16.h),
                              ],
                            );
                          },
                        ),
                      ],
                      const DashedDivider(
                        color: Color(0xffE1E5E1),
                        dashSpace: 8,
                        dashWidth: 8,
                      ),
                      SizedBox(height: 10.h),
                      _buildAmountRow(
                        "Subtotal",
                        "₹ ${purchase.subTotal.toStringAsFixed(2)}",
                        isTablet: isTablet,
                      ),
                      SizedBox(height: 4.h),

                      Row(
                        children: [
                          Image.asset(
                            "assets/images/purdiscount.png",
                            height: 18.h,
                            width: 18.w,
                            fit: BoxFit.contain,
                            color: Color(0xffE05C1A),
                          ),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              purchase.discountPercentage != null
                                  ? "Discount (${purchase.discountPercentage!.toStringAsFixed(0)}%)"
                                  : "Discount",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.5.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),

                          Text(
                            "- ₹ ${(purchase.subTotal * (purchase.discountPercentage ?? 0) / 100).toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),

                      // Padding(
                      //   padding: EdgeInsets.only(left: 25.w, top: 2.h),
                      //   child: Text(
                      //     "200.00 × 1 (12%)",
                      //     style: TextStyle(
                      //       fontSize: 12.sp,
                      //       color: const Color(0xFF6B6E7B),
                      //     ),
                      //   ),
                      // ),
                      SizedBox(height: 10.h),
                      const DashedDivider(
                        color: Color(0xffE1E5E1),
                        dashSpace: 8,
                        dashWidth: 8,
                      ),
                      SizedBox(height: 10.h),
                      _buildAmountRow(
                        "Total",
                        "₹ ${purchase.totalCost.toStringAsFixed(2)}",
                        isTablet: isTablet,
                      ),
                      _buildAmountRow(
                        "Paid Amount",
                        "₹ ${purchase.paidAmount.toStringAsFixed(2)}",
                        isTablet: isTablet,
                      ),
                      _buildAmountRow(
                        "Balance Amount",
                        "₹ ${(purchase.totalCost - purchase.paidAmount).toStringAsFixed(2)}",
                        isTablet: isTablet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInvoiceInfoRow(
    String title,
    String value, {
    bool isTablet = false,
    bool linkColor = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 1.h : 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 70.w,
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 9.sp : 12.sp,
                color: const Color(0xFF080808),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(
            width: 90.w,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isTablet ? 9.sp : 12.sp,
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(
    String name,
    String price,
    String subtitle,
    String tax, {
    required bool isTablet,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.w500, // changed
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.black,
              ),
            ),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.w600, // changed
                fontSize: isTablet ? 8.sp : 13.sp,
                color: Colors.black,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              subtitle,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            Text(
              tax,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF6B6E7B),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmountRow(String title, String value, {required bool isTablet}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.5.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
