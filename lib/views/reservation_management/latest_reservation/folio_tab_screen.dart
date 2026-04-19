import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../models/booking/new_getall_booking_response_model.dart';

class FolioTabScreen extends StatelessWidget {
  final NewBookingRoomMapItem? booking;
  final double extraPaid;
  final double checkoutDiscount;

  const FolioTabScreen({super.key, this.booking, this.extraPaid = 0,this.checkoutDiscount = 0,});

  String _formatCurrency(double v) {
    try {
      return NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(v);
    } catch (_) {
      return '₹${v.toStringAsFixed(2)}';
    }
  }

  int _nights() {
    final overall = booking?.overAllBookingDetails;
    if (overall != null && overall.noOfDays > 0) {
      return overall.noOfDays;
    }

    if (booking == null) return 1;

    final checkIn = DateTime(
      booking!.checkInDate.year,
      booking!.checkInDate.month,
      booking!.checkInDate.day,
    );

    final checkOut = DateTime(
      booking!.checkOutDate.year,
      booking!.checkOutDate.month,
      booking!.checkOutDate.day,
    );

    final diff = checkOut.difference(checkIn).inDays;

    return diff <= 0 ? 1 : diff;
  }

  // double _roomChargeNet() {
  //   final gross = _roomChargeGross();
  //   final discount = booking?.additionalDiscountValue ?? 0.0;
  //
  //   return (gross - discount).clamp(0.0, double.infinity);
  // }

  double _roomChargeNet() {
    final gross = _roomChargeGross();
    final roomDiscount = booking?.additionalDiscountValue ?? 0.0;
    final manualDiscount = checkoutDiscount;

    return (gross - roomDiscount - manualDiscount)
        .clamp(0.0, double.infinity);
  }

  double _laundryNet() {
    if (booking == null) return 0.0;
    return booking!.laundryRequest.fold<double>(
      0.0,
      (sum, l) =>
          sum +
          (l.laundryProducts?.fold<double>(
                0.0,
                (productSum, p) => productSum + (p.totalPrice ?? 0.0),
              ) ??
              0.0),
    );
  }

  double _roomChargeGross() {
    if (booking == null) return 0.0;

    final nights = _nights();
    final isOta = booking?.overAllBookingDetails?.isOtaBooking ?? false;
    final effectiveNights = isOta ? 1 : nights;

    final basePerNight = booking!.basePrice;
    return (basePerNight * effectiveNights).clamp(0.0, double.infinity);
  }

  double _addonsNet() {
    if (booking == null) return 0.0;
    return booking!.addOnDetails.fold<double>(
      0.0,
      (sum, a) => sum + (a.basedPrice ?? 0.0),
    );
  }

  double _packagesNet() {
    if (booking == null) return 0.0;
    return booking!.packageDetails.fold<double>(0.0, (sum, p) {
      final taxSum = p.taxes.fold<double>(
        0.0,
        (s, t) => s + (t.taxAmount.isFinite ? t.taxAmount : 0.0),
      );
      final net = (p.totalPrice - taxSum).clamp(0.0, double.infinity);
      return sum + net;
    });
  }

  double _servicesNet() {
    if (booking == null) return 0.0;
    return booking!.serviceDetails.fold<double>(0.0, (sum, s) {
      final net = (s.basePrice) * (s.quantity <= 0 ? 1 : s.quantity);
      return sum + net;
    });
  }

  double _ordersNet() {
    if (booking == null) return 0.0;
    double sum = 0.0;
    for (final o in booking!.orderDetails) {
      for (final f in o.foodDetails) {
        final qty = f.quantity <= 0 ? 1 : f.quantity;
        final base =
            (f.discountedPrice > 0 ? f.discountedPrice : f.price) * qty;
        sum += base;
      }
    }
    return sum;
  }

  double _ordersGrossFromApi() {
    if (booking == null) return 0.0;
    double sum = 0.0;
    for (final o in booking!.orderDetails) {
      sum += o.totalPrice.isFinite ? o.totalPrice : 0.0;
    }
    return sum;
  }

  double _taxFromPercentage(double baseAmount, double taxPercentage) {
    if (!baseAmount.isFinite || !taxPercentage.isFinite) return 0.0;
    return (baseAmount * (taxPercentage / 100.0)).clamp(0.0, double.infinity);
  }

