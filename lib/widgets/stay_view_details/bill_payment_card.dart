import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/stay_view_details/post_new_charge.dart';
import 'package:intl/intl.dart';

import '../../models/stay_view/stay_view_model.dart';

class BillPaymentCard extends StatefulWidget {
  final RoomDetail room;
  const BillPaymentCard({super.key, required this.room});

  @override
  State<BillPaymentCard> createState() => _BillPaymentCardState();
}

class _BillPaymentCardState extends State<BillPaymentCard> {
  bool _isAdditionalChargesExpanded = true;
  bool _isRoomChargesExpanded = true;
  bool _isOrderChargesExpanded = true;
  bool _isPackagesExpanded = true;
  bool _isAddOnChargesExpanded = true;
  bool _isLaundryChargesExpanded = true;

  bool get _isVipGuest {
    return widget.room.reservation?.overAllBookingDetails.isVipGuest == true;
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    final reservation = widget.room.reservation?.roomDetail;

    final bool isTablet = ScreenUtil().screenWidth > 600;

    if (reservation == null || widget.room.roomStatus.contains("Clean")) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/images/bill.png',
                  height: isTablet ? 10.h : 20.h,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Bill Payment',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Center(
              child: Image.asset('assets/images/no_bill.png', height: 80.h),
            ),
            SizedBox(height: 12.h),
            Center(
              child: Text(
                'Bill will be available after a booking is created.',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      );
    }

    int _calculateNights(DateTime checkIn, DateTime checkOut) {
      final start = DateTime(checkIn.year, checkIn.month, checkIn.day);
      final end = DateTime(checkOut.year, checkOut.month, checkOut.day);
      return end.difference(start).inDays.clamp(0, 999);
    }

    final double billTotals = reservation!.grandTotal;
    final double paidAlready = reservation?.totalPaid ?? 0.0;

    final double amountDue = _isVipGuest
        ? 0.0
        : ((billTotals - paidAlready) < 0 ? 0.0 : (billTotals - paidAlready));

    final overAllBookingDetails =
        widget.room.reservation?.overAllBookingDetails;
    final bool isOtaBooking = overAllBookingDetails?.isOtaBooking ?? false;
    final RoomBookingDetail? roomDetail =
        reservation?.roomId == widget.room.roomId ? reservation : reservation;
    final checkIn = roomDetail?.checkInDate;
    final checkOut = roomDetail?.checkOutDate;
    final nights = _calculateNights(checkIn!, checkOut!);
    final nightsText = nights == 1 ? 'Night' : 'Nights';
    final discount = roomDetail?.additionalDiscountValue;
    final double roomBaseAmount = isOtaBooking
        ? roomDetail!.basePrice
        : (roomDetail!.basePrice * nights);
    final roomTaxItems = roomDetail.taxes.map((tax) {
      final double percentage = tax.taxPercentage;
      final double taxAmount = (roomBaseAmount * percentage) / 100.0;
      return {
        'label': tax.taxName,
        'value': taxAmount,
        'percentage': percentage,
      };
    }).toList();

    final double roomTaxTotal = roomTaxItems.fold<double>(
      0.0,
      (sum, item) => sum + (item['value'] as double),
    );

    double totalTaxes = roomTaxTotal;
    final double roomCharges = roomBaseAmount;

    final additional = _calculateAdditionalChargesForRoom(
      reservation,
      widget.room.roomId,
    );
    final additionalItems = _getAdditionalItemsForRoom(
      reservation,
      widget.room.roomId,
    );

    final orderCharges = _calculateOrderChargesForRoom(
      reservation,
      widget.room.roomId,
    );
    final orderItems = _getOrderItemsForRoom(reservation, widget.room.roomId);
    double additionalChargesTaxTotal = 0.0;

    for (final item in additionalItems) {
      if (item['taxes'] != null) {
        final taxes = item['taxes'] as List<Map<String, dynamic>>;
        additionalChargesTaxTotal +=
            (item['quantity'] as int) *
            taxes.fold<double>(
              0.0,
              (sum, tax) => sum + (tax['value'] as double),
            );
      }
    }

