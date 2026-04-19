import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../providers/cleaning/schedule_cleaning_provider.dart';
import '../../providers/stay_view/get_userby_role_access.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../views/stay_view/stay_view_ui.dart';

class ScheduleHousekeeping extends StatefulWidget {
  final String roomNumber;
  final int roomId; // Add roomId
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final String checkoutDate;
  final int cleaningStatusId;

  const ScheduleHousekeeping({
    super.key,
    required this.roomNumber,
    required this.roomId, // Add roomId
    required this.onCancel,
    required this.onSubmit,
    required this.checkoutDate,
    required this.cleaningStatusId,
  });

  @override
  State<ScheduleHousekeeping> createState() => _ScheduleHousekeepingState();
}

class _ScheduleHousekeepingState extends State<ScheduleHousekeeping> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _specialInstructionsController =
      TextEditingController();
  DateTime? _selectedDate;
  String? _selectedUserId;
  bool isLoading=false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _dateController.text = DateFormat('MMMM d, yyyy').format(_selectedDate!);
  }

  @override
  void dispose() {
    _dateController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      useRootNavigator: false,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF75985E),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            datePickerTheme: const DatePickerThemeData(
              headerBackgroundColor: Color(0xFF75985E),
              headerForegroundColor: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text =
            DateFormat('MMMM d, yyyy').format(picked);
      });
    }
  }


  void _submitHousekeeping() {
    if (_selectedUserId == null) {
      ToastService.showError(context, "Please select a user");
      return;
    }
    _submitToApi();
  }

  Future<void> _submitToApi() async {
    try{
      setState(() {
        isLoading=true;
      });
      final cleaningProvider = Provider.of<ScheduleCleaningProvider>(
        context,
        listen: false,
      );

      final success = await cleaningProvider.scheduleCleaning(
        roomId: widget.roomId,
        cleaningStatusId: 1,
        scheduleDate: _selectedDate!,
        specialInstructions: _specialInstructionsController.text,
        reportedBy: int.parse(_selectedUserId!),
        isMaintance: false,
      );

      if (success) {
        final imageProvider = AssetImage('assets/images/success_pop.png');
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => SuccessDialog(
            scheduledDateTime: _selectedDate ?? DateTime.now(),
            image: imageProvider,
            subtitle: 'Your cleaning has been confirmed for',
          ),
        );
        final stayViewProvider = Provider.of<StayViewProvider>(context, listen: false,);
        await stayViewProvider.fetchStayView();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const StayViewScreen()),
              (Route<dynamic> route) => route.isFirst,
        );
      } else {
        ToastService.showError(
          context,
          cleaningProvider.errorMessage ?? 'Failed to schedule housekeeping',
        );
      }
    }catch(e){}finally{
      setState(() {
        isLoading=false;
      });
    }

  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ScheduleCleaningProvider()),
      ],
      child: Consumer<ScheduleCleaningProvider>(
        builder: (context, cleaningProvider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              double width = sizingInfo.screenSize.width;
              double padding = width * 0.04;
              double titleSize = width * 0.04;
              double fontSize = isTablet ? 8.sp :12.sp;

              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                insetPadding:  EdgeInsets.symmetric(horizontal: 22.w),
                titlePadding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                title: Column(
                  children: [
                    Padding(
                      padding:  EdgeInsets.symmetric(horizontal: 10.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/schedule.png',
                                width: isTablet ? 20.h :32.h,
                                height: isTablet ? 20.h :30.h,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "Schedule Housekeeping",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: fontSize,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFDFE1EA),
                              ),
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child: InkWell(
                              onTap: widget.onCancel,
                              customBorder: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              child:  Padding(
                                padding: EdgeInsets.all(isTablet ? 1.5.w : 2.w),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.black54,
                                  size: isTablet ? 14.sp : 20.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 4.h),
                    const Divider(height: 1, color: Color(0xFFE9E9E9)),
                  ],
                ),
                content: cleaningProvider.isLoading||isLoading
                    ? SizedBox(
                      width: 340.w,
                      height: 200.h,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16.h),
                              Text('Scheduling housekeeping...'),
                            ],
                          ),
                        ),
                      )
                    : SizedBox(width: 340.w,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Room No.",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize,
                                ),
                              ),
                              Text(
                                widget.roomNumber,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: fontSize,
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Text(
                                "Current Schedule",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Builder(
                                builder: (context) {
                                  if (widget.checkoutDate.isEmpty) {
                                    return Text(
                                      DateFormat(
                                        'dd MMM yyyy',
                                      ).format(DateTime.now()),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: fontSize,
                                      ),
                                    );
                                  } else {
                                    final date = DateTime.parse(
                                      widget.checkoutDate,
                                    );
                                    return Text(
                                      DateFormat('dd MMM yyyy').format(date),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: fontSize,
                                      ),
                                    );
                                  }
                                },
                              ),
                              SizedBox(height: 5.h),
                              Text(
                                "Date/Time",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              GestureDetector(
                                onTap: () => _selectDate(context),
                                child: AbsorbPointer(
                                  child: TextField(
                                    controller: _dateController,
                                    readOnly: true,
                                    decoration: InputDecoration(
                                      hintText: 'Select a date',
                                      hintStyle: TextStyle(
                                        color: Colors.grey[500],
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFFF5F5F5),
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide.none,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 12,),
                                      suffixIcon:  Icon(
                                        Icons.calendar_month_outlined,
                                        color: Colors.black54,
                                        size: isTablet ? 14.sp : 20.sp,
                                      ),
                                    ),
                                    style: TextStyle(fontSize: fontSize),
                                  ),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              Text(
                                "Special Instructions",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              TextField(
                                controller: _specialInstructionsController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: 'e.g., "Full Cleaning"',
                                  hintStyle: TextStyle(color: Colors.grey[500]),
                                  filled: true,
                                  fillColor: const Color(0xFFF5F5F5),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  contentPadding: const EdgeInsets.all(12),
                                ),
                                style: TextStyle(fontSize: fontSize),
                              ),
                              SizedBox(height: 5.h),
                              Text(
                                "Reported By",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              _buildReportedByDropdown(fontSize, context),
                            ],
                          ),
                        ),
                      ),
                    actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    actions: cleaningProvider.isLoading||isLoading ? [] : [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: widget.onCancel,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.black,
                                backgroundColor: const Color(0xFFE5E5E5),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: Text(
                                "Cancel",
                                style: TextStyle(fontSize: fontSize),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              onPressed:isLoading?null: _submitHousekeeping,
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: Color(0xFF75985E),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 10,
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: Text(
                                "Confirm",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: fontSize,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildReportedByDropdown(double fontSize, BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                    style: TextStyle(fontSize:isTablet ? 8.sp : fontSize.sp),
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
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: DropdownButtonFormField<String>(
              value: _selectedUserId,
              decoration: const InputDecoration(
                hintText: 'Select user...',
                border: InputBorder.none,
              ),
              dropdownColor: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8.r),
              style: TextStyle(color: Colors.grey[800], fontSize:isTablet ? 8.sp : fontSize.sp),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.black54,
                size: isTablet ? 10.sp :20.sp,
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

class SuccessDialog extends StatefulWidget {
  final DateTime scheduledDateTime;
  final ImageProvider image;
  final String subtitle;
  final Duration autoCloseDuration; // Add auto-close duration

  const SuccessDialog({
    super.key,
    required this.scheduledDateTime,
    required this.image,
    this.subtitle = 'Your cleaning has been confirmed for',
    this.autoCloseDuration = const Duration(seconds: 1), // Default to 1 second
  });

  @override
  State<SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<SuccessDialog> {
  @override
  void initState() {
    super.initState();

    // Auto-close after the specified duration
    Future.delayed(widget.autoCloseDuration, () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateText = DateFormat(
      'MMMM d, yyyy',
    ).format(widget.scheduledDateTime);
    final timeText = DateFormat('h:mm a').format(widget.scheduledDateTime);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // main white card
          Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // image
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Image(
                    image: widget.image,
                    width: 150,
                    height: 150,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 8),

                // Title
                Text(
                  'Success',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 10),

                // Subtitle + date/time line
                Text(
                  '${widget.subtitle}\n$timeText. We look forward to serving you!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          // Top-right close button (floating) - optional since it auto-closes
          Positioned(
            right: 25,
            top: 15,
            child: Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: const BorderSide(color: Color(0xFFE6E8EE)),
              ),
              elevation: 0,
              child: InkWell(
                customBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onTap: () => Navigator.of(context).pop(),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.close, size: 18, color: Colors.black54),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