  double _computedTaxesTotal() {
    if (booking == null) return 0.0;
    double totalTax = 0.0;

    for (final t in booking!.taxes) {
      totalTax += (t.taxAmount.isFinite ? t.taxAmount : 0.0);
    }

    for (final a in booking!.addOnDetails) {
      for (final t in a.taxes) {
        totalTax += (t.taxAmount.isFinite ? t.taxAmount : 0.0);
      }
    }

    for (final p in booking!.packageDetails) {
      for (final t in p.taxes) {
        totalTax += (t.taxAmount.isFinite ? t.taxAmount : 0.0);
      }
    }

    for (final s in booking!.serviceDetails) {
      for (final t in s.serviceTaxDetails) {
        totalTax += (t.taxAmount.isFinite ? t.taxAmount : 0.0);
      }
    }

    for (final o in booking!.orderDetails) {
      for (final f in o.foodDetails) {
        for (final t in f.taxes) {
          totalTax += (t.taxAmount.isFinite ? t.taxAmount : 0.0);
        }
      }
    }
    return totalTax.clamp(0.0, double.infinity);
  }


  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final nights = _nights();
    final roomNet = _roomChargeNet();
    final addonsNet = _addonsNet();
    final packagesNet = _packagesNet();
    final servicesNet = _servicesNet();
    final ordersNet = _ordersNet();
    final laundryNet = _laundryNet();
    final extrasNet =
        addonsNet + packagesNet + servicesNet + ordersNet + laundryNet;
    final taxes = _computedTaxesTotal();
    final double roomDiscount = booking?.additionalDiscountValue ?? 0.0;
    final double manualDiscount = checkoutDiscount;
    final double totalDiscount = roomDiscount + manualDiscount;
    final subTotal = roomNet + extrasNet;

    final ordersGrossFromApi = _ordersGrossFromApi();

    double grandTotal;
    grandTotal = (booking!.grandTotal - checkoutDiscount)
        .clamp(0.0, double.infinity);

    final paymentReceived = (booking?.totalPaid ?? 0.0) + extraPaid;
    final bool isVipGuest = booking?.overAllBookingDetails?.isVipGuest == true;

    final pending = isVipGuest
        ? 0.0
        : (grandTotal - paymentReceived).clamp(0.0, double.infinity);

    final roomTitle = booking?.roomTypeName ?? 'Room';
    final roomLineTitle = '$roomTitle × $nights';
    final effectivePerNight = booking?.basePrice ?? 0.0;
    final isOta = booking?.overAllBookingDetails?.isOtaBooking ?? false;
    final roomSubtitle = isOta
        ? '${_formatCurrency(effectivePerNight)} for $nights night${nights > 1 ? 's' : ''}'
        : '${_formatCurrency(effectivePerNight)} /night × $nights night${nights > 1 ? 's' : ''}';
    final roomGross = _roomChargeGross();

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          _sectionCard(
            title: "Room Charges",
            totalAmount: _formatCurrency(roomGross),
            children: [
              _lineItemWithSubtitle(
                title: '$roomTitle ($nights Night${nights > 1 ? 's' : ''})',
                subtitle: roomSubtitle,
                amount: _formatCurrency(roomGross),
              ),
              if (roomDiscount > 0) ...[
                SizedBox(height: 6.h),
                _twoColumnRow(
                  "Room Discount",
                  "- ${_formatCurrency(roomDiscount)}",
                ),
              ],

              if (manualDiscount > 0) ...[
                SizedBox(height: 6.h),
                _twoColumnRow(
                  "Checkout Discount",
                  "- ${_formatCurrency(manualDiscount)}",
                ),
              ],
            ],
          ),