    for (final service in roomDetail.serviceDetails) {
      totalTaxes += service.serviceTaxDetails.fold(
        0.0,
        (sum, tax) => sum + tax.taxAmount,
      );
    }

    for (final addOn in roomDetail.addOnDetails) {
      totalTaxes += addOn.taxes.fold(0.0, (sum, tax) => sum + tax.taxAmount);
    }

    for (final package in roomDetail.packageDetails) {
      totalTaxes += package.taxes.fold(0.0, (sum, tax) => sum + tax.taxAmount);
    }

    final List<PackageDetail> packages = roomDetail.packageDetails;
    final double packageTotal = packages.fold(
      0,
      (sum, p) => sum + p.totalPrice,
    );
    final double packageTaxTotal = packages.fold(
      0,
      (sum, p) => sum + p.taxes.fold(0, (s, tax) => s + tax.taxAmount),
    );

    final List<AddOnDetail> addOns = roomDetail.addOnDetails;
    final double addOnTotal = addOns.fold(0, (sum, a) => sum + a.basedPrice);
    final double addOnTaxTotal = addOns.fold(
      0,
      (sum, a) => sum + a.taxes.fold(0, (s, tax) => s + tax.taxAmount),
    );

    final laundryCharges = _calculateLaundryChargesForRoom(
      reservation,
      widget.room.roomId,
    );
    final laundryItems = _getLaundryItemsForRoom(
      reservation,
      widget.room.roomId,
    );
    double laundryTaxTotal = 0.0;

    for (final laundry in laundryItems) {
      laundryTaxTotal += laundry['taxTotal'] as double;
    }

    // Update bill total to include laundry charges
    final billTotal = roomDetail.grandTotal; //     +
    // orderCharges +
    // packageTotal +
    // addOnTotal +
    // addOnTaxTotal;

    final paymentStatus =
        widget.room.reservation?.overAllBookingDetails.paymentStatus;

