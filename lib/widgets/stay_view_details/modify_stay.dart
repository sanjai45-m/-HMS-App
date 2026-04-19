import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/stay_view/confirm_room_transfer_request_model.dart';
import '../../models/stay_view/stay_view_model.dart';
import '../../providers/cleaning/schedule_cleaning_provider.dart';
import '../../providers/stay_view/confirm_room_transfer_provider.dart';
import '../../providers/stay_view/get_userby_role_access.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../views/stay_view/stay_view_ui.dart';

class ModifyStay extends StatefulWidget {
  final String? roomNumber;
  final int? roomId;
  final VoidCallback? onCancel;
  final VoidCallback? onSubmit;
  final String? checkoutDate;
  final int? adultCount;
  final int? childCount;
  final double? roomRate;
  final TextEditingController? adultController;
  final TextEditingController? childController;
  final TextEditingController? roomRateController;
  final int? bookRoomMapId;
  final int? roomTypeId;
  final String? roomNo;
  final String? description;
  final List<Tax>? roomTaxDetails;

  const ModifyStay({
    super.key,
    this.roomNumber,
    this.roomId,
    this.onCancel,
    this.onSubmit,
    this.checkoutDate,
    this.adultCount,
    this.childCount,
    this.roomRate,
    this.adultController,
    this.childController,
    this.roomRateController,
    this.bookRoomMapId,
    this.roomTypeId,
    this.roomNo,
    this.description,
    this.roomTaxDetails,
  });

  @override
  State<ModifyStay> createState() => _ModifyStayState();
}

