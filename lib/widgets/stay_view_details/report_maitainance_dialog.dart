import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../providers/cleaning/schedule_cleaning_provider.dart';
import '../../providers/stay_view/get_userby_role_access.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../providers/user/getall_users_provider.dart';
import '../../views/stay_view/stay_view_ui.dart';

class ReportMaintenanceDialog extends StatefulWidget {
  final String roomNumber;
  final int roomId; // Add roomId parameter
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final GetAllUsersProvider? usersProvider;
  final String? selectedUserId;
  final ValueChanged<String?> onUserChanged;
  final int cleaningStatusId;

  const ReportMaintenanceDialog({
    super.key,
    required this.roomNumber,
    required this.roomId, // Add roomId
    required this.onCancel,
    required this.onSubmit,
    this.usersProvider,
    this.selectedUserId,
    required this.onUserChanged,
    required this.cleaningStatusId,
  });

  @override
  State<ReportMaintenanceDialog> createState() =>
      _ReportMaintenanceDialogState();
}

class _ReportMaintenanceDialogState extends State<ReportMaintenanceDialog> {
  final TextEditingController _issueDescriptionController = TextEditingController();
  final ScheduleCleaningProvider _cleaningProvider = ScheduleCleaningProvider();
  String? _selectedUserId;
  final bool isTablet = ScreenUtil().screenWidth > 600;

  @override
  void dispose() {
    _issueDescriptionController.dispose();
    _cleaningProvider.dispose();
    super.dispose();
  }

  void _submitMaintenanceIssue() {
    if (_selectedUserId == null) {
      ToastService.showError(context, 'Please select a user to report the issue',);
      return;
    }

    if (_issueDescriptionController.text.isEmpty) {
      ToastService.showError(context, 'Please describe the maintenance issue');
      return;
    }
    _submitToApi();
  }

  Future<void> _submitToApi() async {
    int newCleaningStatusId;

    switch (widget.cleaningStatusId) {
      case 1:
        newCleaningStatusId = 3;
        break;
      case 2:
        newCleaningStatusId = 3;
        break;
      case 3:
        newCleaningStatusId = 3;
        break;
      default:
        newCleaningStatusId = 3;
    }

    final success = await _cleaningProvider.scheduleCleaning(
      roomId: widget.roomId,
      cleaningStatusId: newCleaningStatusId,
      scheduleDate: DateTime.now(),
      specialInstructions: _issueDescriptionController.text,
      reportedBy: int.parse(_selectedUserId!),
    );

    if (success) {
      ToastService.showSuccess(context, _cleaningProvider.successMessage ?? 'Maintenance issue reported successfully',);

      final bookingProvider = Provider.of<StayViewProvider>(context, listen: false,);
      bookingProvider.fetchStayView();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const StayViewScreen()),
        (Route<dynamic> route) => route.isFirst,
      );
    } else {
      ToastService.showError(
        context,
        _cleaningProvider.errorMessage ?? 'Failed to report maintenance issue',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: _cleaningProvider)],
      child: Consumer<ScheduleCleaningProvider>(
        builder: (context, cleaningProvider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              double width = sizingInfo.screenSize.width;
              double fontSize = isTablet ? 8.sp :12.sp;

              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                insetPadding:  EdgeInsets.symmetric(horizontal: 24.w),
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
                                'assets/images/report_maitainance.png',
                                width: isTablet ? 20.h :32.h,
                                height: isTablet ? 20.h :30.h,
                              ),
                               SizedBox(width: 4.w),
                              Text(
                                "Report Maintenance Issue",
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
                              child: Padding(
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
                content: cleaningProvider.isLoading
                    ? SizedBox(
                        width: 340.w,
                        height: 200.h,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16.h),
                              Text('Submitting maintenance issue...'),
                            ],
                          ),
                        ),
                      )
                    : SizedBox(
                        width: 340.w,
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
                                "Issue Description",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize,
                                ),
                              ),
                               SizedBox(height: 1.h),
                              TextField(
                                controller: _issueDescriptionController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: 'e.g., "AC not cooling properly."',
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
                               SizedBox(height: 2.h),
                              _buildReportedByDropdown(fontSize, context),
                            ],
                          ),
                        ),
                      ),
                actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                actions: cleaningProvider.isLoading ? [] : [
                        Row(mainAxisAlignment: MainAxisAlignment.end,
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
                              onPressed: _submitMaintenanceIssue,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 10,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: Text(
                                "Submit Issue",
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
                  style: TextStyle(fontSize: isTablet ? 8.sp :fontSize.sp, color: Colors.red),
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
                    style: TextStyle(fontSize: isTablet ? 8.sp :fontSize.sp),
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

class ReportMaintenanceDialogWrapper extends StatefulWidget {
  final String roomNumber;
  final int roomId; // Add roomId
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final int cleaningStatusId;

  const ReportMaintenanceDialogWrapper({
    super.key,
    required this.roomNumber,
    required this.roomId, // Add roomId
    required this.onCancel,
    required this.onSubmit,
    required this.cleaningStatusId,
  });

  @override
  State<ReportMaintenanceDialogWrapper> createState() =>
      _ReportMaintenanceDialogWrapperState();
}

class _ReportMaintenanceDialogWrapperState
    extends State<ReportMaintenanceDialogWrapper> {
  String? _selectedUserId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GetAllUsersProvider(),
      child: Consumer<GetAllUsersProvider>(
        builder: (context, usersProvider, child) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (usersProvider.users.isEmpty && !usersProvider.isLoading) {
              usersProvider.fetchAllUsers(context: context);
            }
          });

          return ReportMaintenanceDialog(
            roomNumber: widget.roomNumber,
            roomId: widget.roomId, // Pass roomId
            onCancel: widget.onCancel,
            onSubmit: widget.onSubmit,
            usersProvider: usersProvider,
            selectedUserId: _selectedUserId,
            onUserChanged: (String? userId) {
              setState(() {
                _selectedUserId = userId;
              });
            },
            cleaningStatusId: widget.cleaningStatusId,
          );
        },
      ),
    );
  }
}