          SizedBox(height: 12.h),
          _sectionCard(
            title: "Extra Charges",
            totalAmount: _formatCurrency(extrasNet),
            children: [
              if (booking != null && booking!.addOnDetails.isNotEmpty) ...[
                ...booking!.addOnDetails.map((a) {
                  final net = a.basedPrice;
                  final subtitle = _formatCurrency(a.basedPrice);
                  return Column(
                    children: [
                      _lineItemWithSubtitle(
                        title: a.addOnName,
                        subtitle: subtitle,
                        amount: _formatCurrency(net),
                      ),
                      SizedBox(height: 4.h),
                    ],
                  );
                }).toList(),
              ],

              if (booking != null && booking!.packageDetails.isNotEmpty) ...[
                ...booking!.packageDetails.map((p) {
                  final persons = (p.totalNoOfPerson) <= 0
                      ? 1
                      : p.totalNoOfPerson;
                  final taxSum = p.taxes.fold<double>(
                    0.0,
                    (s, t) => s + (t.taxAmount.isFinite ? t.taxAmount : 0.0),
                  );
                  final net = (p.totalPrice - taxSum).clamp(
                    0.0,
                    double.infinity,
                  );
                  final subtitle =
                      '${_formatCurrency(p.basePrice)} /person × $persons person';
                  return Column(
                    children: [
                      _lineItemWithSubtitle(
                        title: p.packageName,
                        subtitle: subtitle,
                        amount: _formatCurrency(net),
                      ),
                      SizedBox(height: 4.h),
                    ],
                  );
                }).toList(),
              ],

              if (booking != null && booking!.serviceDetails.isNotEmpty) ...[
                ...booking!.serviceDetails.map((s) {
                  final net = s.basePrice * (s.quantity <= 0 ? 1 : s.quantity);
                  final subtitle =
                      '${_formatCurrency(s.basePrice)} × ${s.quantity}';
                  return Column(
                    children: [
                      _lineItemWithSubtitle(
                        title: s.serviceName,
                        subtitle: subtitle,
                        amount: _formatCurrency(net),
                      ),
                      SizedBox(height: 4.h),
                    ],
                  );
                }).toList(),
              ],

              if (booking != null && booking!.orderDetails.isNotEmpty) ...[
                ...booking!.orderDetails.expand((o) {
                  return o.foodDetails.map((f) {
                    final qty = f.quantity <= 0 ? 1 : f.quantity;
                    final unit = f.discountedPrice > 0
                        ? f.discountedPrice
                        : f.price;
                    final net = unit * qty;
                    final subtitle = '${_formatCurrency(unit)} × $qty';
                    return Column(
                      children: [
                        _lineItemWithSubtitle(
                          title: f.foodName,
                          subtitle: subtitle,
                          amount: _formatCurrency(net),
                        ),
                        SizedBox(height: 4.h),
                      ],
                    );
                  });
                }).toList(),
              ],

              if (booking != null && booking!.laundryRequest.isNotEmpty) ...[
                ...booking!.laundryRequest.expand((l) {
                  return l.laundryProducts?.map((p) {
                        final net = p.totalPrice ?? 0.0;
                        final subtitle =
                            '${_formatCurrency(p.basePrice ?? 0.0)} × ${p.quantity ?? 1} (${p.serviceName})';
                        return Column(
                          children: [
                            _lineItemWithSubtitle(
                              title: p.productName ?? 'Laundry',
                              subtitle: subtitle,
                              amount: _formatCurrency(net),
                            ),
                            SizedBox(height: 4.h),
                          ],
                        );
                      }).toList() ??
                      [];
                }).toList(),
              ],

              if ((booking?.addOnDetails.isEmpty ?? true) &&
                  (booking?.packageDetails.isEmpty ?? true) &&
                  (booking?.serviceDetails.isEmpty ?? true) &&
                  (booking?.orderDetails.isEmpty ?? true) &&
                  (booking?.laundryRequest.isEmpty ?? true))
                _lineItem(title: "No extras", amount: _formatCurrency(0.0)),
            ],
          ),

          SizedBox(height: 12.h),