class _ModifyStayState extends State<ModifyStay> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _specialInstructionsController =
      TextEditingController();
  late TextEditingController _adultController;
  late TextEditingController _childController;
  late TextEditingController _roomRateController;
  DateTime? _selectedDate;
  String? _selectedUserId;
  bool isLoading=false;

  @override
  void initState() {
    super.initState();
    _adultController = widget.adultController ?? TextEditingController();
    _childController = widget.childController ?? TextEditingController();
    _roomRateController = widget.roomRateController ?? TextEditingController();

    if (widget.checkoutDate != null) {
      _selectedDate = DateTime.parse(widget.checkoutDate!);
      _dateController.text = DateFormat(
        'MMMM d, yyyy, hh:mm a',
      ).format(_selectedDate!);
    } else {
      _selectedDate = DateTime.now();
      _dateController.text = DateFormat(
        'MMMM d, yyyy, hh:mm a',
      ).format(_selectedDate!);
    }

    _adultController.text = widget.adultCount?.toString() ?? '0';
    _childController.text = widget.childCount?.toString() ?? '0';
    _roomRateController.text = widget.roomRate?.toStringAsFixed(2) ?? '0.00';
  }

  @override
  void dispose() {
    _dateController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      initialEntryMode: DatePickerEntryMode.calendarOnly,

      context: context,
      builder: (BuildContext context, Widget? child) {
        return Center(
          child: SizedBox(
            width: 400.w,
            height: 500.h,
            child: Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFF75985E),
                  onPrimary: Colors.white,
                  onSurface: Colors.black,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF75985E),
                  ),
                ),
                datePickerTheme: DatePickerThemeData(
                  dayStyle: TextStyle(color: const Color(0xFF75985E)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
              child: child!,
            ),
          ),
        );
      },
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate == null) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate ?? DateTime.now()),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF75985E), // header background color
              onPrimary: Colors.white, // header text color
              onSurface: Colors.black, // body text color
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              dialHandColor: const Color(0xFF75985E),
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
                side: const BorderSide(color: Colors.grey, width: 1),
              ),
              dayPeriodBorderSide: const BorderSide(
                color: Colors.grey,
                width: 1,
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF75985E), // button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final pickedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      setState(() {
        _selectedDate = pickedDateTime;
        _dateController.text = DateFormat(
          'MMMM d, yyyy, hh:mm a',
        ).format(pickedDateTime);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ScheduleCleaningProvider()),
      ],
      child: Consumer<ScheduleCleaningProvider>(
        builder: (context, cleaningProvider, child) {
          double fontSize = isTablet ? 8.sp : 12.sp;

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
            titlePadding: EdgeInsets.fromLTRB(10.w, 20.h, 10.w, 0),
            title: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/images/modify_stay.png',
                              width: isTablet ? 20.h : 25.h,
                              height: isTablet ? 20.h : 25.h,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Modify Stay",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    "Update booking details for this reservation",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF4B5563),
                                      fontSize: isTablet ? 8.sp : 10.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFDFE1EA)),
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: InkWell(
                          onTap: widget.onCancel,
                          borderRadius: BorderRadius.circular(5.r),
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Icon(
                              Icons.close,
                              color: Colors.black54,
                              size: isTablet ? 10.sp : 20.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                const Divider(height: 1, color: Color(0xFFE9E9E9)),
              ],
            ),
            content: cleaningProvider.isLoading
                ? SizedBox(
                    width: 380.w,
                    height: 200.h,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(),
                          SizedBox(height: 16.h),
                          Text('Scheduling housekeeping...'),
                        ],
                      ),
                    ),
                  )
                : SizedBox(
                    width: 380.w,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 12.h),
                          Text(
                            "Room No.",
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: fontSize,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            widget.roomNumber ?? 'N/A',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: fontSize,
                            ),
                          ),
                          SizedBox(height: 13.h),

                          Text(
                            "Check-Out Date",
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: fontSize,
                            ),
                          ),

                          SizedBox(height: 4.h),
                          GestureDetector(
                            onTap: () => _selectDateTime(context),
                            child: AbsorbPointer(
                              child: TextField(
                                controller: _dateController,
                                readOnly: true,
                                decoration: InputDecoration(
                                  hintText: 'Select a date',
                                  hintStyle: TextStyle(color: Colors.grey[500]),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F5F5),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  contentPadding: EdgeInsets.all(12.w),
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                    color: Colors.black54,
                                    size: isTablet ? 10.sp : 20.sp,
                                  ),
                                ),
                                style: TextStyle(fontSize: fontSize),
                              ),
                            ),
                          ),

                          SizedBox(height: 10.h),

                          Row(
                            children: [
                              Expanded(
                                child: _buildReadOnlyTextField(
                                  "Adults",
                                  _adultController,
                                  fontSize,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: _buildReadOnlyTextField(
                                  "Children",
                                  _childController,
                                  fontSize,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 13.h),
                          Text(
                            "Room Rate (per night)",
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: fontSize,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          TextField(
                            // readOnly: true,
                            controller: _roomRateController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}'),
                              ),
                            ],
                            decoration: InputDecoration(
                              hintText: 'Room Rate',
                              hintStyle: TextStyle(color: Colors.grey[500]),
                              filled: true,
                              fillColor: const Color(0xFFF5F5F5),
                              border: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.circular(
                                  isTablet ? 4.r : 8.r,
                                ),
                              ),
                              contentPadding: EdgeInsets.all(
                                isTablet ? 8.w : 12.w,
                              ),
                            ),
                            style: TextStyle(fontSize: fontSize),
                          ),
                          SizedBox(height: 13.h),

                          Text(
                            "Reported By",
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: isTablet ? 8.sp : fontSize,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          _buildReportedByDropdown(fontSize, context),
                        ],
                      ),
                    ),
                  ),
            actionsPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
            actions: cleaningProvider.isLoading
                ? []
                : [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: widget.onCancel,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.black,
                            backgroundColor: const Color(0xFFE5E5E5),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 10.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                          child: Text(
                            "Cancel",
                            style: TextStyle(fontSize: fontSize),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        ElevatedButton(
                          onPressed:isLoading?null: () async {
                            try {
                              setState(() {
                                isLoading = true;
                              });
                              final confirmProvider =
                                  Provider.of<ConfirmRoomTransferProvider>(
                                    context,
                                    listen: false,
                                  );

                              final request = RoomTransferRequestModel(
                                action: "extend",
                                roomActionDetails: [
                                  RoomTransferDetails(
                                    bookRoomMapId: widget.bookRoomMapId ?? 0,
                                    roomTypeId: widget.roomTypeId ?? 0,
                                    roomId: widget.roomId ?? 0,
                                    roomNo: widget.roomNumber ?? "",
                                    checkOutDate: DateFormat(
                                      "yyyy-MM-dd'T'HH:mm:ss",
                                    ).format(_selectedDate ?? DateTime.now()),
                                    description: "",
                                    basePrice:
                                        double.tryParse(
                                          _roomRateController.text,
                                        ) ??
                                        0.0,
                                    roomTaxDetails:
                                        widget.roomTaxDetails
                                            ?.map(
                                              (tax) => RoomTransferTax(
                                                taxId: tax.taxId,
                                                taxName: tax.taxName,
                                                taxPercentage:
                                                    tax.taxPercentage,
                                                taxAmount: tax.taxAmount,
                                              ),
                                            )
                                            .toList() ??
                                        [],
                                    additionalPrice: 0.0,
                                    reportedBy: _selectedUserId != null
                                        ? int.tryParse(_selectedUserId!)
                                        : null,
                                  ),
                                ],
                              );

                              final success = await confirmProvider
                                  .confirmRoomTransfer(request);

                              if (success && mounted) {
                                final provider = Provider.of<StayViewProvider>(
                                  context,
                                  listen: false,
                                );
                                await provider.fetchStayView();
                                if (!mounted) return;
                                //pushFast(context, StayViewScreen(), ms: 100);
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                                ToastService.showSuccess(
                                  context,
                                  confirmProvider.successMessage ??
                                      "Room transfer successful!",
                                );

                                if (!mounted) return;

                                pushFast(context, StayViewScreen(), ms: 100);

                                widget.onSubmit?.call();
                              } else if (mounted) {
                                if (mounted) {
                                  ToastService.showError(
                                    context,
                                    confirmProvider.errorMessage ??
                                        "Failed to Modify Stay.",
                                  );
                                }
                              }
                            } catch (e) {
                            } finally {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          },

                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: const Color(0xFF75985E),
                            padding: EdgeInsets.symmetric(
                              horizontal: 22.w,
                              vertical: isTablet ? 8.h : 10.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: Consumer<ConfirmRoomTransferProvider>(
                            builder: (context, confirmProvider, _) {
                              return confirmProvider.isLoading||isLoading
                                  ? SizedBox(
                                      width: 20.w,
                                      height: 20.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      "Confirm",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: fontSize,
                                      ),
                                    );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
          );
        },
      ),
    );
  }

  Widget _buildReadOnlyTextField(
    String label,
    TextEditingController controller,
    double fontSize,
  ) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[700], fontSize: fontSize),
        ),
        SizedBox(height: 6.h),
        TextField(
          readOnly: true,
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(isTablet ? 4.r : 8.r),
            ),
            contentPadding: isTablet
                ? EdgeInsets.all(4.w)
                : EdgeInsets.all(12.w),
          ),
          style: TextStyle(fontSize: fontSize),
        ),
      ],
    );
  }

  Widget _buildReportedByDropdown(double fontSize, BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;
    return ChangeNotifierProvider(
      create: (context) => GetUserByRoleAccess(),
      child: Consumer<GetUserByRoleAccess>(
        builder: (context, userAccessProvider, child) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (userAccessProvider.userByRoleAccessData.isEmpty &&
                !userAccessProvider.isLoading) {
              final storage = const FlutterSecureStorage();
              final accessJson = await storage.read(key: 'access');

              if (accessJson != null) {
                final accessList = json.decode(accessJson) as List<dynamic>;

                for (var app in accessList) {
                  final menuList = app['menuSubmenu'] ?? [];
                  for (var menu in menuList) {
                    final String normName = menu['menuName']
                        .toString()
                        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
                        .toLowerCase();

                    if (normName == "housekeeping") {
                      final int menuId = menu['menuId'];
                      final bool canRead = menu['read'] ?? false;
                      final bool canWrite = menu['write'] ?? false;

                      await userAccessProvider.fetchUserByRoleAccess(
                        menuId,
                        canRead,
                        canWrite,
                      );
                      break;
                    }
                  }
                }
              }
            }
          });

          if (userAccessProvider.isLoading) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }

          if (userAccessProvider.errorMessage != null) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Text(
                  userAccessProvider.errorMessage ?? "Failed to load users",
                  style: TextStyle(fontSize: fontSize.sp, color: Colors.red),
                ),
              ),
            );
          }

          final dropdownItems = userAccessProvider.userByRoleAccessData
              .map(
                (user) => DropdownMenuItem<String>(
                  value: user.userId.toString(),
                  child: Text(
                    user.userName,
                    style: TextStyle(fontSize: isTablet ? 8.sp : fontSize.sp),
                  ),
                ),
              )
              .toList();

          if (dropdownItems.isEmpty) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Text(
                  "No users found",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : fontSize.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            );
          }

          return Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(isTablet ? 4.r : 8.r),
            ),
            child: DropdownButtonFormField<String>(
              value: _selectedUserId,
              decoration: const InputDecoration(
                hintText: 'Select user...',
                border: InputBorder.none,
              ),
              dropdownColor: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8.r),
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: isTablet ? 8.sp : fontSize.sp,
              ),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.black54,
                size: isTablet ? 8.sp : 20.sp,
              ),
              elevation: 2,
              items: dropdownItems,
              onChanged: (String? userId) {
                setState(() {
                  _selectedUserId = userId;
                });
              },
            ),
          );
        },
      ),
    );
  }
}
