import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/providers/room/update_room_provider.dart';
import 'package:hms_backoffice/views/room/room_management_screen.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/room/room_response_model.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/room/create_room_provider.dart';
import '../../providers/room/room_provider.dart';
import '../../providers/room_type/room_type_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class UpdateRoomScreen extends StatefulWidget {
  final RoomModel room;
  const UpdateRoomScreen({super.key, required this.room});

  @override
  State<UpdateRoomScreen> createState() => _UpdateRoomScreenState();
}

class _UpdateRoomScreenState extends State<UpdateRoomScreen> {
  final _roomNoController = TextEditingController();
  final _descController = TextEditingController();
  String? selectedRoomType;
  int? selectedRoomTypeId;
  bool _isActive = true;
  bool _roomField = true;

  @override
  void initState() {
    super.initState();
    _prefillFormData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRoomTypes();
    });
  }

  void _prefillFormData() {
    _roomNoController.text = widget.room.roomNumber;
    _descController.text = widget.room.description;
    selectedRoomType = widget.room.roomName;
    selectedRoomTypeId = widget.room.roomTypeDetails.roomTypeId;
    _isActive = widget.room.status.toLowerCase() == 'active';
  }

  void _loadRoomTypes() {
    final provider = Provider.of<RoomTypeWithPaginationProvider>(context, listen: false,);
    provider.fetchAllRoomTypesWithContext(context: context, getAll: true);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet = ScreenUtil().screenWidth > 600;
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: GradientAppBar(
              title: "Update Room",
            ),
            body: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Consumer<SelectedBranchProvider>(
                      builder: (context, branchProvider, child) {
                        if (branchProvider.hasSelectedBranch) {
                          return Container(
                            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E8),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: const Color(0xFF75985E),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.business,
                                  size: isTablet ? 13.w : 16.w,
                                  color: const Color(0xFF75985E),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    "Branch: ${branchProvider.selectedBranchName ?? 'Unknown'}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF75985E),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                    SizedBox(height: 16.h),

                    Text(
                      "Update room details and manage it easily.",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        color: const Color(0xFF4A4A4A),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 8.w : 12.w,
                        vertical: isTablet ? 4.h : 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(widget.room.status),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: _getStatusBorderColor(widget.room.status),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: isTablet ? 6.w : 8.w,
                            height: isTablet ? 6.h : 8.h,
                            decoration: BoxDecoration(
                              color: _getStatusDotColor(widget.room.status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            "Status: ${widget.room.status}",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              color: _getStatusTextColor(widget.room.status),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 18.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildLabelFieldWithIcon(
                            label: "Room No",
                            hint: "--Enter Room No--",
                            controller: _roomNoController,
                            iconPath: 'assets/images/room.png',
                            isRequired: true,
                          ),
                          SizedBox(height: 12.h),
                          Consumer<RoomTypeWithPaginationProvider>(
                            builder: (context, provider, child) {
                              if (provider.isLoading &&
                                  provider.roomTypes.isEmpty) {
                                return _buildRoomTypeLoading();
                              }
                              if (provider.roomTypes.isEmpty) {
                                return _buildNoRoomTypesAvailable();
                              }
                              return _buildRoomTypeDropdown(provider);
                            },
                          ),
                          SizedBox(height: 12.h),
                          buildCommonDescriptionField(
                            controller: _descController,
                            label: "Description",
                            hint: "Eg: Corner sea-view room near lift.",
                            isRequired: false,
                          ),
                          SizedBox(height: 5.h),
                          _buildStatusToggleRow(),
                        ],
                      ),
                    ),
                    SizedBox(height: 100.h),
                  ],
                ),
              ),
            ),


            bottomNavigationBar: Consumer<CreateRoomProvider>(
              builder: (context, createRoomProvider, child) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Error Message
                          if (createRoomProvider.errorMessage != null)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(12.w),
                              margin: EdgeInsets.only(bottom: 8.h),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(color: Colors.red, width: 1),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: isTablet ? 13.w : 16.w,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      createRoomProvider.errorMessage!,
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: Colors.red[700],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () =>
                                        createRoomProvider.clearError(),
                                    child: Icon(
                                      Icons.close,
                                      size: isTablet ? 13.w : 16.w,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Success Message
                          if (createRoomProvider.successMessage != null)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(12.w),
                              margin: EdgeInsets.only(bottom: 8.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E8),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: const Color(0xFF75985E),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: isTablet ? 13.w : 16.w,
                                    color: const Color(0xFF75985E),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      createRoomProvider.successMessage!,
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: const Color(0xFF75985E),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),


                          GestureDetector(
                            onTap: createRoomProvider.isLoading
                                ? null
                                : _updateRoom,
                            child: Container(
                              height: isTablet ? 28.h : 38.h,
                              decoration: BoxDecoration(
                                color: createRoomProvider.isLoading
                                    ? Colors.grey[400]
                                    : const Color(0xFF75985E),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              alignment: Alignment.center,
                              child: createRoomProvider.isLoading
                                  ? SizedBox(
                                width: 20.w,
                                height: 20.h,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                  AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                                  : Text(
                                "Update Room", // Changed from "Save Room"
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusToggleRow() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          'assets/images/status.png',
          width: isTablet ? 18.w : 22.w,
          height: isTablet ? 18.h : 22.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Switch(
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                    activeTrackColor: const Color(0xFF2563EB),
                    activeColor: const Color(0xFFFFFFFF),
                    inactiveTrackColor: const Color(0xFFFDEAEA),
                    inactiveThumbColor: const Color(0xFFEB5757),
                    trackOutlineColor: MaterialStateProperty.all(
                      Colors.transparent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFFE9F9E5);
      case 'inactive':
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF2E7D32);
      case 'inactive':
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFF757575);
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFFC8E6C9);
      case 'inactive':
        return const Color(0xFFFFCDD2);
      default:
        return const Color(0xFFE0E0E0);
    }
  }

  Color _getStatusDotColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF4CAF50);
      case 'inactive':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  Widget _buildRoomTypeLoading() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Room Type",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF303030),
          ),
        ),
        SizedBox(height: 6.h),
        Container(
          height: isTablet ? 35.h : 40.h,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ],
    );
  }

  Widget _buildNoRoomTypesAvailable() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Room Type",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF303030),
          ),
        ),
        SizedBox(height: 6.h),
        Container(
          height: isTablet ? 35.h : 40.h,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
          ),
          child: Center(
            child: Text(
              "No room types available",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.grey[600],
              ),
            ),
          ),
        ),
        SizedBox(height: 4.h),
        GestureDetector(
          onTap: _loadRoomTypes,
          child: Text(
            "Tap to retry",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 10.sp,
              color: const Color(0xFF75985E),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoomTypeDropdown(RoomTypeWithPaginationProvider provider) {
    final roomTypes = provider.roomTypes.where((rt) => rt.status ?? false).toList();
    if (provider.isLoading && roomTypes.isEmpty) {
      return _buildRoomTypeLoading();
    }
    if (roomTypes.isEmpty) {
      return _buildNoRoomTypesAvailable();
    }

    final ids = roomTypes.map((rt) => rt.roomTypeId).toList();

    return buildNewDropdown<int>(
      label: "Room Type",
      hint: "Select Room Type",
      value: selectedRoomTypeId,
      items: ids,
      isRequired: true,
      getItemLabel: (id) {
        final rt = roomTypes.firstWhere((r) => r.roomTypeId == id, orElse: () => roomTypes.first);
        return rt.roomTypeName ?? '';
      },
      onChanged: (val) {
        setState(() {
          selectedRoomTypeId = val;
          if (val != null) {
            final selected = roomTypes.firstWhere((r) => r.roomTypeId == val, orElse: () => roomTypes.first);
            selectedRoomType = selected.roomTypeName;
          } else {
            selectedRoomType = null;
          }
        });
        debugPrint("Selected Room Type: $selectedRoomType (ID: $selectedRoomTypeId)");
      },
      showField: _roomField,
      onTapToggle: () {
        setState(() {
          _roomField = !_roomField;
        });
      },
    );
  }


  void _updateRoom() async {
    FocusScope.of(context).unfocus();

    // Validation
    if (_roomNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter room number"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedRoomType == null || selectedRoomTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a room type"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final branchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    if (!branchProvider.hasSelectedBranch) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No branch selected"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final createRoomProvider = Provider.of<UpdateRoomProvider>(
      context,
      listen: false,
    );


    final currentStatus = _isActive ? 'active' : 'inactive';

    final hasChanges =
        _roomNoController.text.trim() != widget.room.roomNumber ||
            _descController.text.trim() != widget.room.description ||
            selectedRoomTypeId != widget.room.roomTypeDetails.roomTypeId ||
            currentStatus.toLowerCase() != widget.room.status.toLowerCase();

    if (!hasChanges) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No changes detected"),
          backgroundColor: Colors.blue,
        ),
      );
      return;
    }

    final success = await createRoomProvider.updateRoom(
      roomId: widget.room.roomId,
      roomTypeId: selectedRoomTypeId!,
      roomNumber: _roomNoController.text.trim(),
      description: _descController.text.trim(),
      status: _isActive,
    );

    ToastService.showSuccess(
      context,
      createRoomProvider.successMessage ?? "Room Updated successfully",
    );

    final roomListProvider = Provider.of<RoomProvider>(context, listen: false);
    await roomListProvider.fetchRooms();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const RoomManagementScreen()),
          (Route<dynamic> route) => route.isFirst,
    );
  }

  @override
  void dispose() {
    _roomNoController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
