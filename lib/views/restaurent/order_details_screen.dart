import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/foodOrder/getall_orders_model.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/foodOrder/order_delivery_model.dart' as delivery_model;
import '../../providers/account/account_list_provider.dart';
import '../../providers/foodOrder/getall_order_provider.dart';
import '../../providers/foodOrder/order_delivery_provider.dart';
import '../../providers/foodOrder/update_order_status_provider.dart';
import '../../widgets/restaurant/confirm_dialog.dart';
import '../reservation_management/reservation_details_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  final OrderList order;
  final int? selectedBookingRoomMapId;

  const OrderDetailsScreen({
    super.key,
    required this.order,
    required this.selectedBookingRoomMapId,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Map<int, bool> expandedItems = {};
  int? _selectedAccountId;

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final order = widget.order;
    final totalTax = _calculateTotalTax(order.foodDetails);
    final subtotal = order.subTotal;
    final total = order.totalPrice;

    return ChangeNotifierProvider(
      create: (context) => UpdateOrderStatusProvider(),
      child: Scaffold(
        backgroundColor: Color(0xFFF6F6F6),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(isTablet ? 90.h : 120.h),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: EdgeInsets.only(
              top: isTablet ? 38.h : 48.h,
              left: 12.w,
              right: 12.w,
            ),
            child: Row(
              children: [
                Container(
                  height: isTablet ? 20.h : 30.h,
                  width: isTablet ? 20.w : 29.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.only(left: 6.w),
                    icon: Icon(
                      Icons.arrow_back_ios,
                      size: isTablet ? 10.sp : 14.sp,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Order ID: ${order.orderNo}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Image.asset(
                    'assets/images/helper.png',
                    width: isTablet ? 20.w : 33.w,
                    height: isTablet ? 20.h : 33.h,
                  ),
                ),
              ],
            ),
          ),
        ),

        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Order Details",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12.w : 16.w,
                  vertical: isTablet ? 10.h : 15.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(5.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 5,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.roomNo.isNotEmpty
                              ? "Room Number: ${order.roomNo}"
                              : "Table: ${order.tableNo}",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: isTablet ? 2.h : 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Text(
                            _getOrderSourceText(order.orderSource),
                            style: TextStyle(
                              color: Color(0xFF2263ED),
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 7.sp : 10.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/order_id.png',
                          width: isTablet ? 12.w : 15.w,
                          height: isTablet ? 12.h : 15.h,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Order ID: ${order.orderNo}",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 10.5.sp,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 5.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/order_date.png',
                          width: isTablet ? 12.w : 15.w,
                          height: isTablet ? 12.h : 15.h,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Date & Time: ${_formatDate(order.createdDate)}",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 10.5.sp,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    dottedSeparator(),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/person.png',
                              width: isTablet ? 12.w : 14.w,
                              height: isTablet ? 12.h : 14.h,
                              color: Colors.black54,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "Guest Name:",
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 12.sp,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          order.guestName.isNotEmpty ? order.guestName : "N/A",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (order.phone != 0) ...[
                      SizedBox(height: 6.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.phone,
                                size: isTablet ? 12.w : 14.w,
                                color: Colors.black54,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "Phone:",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            order.phone.toString(),
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                    SizedBox(height: 8.h),
                    if (order.specialInstructions.isNotEmpty) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Special Instructions:",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            order.specialInstructions,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              color: Colors.black54,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          SizedBox(height: 8.h),
                        ],
                      ),
                    ],
                    SizedBox(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade50,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          minimumSize: Size(0, 32.h),
                          elevation: 0,
                        ),
                        icon: Icon(
                          Icons.call,
                          color: Colors.green,
                          size: isTablet ? 14.sp : 16.sp,
                        ),
                        label: Text(
                          "Call Room",
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: isTablet ? 7.sp : 10.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () async {
                          final phone = order.phone.toString();
                          if (phone.isNotEmpty && phone != "0") {
                            final Uri launchUri = Uri(
                              scheme: 'tel',
                              path: phone,
                            );
                            await launchUrl(launchUri);
                          } else {
                            print("Invalid phone number");
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                "Bill Details",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12.w : 16.w,
                  vertical: isTablet ? 10.h : 15.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(5.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 5,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (order.foodDetails.isNotEmpty) ...[
                      ...order.foodDetails.asMap().entries.map((entry) {
                        final index = entry.key;
                        final foodItem = entry.value;
                        final isExpanded = expandedItems[index] ?? true;

                        return _buildFoodItem(
                          context,
                          foodItem,
                          isTablet: isTablet,
                          isExpanded: isExpanded,
                          onTap: () => setState(() {
                            expandedItems[index] = !isExpanded;
                          }),
                        );
                      }),
                      SizedBox(height: 10.h),
                    ] else ...[
                      Text(
                        "No items in order",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 10.sp,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],
                    _buildBillSummaryRow(
                      context,
                      "Subtotal",
                      "₹${subtotal.toStringAsFixed(2)}",
                      isTablet: isTablet,
                    ),
                    // if (totalTax > 0) ...[
                    //   _buildBillSummaryRow(
                    //     context,
                    //     "Tax",
                    //     "₹${totalTax.toStringAsFixed(2)}",
                    //     isTablet: isTablet,
                    //   ),
                    // ],
                    dottedSeparator(),
                    _buildBillSummaryRow(
                      context,
                      "Total",
                      "₹${total.toStringAsFixed(2)}",
                      isTablet: isTablet,
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Consumer<UpdateOrderStatusProvider>(
          builder: (context, updateStatusProvider, child) {
            if (order.orderStatusId == 3 || order.orderStatusId == 4) {
              return SizedBox.shrink();
            }
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: updateStatusProvider.isLoading
                          ? null
                          : () {
                              _showPermanentCancelDialog(
                                context,
                                order.orderNo,
                                order.orderId,
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Color(0xFFF4F4F4),
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 8.h : 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        side: BorderSide(color: Colors.transparent),
                      ),
                      child: updateStatusProvider.isLoading
                          ? SizedBox(
                              width: 16.w,
                              height: 16.h,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              "Cancel Order",
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                                fontSize: isTablet ? 7.sp : 11.sp,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: updateStatusProvider.isLoading
                          ? null
                          : () {
                              _handleStatusUpdate(context, order);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF75985E),
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 8.h : 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: updateStatusProvider.isLoading
                          ? SizedBox(
                              width: 16.w,
                              height: 16.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _getActionButtonText(order.orderStatusId),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: isTablet ? 7.sp : 11.sp,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFoodItem(
    BuildContext context,
    FoodDetail foodItem, {
    required bool isTablet,
    bool isExpanded = false,
    required VoidCallback onTap,
  }) {
    final hasTaxes = foodItem.taxes.isNotEmpty;
    final finalPrice = foodItem.discountedPrice > 0
        ? foodItem.discountedPrice
        : foodItem.price;
    final totalPrice = finalPrice * foodItem.quantity;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              'assets/images/verified.png',
              width: isTablet ? 10.w : 14.w,
              height: isTablet ? 10.h : 14.h,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${foodItem.quantity}x ${foodItem.foodName}",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: isTablet ? 7.sp : 11.sp,
                    ),
                  ),
                  if (foodItem.discountedPrice > 0 &&
                      foodItem.discountedPrice != foodItem.price) ...[
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Text(
                          "₹${foodItem.price.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: isTablet ? 6.sp : 11.sp,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          "₹${foodItem.discountedPrice.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: isTablet ? 6.sp : 11.sp,
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (foodItem.discountPercentage > 0) ...[
                          SizedBox(width: 4.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 1.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                            child: Text(
                              "${foodItem.discountPercentage}% OFF",
                              style: TextStyle(
                                fontSize: isTablet ? 6.sp : 10.sp,
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Text(
              "₹${totalPrice.toStringAsFixed(2)}",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: isTablet ? 7.sp : 11.sp,
              ),
            ),
          ],
        ),
        if (hasTaxes) ...[
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onTap,
              style: ButtonStyle(
                padding: WidgetStateProperty.all(EdgeInsets.zero),
                minimumSize: WidgetStateProperty.all(Size(0, 5.h)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Tax Details",
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: isTablet ? 6.sp : 9.sp,
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                    size: isTablet ? 10.w : 12.w,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) _buildTaxDetails(foodItem.taxes, isTablet: isTablet),
        ],
        SizedBox(height: 8.h),
      ],
    );
  }

  Widget _buildTaxDetails(List<Tax> taxes, {required bool isTablet}) {
    return Padding(
      padding: EdgeInsets.only(left: 23.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: taxes.map((tax) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${tax.taxName} (${tax.taxPercentage}%)',
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 10.sp,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  "₹${tax.taxAmount?.toStringAsFixed(2) ?? '0.00'}",
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 10.sp,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBillSummaryRow(
    BuildContext context,
    String label,
    String value, {
    required bool isTablet,
    bool bold = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              fontSize: isTablet ? 7.sp : 11.sp,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              fontSize: isTablet ? 7.sp : 11.sp,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final month = months[dateTime.month - 1];
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final period = dateTime.hour < 12 ? 'AM' : 'PM';
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '$month ${dateTime.day}, ${dateTime.year} | $hour:$minute $period';
    } catch (e) {
      return dateString;
    }
  }

  String _getOrderSourceText(String orderSource) {
    switch (orderSource.toLowerCase()) {
      case 'room':
        return 'Room Service';
      case 'table':
        return 'Table Service';
      case 'takeaway':
        return 'Takeaway';
      default:
        return orderSource;
    }
  }

  String _getActionButtonText(int orderStatusId) {
    switch (orderStatusId) {
      case 1:
        return 'Mark as Preparing';
      case 2:
        return 'Mark as Delivered';
      case 3:
        return 'Mark as Delivered';
      case 4:
        return 'Completed';
      case 5:
        return 'Cancelled';
      default:
        return 'Update Status';
    }
  }

  double _calculateTotalTax(List<FoodDetail> foodDetails) {
    double totalTax = 0;
    for (final food in foodDetails) {
      for (final tax in food.taxes) {
        totalTax += (tax.taxAmount ?? 0) * food.quantity;
      }
    }
    return totalTax;
  }

  void _handleStatusUpdate(BuildContext context, OrderList order) {
    final nextStatus = _getNextStatusId(order.orderStatusId);

    if (nextStatus == order.orderStatusId) {
      ToastService.show(
        context: context,
        message: "Order is already in its final status",
        imagePath: "assets/images/warning.png",
      );
      return;
    }

    switch (nextStatus) {
      case 2:
        _showMarkAsPreparingDialog(context, order.orderNo, order.orderId);
        break;
      case 4:
        _showConfirmDeliveryDialog(
          context,
          order.orderNo,
          order.orderId,
          order.roomNo,
          order.guestName,
        );
        break;
      default:
        _showGenericStatusDialog(
          context,
          order.orderNo,
          order.orderId,
          nextStatus,
        );
    }
  }

  int _getNextStatusId(int currentStatusId) {
    switch (currentStatusId) {
      case 1:
        return 2;
      case 2:
        return 4;
      case 3:
        return 4;
      default:
        return currentStatusId;
    }
  }

  void _showMarkAsPreparingDialog(
    BuildContext context,
    String orderNo,
    int orderId,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ConfirmDialog(
        title: 'Confirm Order Preparation',
        description:
            'Are you sure you want to mark Order ID: $orderNo as Preparing?',
        cancelLabel: 'Cancel',
        onCancel: () => Navigator.of(ctx).pop(),
        primaryLabel: 'Mark as Preparing',
        onPrimary: () {
          Navigator.of(ctx).pop();
          _updateOrderStatus(context, [orderId], 2);
        },
        primaryColor: const Color(0xFF75985E),
      ),
    );
  }

  void _showConfirmDeliveryDialog(
    BuildContext context,
    String orderNo,
    int orderId,
    String room,
    String guestName,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    String? selectedPaymentOption = 'postToBill';
    String? selectedPaymentMethod = 'cash';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final provider = context.watch<AccountsListProvider>();
        final allaccounts = provider.accounts;
        final activeAccounts = allaccounts
            .where((e) => e.status == true)
            .toList();
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return ChangeNotifierProvider(
              create: (context) => OrderDeliveryProvider(),
              child: Consumer<OrderDeliveryProvider>(
                builder: (context, orderDeliveryProvider, child) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: isTablet ? 50.h : 50.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16.r),
                            topRight: Radius.circular(16.r),
                          ),
                        ),
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.all(isTablet ? 15.w : 20.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Container(
                                    width: isTablet ? 30.w : 40.w,
                                    height: isTablet ? 3.h : 4.h,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(2.r),
                                    ),
                                  ),
                                ),
                                SizedBox(height: isTablet ? 16.h : 4.h),
                                Text(
                                  'Settle Payment',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: isTablet ? 3.h : 4.h),
                                Text(
                                  'Choose how the guest has settled this Order',
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    color: Colors.black54,
                                  ),
                                ),
                                SizedBox(height: isTablet ? 12.h : 16.h),
                                GestureDetector(
                                  onTap: () => setModalState(
                                    () => selectedPaymentOption = 'postToBill',
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.all(
                                      isTablet ? 12.w : 16.w,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color:
                                            selectedPaymentOption ==
                                                'postToBill'
                                            ? const Color(0xFF75985E)
                                            : Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        isTablet ? 6.r : 8.r,
                                      ),
                                      color:
                                          selectedPaymentOption == 'postToBill'
                                          ? const Color(
                                              0xFF75985E,
                                            ).withOpacity(0.1)
                                          : Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: isTablet ? 16.w : 20.w,
                                          height: isTablet ? 16.w : 20.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color:
                                                  selectedPaymentOption ==
                                                      'postToBill'
                                                  ? const Color(0xFF75985E)
                                                  : Colors.grey.shade400,
                                            ),
                                            color:
                                                selectedPaymentOption ==
                                                    'postToBill'
                                                ? const Color(0xFF75985E)
                                                : Colors.white,
                                          ),
                                          child:
                                              selectedPaymentOption ==
                                                  'postToBill'
                                              ? Center(
                                                  child: Icon(
                                                    Icons.check,
                                                    color: Colors.white,
                                                    size: isTablet
                                                        ? 10.sp
                                                        : 12.sp,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        SizedBox(width: isTablet ? 10.w : 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Post to Bill (Add to Room Folio)',
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              SizedBox(
                                                height: isTablet ? 3.h : 4.h,
                                              ),
                                              Text(
                                                'Charge will be added to the guest\'s room bill.',
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 11.sp,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: isTablet ? 10.h : 12.h),
                                GestureDetector(
                                  onTap: () => setModalState(
                                    () =>
                                        selectedPaymentOption = 'guestPaidNow',
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.all(
                                      isTablet ? 12.w : 16.w,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color:
                                            selectedPaymentOption ==
                                                'guestPaidNow'
                                            ? const Color(0xFF75985E)
                                            : Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        isTablet ? 6.r : 8.r,
                                      ),
                                      color:
                                          selectedPaymentOption ==
                                              'guestPaidNow'
                                          ? const Color(
                                              0xFF75985E,
                                            ).withOpacity(0.1)
                                          : Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: isTablet ? 16.w : 20.w,
                                          height: isTablet ? 16.w : 20.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color:
                                                  selectedPaymentOption ==
                                                      'guestPaidNow'
                                                  ? const Color(0xFF75985E)
                                                  : Colors.grey.shade400,
                                            ),
                                            color:
                                                selectedPaymentOption ==
                                                    'guestPaidNow'
                                                ? const Color(0xFF75985E)
                                                : Colors.white,
                                          ),
                                          child:
                                              selectedPaymentOption ==
                                                  'guestPaidNow'
                                              ? Center(
                                                  child: Icon(
                                                    Icons.check,
                                                    color: Colors.white,
                                                    size: isTablet
                                                        ? 10.sp
                                                        : 12.sp,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        SizedBox(width: isTablet ? 10.w : 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Guest Paid Now',
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              SizedBox(
                                                height: isTablet ? 3.h : 4.h,
                                              ),
                                              Text(
                                                'Guest has paid the amount immediately.',
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 11.sp,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: isTablet ? 18.h : 4.h),
                                if (selectedPaymentOption ==
                                    'guestPaidNow') ...[
                                  Text(
                                    'Select Payment Method',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: isTablet ? 6.h : 8.h),
                                  Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () => setModalState(
                                          () => selectedPaymentMethod = 'cash',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              selectedPaymentMethod == 'cash'
                                              ? const Color(0xFF75985E)
                                              : Colors.grey.shade200,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet ? 12.w : 16.w,
                                            vertical: isTablet ? 6.h : 8.h,
                                          ),
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20.r,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Cash',
                                          style: TextStyle(
                                            color:
                                                selectedPaymentMethod == 'cash'
                                                ? Colors.white
                                                : Colors.black87,
                                            fontSize: isTablet ? 7.sp : 11.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: isTablet ? 6.w : 8.w),
                                      ElevatedButton(
                                        onPressed: () => setModalState(
                                          () => selectedPaymentMethod = 'upi',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              selectedPaymentMethod == 'upi'
                                              ? const Color(0xFF75985E)
                                              : Colors.grey.shade200,
                                          elevation: 0,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet ? 12.w : 16.w,
                                            vertical: isTablet ? 6.h : 8.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20.r,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'UPI',
                                          style: TextStyle(
                                            color:
                                                selectedPaymentMethod == 'upi'
                                                ? Colors.white
                                                : Colors.black87,
                                            fontSize: isTablet ? 7.sp : 11.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: isTablet ? 6.w : 8.w),
                                      ElevatedButton(
                                        onPressed: () => setModalState(
                                          () => selectedPaymentMethod = 'card',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              selectedPaymentMethod == 'card'
                                              ? const Color(0xFF75985E)
                                              : Colors.grey.shade200,
                                          elevation: 0,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet ? 12.w : 16.w,
                                            vertical: isTablet ? 6.h : 8.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20.r,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Card',
                                          style: TextStyle(
                                            color:
                                                selectedPaymentMethod == 'card'
                                                ? Colors.white
                                                : Colors.black87,
                                            fontSize: isTablet ? 7.sp : 11.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: isTablet ? 18.h : 8.h),

                                  // if (selectedPaymentMethod == 'card' ||
                                  //     selectedPaymentMethod == 'upi') ...[
                                  //   DropdownButtonHideUnderline(
                                  //     child: DropdownButton2<int>(
                                  //       isExpanded: true,
                                  //       value: _selectedAccountId,
                                  //       hint: Text(
                                  //         "Select Account",
                                  //         style: TextStyle(
                                  //           fontSize: 14.sp,
                                  //           fontWeight: FontWeight.w500,
                                  //           color: const Color(0xff9CA3AF),
                                  //         ),
                                  //       ),
                                  //
                                  //       items: activeAccounts
                                  //           .map<DropdownMenuItem<int>>((acc) {
                                  //             return DropdownMenuItem<int>(
                                  //               value: acc.accountId,
                                  //               child: Text(
                                  //                 "${acc.bankName} (${acc.bankAccountNo})",
                                  //                 overflow:
                                  //                     TextOverflow.ellipsis,
                                  //                 style: TextStyle(
                                  //                   fontSize: 14.sp,
                                  //                   fontWeight: FontWeight.w500,
                                  //                   color: Colors.black,
                                  //                 ),
                                  //               ),
                                  //             );
                                  //           })
                                  //           .toList(),
                                  //       onChanged: (val) {
                                  //         setState(
                                  //           () => _selectedAccountId = val,
                                  //         );
                                  //       },
                                  //       iconStyleData: const IconStyleData(
                                  //         icon: Icon(Icons.keyboard_arrow_down),
                                  //       ),
                                  //       buttonStyleData: ButtonStyleData(
                                  //         height: 30.h,
                                  //         padding: EdgeInsets.zero,
                                  //         decoration: BoxDecoration(
                                  //           border: Border.all(
                                  //             color: Color(0xFFECECEC),
                                  //           ),
                                  //           borderRadius: BorderRadius.circular(
                                  //             5.r,
                                  //           ),
                                  //         ),
                                  //       ),
                                  //       dropdownStyleData: DropdownStyleData(
                                  //         decoration: BoxDecoration(
                                  //           borderRadius: BorderRadius.circular(
                                  //             12.r,
                                  //           ),
                                  //           color: Colors.white,
                                  //         ),
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ],
                                ],
                                // selectedPaymentMethod == 'card' ||
                                //         selectedPaymentMethod == 'upi'
                                //     ?
                                SizedBox(height: isTablet ? 18.h : 14.h),
                                    // : SizedBox.shrink(),

                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: orderDeliveryProvider.isLoading
                                        ? null
                                        : () async {
                                            final order = widget.order;
                                            final totalAmount =
                                                order.totalPrice +
                                                _calculateTotalTax(
                                                  order.foodDetails,
                                                );
                                            List<delivery_model.PaymentDetail>
                                            paymentDetails = [];
                                            if (selectedPaymentOption ==
                                                'guestPaidNow') {
                                              paymentDetails.add(
                                                delivery_model.PaymentDetail(
                                                  amount: totalAmount,
                                                  paymentType:
                                                      selectedPaymentMethod ??
                                                      'cash',
                                                  paymentReference: '',
                                                ),
                                              );
                                            } else {
                                              paymentDetails.add(
                                                delivery_model.PaymentDetail(
                                                  amount: totalAmount,
                                                  paymentType: 'post_to_bill',
                                                  paymentReference: '',
                                                ),
                                              );
                                            }
                                            final storage =
                                                FlutterSecureStorage();
                                            final storedId = await storage.read(
                                              key:
                                                  'restaurant_selected_booking_room_map_id',
                                            );

                                            final int?
                                            selectedBookingRoomMapId =
                                                storedId == null
                                                ? null
                                                : int.tryParse(storedId);

                                            final success = await orderDeliveryProvider
                                                .markOrderAsDelivered(
                                                  orderId: orderId,
                                                  postToBilling:
                                                      selectedPaymentOption ==
                                                      'postToBill',

                                                  bookingRoomMapId:
                                                      selectedPaymentOption ==
                                                          'guestPaidNow'
                                                      ? null
                                                      : selectedBookingRoomMapId,
                                                  paymentDetails:
                                                      paymentDetails,
                                                );
                                            if (success && mounted) {
                                              final getAllOrdersProvider =
                                                  Provider.of<
                                                    GetAllOrdersProvider
                                                  >(context, listen: false);
                                              await getAllOrdersProvider
                                                  .fetchAllOrders();
                                              ToastService.showSuccess(
                                                context,
                                                "Order marked as delivered successfully!",
                                              );
                                              Navigator.of(ctx).pop();
                                              await storage.delete(
                                                key:
                                                    'restaurant_selected_booking_room_map_id',
                                              );

                                              Navigator.of(context).pop(true);
                                            } else if (mounted) {
                                              ToastService.showError(
                                                context,
                                                orderDeliveryProvider
                                                        .errorMessage ??
                                                    "Failed to mark order as delivered",
                                              );
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF75985E),
                                      padding: EdgeInsets.symmetric(
                                        vertical: isTablet ? 10.h : 12.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                    ),
                                    child: orderDeliveryProvider.isLoading
                                        ? SizedBox(
                                            width: 16.w,
                                            height: 16.h,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            'Confirm Payment & Mark as Delivered',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                            ),
                                          ),
                                  ),
                                ),
                                SizedBox(
                                  height: MediaQuery.of(ctx).viewInsets.bottom,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: isTablet ? 5.h : 5.h,
                        child: GestureDetector(
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Container(
                            width: isTablet ? 30.w : 40.w,
                            height: isTablet ? 30.w : 40.w,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: isTablet ? 16.w : 22.w,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _showPermanentCancelDialog(
    BuildContext context,
    String orderNo,
    int orderId,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ConfirmDialog(
        title: 'Permanently Cancel Order',
        description:
            'Are you sure you want to permanently cancel Order ID: $orderNo? This action cannot be undone.',
        cancelLabel: 'No, Keep Order',
        onCancel: () => Navigator.of(ctx).pop(),
        primaryLabel: 'Yes, Cancel Order',
        onPrimary: () async {
          Navigator.of(ctx).pop();
          final updateStatusProvider = Provider.of<UpdateOrderStatusProvider>(
            context,
            listen: false,
          );
          final success = await updateStatusProvider.updateOrderStatus(
            orderIds: [orderId],
            orderStatus: 4,
          );
          if (success && mounted) {
            final getAllOrdersProvider = Provider.of<GetAllOrdersProvider>(
              context,
              listen: false,
            );
            await getAllOrdersProvider.fetchAllOrders();
            ToastService.showSuccess(context, "Order cancelled successfully!");
            Navigator.of(context).pop(true);
          } else if (mounted) {
            ToastService.showError(
              context,
              "Failed to cancel order. Please try again.",
            );
          }
        },
        isDestructivePrimary: true,
      ),
    );
  }

  void _showGenericStatusDialog(
    BuildContext context,
    String orderNo,
    int orderId,
    int status,
  ) {
    final statusText = _getStatusText(status);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ConfirmDialog(
        title: 'Update Order Status',
        description:
            'Are you sure you want to mark Order ID: $orderNo as $statusText?',
        cancelLabel: 'Cancel',
        onCancel: () => Navigator.of(ctx).pop(),
        primaryLabel: 'Update Status',
        onPrimary: () {
          Navigator.of(ctx).pop();
          _updateOrderStatus(context, [orderId], status);
        },
        primaryColor: Colors.blue,
      ),
    );
  }

  String _getStatusText(int status) {
    switch (status) {
      case 1:
        return 'Pending';
      case 2:
        return 'Preparing';
      case 3:
        return 'Delivered';
      case 5:
        return 'Cancelled';
      default:
        return 'Updated';
    }
  }

  Future<void> _updateOrderStatus(
    BuildContext context,
    List<int> orderIds,
    int orderStatus,
  ) async {
    final updateStatusProvider = Provider.of<UpdateOrderStatusProvider>(
      context,
      listen: false,
    );
    final success = await updateStatusProvider.updateOrderStatus(
      orderIds: orderIds,
      orderStatus: orderStatus,
    );
    if (success && mounted) {
      final getAllOrdersProvider = Provider.of<GetAllOrdersProvider>(
        context,
        listen: false,
      );
      await getAllOrdersProvider.fetchAllOrders();
      ToastService.showSuccess(context, updateStatusProvider.successMessage!);
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ToastService.showError(context, updateStatusProvider.errorMessage!);
    }
  }
}
