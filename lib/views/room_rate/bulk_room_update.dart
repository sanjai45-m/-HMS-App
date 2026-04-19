import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';

import '../../models/updaterate/update_rate_model.dart';
import '../../providers/updaterate/update_rate_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class ApplyBulkRoomRateUpdate extends StatefulWidget {
  final List<UpdateRateResponse> updateRateResponse;
  const ApplyBulkRoomRateUpdate({super.key, required this.updateRateResponse});

  @override
  State<ApplyBulkRoomRateUpdate> createState() =>
      _ApplyBulkRoomRateUpdateState();
}

class _ApplyBulkRoomRateUpdateState extends State<ApplyBulkRoomRateUpdate> {
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  bool get isTablet => ScreenUtil().screenWidth > 600;

  List<DateTime?> selectedDates = [];
  String? selectedModificationRule;
  bool _isLoading = false;

  void _openCalendarDialog(BuildContext context) async {
    final config = CalendarDatePicker2WithActionButtonsConfig(
      calendarType: CalendarDatePicker2Type.range,
      firstDate: DateTime.now(),
      selectedDayHighlightColor: const Color(0xFF75985E),
      dayTextStyle: const TextStyle(color: Colors.black),
      weekdayLabelTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      controlsTextStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        color: Color(0xFF75985E),
      ),
      okButton: Text(
        'OK',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: const Color(0xFF75985E),
          fontSize: isTablet ? 8.sp : 13.sp,
        ),
      ),
      cancelButton: Text(
        'CANCEL',
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: Colors.grey[700],
          fontSize: isTablet ? 8.sp : 13.sp,
        ),
      ),
    );

    final values = await showDialog<List<DateTime?>>(
      context: context,
      builder: (_) => Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Material(
            elevation: 10,
            color: Colors.white,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 300.w : 340.w,
                maxHeight: 440.h,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: CalendarDatePicker2WithActionButtons(
                    config: config,
                    value: selectedDates,
                    onOkTapped: () => Navigator.pop(context, selectedDates),
                    onCancelTapped: () => Navigator.pop(context, null),
                    onValueChanged: (dates) => selectedDates = dates,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (values != null && values.isNotEmpty) {
      setState(() {
        if (values.length > 1 && values[0] != null && values[1] != null) {
          final difference = values[1]!.difference(values[0]!).inDays;
          if (difference >= 7) {
            values[1] = values[0]!.add(const Duration(days: 6));

            ToastService.show(
              context: context,
              message: "The date range cannot be more than 7 days.",
              imagePath: "assets/images/warning.png",
            );
          }
        } else if (values.length == 1 && values[0] != null) {
          values.add(values[0]!.add(const Duration(days: 6)));
        }
        selectedDates = values;

        if (selectedDates.isNotEmpty && selectedDates[0] != null) {
          String formattedRange =
              '${selectedDates[0]!.day}/${selectedDates[0]!.month}/${selectedDates[0]!.year}';
          if (selectedDates.length > 1 && selectedDates[1] != null) {
            formattedRange +=
                ' - ${selectedDates[1]!.day}/${selectedDates[1]!.month}/${selectedDates[1]!.year}';
          }
          dateController.text = formattedRange;
        }
      });
    }
  }

  late List<bool> isSelected;

  @override
  void initState() {
    super.initState();
    // Initialize the isSelected list based on the length of the response
    isSelected = List.generate(widget.updateRateResponse.length, (_) => false);
  }

  Future<void> _applyBulkUpdate() async {
    // Validate inputs
    if (selectedDates.length < 2 ||
        selectedDates[0] == null ||
        selectedDates[1] == null) {
      ToastService.show(
        context: context,
        message: "Please select date range",
        imagePath: "assets/images/warning.png",
      );

      return;
    }

    if (selectedModificationRule == null) {
      ToastService.show(
        context: context,
        message: "Please select modification rule",
        imagePath: "assets/images/warning.png",
      );

      return;
    }

    if (_valueController.text.isEmpty) {
      ToastService.show(
        context: context,
        message: "Please enter value",
        imagePath: "assets/images/warning.png",
      );

      return;
    }

    final selectedRoomIds = <int>[];
    for (int i = 0; i < isSelected.length; i++) {
      if (isSelected[i]) {
        selectedRoomIds.add(widget.updateRateResponse[i].roomTypeId);
      }
    }

    if (selectedRoomIds.isEmpty) {
      ToastService.showError(context, "Please select at least one room type");

      return;
    }

    final value = double.tryParse(_valueController.text);
    if (value == null) {
      ToastService.showError(context, "Please enter a valid value");

      return;
    }

    final discount = double.tryParse(_discountController.text) ?? 0.0;

    // Determine isPercentage and isIncrease based on selected modification rule
    bool isPercentage = false;
    bool isIncrease = false;

    switch (selectedModificationRule) {
      case "Increase By %":
        isPercentage = true;
        isIncrease = true;
        break;
      case "Decrease By %":
        isPercentage = true;
        isIncrease = false;
        break;
      case "Add Value":
        isPercentage = false;
        isIncrease = true;
        break;
      case "Subtract Value":
        isPercentage = false;
        isIncrease = false;
        break;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updateRateProvider = Provider.of<UpdateRateProvider>(
        context,
        listen: false,
      );

      final success = await updateRateProvider.updateBulkRoomRate(
        roomTypeIds: selectedRoomIds,
        isPercentage: isPercentage,
        isIncrease: isIncrease,
        value: value,
        discount: discount,
        remarks: _remarksController.text,
        startDate: selectedDates[0]!,
        endDate: selectedDates[1]!,
      );

      if (success) {
        ToastService.show(
          context: context,
          message: "Bulk room rate updated successfully!",
          imagePath: "assets/images/success.png",
        );

        // Refresh the data and navigate back
        await updateRateProvider.fetchAllUpdateRates();
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } else {
        ToastService.showError(context, "Failed to update bulk room rate");
      }
    } catch (e) {
      ToastService.showError(context, "An error occurred: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTab = isTablet;
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: const GradientAppBar(
        title: "Apply Bulk Room Rate Update",
        showHelper: false,
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.05,
          vertical: height * 0.02,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: isTab ? 30.h : 40.h,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _applyBulkUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isLoading
                      ? Colors.grey
                      : const Color(0xFF789D5D),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? SizedBox(
                        height: 20.h,
                        width: 20.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        "Apply Bulk Update",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTab ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.05,
          vertical: height * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Update multiple room rates across date ranges and rate plans",
              style: TextStyle(
                fontSize: isTab ? 8.sp : 12.sp,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: height * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Room Types",
                  style: TextStyle(
                    fontSize: isTab ? 8.sp : 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      final allSelected = isSelected.every(
                        (element) => element,
                      );
                      for (int i = 0; i < isSelected.length; i++) {
                        isSelected[i] = !allSelected;
                      }
                    });
                  },
                  child: Text(
                    "Select All",
                    style: TextStyle(
                      fontSize: isTab ? 8.sp : 12.sp,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            // Room List
            ...List.generate(widget.updateRateResponse.length, (index) {
              return CheckboxListTile(
                value: isSelected[index],
                onChanged: (val) {
                  setState(() {
                    isSelected[index] = val!;
                  });
                },
                activeColor: const Color(0xFF789D5D),
                side: BorderSide(color: Colors.grey.shade400),
                contentPadding: EdgeInsets.zero,
                title: Container(
                  margin: EdgeInsets.only(left: 1.w),
                  padding: EdgeInsets.symmetric(vertical: height * 0.001),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                    ),
                    padding: EdgeInsets.all(10.w),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/images/sample_item.png',
                            height: isTab ? 28.sp : 35.sp,
                            width: isTab ? 28.sp : 35.sp,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: width * 0.04),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.updateRateResponse[index].roomTypeName,
                                style: TextStyle(
                                  fontSize: isTab ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                '₹${widget.updateRateResponse[index].defaultprice} / Night',
                                style: TextStyle(
                                  fontSize: isTab ? 8.sp : 12.sp,
                                  color: Colors.indigo.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),

            SizedBox(height: height * 0.02),
            Text(
              "Update Configuration",
              style: TextStyle(
                fontSize: isTab ? 8.sp : 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: height * 0.005),
            Text(
              "Define the scope and parameters for your bulk rate update",
              style: TextStyle(
                fontSize: isTab ? 8.sp : 12.sp,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: height * 0.02),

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
                  Row(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: 8.w),
                        child: Image.asset(
                          "assets/images/purdate.png",
                          height: isTab ? 14.h : 18.h,
                          width: isTab ? 14.w : 18.w,
                        ),
                      ),
                      Expanded(
                        child: buildHyphenDatePickerFieldFutureDatesRange(
                          context: context,
                          isTablet: isTablet,
                          label: "Dates",
                          controller: dateController,
                          onTap: () => _openCalendarDialog(context),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Image.asset(
                        "assets/images/value_img.png",
                        height: isTab ? 15.h : 20.h,
                        width: isTab ? 15.w : 20.w,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: buildHyphenNewDropdown<String>(
                          label: "Modification Rule",
                          hint: "--Select --",
                          value: selectedModificationRule,
                          items: const [
                            "Increase By %",
                            "Decrease By %",
                            "Add Value",
                            "Subtract Value",
                          ],
                          onChanged: (newValue) {
                            if (newValue != null) {
                              setState(() {
                                final wasPercentage =
                                    selectedModificationRule ==
                                        "Increase By %" ||
                                    selectedModificationRule == "Decrease By %";
                                final nowPercentage =
                                    newValue == "Increase By %" ||
                                    newValue == "Decrease By %";

                                if (!wasPercentage && nowPercentage) {
                                  final currentVal = double.tryParse(
                                    _valueController.text,
                                  );
                                  if (currentVal != null &&
                                      (currentVal < 0 || currentVal > 100)) {
                                    _valueController.text = '0';
                                  }
                                }

                                selectedModificationRule = newValue;
                              });
                            }
                          },
                          getItemLabel: (item) => item,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  buildHypenLabeledField(
                    "Value",
                    "--Enter Value--",
                    readOnly: false,
                    controller: _valueController,
                    hintImagePath: "assets/images/value_img.png",
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    onChanged: (value) {
                      final isPercentageRule =
                          selectedModificationRule == "Increase By %" ||
                          selectedModificationRule == "Decrease By %";

                      if (value.isEmpty) return;

                      final numValue = double.tryParse(value);
                      if (numValue == null) return;

                      if (isPercentageRule) {
                        if (numValue < 0) {
                          _valueController.text = '0';
                          _valueController.selection = TextSelection.collapsed(
                            offset: 1,
                          );
                        } else if (numValue > 100) {
                          _valueController.text = '100';
                          _valueController.selection = TextSelection.collapsed(
                            offset: 3,
                          );
                        }
                      }
                    },
                  ),
                  SizedBox(height: 10.h),
                  buildHypenLabeledField(
                    "Discount (%)",
                    "--Enter Discount (%)--",
                    controller: _discountController,
                    hintImagePath: "assets/images/discount_green.png",
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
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
                  SizedBox(height: 10.h),
                  Text(
                    "Remarks",
                    style: TextStyle(
                      fontSize: isTab ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: height * 0.01),
                  Container(
                    width: double.infinity,
                    height: 100.h,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: TextField(
                      controller: _remarksController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: "Add any notes about this bulk update...",
                        hintStyle: TextStyle(
                          fontSize: isTab ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF666666),
                        ),
                      ),
                      style: TextStyle(
                        fontSize: isTab ? 8.sp : 12.sp,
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
    );
  }
}