          if (taxes > 0) ...[
            _sectionCard(
              title: "Tax Charges",
              totalAmount: _formatCurrency(taxes),
              children: [
                if (booking != null && booking!.taxes.isNotEmpty) ...[
                  Text(
                    roomLineTitle,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xff111827),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 1.h),

                  ...booking!.taxes.map((t) {
                    final taxAmt = (t.taxAmount.isFinite ? t.taxAmount : 0.0);
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${t.taxName} (${t.taxPercentage.toStringAsFixed(2)}%)',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: const Color(0xff6B7280),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            _formatCurrency(taxAmt),
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 11.sp,
                              color: const Color(0xff111827),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  SizedBox(height: 10.h),
                ],
                ...booking!.packageDetails.map((p) {
                  if (p.taxes.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.packageName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xff111827),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      ...p.taxes.map((t) {
                        final taxAmt = (t.taxAmount.isFinite
                            ? t.taxAmount
                            : 0.0);
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${t.taxName} (${t.taxPercentage.toStringAsFixed(2)}%)',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    color: const Color(0xff6B7280),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                _formatCurrency(taxAmt),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                  color: const Color(0xff111827),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 10.h),
                    ],
                  );
                }),

                ...booking!.addOnDetails.map((a) {
                  if (a.taxes.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.addOnName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xff111827),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      ...a.taxes.map((t) {
                        final taxAmt = (t.taxAmount.isFinite
                            ? t.taxAmount
                            : 0.0);
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${t.taxName} (${t.taxPercentage.toStringAsFixed(2)}%)',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    color: const Color(0xff6B7280),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                _formatCurrency(taxAmt),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                  color: const Color(0xff111827),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 10.h),
                    ],
                  );
                }),

                ...booking!.serviceDetails.map((s) {
                  if (s.serviceTaxDetails.isEmpty)
                    return const SizedBox.shrink();
                  final isTablet = ScreenUtil().screenWidth > 600;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.serviceName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xff111827),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      ...s.serviceTaxDetails.map((t) {
                        final taxAmt = (t.taxAmount.isFinite
                            ? t.taxAmount
                            : 0.0);
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${t.taxName} (${t.taxPercentage.toStringAsFixed(2)}%)',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    color: const Color(0xff6B7280),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                _formatCurrency(taxAmt),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                  color: const Color(0xff111827),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 10.h),
                    ],
                  );
                }),

                for (final o in booking!.orderDetails)
                  for (final f in o.foodDetails)
                    if (f.taxes.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.foodName,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xff111827),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          ...f.taxes.map((t) {
                            final taxAmt = (t.taxAmount.isFinite
                                ? t.taxAmount
                                : 0.0);
                            final isTablet = ScreenUtil().screenWidth > 600;
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${t.taxName} (${t.taxPercentage.toStringAsFixed(2)}%)',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                        color: const Color(0xff6B7280),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(taxAmt),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      color: const Color(0xff111827),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          SizedBox(height: 10.h),
                        ],
                      ),
              ],
            ),
          ],

          SizedBox(height: 12.h),

          _sectionCard(
            title: "Grand Total Summary",
            totalAmount: _formatCurrency(subTotal),
            children: [
              _twoColumnRow("Total Room Charges", _formatCurrency(roomNet)),
              SizedBox(height: 8.h),
              _twoColumnRow("Extra Charges", _formatCurrency(extrasNet)),
              SizedBox(height: 8.h),
              _dashedSeparator(),
              SizedBox(height: 6.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Sub Total",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xff6B7280),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _formatCurrency(subTotal),
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xff1F2937),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8.r,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Total Charges for Stay",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xff1F2937),
                      ),
                    ),
                    Text(
                      _formatCurrency(grandTotal),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xff1FA155),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                _twoColumnRow(
                  "Payment Received",
                  paymentReceived == 0
                      ? _formatCurrency(paymentReceived)
                      : "- ${_formatCurrency(paymentReceived)}",
                ),

                // SizedBox(height: 6.h),
                // _twoColumnRow("Taxes", _formatCurrency(taxes)),
              ],
            ),
          ),

          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8.r,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Pending Amount",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff1F2937),
                  ),
                ),
                Text(
                  _formatCurrency(pending),
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xffEB5569),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required String totalAmount,
    required List<Widget> children,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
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
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: const Color(0xff111827),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                totalAmount,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: const Color(0xff111827),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),
          ...children,
        ],
      ),
    );
  }

  Widget _lineItem({required String title, required String amount}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xff374151),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xff111827),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _lineItemWithSubtitle({
    required String title,
    required String subtitle,
    required String amount,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: const Color(0xff111827),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  color: const Color(0xff6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          amount,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xff111827),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _twoColumnRow(String left, String right, {String? subtitle}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              left,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xff6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              right,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xff111827),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (subtitle != null) ...[
          SizedBox(height: 6.h),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              subtitle,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 11.sp,
                color: const Color(0xff6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _dividerThin() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Container(height: 1.h, color: const Color(0xffF3F4F6)),
    );
  }

  Widget _dashedSeparator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: DashedDivider(
        color: const Color(0xffE5E7EB),
        height: 1.h,
        dashWidth: 6.w,
        dashSpace: 4.w,
      ),
    );
  }
}

class DashedDivider extends StatelessWidget {
  final double height;
  final double dashWidth;
  final double dashSpace;
  final Color color;

  const DashedDivider({
    super.key,
    this.height = 1,
    this.dashWidth = 5,
    this.dashSpace = 3,
    this.color = Colors.black12,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            );
          }),
        );
      },
    );
  }
}