    final double grandTotal = roomDetail.grandTotal ?? 0.0;
    final double totalPaid = roomDetail.totalPaid ?? 0.0;
    final double pendingAmount = grandTotal - totalPaid;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/bill.png',
                height: isTablet ? 10.h : 19.h,
              ),
              SizedBox(width: 8.w),
              Text(
                'Bill Payment',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          InkWell(
            onTap: () {
              setState(() {
                _isRoomChargesExpanded = !_isRoomChargesExpanded;
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Room Charges',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      _isRoomChargesExpanded
                          ? Icons.expand_less
                          : Icons.expand_more,
                      size: isTablet ? 10.h : 20.h,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      currency.format(roomCharges + roomTaxTotal),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
          Visibility(
            visible: _isRoomChargesExpanded,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Room No -${widget.room.roomNumber} (x $nights $nightsText)',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: isTablet ? 8.sp : 12.sp,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    currency.format(roomCharges),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: isTablet ? 8.sp : 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Visibility(
            visible: _isRoomChargesExpanded,
            child: Builder(
              builder: (context) {
                if (roomTaxItems.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.only(left: 8.w, top: 2.h),
                  child: Column(
                    children: roomTaxItems
                        .map(
                          (e) => _moneyRow(
                            currency,
                            '${e['label']} (${e['percentage']}%) ',
                            currency.format(e['value'] as double),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ),
          if (_isRoomChargesExpanded && discount! > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 8.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Discount',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: isTablet ? 8.sp : 12.sp,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    '- ${currency.format(discount)}',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: 8.h),
          if (orderItems.isNotEmpty) ...[
            InkWell(
              onTap: () {
                setState(() {
                  _isOrderChargesExpanded = !_isOrderChargesExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Order Charges',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        _isOrderChargesExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: isTablet ? 10.h : 20.h,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        currency.format(orderCharges),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            Padding(
              padding: EdgeInsets.only(left: 0.w, top: 0.h),
              child: Column(
                children: orderItems
                    .map(
                      (e) => Visibility(
                        visible: _isOrderChargesExpanded,
                        child: _orderItemRow(
                          currency,
                          e['orderNo'] as String,
                          e['foodItems'] as List<Map<String, dynamic>>,
                          e['totalPrice'] as double,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 8.h),
          ],
          if (laundryItems.isNotEmpty) ...[
            InkWell(
              onTap: () {
                setState(() {
                  _isLaundryChargesExpanded = !_isLaundryChargesExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Laundry Charges',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        _isLaundryChargesExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: isTablet ? 10.h : 20.h,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        currency.format(laundryCharges),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            Padding(
              padding: EdgeInsets.only(left: 0.w, top: 6.h),
              child: Column(
                children: laundryItems
                    .map(
                      (e) => Visibility(
                        visible: _isLaundryChargesExpanded,
                        child: _laundryItemRow(
                          currency,
                          e['requestNo'] as String,
                          e['products'] as List<Map<String, dynamic>>,
                          e['subTotal'] as double,
                          e['taxTotal'] as double,
                          e['grandTotal'] as double,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 8.h),
          ],
          if (additionalItems.isNotEmpty) ...[
            InkWell(
              onTap: () {
                setState(() {
                  _isAdditionalChargesExpanded = !_isAdditionalChargesExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Additional Charges',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        _isAdditionalChargesExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: isTablet ? 10.h : 20.h,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        currency.format(additional),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            Padding(
              padding: EdgeInsets.only(left: 0.w, top: 6.h),
              child: Column(
                children: additionalItems
                    .map(
                      (e) => Visibility(
                        visible: _isAdditionalChargesExpanded,
                        child: _additionalItemRow(
                          currency,
                          e['label'] as String,
                          currency.format(
                            (e['value'] as double) * (e['quantity'] as int),
                          ),
                          e['type'] as String,
                          e['quantity'] as int,
                          e['taxes'] as List<Map<String, dynamic>>?,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          if (addOns.isNotEmpty) ...[
            InkWell(
              onTap: () {
                setState(() {
                  _isAddOnChargesExpanded = !_isAddOnChargesExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'AddOn Charges',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        _isAddOnChargesExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: isTablet ? 10.h : 20.h,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        currency.format(addOnTotal + addOnTaxTotal),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            Visibility(
              visible: _isAddOnChargesExpanded,
              child: Column(
                children: addOns.expand((a) {
                  final taxLines = a.taxes
                      .map(
                        (t) => _moneyRow(
                          currency,
                          '  ${t.taxName} (${t.taxPercentage.toStringAsFixed(1)}%)',
                          currency.format(t.taxAmount),
                        ),
                      )
                      .toList();
                  return [
                    _moneyRow(
                      currency,
                      a.addOnName,
                      currency.format(a.basedPrice),
                    ),
                    ...taxLines,
                  ];
                }).toList(),
              ),
            ),
          ],

          if (packages.isNotEmpty) ...[
            InkWell(
              onTap: () {
                setState(() {
                  _isPackagesExpanded = !_isPackagesExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Packages',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        _isPackagesExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: isTablet ? 10.h : 20.h,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        currency.format(packageTotal),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            Visibility(
              visible: _isPackagesExpanded,
              child: Column(
                children: packages.expand((p) {
                  final double packageBaseTotal =
                      (p.basePrice ?? 0) * (p.totalNoOfPerson ?? 1);
                  final taxLines = (p.taxes ?? <dynamic>[])
                      .map(
                        (t) => _moneyRow(
                          currency,
                          '  ${t.taxName} (${(t.taxPercentage ?? 0).toStringAsFixed(1)}%)',
                          currency.format(t.taxAmount ?? 0),
                        ),
                      )
                      .toList();
                  return [
                    _moneyRow(
                      currency,
                      '${p.packageName} (${p.totalNoOfPerson ?? 1})',
                      currency.format(packageBaseTotal),
                    ),
                    ...taxLines,
                  ];
                }).toList(),
              ),
            ),
          ],

          SizedBox(height: 6.h),
          dottedSeparator(),
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bill Total',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              ),
              Text(
                currency.format(billTotal),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: isTablet ? 8.sp : 13.sp,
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
              Text(
                'Payment Status',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black54,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getPaymentStatusColor(paymentStatus!),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  paymentStatus.toUpperCase(),
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 10.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          if (paidAlready > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Paid Already',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  currency.format(paidAlready),
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pending Amount',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black54,
                ),
              ),
              Text(
                currency.format(pendingAmount),
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          dottedSeparator(),
          SizedBox(height: 8.h),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFF5F6F8),
              side: const BorderSide(color: Color(0xFFE3E3E3)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 7.h),
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => PostNewCharge(room: reservation),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/images/post_charge.png",
                  height: isTablet ? 10.h : 12.h,
                  width: isTablet ? 10.w : 12.w,
                ),
                SizedBox(width: 5.h),
                Text(
                  "Add Charge",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: Color(0xFF34373E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }

  double _calculateLaundryChargesForRoom(
    RoomBookingDetail reservation,
    int roomId,
  ) {
    double laundryTotal = 0.0;

    final RoomBookingDetail? roomDetail =
        reservation?.roomId == widget.room.roomId ? reservation : reservation;

    final laundryRequests = widget.room.reservation?.laundryRequest ?? [];

    for (final laundry in laundryRequests) {
      if (laundry.bookingRoomMapId == reservation.bookRoomMapId) {
        laundryTotal += laundry.grandTotal;
      }
    }

    return laundryTotal;
  }

  List<Map<String, dynamic>> _getLaundryItemsForRoom(
    RoomBookingDetail reservation,
    int roomId,
  ) {
    final List<Map<String, dynamic>> laundryItems = [];

    final laundryRequests = widget.room.reservation?.laundryRequest ?? [];

    for (final laundry in laundryRequests) {
      if (laundry.bookingRoomMapId == reservation.bookRoomMapId) {
        final products = laundry.laundryProducts.map((product) {
          return {
            'name': '${product.productName} - ${product.serviceName}',
            'quantity': product.quantity,
            'basePrice': product.basePrice,
            'totalPrice': product.totalPrice,
          };
        }).toList();

        final taxTotal = laundry.laundryTaxes.fold(
          0.0,
          (sum, tax) => sum + tax.taxAmount,
        );

        laundryItems.add({
          'requestNo': laundry.requestNo,
          'products': products,
          'subTotal': laundry.subTotal,
          'taxTotal': taxTotal,
          'grandTotal': laundry.grandTotal,
        });
      }
    }

    return laundryItems;
  }

  Widget _laundryItemRow(
    NumberFormat currency,
    String requestNo,
    List<Map<String, dynamic>> products,
    double subTotal,
    double taxTotal,
    double grandTotal,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: products.map((product) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${product['name']} (x${product['quantity']})',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                currency.format(product['totalPrice'] as double),
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: isTablet ? 8.sp : 12.sp,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _moneyRow(NumberFormat currency, String label, String value) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.black,
                fontSize: isTablet ? 8.sp : 12.sp,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            value,
            style: TextStyle(
              color: Colors.black,
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderItemRow(
    NumberFormat currency,
    String orderNo,
    List<Map<String, dynamic>> foodItems,
    double totalPrice,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: foodItems.map((foodItem) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${foodItem['name']} (x${foodItem['quantity']})',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                currency.format(foodItem['finalPrice'] as double),
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _additionalItemRow(
    NumberFormat currency,
    String label,
    String value,
    String type,
    int quantity,
    List<Map<String, dynamic>>? taxes,
  ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                value,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // Show tax breakdown for services
        if (type == 'service' && taxes != null && taxes.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(left: 12.w),
            child: Column(
              children: taxes
                  .map(
                    (tax) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '  ${tax['label']}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: isTablet ? 8.sp : 11.sp,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            currency.format((tax['value'] as double)),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: isTablet ? 8.sp : 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }

  double _calculateOrderChargesForRoom(
    RoomBookingDetail reservation,
    int roomId,
  ) {
    double orderTotal = 0.0;

    final RoomBookingDetail? roomDetail =
        reservation?.roomId == widget.room.roomId ? reservation : reservation;

    for (final order in roomDetail!.orderDetails) {
      orderTotal += order.totalPrice;
    }

    return orderTotal;
  }

  List<Map<String, dynamic>> _getOrderItemsForRoom(
    RoomBookingDetail reservation,
    int roomId,
  ) {
    final List<Map<String, dynamic>> orderItems = [];

    final RoomBookingDetail? roomDetail =
        reservation?.roomId == widget.room.roomId ? reservation : reservation;

    for (final order in roomDetail!.orderDetails) {
      final foodItems = order.foodDetails.map((food) {
        final foodTaxes = food.taxes
            .map(
              (tax) => {
                'label': tax.taxName,
                'value': tax.taxAmount,
                'taxPercentage': tax.taxPercentage,
              },
            )
            .toList();

        final double perItemPrice = food.discountedPrice ?? food.price;
        final double finalPrice = perItemPrice * food.quantity;

        return {
          'name': food.foodName,
          'quantity': food.quantity,
          'price': food.price,
          'discountedPrice': food.discountedPrice,
          'finalPrice': finalPrice,
          'taxes': foodTaxes,
        };
      }).toList();

      orderItems.add({
        'orderNo': order.orderNo,
        'foodItems': foodItems,
        'totalPrice': order.totalPrice,
      });
    }

    return orderItems;
  }

  List<Map<String, dynamic>> _getAdditionalItemsForRoom(
    RoomBookingDetail reservation,
    int roomId,
  ) {
    final List<Map<String, dynamic>> additionalItems = [];

    final RoomBookingDetail? roomDetail =
        reservation?.roomId == widget.room.roomId ? reservation : reservation;

    for (final service in roomDetail!.serviceDetails) {
      final serviceTaxes = service.serviceTaxDetails
          .map((tax) => {'label': tax.taxName, 'value': tax.taxAmount})
          .toList();

      additionalItems.add({
        'label': '${service.serviceName} (x${service.quantity})',
        'value': service.basePrice,
        'type': 'service',
        'taxes': serviceTaxes,
        'quantity': service.quantity,
      });
    }

    return additionalItems;
  }

  double _calculateAdditionalChargesForRoom(
    RoomBookingDetail reservation,
    int roomId,
  ) {
    double additional = 0.0;

    final RoomBookingDetail? roomDetail =
        reservation?.roomId == widget.room.roomId ? reservation : reservation;
    for (final service in roomDetail!.serviceDetails) {
      double serviceTotal = service.basePrice * service.quantity;
      double taxTotal = 0;
      for (var tax in service.serviceTaxDetails) {
        taxTotal += tax.taxAmount;
      }
      additional += serviceTotal + (taxTotal);
    }

    return additional;
  }

  Color _getPaymentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return const Color(0xFF34AA65);
      case 'pending':
        return const Color(0xFFFFA500);
      case 'not paid':
        return const Color(0xFFE53636);
      default:
        return const Color(0xFF737373);
    }
  }
}

Widget dottedSeparator() {
  return LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final boxWidth = constraints.constrainWidth();
      const dashWidth = 4.0;
      const dashHeight = 1.0;
      final dashCount = (boxWidth / (2 * dashWidth)).floor();
      return Flex(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        direction: Axis.horizontal,
        children: List.generate(dashCount, (_) {
          return SizedBox(
            width: dashWidth,
            height: dashHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.grey.shade400),
            ),
          );
        }),
      );
    },
  );
}
