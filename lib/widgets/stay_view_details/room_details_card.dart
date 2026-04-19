import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/account/account_list_model.dart';
import '../../models/payment_method/payment_method_model.dart';
import '../../models/record_payment/add_payment_request_model.dart';
import '../../models/stay_view/stay_view_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/payment_method/payment_method_provider.dart';
import '../../providers/record_payment/add_payment_provider.dart';
import '../new_label_fields.dart';

const String designImageLocalPath = '/mnt/data/Frame 2121455022.png';

class RoomDetailsCard extends StatelessWidget {
  final RoomDetail room;
  final RoomType roomType;

  const RoomDetailsCard({
    super.key,
    required this.room,
    required this.roomType,
  });

  @override
  Widget build(BuildContext context) {
    final reservation = room.reservation;
    final roomDetail = reservation?.roomDetail;
    final adultCount = roomDetail?.noOfAdult ?? 0;
    final childCount = roomDetail?.noOfChild ?? 0;
    final primaryGuest = reservation?.customerDetailDto;
    final checkIn = roomDetail?.checkInDate;
    final checkOut = roomDetail?.checkOutDate;
    final int nights = (checkIn != null && checkOut != null)
        ? _calculateNights(checkIn, checkOut)
        : 0;
    final nightsText = nights == 1 ? 'Night' : 'Nights';

    final details = roomType.styViwRoomDetails;
    // final isVipGuest = details.any(
    //   (e) => e.reservation?.overAllBookingDetails.isVipGuest == true,
    // );
    final isVipGuest =
        room.reservation?.overAllBookingDetails.isVipGuest ?? false;

    // final nights = (roomDetail != null)
    //     ? _calculateNights(roomDetail.checkInDate, roomDetail.checkOutDate)
    //     : 0;
    final price = roomDetail?.basePrice;
    final displayPrice = price != null ? '₹${price.toStringAsFixed(0)}' : 'N/A';

    final source = reservation?.overAllBookingDetails.source ?? 'N/A';

    final noOfDays = reservation?.overAllBookingDetails.noOfDays;
    // final nights = noOfDays != null
    //     ? '$noOfDays ${noOfDays == 1 ? 'Night' : 'Nights'}'
    //     : '-';

    final dateFormatter = DateFormat('MMM d, yyyy');
    final timeFormatter = DateFormat('h:mm a');
    final bool isTablet = ScreenUtil().screenWidth > 600;

    String _displayRoomType(RoomDetail room, RoomBookingDetail? roomDetail) {
      if (roomDetail?.roomTypeName.isNotEmpty == true) {
        return roomDetail!.roomTypeName;
      }
      if (roomType.roomTypeName.isNotEmpty) {
        return roomType.roomTypeName;
      }
      return room.roomNumber;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    'Stay Information',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 9.w,
                    vertical: isTablet ? 3.h : 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(room),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 5.w,
                        height: 5.w,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        _getStatusText(room),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 7.sp : 8.5.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 7.h),

            if (roomDetail?.bookingCode != null &&
                roomDetail!.bookingCode.isNotEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(isTablet ? 8.r : 10.r),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF6F0), Color(0xFFFFFFFF)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confirmation #:',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Color(0xFFB55A2E),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      roomDetail.bookingCode,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),

            SizedBox(height: 10.h),

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    width: isTablet ? 30.w : 45.w,
                    height: isTablet ? 30.w : 38.h,
                    color: Colors.grey[200],
                    child: _buildThumbnail(room.images),
                  ),
                ),

                SizedBox(width: 10.w),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // '${room.roomNumber} — ${_getRoomType(room)}',
                        _displayRoomType(room, roomDetail),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w900,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/persons.png',
                            height: isTablet ? 10.h : 12.h,
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              _occupantText(adultCount, childCount),
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 10.sp,
                                color: const Color(0xFF7D7D7D),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F4),
                    borderRadius: BorderRadius.circular(isTablet ? 4.r : 7.r),
                  ),
                  child: Text(
                    room.roomNumber,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            if (roomDetail != null)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(6.w),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Check In',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF475CB2),
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      dateFormatter.format(
                                        roomDetail.checkInDate,
                                      ),
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      timeFormatter
                                          .format(roomDetail.checkInDate)
                                          .toLowerCase(),
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (roomDetail.bookingStatus == "CheckedIn" &&
                                  !isVipGuest &&
                                  !room.roomStatus.contains("Clean"))
                                InkWell(
                                  onTap: () async {
                                    final result = await showSalesUpdateSheet(context, roomDetail);

                                    if (result == true && context.mounted) {
                                      Navigator.pop(context, true);
                                    }
                                  },
                                  child: Container(
                                    height: 22.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xff75985E),
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Add Payments",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 8.5.sp,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(8.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Check Out',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF475CB2),
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                dateFormatter.format(roomDetail.checkOutDate),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                timeFormatter
                                    .format(roomDetail.checkOutDate)
                                    .toLowerCase(),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            SizedBox(height: 2.h),

            // if (nights > 0 || source.isNotEmpty)
            Row(
              children: [
                Container(
                  width: isTablet ? 18.w : 25.w,
                  height: isTablet ? 18.w : 25.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E6),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/moon.png',
                      width: isTablet ? 14.w : 18.w,
                      height: isTablet ? 14.w : 18.w,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  '$nights $nightsText',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xff1F2937),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (source.isNotEmpty)
                  Row(
                    children: [
                      Container(
                        width: isTablet ? 12.sp : 18.w,
                        height: isTablet ? 12.sp : 18.w,
                        child: Image.asset('assets/images/mobile_icon.png'),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        source,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(List<RoomImage> roomImages) {
    final imageUrls = roomImages
        .map((e) => e.imagePath)
        .where((p) => p != null && p.isNotEmpty)
        .toList();

    if (imageUrls.isEmpty) {
      try {
        final file = File(designImageLocalPath);
        if (file.existsSync()) {
          return Image.file(
            file,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          );
        }
      } catch (_) {}
      return Image.asset(
        'assets/images/roomdetails.png',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    final imageUrl = imageUrls.first;
    return Image.network(
      '${BaseUrl.imageUrl}$imageUrl',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, st) {
        return Image.asset(
          'assets/images/roomdetails.png',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        );
      },
    );
  }

  String _occupantText(int adults, int children) {
    final parts = <String>[];
    if (adults > 0) parts.add('$adults Adult${adults > 1 ? 's' : ''}');
    if (children > 0) parts.add('$children Child${children > 1 ? 'ren' : ''}');
    return parts.isEmpty ? 'Guest' : parts.join(', ');
  }

  Color _getStatusColor(RoomDetail room) {
    final status = room.roomStatus.trim().toLowerCase();
    if (status.contains('available') || status.contains('clean')) {
      return const Color(0xFF2E7D32);
    } else if (status.contains('occupied')) {
      return const Color(0xFF0066CC);
    } else if (status.contains('maintenance')) {
      return const Color(0xFFCC8500);
    } else if (status.contains('dirty')) {
      return const Color(0xFFD32F2F);
    } else if (status.contains('reserved')) {
      return const Color(0xFF7B1FA2);
    } else {
      return const Color(0xFF475CB2);
    }
  }

  String _getStatusText(RoomDetail room) {
    final status = room.roomStatus.trim().toLowerCase();
    if (status.contains('clean') || status.contains('available')) {
      return 'Available';
    } else if (status.contains('occupied')) {
      return 'Occupied';
    } else if (status.contains('maintenance')) {
      return 'Maintenance';
    } else if (status.contains('dirty')) {
      return 'Dirty';
    } else if (status.contains('reserved')) {
      return 'Reserved';
    } else {
      return 'N/A';
    }
  }

  int _calculateNights(DateTime checkIn, DateTime checkOut) {
    final start = DateTime(checkIn.year, checkIn.month, checkIn.day);
    final end = DateTime(checkOut.year, checkOut.month, checkOut.day);
    final days = end.difference(start).inDays;
    return days < 0 ? 0 : days;
  }
}

Future<bool?> showSalesUpdateSheet(
  BuildContext context,
  RoomBookingDetail booking,
) async {
  final bool isTablet = ScreenUtil().screenWidth > 600;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController referenceController = TextEditingController();

  int? selectedPaymentMethodId;
  PaymentMethodItem? selectedPaymentMethod;
  AccountModel? selectedAccount;
  int? selectedAccountId;
  String? _amountErrorText;

  final double baseGrandTotal = booking.grandTotal;
  final double totalPaid = booking.totalPaid;
  double orderExtraTotal = 0.0;

  for (final order in booking.orderDetails) {
    for (final food in order.foodDetails) {
      final double unitBase =
          (food.discountedPrice != null && food.discountedPrice! > 0)
          ? food.discountedPrice!
          : food.price;

      final double lineBase = unitBase * food.quantity;
      double lineTax = 0.0;

      for (final tax in food.taxes) {
        lineTax += lineBase * (tax.taxPercentage / 100);
      }

      orderExtraTotal += (lineBase + lineTax);
    }
  }

  final double pendingAmount = (baseGrandTotal + orderExtraTotal - totalPaid)
      .clamp(0, double.infinity);

  Provider.of<PaymentMethodProvider>(
    context,
    listen: false,
  ).fetchPaymentMethods(statusType: "active");

  return await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          bool _requiresBankAccount(PaymentMethodItem? method) {
            final code = method?.name
                ?.replaceAll(" ", "")
                .toLowerCase();

            return code == "card" ||
                code == "paytm" ||
                code == "upi" ||
                code == "pos" ||
                code == "pos-indianbank";
          }

          final bool shouldShowAccountDropdown =
          _requiresBankAccount(selectedPaymentMethod);

          return Consumer<AddPaymentProvider>(
            builder: (context, paymentProvider, _) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(10.r),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 10.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Record Payment",
                                style: AppTextStyles.baseTextStyle().copyWith(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Image.asset(
                                  'assets/images/close.png',
                                  width: isTablet ? 15.w : 21.w,
                                  height: isTablet ? 15.h : 21.h,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          buildLabelField(
                            label:
                                "Payment Amount (Max: ₹${pendingAmount.toStringAsFixed(2)})",
                            hint: "Enter amount",
                            controller: amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            prefixIcon: const Icon(
                              Icons.currency_rupee,
                              size: 20,
                            ),
                            errorText: _amountErrorText,
                            onChanged: (value) {
                              if (value.isEmpty) return;
                              final entered = double.tryParse(value);
                              if (entered != null && entered > pendingAmount) {
                                amountController.text = pendingAmount
                                    .toStringAsFixed(2);
                                amountController.selection =
                                    TextSelection.fromPosition(
                                      TextPosition(
                                        offset: amountController.text.length,
                                      ),
                                    );
                                setState(() {
                                  _amountErrorText =
                                      "Amount cannot exceed pending balance";
                                });
                              } else {
                                setState(() => _amountErrorText = null);
                              }
                            },
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              Expanded(
                                child: Consumer<PaymentMethodProvider>(
                                  builder: (context, pmProvider, _) {
                                    final methods =
                                        pmProvider.activePaymentMethods;

                                    return buildNewDropdown<int>(
                                      label: 'Payment Method',
                                      hint: 'Select Method',
                                      value: selectedPaymentMethodId,
                                      items: methods
                                          .map((m) => m.paymentMethodId)
                                          .toList(),
                                      onChanged: (val) {
                                        final method = methods.firstWhere(
                                          (m) => m.paymentMethodId == val,
                                        );
                                        setState(() {
                                          selectedPaymentMethodId = val;
                                          selectedPaymentMethod = method;
                                          selectedAccountId = null;
                                        });
                                      },
                                      getItemLabel: (id) => methods
                                          .firstWhere(
                                            (m) => m.paymentMethodId == id,
                                          )
                                          .name,
                                    );
                                  },
                                ),
                              ),
                              if (selectedPaymentMethodId != null)
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: 8.w,
                                    top: 22.h,
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedPaymentMethodId = null;
                                        selectedPaymentMethod = null;
                                        selectedAccountId = null;
                                        referenceController.clear();
                                      });
                                    },
                                    child: Icon(
                                      Icons.clear,
                                      size: isTablet ? 10.sp : 18.sp,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (shouldShowAccountDropdown) ...[
                            SizedBox(height: 10.h),
                            Consumer<AccountsListProvider>(
                              builder: (context, accountProvider, _) {
                                final activeAccounts = accountProvider.accounts
                                    .where((a) => a.status == true)
                                    .toList();

                                return buildNewDropdown<AccountModel>(
                                  label: 'By Account',
                                  hint: 'Select Account',
                                  value: selectedAccount,
                                  items: activeAccounts,
                                  onChanged: (acc) {
                                    setState(() {
                                      selectedAccount = acc;
                                      selectedAccountId = acc?.accountId;
                                    });
                                  },
                                  getItemLabel: (acc) {
                                    final nick = acc.bankNickName?.trim();
                                    return nick == null || nick.isEmpty
                                        ? acc.bankAccountNo
                                        : "${acc.bankAccountNo} ($nick)";
                                  },
                                );
                              },
                            )
                            // Consumer<AccountsListProvider>(
                            //   builder: (context, accountProvider, _) {
                            //     final activeAccounts = accountProvider.accounts
                            //         .where((a) => a.status == true)
                            //         .toList();
                            //
                            //     return buildNewDropdown<int>(
                            //       label: 'By Account',
                            //       hint: 'Select Account',
                            //       value: selectedAccountId,
                            //       items: activeAccounts
                            //           .map((a) => a.accountId)
                            //           .toList(),
                            //       onChanged: (val) =>
                            //           setState(() => selectedAccountId = val),
                            //       getItemLabel: (id) => activeAccounts
                            //           .firstWhere((a) => a.accountId == id)
                            //           .bankName,
                            //     );
                            //   },
                            // ),
                          ],
                          SizedBox(height: 10.h),
                          buildLabelField(
                            label: "Payment Reference",
                            hint: "Enter reference / transaction ID",
                            controller: referenceController,
                            isRequired: false,
                          ),

                          SizedBox(height: 16.h),

                          ElevatedButton(
                            onPressed: paymentProvider.isLoading
                                ? null
                                : () async {
                                    if (amountController.text.isEmpty) {
                                      ToastService.showError(
                                        context,
                                        "Please enter amount",
                                      );
                                      return;
                                    }

                                    if (selectedPaymentMethodId == null) {
                                      ToastService.showError(
                                        context,
                                        "Please select payment method",
                                      );
                                      return;
                                    }

                                    if (shouldShowAccountDropdown &&
                                        selectedAccountId == null) {
                                      ToastService.showError(
                                        context,
                                        "Please select bank account",
                                      );
                                      return;
                                    }

                                    final amount = double.tryParse(
                                      amountController.text,
                                    );
                                    if (amount == null || amount <= 0) {
                                      ToastService.showError(
                                        context,
                                        "Invalid amount",
                                      );
                                      return;
                                    }

                                    final request = AddPaymentRequestModel(
                                      bookingRoomMapId: booking.bookRoomMapId,
                                      paymentDetails: [
                                        PaymentDetailModel(
                                          amount: amount,
                                          paymentType:
                                              selectedPaymentMethod!.name,
                                          otaPaymentStatus:
                                              selectedPaymentMethod!.code ==
                                                  "OTA"
                                              ? "Prepaid with OTA"
                                              : null,
                                          paymentReference:
                                              referenceController
                                                  .text
                                                  .isNotEmpty
                                              ? referenceController.text
                                              : null,
                                          accountId: selectedAccountId,
                                        ),
                                      ],
                                    );

                                    final success = await paymentProvider
                                        .addPayment(request);

                                    if (success && context.mounted) {
                                      ToastService.showSuccess(
                                        context,
                                        "Payment recorded successfully!",
                                      );

                                      Navigator.pop(context, true);
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff75985E),
                              minimumSize: Size(
                                double.infinity,
                                isTablet ? 28.h : 37.h,
                              ),
                            ),
                            child: Text(
                              "Record Payment",
                              style: AppTextStyles.baseTextStyle().copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          SizedBox(height: 10.h),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}
