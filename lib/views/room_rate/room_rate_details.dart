import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';

import '../../models/updaterate/update_rate_model.dart';
import '../../providers/updaterate/update_rate_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class RoomRateDetails extends StatefulWidget {
  final UpdateRateResponse? room;
  final DateTime selectedDate;

  const RoomRateDetails({super.key, this.room, required this.selectedDate});

  @override
  State<RoomRateDetails> createState() => _RoomRateDetailsState();
}

class _RoomRateDetailsState extends State<RoomRateDetails> {
  final TextEditingController _currentPriceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _reasonForChangeController =
      TextEditingController();
  final TextEditingController dateController = TextEditingController();
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.selectedDate;

    dateController.text =
        "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";

    _setCurrentPrice();
  }

  void _setCurrentPrice() {
    final updateRateProvider = Provider.of<UpdateRateProvider>(
      context,
      listen: false,
    );

    // Get the price for the selected date
    final price = updateRateProvider.getPriceForRoomTypeAndDate(
      widget.room?.roomTypeId ?? 0,
      selectedDate!,
    );

    // Get discount for the selected date
    final discount = updateRateProvider.getDiscountForRoomTypeAndDate(
      widget.room?.roomTypeId ?? 0,
      selectedDate!,
    );

    // Set current price
    _currentPriceController.text = price.toStringAsFixed(0);

    // Set discount if available
    if (discount > 0) {
      _discountController.text = discount.toStringAsFixed(0);
    }
  }

  Future<void> _saveRoomRate() async {
    // Validate inputs
    if (_currentPriceController.text.isEmpty) {
      ToastService.showError(context, "Please enter current price");

      return;
    }

    if (selectedDate == null) {
      ToastService.showError(context, "Please select effective date");

      return;
    }

    final newPrice = double.tryParse(_currentPriceController.text);
    if (newPrice == null) {
      ToastService.showError(context, "Please enter a valid price");

      return;
    }

    final discountPercentage = double.tryParse(_discountController.text) ?? 0.0;

    final updateRateProvider = Provider.of<UpdateRateProvider>(
      context,
      listen: false,
    );

    setState(() {});

    try {
      // Call the API
      final success = await updateRateProvider.updateRoomRate(
        roomTypeId: widget.room?.roomTypeId ?? 0,
        price: newPrice,
        date: selectedDate!,
        discountPercentage: discountPercentage,
      );

      if (success) {
        ToastService.showSuccess(context, "Room rate updated successfully!");

        await updateRateProvider.fetchAllUpdateRates();
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } else {
        ToastService.showError(
          context,
          updateRateProvider.errorMessage ?? "Failed to update room rate",
        );
      }
    } catch (e) {
      ToastService.showError(context, "An error occurred: $e");
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final updateRateProvider = Provider.of<UpdateRateProvider>(context);
    bool isTablet = ScreenUtil().screenWidth > 600;
    final currentDisplayPrice = updateRateProvider.getPriceForRoomTypeAndDate(
      widget.room?.roomTypeId ?? 0,
      selectedDate!,
    );

    final basePriceForDisplay = updateRateProvider.getBasePriceForDisplay(
      widget.room?.roomTypeId ?? 0,
      selectedDate!,
    );

    final hasModifiedRate = updateRateProvider.hasModifiedRateOnDate(
      widget.room?.roomTypeId ?? 0,
      selectedDate!,
    );

    return Scaffold(
      backgroundColor: Color(0xFFF4F5F4),
      appBar: const GradientAppBar(title: "Edit Room Rate", showHelper: false),
      bottomNavigationBar: Container(
        height: isTablet ? 30.h : 40.h,
        margin: EdgeInsets.symmetric(
          horizontal: 14.w,
          vertical: isTablet ? 10.h : 14.h,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF75985E),
          borderRadius: BorderRadius.circular(8.r),
        ),
        width: double.infinity,
        child: TextButton(
          onPressed: () async {
            await _saveRoomRate();
          },
          child: Text(
            "Save",
            style: TextStyle(
              color: Colors.white,
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(isTablet ? 6.sp : 8.sp),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.h),

              Text(
                "Edit Room Rate – ${widget.room?.roomTypeName ?? ''}",
                style: TextStyle(
                  color: Color(0xFF383A41),
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 10.h),

              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: isTablet ? 8.h : 10.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      "assets/images/sample_item.png",
                      height: isTablet ? 28.h : 35.h,
                      width: isTablet ? 28.w : 35.w,
                    ),
                    SizedBox(width: 5.w),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.room?.roomTypeName ?? '',
                          style: TextStyle(
                            color: Color(0xFF383A41),
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Base Price: ",
                              style: TextStyle(
                                color: Color(0xFF6F7176),
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '₹ ${basePriceForDisplay.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: Color(0xFF475CB2),
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (hasModifiedRate)
                              Padding(
                                padding: EdgeInsets.only(left: 8.w),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.w,
                                    vertical: 2.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4.r),
                                    border: Border.all(
                                      color: Colors.orange,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Text(
                                    "Modified",
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontSize: isTablet ? 7.sp : 10.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildHypenLabeledField(
                      "Current Price",
                      "--Enter Current Price--",
                      readOnly: false,
                      controller: _currentPriceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      hintImagePath: "assets/images/opening_balance.png",
                      suffixIcon: Container(
                        height: isTablet ? 8.sp : 12.sp,
                        width: isTablet ? 8.sp : 12.sp,
                        child: Image.asset(
                          "assets/images/greenarrow.png",
                          height: isTablet ? 8.sp : 12.sp,
                          width: isTablet ? 8.sp : 12.sp,
                        ),
                      ),
                    ),

                    buildHypenLabeledField(
                      "Discount (%)",
                      "--Enter Discount (%)--",
                      controller: _discountController,
                      hintImagePath: "assets/images/discount_green.png",
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ), // Allow digits and one dot
                      ],
                      onChanged: (value) {
                        if (value.isEmpty) return;
                        final numValue = double.tryParse(value);
                        if (numValue != null) {
                          if (numValue < 0) {
                            _discountController.text = '0';
                            _discountController.selection =
                                TextSelection.collapsed(offset: 1);
                          } else if (numValue > 100) {
                            _discountController.text = '100';
                            _discountController.selection =
                                TextSelection.collapsed(offset: 3);
                          }
                        }
                      },
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),

                    Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: Image.asset(
                            "assets/images/purdate.png",
                            height: isTablet ? 14.h : 18.h,
                            width: isTablet ? 14.w : 18.w,
                          ),
                        ),
                        Expanded(
                          child: buildHyphenDatePickerFieldFutureDates(
                            context: context,
                            label: "Effective Dates",
                            value: selectedDate,
                            controller: dateController,
                            onChanged: (picked) {
                              setState(() {
                                selectedDate = picked;
                                dateController.text =
                                    "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                _setCurrentPrice();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Room for Change",
                      style: TextStyle(
                        color: Color(0xFF383A41),
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      height: isTablet ? 80.h : 100.h,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: TextField(
                        controller: _reasonForChangeController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "e.g., \"Festival offer\"",
                          hintStyle: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF666666),
                          ),
                        ),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPriceController.dispose();
    _discountController.dispose();
    _reasonForChangeController.dispose();
    dateController.dispose();
    super.dispose();
  }
}
