import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/user/getalluser_model.dart';
import 'package:hms_backoffice/views/usermanagement/user_management.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/constant.dart';
import '../../../core/utils/helpers.dart';
import '../../../providers/user/delete_user_provider.dart';
import '../../../providers/user/getall_users_provider.dart';
import '../../../widgets/custom/gradient_app_bar.dart';
import '../update_user_screen.dart';

class UserDetailsScreen extends StatelessWidget {
  final UserModel user;
  final bool canEditAndDelete;

  UserDetailsScreen({required this.user,    required this.canEditAndDelete,});

  void _showDeleteUserBottomSheet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        final isTablet = ScreenUtil().screenWidth > 600;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.05,
                vertical: height * 0.01,
              ).copyWith(top: height * 0.01 + (width * 0.12 / 3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                   Text(
                    "Delete User",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: height * 0.015),

                  // Description
                  Text(
                    "Are you sure you want to delete this user?\nThis action cannot be undone.",
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 14.sp,
                      height: 1.4,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: height * 0.03),

                  // Buttons
                  Consumer<DeleteUserProvider>(
                    builder: (context, deleteProvider, child) {
                      if (deleteProvider.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE6E6E6),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: height * 0.012,
                                ),
                              ),
                              child: Text(
                                "No, Keep",
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize:  isTablet ? 8.sp :15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: width * 0.04),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final success = await deleteProvider.deleteUser(
                                  user.userId.toString(),
                                );
                                if (success) {
                                  final bookingProvider =
                                      Provider.of<GetAllUsersProvider>(
                                        context,
                                        listen: false,
                                      );
                                  bookingProvider.fetchAllUsers(context: context);
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const UserManagementScreen(),
                                    ),
                                    (Route<dynamic> route) => route.isFirst,
                                  );
                                  Navigator.pop(
                                    context,
                                  ); // Navigate back to user list

                                  // Show success snackbar

                                  ToastService.showSuccess(
                                    context,
                                    deleteProvider.successMessage ??
                                        "User deleted successfully",
                                  );

                                  // Refresh the user list
                                  final getAllUsersProvider =
                                      Provider.of<GetAllUsersProvider>(
                                        context,
                                        listen: false,
                                      );
                                  await getAllUsersProvider.fetchAllUsers(context: context);
                                } else {
                                  // Show error snackbar

                                  ToastService.showError(
                                    context,
                                    deleteProvider.errorMessage ??
                                        "Failed to delete user",
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD11A2A),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: height * 0.012,
                                ),
                              ),
                              child: Text(
                                "Yes, Delete",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp :15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: height * 0.02),
                ],
              ),
            ),
            // Close button
            Positioned(
              top: -(width * 0.32 / 2),
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: isTablet ? width * 0.08 : width * 0.12,
                  height: isTablet ? width * 0.08 : width * 0.12,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF4A4A4A),
                  ),
                  child: IconButton(
                    iconSize: isTablet ? 12.sp : 24.sp,
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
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
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    final isTablet = ScreenUtil().screenWidth > 600;
    return ChangeNotifierProvider(
      create: (context) => DeleteUserProvider(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F4),
        appBar: GradientAppBar(
          title: user.userName,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: SingleChildScrollView(
          child: Container(
            width: width,
            padding: EdgeInsets.all(width * 0.04),
            color: const Color(0xFFF6F6F6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Container(
                  width: width,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.all(width * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: width * 0.05,
                                    backgroundImage:
                                        (user.image != null &&
                                            user.image!.isNotEmpty)
                                        ? NetworkImage(
                                            "${BaseUrl.imageUrl}${user.image!}",
                                          )
                                        : const AssetImage('assets/images/profile_imgg.png',)
                                              as ImageProvider,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Spacer(),
                          if (canEditAndDelete)
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  pushFast(
                                    context,
                                    UpdateUserScreen(user: user),
                                    ms: 100,
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: width * 0.025,
                                    vertical: height * 0.006,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECF0FF),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/edit_purple.png",
                                        height: isTablet ? 10.h :15.h,
                                        width:isTablet ? 10.w : 15.w,
                                      ),
                                      SizedBox(width: width * 0.01),
                                      Text(
                                        "Edit",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          color: Color(0xFF475CB2),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // GestureDetector(
                              //   onTap: () {
                              //     _showDeleteUserBottomSheet(context);
                              //   },
                              //   child: Container(
                              //     padding: EdgeInsets.symmetric(
                              //       vertical: height * 0.006,
                              //       horizontal: width * 0.01,
                              //     ),
                              //     decoration: BoxDecoration(
                              //       color: Color(0xFFFEF3F4),
                              //       borderRadius: BorderRadius.circular(5.r),
                              //     ),
                              //     child: Image.asset(
                              //       'assets/images/delete_icon.png',
                              //       height:isTablet ? 10.h : 15.h,
                              //       width: isTablet ? 10.w :15.w,
                              //       color: const Color(0xffD11A2A),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.userName,
                                style: TextStyle(
                                  fontSize:isTablet ? 8.sp : 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: height * 0.004),
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(width: width * 0.01),
                                  Text(
                                    "Role: ${user.role}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp :13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Spacer(),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      const Divider(height: 1, color: Color(0xFFE0E0E0)),
                      SizedBox(height: height * 0.015),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoColumn(
                                  context,
                                  label: "Email Address",
                                  value: user.mail,
                                ),
                                SizedBox(height: height * 0.02),
                                _infoColumn(
                                  context,
                                  label: "Mobile Number",
                                  value: user.phone?.toString() ?? "N/A",
                                ),
                                SizedBox(height: height * 0.02),
                                _infoColumn(
                                  context,
                                  label: "UserName",
                                  value: user.userName,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: width * 0.08),
                          // Second Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Password",
                                  style: TextStyle(
                                    fontSize:  isTablet ? 7.sp :13,
                                    color: Colors.black54,
                                  ),
                                ),
                                SizedBox(height: height * 0.004),
                                 Text(
                                  "****",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: height * 0.02),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Status",
                                      style: TextStyle(
                                        fontSize:  isTablet ? 7.sp :13,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    SizedBox(height: height * 0.004),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: width * 0.03,
                                        vertical: height * 0.003,
                                      ),
                                      decoration: BoxDecoration(
                                        color: user.status == true
                                            ? const Color(0xFFDFF2D9)
                                            : const Color(0xFFFFE6E6),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        user.status == true
                                            ? "Active"
                                            : "Inactive",
                                        style: TextStyle(
                                          color: user.status == true
                                              ? Colors.green
                                              : Colors.red,
                                          fontSize: isTablet ? 6.sp :12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.02),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _highlightedInfo(
                              label: "Created On",
                              value: formatDateOnly(user.createdDate),
                            ),
                          ),
                          SizedBox(width: width * 0.08),
                          Expanded(
                            child: _highlightedInfo(
                              label: "Last Updated On",
                              value: formatDateOnly(user.updatedDate),
                            )
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String formatDateOnly(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "N/A";
    try {
      return dateString.split('T').first;
    } catch (_) {
      return dateString;
    }
  }


  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return "Invalid Date";
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

Widget _infoColumn(
  BuildContext context, {
  required String label,
  required String value,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize:isTablet ? 7.sp : 12.sp, color: Colors.black54),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(
          fontSize:isTablet ? 7.sp : 12.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    ],
  );
}

class _highlightedInfo extends StatelessWidget {
  final String label;
  final String value;
  _highlightedInfo({required this.label, required this.value});
  final isTablet = ScreenUtil().screenWidth > 600;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "$label ",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp :12.sp,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: isTablet ? 7.sp :12.sp, color: Colors.black87),
        ),
      ],
    );
  }
}
