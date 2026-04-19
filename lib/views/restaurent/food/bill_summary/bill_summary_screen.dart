import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/restaurent/food/category_details.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart'; // Added import

import '../../../../core/utils/helpers.dart';
import '../../../../providers/cart/cart_provider.dart';
import '../../../../providers/food/food_order_provider.dart';
import '../../../../widgets/restaurant/bill_detail_section.dart';
import '../../../../widgets/restaurant/bottom_confim_bar.dart';
import '../../../../widgets/restaurant/item_list_section.dart';
import '../../../../widgets/restaurant/room_guest_section.dart';
import '../../restaurent_order_screen.dart';

class BillSummaryScreen extends StatefulWidget {
  final int categoryid;
  final String categoryname;
  final bool isfromnavbar;


  const BillSummaryScreen({
    super.key,
    required this.categoryid,
    required this.categoryname,
    required this.isfromnavbar,
  });

  @override
  State<BillSummaryScreen> createState() => _BillSummaryScreenState();
}

class _BillSummaryScreenState extends State<BillSummaryScreen> {
  String? _selectedRoomNumber;
  String? _guestName;
  String? mobileNumber;
  int? bookingRoomMapId;

  void _onRoomSelected(
    String roomNumber,
    String? guestName,
    String? mobileNumber,
    int? bookingRoomMapId,
  ) async {
    setState(() {
      _selectedRoomNumber = roomNumber;
      _guestName = guestName;
      this.mobileNumber = mobileNumber;
      this.bookingRoomMapId = bookingRoomMapId;
    });

    final storage = FlutterSecureStorage();
    await storage.write(
      key: 'restaurant_selected_booking_room_map_id',
      value: bookingRoomMapId?.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => CategoryDetails(
                categoryId: widget.categoryid,
                categoryName: widget.categoryname,
                isfromnavbar: widget.isfromnavbar,
              ),
            ),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          return Scaffold(
            backgroundColor: const Color(0xFFFAECE3),
            bottomNavigationBar: Consumer<OrderProvider>(
              builder: (context, orderProvider, child) {
                return BottomConfirmBar(
                  buttonText: orderProvider.isLoading
                      ? 'Placing Order...'
                      : 'Confirm Order',
                  onPressed: orderProvider.isLoading
                      ? () {}
                      : () => _confirmOrder(context),
                );
              },
            ),
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(120.h),
              child: Container(
                decoration: const BoxDecoration(color: Color(0xFF567A3F)),
                padding: EdgeInsets.only(top: 45.h, left: 12.w, right: 12.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: isTablet ? 20.h : 24.h,
                      width: isTablet ? 20.w : 29.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(5.r),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.only(left: 6.w),
                        icon: Icon(
                          Icons.arrow_back_ios,
                          size: isTablet ? 8.sp : 14.sp,
                          color: Colors.black,
                        ),
                        onPressed: () => pushFast(
                          context,
                          CategoryDetails(
                            categoryId: widget.categoryid,
                            categoryName: widget.categoryname,
                            isfromnavbar: widget.isfromnavbar,
                          ),
                          ms: 100,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "Bill Summary",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 29.w, height: 30.h),
                  ],
                ),
              ),
            ),
            body: Consumer<CartProvider>(
              builder: (context, cartProvider, child) {
                return Column(
                  children: [
                    Expanded(
                      child: Container(
                        color: Colors.white,
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              14.w,
                              16.h,
                              14.w,
                              90.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RoomGuestSection(
                                  onRoomSelected: _onRoomSelected,
                                ),
                                const SizedBox(height: 12),
                                ItemListSection(
                                  cartItems: cartProvider.groupedItems,
                                ),
                                const SizedBox(height: 12),
                                BillDetailsSection(
                                  subtotal: cartProvider.subtotal,
                                  total: cartProvider.totalPrice,
                                  cartItems: cartProvider.groupedItems,
                                  taxBreakdown: cartProvider.taxBreakdown,
                                  totalTax: cartProvider.totalTaxAmount,
                                ),
                              ],
                            ),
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
      ),
    );
  }

  Future<void> _confirmOrder(BuildContext context) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final isTablet = MediaQuery.of(context).size.width > 600;
    if (cartProvider.totalItems == 0) {
      ToastService.show(
        context: context,
        message: "Please add items to cart first",
        imagePath: "assets/images/warning.png",
      );

      return;
    }
    if (_selectedRoomNumber == null || _guestName == null) {
      ToastService.show(
        context: context,
        message: "Please select room and guest details",
        imagePath: "assets/images/warning.png",
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        backgroundColor: Colors.white,
        title: Text(
          'Confirm Order',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 8.sp : 10.sp,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildConfirmationRow('Room:', _selectedRoomNumber!, isTablet),
            _buildConfirmationRow('Guest:', _guestName!, isTablet),
            _buildConfirmationRow(
              'Items:',
              '${cartProvider.totalItems}',
              isTablet,
            ),
            const Divider(height: 20, thickness: 1),
            _buildConfirmationRow(
              'Total:',
              '₹${cartProvider.totalPrice.toStringAsFixed(2)}',
              isTablet,
              isTotal: true,
            ),
            SizedBox(height: 20.h),
            Center(
              child: Text(
                'Are you sure you want to place this order?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: Colors.black54,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: isTablet ? 7.sp : 11.sp,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF32524D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Confirm',
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 7.sp : 10.sp,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _placeOrder(context, cartProvider, orderProvider);
    }
  }

  Future<void> _placeOrder(
    BuildContext context,
    CartProvider cartProvider,
    OrderProvider orderProvider,
  ) async {
    try {
      final orderRequest = await cartProvider.createOrderRequest(
        guestName: _guestName!,
        roomNo: _selectedRoomNumber!,
        specialRequest: '',
        mobile: mobileNumber!,
        BookRoomMapId: null,
      );
      final bool isSuccess = await orderProvider.placeOrder(orderRequest);

      if (isSuccess) {
        showOrderSuccessDialog(
          context,
          orderId: orderProvider.orderResponse!.orderId.toString(),
          roomNo: _selectedRoomNumber!,
        );
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          cartProvider.clearCart();
          pushFast(
            context,
            RestaurantOrdersScreen(selectedBookingRoomMapId: bookingRoomMapId),
          );
        }
      } else {
        ToastService.showError(
          context,
          orderProvider.errorMessage ?? 'Order failed. Please try again.',
        );
      }
    } catch (error) {
      ToastService.showError(context, 'Error: $error');
    }
  }

  Widget _buildConfirmationRow(
    String label,
    String value,
    bool isTablet, {
    bool isTotal = false,
  }) {
    final textStyle = TextStyle(
      fontSize: isTablet ? 7.sp : (isTotal ? 10.sp : 11.sp),
      fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
      color: Colors.black,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textStyle.copyWith(
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          Text(value, style: textStyle),
        ],
      ),
    );
  }
}

void showOrderSuccessDialog(
  BuildContext context, {
  required String orderId,
  required String roomNo,
}) {
  final isTablet = MediaQuery.of(context).size.width > 600;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/success_pop.png',
                width: isTablet ? 60.w : 100,
                height: isTablet ? 60.w : 100,
              ),
              const SizedBox(height: 16),
              Text(
                'Order Placed Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Order #$orderId for Room $roomNo has been sent for preparation.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
