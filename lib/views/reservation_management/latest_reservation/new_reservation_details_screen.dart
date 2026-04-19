import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../reservation_update_screen.dart';
import '../../../models/booking/new_getall_booking_response_model.dart';
import '../../../models/booking/update_pending_amount_model.dart';
import '../../../models/stay_view/stay_view_room_checkout_model.dart';
import '../../../providers/booking/new_getall_booking_provider.dart';
import '../../../providers/booking/update_pending_amount_provider.dart';
import '../../../providers/stay_view/stay_view_room_checkout.dart';
import '../../../widgets/custom/gradient_app_bar.dart';
import '../../../widgets/reservation_detail/guest_card.dart';
import 'booking_tab_screen.dart';
import 'new_add_payment_screen.dart';
import 'new_checkout_list_screen.dart';

class NewReservationDetailsScreen extends StatefulWidget {
  final NewBookingRoomMapItem? booking;
  final List<Map<String, dynamic>>? initialPaymentEntries;
  final bool canEditAndDelete;

  const NewReservationDetailsScreen({
    super.key,
    required this.booking,
    this.initialPaymentEntries,
    required this.canEditAndDelete,
  });

  @override
  State<NewReservationDetailsScreen> createState() =>
      _NewReservationDetailsScreenState();
}

class _NewReservationDetailsScreenState
    extends State<NewReservationDetailsScreen> {
  List<Map<String, dynamic>> paymentEntries = [];
  bool isKeyCardAssigned = true;
  late bool isActive;
  double _extraPaidTotal = 0.0;
  String _partialPaymentReason = '';
  late final TextEditingController payableAtPropertyController;
  late TextEditingController _pendingEditController;
  double _originalPending = 0.0;
  bool _isEditingPending = false;
  double _checkoutDiscount = 0.0;

  @override
  void initState() {
    super.initState();
    isActive = true;
    if (widget.initialPaymentEntries != null &&
        widget.initialPaymentEntries!.isNotEmpty) {
      double sum = 0.0;
      paymentEntries = widget.initialPaymentEntries!.map((e) {
        final amtText = (e['amount'] as String?) ?? '';
        final refText = (e['reference'] as String?) ?? '';
        final pm = e['paymentMethod'];

        double amountVal = 0.0;
        if (e.containsKey('amountValue')) {
          final v = e['amountValue'];
          if (v is num) {
            amountVal = v.toDouble();
          } else {
            amountVal = double.tryParse(v?.toString() ?? '') ?? 0.0;
          }
        } else {
          amountVal = double.tryParse(amtText.replaceAll(',', '')) ?? 0.0;
        }
        sum += amountVal;

        final amountCtrl = TextEditingController(
          text: _formatNumber(amountVal),
        );
        final refCtrl = TextEditingController(text: refText);
        return {
          'amountController': amountCtrl,
          'refController': refCtrl,
          'paymentMethod': pm,
          'otaPaymentStatus': e['otaPaymentStatus'],
        };
      }).toList();
      _extraPaidTotal = sum;
    } else {
      paymentEntries = [];
      _extraPaidTotal = 0.0;
    }

    payableAtPropertyController = TextEditingController(
      text: _formatNumber(widget.booking?.paidwithProperty ?? 0.0),
    );
    final basePending = widget.booking!.grandTotal - widget.booking!.totalPaid;

    _originalPending = basePending < 0 ? 0 : basePending;

    _pendingEditController = TextEditingController(
      text: _originalPending.toStringAsFixed(0),
    );
  }

  Future<void> _applyPendingUpdate() async {
    final provider = Provider.of<UpdatePendingAmountProvider>(
      context,
      listen: false,
    );

    final newPending =
        double.tryParse(_pendingEditController.text) ?? _originalPending;

    final payable = double.tryParse(
      payableAtPropertyController.text.replaceAll(',', '').trim(),
    );

    final model = UpdatePendingAmountModel(
      bookingRoomMapId: widget.booking!.bookRoomMapId,
      amount: newPending,
      paidWithProperty: payable!,
    );
    print("sorting${model.toJson()}");
    final ok = await provider.updatePendingAmount(model);

    if (ok) {
      ToastService.showSuccess(context, provider.successMessage ?? "Updated");

      final bookingProvider = Provider.of<RoomSeparatedBookingProvider>(
        context,
        listen: false,
      );

      await bookingProvider.fetchBookings();

      Navigator.of(context).pop();
    } else {
      ToastService.showError(context, provider.errorMessage ?? "Failed");
    }
  }

  String _formatNumber(double value) {
    try {
      final f = NumberFormat('#,##,##0.00', 'en_IN');
      return f.format(value);
    } catch (_) {
      return value.toStringAsFixed(2);
    }
  }

  bool get _isVipGuest {
    return widget.booking?.overAllBookingDetails?.isVipGuest == true;
  }

  @override
  void dispose() {
    payableAtPropertyController.dispose();
    _pendingEditController.dispose();
    for (final entry in paymentEntries) {
      try {
        entry['amountController']?.dispose();
        entry['refController']?.dispose();
      } catch (_) {}
    }
    super.dispose();
  }

  Future<void> _handleCheckout() async {
    if (widget.booking == null) return;

    final checkoutProvider = Provider.of<StayViewRoomCheckoutProvider>(
      context,
      listen: false,
    );
    final List<CheckoutPayment> payments = [];
    double sumNewPayments = 0.0;

    for (int i = 0; i < paymentEntries.length; i++) {
      final entry = paymentEntries[i];
      final TextEditingController? amountCtrl = entry['amountController'];
      final TextEditingController? refCtrl = entry['refController'];
      final dynamic method = entry['paymentMethod'];
      final int? selectedAccountId = entry['accountId'];
      final rawAmount = (amountCtrl?.text ?? '').trim();
      final sanitized = rawAmount.replaceAll(',', '');

      if (sanitized.isEmpty) {
        ToastService.showError(
          context,
          "Please enter amount for Payment ${i + 1}.",
        );
        return;
      }

      final parsed = double.tryParse(sanitized) ?? 0.0;
      if (parsed < 0.0) {
        ToastService.showError(
          context,
          "Please enter a valid amount for Payment ${i + 1}.",
        );
        return;
      }

      final refText = (refCtrl?.text ?? '').trim();
      final modeText = method?.toString() ?? 'Unknown';

      final otaType = entry['otaPaymentStatus'];

      String? otaPaymentStatus;
      if (modeText == "OTA") {
        if (otaType == "Prepaid with OTA" || otaType == "Paid at Hotel") {
          otaPaymentStatus = otaType;
        } else {
          otaPaymentStatus = null;
        }
      } else {
        otaPaymentStatus = null;
      }

      payments.add(
        CheckoutPayment(
          paymentMode: modeText,
          otaPaymentStatus: otaPaymentStatus,
          paymentReference: refText,
          paidAmount: parsed,
          bankAccountId: selectedAccountId,
        ),
      );

      sumNewPayments += parsed;
    }

    final booking = widget.booking!;
    final double previousPaid = booking.totalPaid;
    final double grandTotal = _computeGrandTotalWithOrders(booking)- _checkoutDiscount;
    final double balanceDue = grandTotal - previousPaid;

    const double eps = 0.01;

    if (!_isVipGuest) {
      // if (sumNewPayments + eps < balanceDue) {
      //   ToastService.showError(context, "Insufficient amount collected.");
      //   return;
      // }

      // if (sumNewPayments - balanceDue > eps) {
      //   ToastService.showError(context, "Amount exceeds balance due.");
      //   return;
      // }
    } else {
      print('VIP guest checkout - skipping payment validation');
    }

    final double combinedPaid = previousPaid + sumNewPayments;

    String paymentStatus;
    if (combinedPaid <= 0) {
      paymentStatus = 'not paid';
    } else if ((combinedPaid - grandTotal).abs() < eps ||
        combinedPaid >= grandTotal) {
      paymentStatus = 'paid';
    } else {
      paymentStatus = 'partial';
    }

    final checkoutModel = StayViewRoomCheckoutModel(
      payments: payments,
      reason: _partialPaymentReason,
      discount: _checkoutDiscount == 0 ? null : _checkoutDiscount,
      bookRoomMapId: widget.booking!.bookRoomMapId,
    );
    debugPrint(
      '[Details -> Checkout] checkoutModel = ${jsonEncode(checkoutModel.toJson())}',
    );
    final success = await checkoutProvider.stayViewRoomCheckout(checkoutModel);

    if (success && mounted) {
      ToastService.showSuccess(
        context,
        checkoutProvider.successMessage ?? 'Checkout completed successfully!',
      );
      final bookingProvider = Provider.of<RoomSeparatedBookingProvider>(
        context,
        listen: false,
      );
      bookingProvider.setFilters(bookingStatusId: [3]);
      await bookingProvider.fetchBookings();
      BackAction.goToDashboard;
      Navigator.of(context).popUntil((route) => route.isFirst);
      pushFast(context, NewCheckoutListScreen(), ms: 100);
    } else if (mounted) {
      ToastService.showError(
        context,
        checkoutProvider.errorMessage ?? 'Checkout failed!',
      );
    }
  }

  void _handleButtonPress() {
    print("Widget booking id ${widget.booking}");
    if (widget.booking == null) return;
    final status = widget.booking!.bookingStatus.toLowerCase();
    switch (status) {
      case 'reserved':
        pushFast(
          context,
          ReservationUpdatescreen(booking: widget.booking!),
          ms: 100,
        );
        return;
      case 'checkedin':
        final bool isPaymentDue =
            widget.booking!.totalPrice != widget.booking!.totalPaid;
        final bool showPaymentMethods =
            isPaymentDue &&
            widget.booking!.bookingStatus.toLowerCase() != 'reserved' &&
            widget.booking!.bookingStatus.toLowerCase() != 'checkedout';
        _showCheckoutConfirmation();
        return;
      case 'checkedout':
        break;
      default:
        break;
    }
  }

  void _showCheckoutConfirmation() {
    final isTablet = ScreenUtil().screenWidth > 600;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final theme = Theme.of(context);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          backgroundColor: Colors.white,
          elevation: 8,
          title: Text(
            'Confirm Checkout',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isTablet ? 8.sp : 18.sp,
              color: Colors.black87,
            ),
          ),
          content: Text(
            'Are you sure you want to checkout $_guestName?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: Colors.black54,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleCheckout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEB5569),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: const Text(
                'Checkout',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizingInfo = getDeviceType(MediaQuery.of(context).size);
    final isTablet = sizingInfo == DeviceScreenType.tablet;
    final checkoutProvider = Provider.of<StayViewRoomCheckoutProvider>(context);
    final hasBooking = widget.booking != null;
    final bookingStatus = hasBooking
        ? widget.booking!.bookingStatus.toLowerCase()
        : '';
    // final hasPendingAmount =
    //     !_isVipGuest &&
    //         _effectivePending > 0.01 &&
    //         _partialPaymentReason.trim().isEmpty;
    final bool hasPendingAmount = !_isVipGuest && _effectivePending > 0.01;

    final bool canCheckout = !_isVipGuest
        ? (_effectivePending <= 0.01 || _partialPaymentReason.trim().isNotEmpty)
        : true;

    print("has pending Amount $hasPendingAmount");

    return WillPopScope(
      onWillPop: () async {
        return await _confirmDiscardChanges();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        appBar: GradientAppBar(
          title: _guestName,
          onBack: () async {
            final shouldPop = await _confirmDiscardChanges();
            if (shouldPop) {
              Navigator.of(context).pop();
            }
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
              child: bookingStatus == 'checkedin'
                  ? Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: hasPendingAmount
                                ? () async {
                                    final result = await pushFast(context,
                                      NewAddPaymentScreen(
                                        booking: widget.booking,
                                        initialPaymentEntries: paymentEntries,
                                        initialPartialReason: _partialPaymentReason,
                                      ), ms: 100,
                                    );
                                    if (result != null) {
                                      final List<dynamic> paymentList = result["payments"] ?? [];
                                      final double discount = (result["discount"] as num?)?.toDouble() ?? 0.0;
                                      debugPrint(
                                        '[Details <- received] raw result = ${jsonEncode(result)}',
                                      );
                                      _checkoutDiscount = discount;
                                      for (final entry in paymentEntries) {
                                        try {
                                          entry['amountController']?.dispose();
                                          entry['refController']?.dispose();
                                        } catch (_) {}
                                      }

                                      final List<Map<String, dynamic>>
                                      newEntries = [];
                                      double newTotal = 0.0;

                                      String detectedReason = '';

                                      for (final e in paymentList) {
                                        if ((e['reason'] ?? '').toString().trim().isNotEmpty) {
                                          detectedReason = e['reason'].toString().trim();
                                        }
                                        double amountVal = 0.0;
                                        final accountId = e['accountId'];
                                        if (e.containsKey('amountValue')) {
                                          final v = e['amountValue'];
                                          if (v is num) {
                                            amountVal = v.toDouble();
                                          } else {
                                            amountVal = double.tryParse(v?.toString() ?? '',) ?? 0.0;
                                          }
                                        } else {
                                          final amtStr = (e['amount'] ?? '').toString();
                                          amountVal = double.tryParse(amtStr.replaceAll(',', ''),) ?? 0.0;
                                        }
                                        newTotal += amountVal;
                                        final amtController = TextEditingController(text: _formatNumber(amountVal),);
                                        final refController = TextEditingController(text: (e['reference'] ?? '').toString(),);
                                        final pm = e['paymentMethod'];
                                        debugPrint(
                                          '[Details <- mapped] amountValue=$amountVal paymentMethod=$pm reference=${refController.text}',
                                        );
                                        final otaStatus = e['otaPaymentStatus'];

                                        newEntries.add({
                                          "amountController": amtController,
                                          "refController": refController,
                                          "paymentMethod": pm,
                                          "otaPaymentStatus": otaStatus,
                                          "accountId": accountId,
                                        });
                                      }
                                      _partialPaymentReason = detectedReason;
                                      paymentEntries = newEntries;
                                      _extraPaidTotal = newTotal;

                                      setState(() {});
                                    }
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              backgroundColor: hasPendingAmount
                                  ? const Color(0xFFEDEDED)
                                  : Colors.grey.shade300,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: Text(
                              "Add Payment",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: hasPendingAmount
                                    ? const Color(0xff1D242E)
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        if (widget.canEditAndDelete) SizedBox(width: 12.w),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                checkoutProvider.isLoading || !canCheckout
                                ? null
                                : _handleButtonPress,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              backgroundColor: _getButtonColor(),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              elevation: 0,
                            ),
                            child: checkoutProvider.isLoading
                                ? SizedBox(
                                    width: 20.w,
                                    height: 20.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    _getButtonText(),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: _getButtonText().isNotEmpty
                          ? ElevatedButton(
                              onPressed: checkoutProvider.isLoading
                                  ? null
                                  : _handleButtonPress,
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  vertical: isTablet ? 8.h : 12.h,
                                ),
                                backgroundColor: _getButtonColor(),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                elevation: 0,
                              ),
                              child: checkoutProvider.isLoading
                                  ? SizedBox(
                                      width: 20.w,
                                      height: 20.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Text(
                                      _getButtonText(),
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            )
                          : SizedBox.shrink(),
                    ),
            ),
          ),
        ),
        body: widget.booking == null
            ? _buildErrorState(isTablet)
            : GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: ListView(
                  children: [
                    newGuestCard(
                      booking: widget.booking,
                      avatarLetter: _guestAvatarLetter,
                      guestName: _guestName,
                      summary: _guestSummary,
                      isTablet: isTablet,
                      context: context,
                      onEdit: () {},
                    ),
                    SizedBox(height: 8.h),
                    newGuestDetailsCard(
                      booking: widget.booking,
                      avatarLetter: _guestAvatarLetter,
                      guestName: _guestName,
                      summary: _guestSummary,
                      isTablet: isTablet,
                      context: context,
                      extraPaidAmount: _localPaymentSum,
                      checkoutDiscount: _checkoutDiscount,
                      payableAtPropertyController: payableAtPropertyController,
                      pendingController: _pendingEditController,
                      isEditingPending: _isEditingPending,
                      onEditPending: () {
                        setState(() {
                          _isEditingPending = true;
                        });
                      },
                      onApplyPending: () async {
                        await _applyPendingUpdate();
                      },
                      onEdit: () {},
                      onCancelPending: () {
                        setState(() {
                          _isEditingPending = false;
                        });
                      },
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: BookingTabsScreen(
                        booking: widget.booking,
                        extraPaid: _localPaymentSum,
                        extraPaidAmount: _localPaymentSum,
                        checkoutDiscount: _checkoutDiscount,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  bool get _hasUnsavedPayments {
    if (widget.booking == null) return false;
    if (widget.booking!.bookingStatus.toLowerCase() != 'checkedin')
      return false;
    return _extraPaidTotal > 0.0;
  }

  Future<bool> _confirmDiscardChanges() async {
    if (!_hasUnsavedPayments) {
      return true;
    }
    final isTablet = ScreenUtil().screenWidth > 600;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          backgroundColor: Colors.white,
          title: Text(
            'Discard payment?',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'You have entered payment details that are not saved. If you go back now, they will be lost.',
            style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(
                'Discard',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Stay',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  double _computeGrandTotalWithOrders(NewBookingRoomMapItem b) {
    int nights = 0;
    try {
      nights = b.checkOutDate.difference(b.checkInDate).inDays;
    } catch (_) {
      nights = 1;
    }
    if (nights <= 0) nights = 1;

    final roomNet = (b.basePrice.clamp(0.0, double.infinity)) * nights;

    final addonsNet = b.addOnDetails.fold<double>(
      0.0,
      (sum, a) => sum + a.basedPrice,
    );

    final packagesNet = b.packageDetails.fold<double>(0.0, (sum, p) {
      final taxSum = p.taxes.fold<double>(
        0.0,
        (s, t) => s + (t.taxAmount.isFinite ? t.taxAmount : 0.0),
      );
      final net = (p.totalPrice - taxSum).clamp(0.0, double.infinity);
      return sum + net;
    });

    final servicesNet = b.serviceDetails.fold<double>(0.0, (sum, s) {
      final qty = s.quantity <= 0 ? 1 : s.quantity;
      final net = s.basePrice * qty;
      return sum + net;
    });

    double ordersNet = 0.0;
    for (final o in b.orderDetails) {
      for (final f in o.foodDetails) {
        final qty = f.quantity <= 0 ? 1 : f.quantity;
        final base =
            (f.discountedPrice > 0 ? f.discountedPrice : f.price) * qty;
        ordersNet += base;
      }
    }

    final extrasNet = addonsNet + packagesNet + servicesNet;

    double taxes = 0.0;
    for (final t in b.taxes) {
      taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
    }
    for (final a in b.addOnDetails) {
      for (final t in a.taxes) {
        taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
      }
    }
    for (final p in b.packageDetails) {
      for (final t in p.taxes) {
        taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
      }
    }
    for (final s in b.serviceDetails) {
      for (final t in s.serviceTaxDetails) {
        taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
      }
    }
    for (final o in b.orderDetails) {
      for (final f in o.foodDetails) {
        for (final t in f.taxes) {
          taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
        }
      }
    }

    final subTotal = roomNet + extrasNet + ordersNet;
    final grand = (subTotal + taxes).clamp(0.0, double.infinity);
    return grand;
  }

  double get _localPaymentSum => _extraPaidTotal;

  double get _effectivePending {
    if (widget.booking == null) return 0.0;
    if (_isVipGuest) return 0.0;

    final room = widget.booking!;

    final double pending =
        room.grandTotal -
            _checkoutDiscount -
            (room.totalPaid + _localPaymentSum);

    return pending <= 0.0 ? 0.0 : pending;
  }

  String _getButtonText() {
    if (widget.booking == null) return 'View Details';

    final status = widget.booking!.bookingStatus.toLowerCase();

    switch (status) {
      case 'reserved':
        return 'Check-In';
      case 'checkedin':
        return 'Check-Out';
      case 'checkedout':
        return '';
      default:
        return '';
    }
  }

  Color _getButtonColor() {
    if (widget.booking == null) return const Color(0xFF75985E);

    final status = widget.booking!.bookingStatus.toLowerCase();

    switch (status) {
      case 'reserved':
        return const Color(0xFF75985E);
      case 'checkedin':
        return const Color(0xFF75985E);
      case 'checkedout':
        return const Color(0xFF75985E);
      default:
        return const Color(0xFF75985E);
    }
  }

  String get _guestName {
    final name =
        widget.booking?.customerDetailDto.name ??
        widget.booking?.customerDetailDto.customerName;
    if (name == null || name.trim().isEmpty) return 'Guest';
    return name;
  }

  String get _guestAvatarLetter {
    return _guestName.isNotEmpty
        ? _guestName.substring(0, 1).toUpperCase()
        : 'G';
  }

  String get _guestSummary {
    if (widget.booking == null) return 'No details';
    return '${widget.booking!.noOfAdult} Adults, ${widget.booking!.noOfChild} Children';
  }

  Widget _buildErrorState(bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 50.sp),
          SizedBox(height: 16.h),
          Text(
            'No booking data available',
            style: TextStyle(
              fontSize: isTablet ? 16.sp : 14.sp,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  void showAutomationStatusDialog(BuildContext context) {
    bool guestKeycardActive = true;
    bool powerOn = true;
    final isTablet = ScreenUtil().screenWidth > 600;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              backgroundColor: Colors.white,
              insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Automation Status",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Image.asset(
                            'assets/images/oneclose.png',
                            width: isTablet ? 20.w : 22.w,
                            height: isTablet ? 20.h : 22.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/settings.png',
                          width: isTablet ? 30.w : 40.w,
                          height: isTablet ? 30.h : 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Power ON",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Guest Keycard detected in power slot.",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/keycard.png',
                          width: 40.w,
                          height: 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Guest Keycard Active",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Last Scanned : 10:12 AM",
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/tv.png',
                          width: isTablet ? 30.w : 40.w,
                          height: isTablet ? 30.h : 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "TV ON",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "TV is powered on through guest keycard.",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

Widget dottedSeparator() {
  return SizedBox(
    height: 2.h,
    child: LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 8.0;
        const dashSpace = 5.0;
        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: List.generate(count, (_) {
            return Container(
              width: dashWidth,
              height: 1.h,
              decoration: BoxDecoration(
                color: const Color(0xFFEDEDED),
                borderRadius: BorderRadius.circular(2.r),
              ),
            );
          }),
        );
      },
    ),
  );
}
