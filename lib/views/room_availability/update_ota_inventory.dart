import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:intl/intl.dart';

import 'package:provider/provider.dart';
import '../../models/room_availability/get_all_room_availability_model.dart';
import '../../models/room_availability/ota_room_availability_model.dart';
import '../../providers/room_availability/get_all_roomavailability_provider.dart';
import '../../providers/room_availability/ota_room_availability.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class UpdateOtaInventory extends StatefulWidget {
  final List<RoomTypeAvailabilityModel> rooms;

  const UpdateOtaInventory({super.key, required this.rooms});

  @override
  State<UpdateOtaInventory> createState() => _UpdateOtaInventoryState();
}

class _UpdateOtaInventoryState extends State<UpdateOtaInventory> {
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  List<DateTime?> selectedDates = [];
  String? selectedModificationRule;
  bool _isLoading = false;

  late List<bool> isSelected;

  @override
  void initState() {
    super.initState();
    // initialize selection list to the number of rooms passed
    isSelected = List.generate(widget.rooms.length, (_) => false);
  }

  @override
  void dispose() {
    _valueController.dispose();
    _discountController.dispose();
    _remarksController.dispose();
    dateController.dispose();
    super.dispose();
  }

  void _openCalendarDialog(BuildContext context) async {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                maxHeight: isTablet ? 440.h : 440.h,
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
        // enforce max 7 days same as other screen
        if (values.length > 1 && values[0] != null && values[1] != null) {
          final difference = values[1]!.difference(values[0]!).inDays;
          if (difference >= 7) {
            values[1] = values[0]!.add(const Duration(days: 6));
            // show toast/warning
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

  String _formatForApi(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  Future<void> _submitOtaUpdate() async {
    // validate
    final selectedIndices = List<int>.generate(
      isSelected.length,
      (i) => i,
    ).where((i) => isSelected[i]).toList();
    if (selectedIndices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one room type.')),
      );
      return;
    }

    final countText = _discountController.text.trim();
    final roomCount = int.tryParse(countText);
    if (roomCount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid OTA Inventory Count.'),
        ),
      );
      return;
    }

    // Find the selected room
    final selectedRoom = widget.rooms[selectedIndices.first];

    // Validate room count against total rooms
    if (roomCount > selectedRoom.totalRooms) {
      ToastService.showError(
        context,

        'OTA count cannot be more than total rooms (${selectedRoom.totalRooms}) for ${selectedRoom.roomTypeName}.',
      );

      return;
    }

    if (selectedDates.length < 1 || selectedDates[0] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date range.')),
      );
      return;
    }

    // compute start & end
    final start = selectedDates[0]!;
    final end = (selectedDates.length > 1 && selectedDates[1] != null)
        ? selectedDates[1]!
        : selectedDates[0]!.add(const Duration(days: 6));

    setState(() {
      _isLoading = true;
    });

    final otaProvider = context.read<OTARoomAvailabilityProvider>();
    otaProvider.resetMessages();

    bool allSuccess = true;
    String? firstErrorMessage;

    for (final idx in selectedIndices) {
      final room = widget.rooms[idx];
      final payload = OtaRoomAvailabilityModel(
        roomTypeId: room.roomTypeId,
        startDate: _formatForApi(start),
        endDate: _formatForApi(end),
        roomCount: roomCount,
      );

      final success = await otaProvider.otaRoomAvailability(payload);
      if (!success) {
        allSuccess = false;
        firstErrorMessage ??=
            otaProvider.errorMessage ??
            'Failed to update for ${room.roomTypeName}';
      }
    }

    setState(() {
      _isLoading = false;
    });

    if (allSuccess) {
      ToastService.show(
        context: context,
        message: 'OTA inventory updated successfully.',
        imagePath: 'assets/images/success.png',
      );
      final serviceListingProvider =
          Provider.of<GetAllRoomAvailabilityProvider>(context, listen: false);
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));

      await serviceListingProvider.getAllRoomAvailability(
        checkInDate: today,
        checkOutDate: tomorrow,
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(firstErrorMessage ?? 'One or more updates failed.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final bool isTablet = width > 600;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: const GradientAppBar(
        title: "Update OTA Inventory",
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
              height: isTablet ? 30.h : 40.h,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitOtaUpdate,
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
                        "Update OTA Inventory",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 12.sp,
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
              "Update room inventory for selected room type and dates.",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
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
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // GestureDetector(
                //   onTap: () {
                //     setState(() {
                //       final allSelected = isSelected.every(
                //         (element) => element,
                //       );
                //       for (int i = 0; i < isSelected.length; i++) {
                //         isSelected[i] = !allSelected;
                //       }
                //     });
                //   },
                //   child: Text(
                //     "Select All",
                //     style: TextStyle(
                //       fontSize: 12.sp,
                //       color: Colors.blue.shade700,
                //       fontWeight: FontWeight.w500,
                //     ),
                //   ),
                // ),
              ],
            ),

            const SizedBox(height: 8),

            // room list
            ...List.generate(widget.rooms.length, (index) {
              final room = widget.rooms[index];
              return CheckboxListTile(
                value: isSelected[index],
                onChanged: (val) {
                  setState(() {
                    for (int i = 0; i < isSelected.length; i++) {
                      isSelected[i] = false;
                    }
                    isSelected[index] = val ?? false;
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
                            height: isTablet ? 25.sp : 35.sp,
                            width: isTablet ? 25.sp : 35.sp,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: width * 0.04),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                room.roomTypeName,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                'Total Room : ${room.totalRooms}',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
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
              "OTA Inventory Update",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: height * 0.005),
            Text(
              "Set OTA availability for the selected date range and room type.",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: height * 0.02),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: isTablet ? 6.h : 10.h,
              ),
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
                          height: isTablet ? 14.h : 18.h,
                          width: isTablet ? 14.w : 18.w,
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
                  SizedBox(height: 12.h),
                  buildHypenLabeledField(
                    "OTA Inventory Count",
                    "--Enter Value--",
                    controller: _discountController,
                    hintImagePath: "assets/images/discount_green.png",
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
