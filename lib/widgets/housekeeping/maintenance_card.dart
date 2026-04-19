import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hms_backoffice/widgets/housekeeping/room_details_dialog.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/room/assign_technician_model.dart';
import '../../providers/housekeeping/housekeeping_provider.dart';
import '../../providers/housekeeping/mark_complete_provider.dart';
import '../../providers/room/assign_technician_provider.dart';
import '../../providers/stay_view/get_userby_role_access.dart';
import '../dashboard/dashboard_card.dart';

class MaintenanceCard extends StatelessWidget {
  final String title;
  final String roomLabel;
  final String issueSummary;
  final String reporterName;
  final String reportedAt;
  final String? roomIcon;
  final Color? roomColor;
  final bool showIssueBox;
  final String houseKeepingAndMaintanceId;
  final VoidCallback onRefresh;
  final String cleaningStatus;
  final int? workDoneById;
  final String workDoneBy;

  const MaintenanceCard({
    super.key,
    required this.title,
    required this.roomLabel,
    required this.issueSummary,
    required this.reporterName,
    required this.reportedAt,
    this.roomIcon,
    this.roomColor,
    this.showIssueBox = true,
    required this.houseKeepingAndMaintanceId,
    required this.onRefresh,
    required this.cleaningStatus,
    this.workDoneById,
    required this.workDoneBy,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;
    final String iconPath = roomIcon ?? 'assets/images/room_blue.png';
    final Color color = _getColorFromStatus(cleaningStatus);
    final String popupStatus = _getPopupStatus(cleaningStatus);

    return GestureDetector(
      onTap: () {
        final markProvider = Provider.of<MarkCompleteProvider>(
          context,
          listen: false,
        );
        markProvider.clearMessages();

        showDialog(
          context: context,
          builder: (_) => RoomDetailsDialog(
            cleaningStatus: popupStatus,
            roomNo: roomLabel,
            roomType: title,
            reportedBy: reporterName,
            details: issueSummary.isEmpty
                ? 'No issues reported.'
                : issueSummary,
            scheduledTime: popupStatus == 'clean' ? reportedAt : null,
            houseKeepingAndMaintanceId: houseKeepingAndMaintanceId,
          ),
        ).then((shouldRefresh) {
          if (shouldRefresh == true) {
            onRefresh();
          }
        });
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(4.w, 0.h, 4.w, 0),
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 5.h),
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              const BoxShadow(
                color: Color(0xff1A000000),
                blurRadius: 32,
                offset: Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: isTablet ? 20.w : 34.w,
                    width: isTablet ? 20.w : 34.w,
                    decoration: BoxDecoration(
                      color: _statusColor(),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Image.asset(
                        _statusIcon(),
                        height: isTablet ? 10.h : 18.h,
                        width: isTablet ? 10.w : 18.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Row(
                          children: [
                            Image.asset(
                              "assets/images/door.png",
                              height: 17.h,
                              width: 17.w,
                              color: _roomTextColor(),
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              roomLabel,
                              style: TextStyle(
                                color: _roomTextColor(),
                                fontSize: isTablet ? 8.sp : 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Spacer(),
                            Image.asset(
                              "assets/images/calendar.png",
                              height: 13.h,
                              width: 13.w,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              reportedAt,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 10.sp,
                                color: Color(0xff63687D),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (cleaningStatus.trim().toLowerCase() != "dirty") ...[
                SizedBox(height: 3.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffF5F6FA),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    issueSummary,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 11.sp,
                      color: Color(0xff63687D),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              SizedBox(height: 5.h),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Reported by :",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            color: Color(0xff63687D),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          reporterName,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (workDoneById != null &&
                      (workDoneBy ?? '').trim().isNotEmpty) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Assigned to :",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            color: Color(0xff63687D),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          workDoneBy ?? '',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Color(0xff333540),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xff2670DF),
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 4.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        minimumSize: Size(7.w, 28.h),
                        elevation: 0,
                      ),
                      onPressed: () {
                        showAssignHousekeepingStaffSheet(
                          context,
                          houseKeepingId: houseKeepingAndMaintanceId,
                          isTablet: isTablet,
                          parentContext: context,
                        );
                      },
                      icon: Image.asset(
                        "assets/images/hoda4.png",
                        height: isTablet ? 12.h : 15.h,
                        width: isTablet ? 12.w : 15.w,
                      ),
                      label: Text(
                        "Assign Technician",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> showAssignHousekeepingStaffSheet(
      BuildContext context, {
        required String houseKeepingId,
        bool isTablet = false,
        required BuildContext parentContext,
      }) async {
    String? selectedStaffId;
    return await showModalBottomSheet<bool?>(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final media = MediaQuery.of(context);
        final maxSheetHeight = media.size.height * 0.75;
        return ChangeNotifierProvider(
          create: (_) => AssignTechnicianProvider(),
          child: StatefulBuilder(
            builder: (context, setState) {
              final formKey = GlobalKey<FormState>();
              final assignProvider = Provider.of<AssignTechnicianProvider>(
                context,
              );
              return AnimatedPadding(
                duration: const Duration(milliseconds: 160),
                padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxSheetHeight),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(10.r),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        bottom:
                        media.viewInsets.bottom + (isTablet ? 8.h : 12.h),
                      ),
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 10.h,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Assign Staff",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 15.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            Navigator.pop(context, false),
                                        child: Image.asset(
                                          'assets/images/close.png',
                                          width: isTablet ? 14.w : 21.w,
                                          height: isTablet ? 14.h : 21.h,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16.h),
                                  ChangeNotifierProvider(
                                    create: (ctx) => GetUserByRoleAccess(),
                                    child: Consumer<GetUserByRoleAccess>(
                                      builder: (ctx, userAccessProvider, child) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) async {
                                          if (!ctx.mounted) return;
                                          if (userAccessProvider
                                              .userByRoleAccessData
                                              .isEmpty &&
                                              !userAccessProvider
                                                  .isLoading) {
                                            final storage =
                                            const FlutterSecureStorage();
                                            final accessJson = await storage
                                                .read(key: 'access');
                                            if (!ctx.mounted) return;
                                            if (accessJson != null) {
                                              final accessList =
                                              json.decode(accessJson)
                                              as List<dynamic>;
                                              for (var app in accessList) {
                                                final menuList =
                                                    app['menuSubmenu'] ??
                                                        [];
                                                for (var menu in menuList) {
                                                  final String
                                                  normName = menu['menuName']
                                                      .toString()
                                                      .replaceAll(
                                                    RegExp(
                                                      r'[^A-Za-z0-9]',
                                                    ),
                                                    '',
                                                  )
                                                      .toLowerCase();
                                                  if (normName ==
                                                      "housekeeping") {
                                                    final int menuId =
                                                    menu['menuId'];
                                                    final bool canRead =
                                                        menu['read'] ??
                                                            false;
                                                    final bool canWrite =
                                                        menu['write'] ??
                                                            false;
                                                    await userAccessProvider
                                                        .fetchUserByRoleAccess(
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
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12.w,
                                              vertical: 16.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF5F5F5),
                                              borderRadius:
                                              BorderRadius.circular(8.r),
                                            ),
                                            child: Center(
                                              child: SizedBox(
                                                width: 20.w,
                                                height: 20.w,
                                                child:
                                                CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            ),
                                          );
                                        }

                                        if (userAccessProvider.errorMessage !=
                                            null) {
                                          return Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12.w,
                                              vertical: 16.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF5F5F5),
                                              borderRadius:
                                              BorderRadius.circular(8.r),
                                            ),
                                            child: Center(
                                              child: Text(
                                                userAccessProvider
                                                    .errorMessage ??
                                                    "Failed to load users",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 14.sp,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          );
                                        }

                                        final dropdownItems = userAccessProvider
                                            .userByRoleAccessData
                                            .map(
                                              (
                                              user,
                                              ) => DropdownMenuItem<String>(
                                            value: user.userId.toString(),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: isTablet
                                                    ? 3.h
                                                    : 12.h,
                                                horizontal: isTablet
                                                    ? 8.w
                                                    : 12.w,
                                              ),
                                              child: Text(
                                                user.userName,
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 14.sp,
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                            .toList();

                                        if (dropdownItems.isEmpty) {
                                          return Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: isTablet
                                                  ? 10.w
                                                  : 12.w,
                                              vertical: isTablet ? 12.h : 16.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF5F5F5),
                                              borderRadius:
                                              BorderRadius.circular(8.r),
                                            ),
                                            child: Center(
                                              child: Text(
                                                "No Staff found",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 7.sp
                                                      : 14.sp,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ),
                                          );
                                        }

                                        // Create a map to store staff names by ID
                                        final staffNameMap = <String, String>{};
                                        for (var user in userAccessProvider.userByRoleAccessData) {
                                          staffNameMap[user.userId.toString()] = user.userName;
                                        }

                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet ? 4.w : 12.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F5F5),
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                          ),
                                          child: DropdownButtonFormField<String>(
                                            value: selectedStaffId,
                                            decoration: InputDecoration(
                                              hintText: 'Select Staff',
                                              border: InputBorder.none,
                                              isDense: true,
                                              contentPadding:
                                              EdgeInsets.symmetric(
                                                vertical: isTablet
                                                    ? 4.h
                                                    : 12.h,
                                                horizontal: isTablet
                                                    ? 6.w
                                                    : 12.w,
                                              ),
                                            ),
                                            dropdownColor: const Color(
                                              0xFFF5F5F5,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                            selectedItemBuilder: (BuildContext context) {
                                              return dropdownItems
                                                  .map<Widget>(
                                                    (DropdownMenuItem<String> item) {
                                                  final staffName = staffNameMap[item.value] ?? 'Select Staff';
                                                  return Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Text(
                                                      staffName,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color: Colors.grey[800],
                                                        fontSize: isTablet ? 9.sp : 14.sp,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              )
                                                  .toList();
                                            },
                                            style: TextStyle(
                                              color: Colors.grey[800],
                                              fontSize: isTablet ? 9.sp : 14.sp,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            icon: Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: Colors.black54,
                                              size: isTablet ? 10.sp : 20.sp,
                                            ),
                                            elevation: 2,
                                            items: dropdownItems,
                                            onChanged: (String? userId) {
                                              setState(() {
                                                selectedStaffId = userId;
                                              });
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(height: isTablet ? 8.h : 10.h),
                                  Padding(
                                    padding: EdgeInsets.only(
                                      bottom:
                                      media.padding.bottom +
                                          (isTablet ? 8.h : 12.h),
                                    ),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: assignProvider.isLoading
                                            ? null
                                            : () async {
                                          if (selectedStaffId == null) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Please select a staff member',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          final int? hkId = int.tryParse(
                                            houseKeepingId,
                                          );
                                          final int? userId =
                                          int.tryParse(
                                            selectedStaffId!,
                                          );
                                          if (hkId == null ||
                                              userId == null) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Invalid ids',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          assignProvider.resetMessages();
                                          final model =
                                          AssignTechnicianModel(
                                            houseKeepingId: hkId,
                                            userId: userId,
                                          );
                                          final success =
                                          await assignProvider
                                              .assignTechnician(
                                            model,
                                          );
                                          if (success) {
                                            Provider.of<
                                                HousekeepingProvider
                                            >(
                                              parentContext,
                                              listen: false,
                                            )
                                                .fetchHousekeepingDetails();
                                            ToastService.showSuccess(
                                              context,
                                              assignProvider
                                                  .successMessage ??
                                                  'Assigned successfully',
                                            );
                                            Navigator.pop(context, true);
                                          } else {
                                            ToastService.showError(
                                              context,
                                              assignProvider
                                                  .errorMessage ??
                                                  'Failed to assign',
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xff75985E,
                                          ),
                                          minimumSize: Size(
                                            double.infinity,
                                            isTablet ? 28.h : 37.h,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10.r,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: assignProvider.isLoading
                                            ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                            AlwaysStoppedAnimation<
                                                Color
                                            >(Colors.white),
                                          ),
                                        )
                                            : Text(
                                          'Assign Now',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: isTablet
                                                ? 7.sp
                                                : 14.sp,
                                          ),
                                        ),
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
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Color _getColorFromStatus(String status) {
    final normalizedStatus = status.trim().toLowerCase();

    if (normalizedStatus.contains('maintenance')) {
      return const Color(0xffEB9C25);
    } else if (normalizedStatus.contains('dirty')) {
      return const Color(0xffFF725E);
    } else if (normalizedStatus.contains('clean')) {
      return const Color(0xff298DB4);
    }

    return const Color(0xffEB9C25);
  }

  String _getPopupStatus(String status) {
    final normalizedStatus = status.trim().toLowerCase();

    if (normalizedStatus.contains('maintenance')) {
      return 'maintenance';
    } else if (normalizedStatus.contains('dirty')) {
      return 'dirty';
    } else if (normalizedStatus.contains('clean')) {
      return 'clean';
    }

    return 'maintenance';
  }

  Color _statusColor() {
    final s = cleaningStatus.toLowerCase();
    if (s.contains("maintenance")) return Color(0xffFFF7D9);
    if (s.contains("dirty")) return Color(0xffFFEEEC);
    if (s.contains("clean")) return Color(0xffEEFAFF);
    return Color(0xffFFF7D9);
  }

  String _statusIcon() {
    final s = cleaningStatus.toLowerCase();
    if (s.contains("maintenance")) return "assets/images/hoda3.png";
    if (s.contains("dirty")) return "assets/images/hk2.png";
    if (s.contains("clean")) return "assets/images/hk1.png";
    return "assets/images/hoda3.png";
  }

  Color _roomTextColor() {
    final s = cleaningStatus.toLowerCase();
    if (s.contains("maintenance")) return Color(0xffEB9C25);
    if (s.contains("dirty")) return Color(0xffFF725E);
    if (s.contains("clean")) return Color(0xff298DB4);
    return Color(0xffEB9C25);
  }
}