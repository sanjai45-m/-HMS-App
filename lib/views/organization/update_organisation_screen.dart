import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart'
    show ToastService;
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/organization_model/update_organization_model.dart';
import 'package:hms_backoffice/providers/organization_model/update_organization_service.dart';
import 'package:hms_backoffice/views/organization/organisation_management_screen.dart';
import 'package:hms_backoffice/widgets/new_label_fields.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../providers/organization_model/organization_list_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class UpdateOrganisationScreen extends StatefulWidget {
  final String name;
  final String type;
  final String website;
  final String phone;
  final String email;
  final String databaseName;
  final String startDate;
  final String endDate;
  final String? imagePath;
  final int organizationId;
  final int roomCount;
  final int branchCount;
  final int userCount;
  final bool status;
  final String socialMediaLink;

  const UpdateOrganisationScreen({
    super.key,
    required this.name,
    required this.type,
    required this.website,
    required this.phone,
    required this.email,
    required this.databaseName,
    required this.startDate,
    required this.endDate,
    required this.organizationId,
    required this.roomCount,
    required this.branchCount,
    required this.userCount,
    required this.status,
    required this.socialMediaLink,
    this.imagePath,
  });

  @override
  State<UpdateOrganisationScreen> createState() =>
      _UpdateOrganisationScreenState();
}

class _UpdateOrganisationScreenState extends State<UpdateOrganisationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameCtrl;
  late TextEditingController _typeCtrl;
  late TextEditingController _websiteCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _dbNameCtrl;
  final TextEditingController _socialMediaCtrl = TextEditingController();
  final TextEditingController _userCountCtrl = TextEditingController();
  final TextEditingController _branchCountCtrl = TextEditingController();
  final TextEditingController _roomCountCtrl = TextEditingController();

  final TextEditingController endDateController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  XFile? _selectedImage;
  File? _selectedImageFile;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _removeLogo = false;
  bool roomstatus = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _nameCtrl = TextEditingController(text: widget.name);
    _typeCtrl = TextEditingController(text: widget.type);
    _websiteCtrl = TextEditingController(text: widget.website);
    _phoneCtrl = TextEditingController(text: widget.phone);
    _emailCtrl = TextEditingController(text: widget.email);
    _dbNameCtrl = TextEditingController(text: widget.databaseName);
    _socialMediaCtrl.text = widget.socialMediaLink;
    _userCountCtrl.text = widget.userCount.toString();
    _roomCountCtrl.text = widget.roomCount.toString();
    _branchCountCtrl.text = widget.branchCount.toString();

    _startDate = _parseDateString(widget.startDate);
    _endDate = _parseDateString(widget.endDate);
    roomstatus = widget.status ?? true;
  }

  DateTime? _parseDateString(String dateStr) {
    if (dateStr.isEmpty) return null;
    try {
      return DateFormat("dd MMM yyyy").parse(dateStr);
    } catch (e) {
      try {
        return DateTime.parse(dateStr);
      } catch (e2) {
        return null;
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    _websiteCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _dbNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = image;
        _selectedImageFile = File(image.path);
        _removeLogo = false;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageFile = null;

      if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
        _removeLogo = true;
      }
    });
  }

  void _restoreImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageFile = null;
      _removeLogo = false;
    });
  }

  Future<void> _updateOrganisation() async {
    if (_nameCtrl.text.isEmpty) {
      ToastService.showError(context, "Please enter Organization Name");
      return;
    }

    if (_typeCtrl.text.isEmpty) {
      ToastService.showError(context, "Please enter Organization Type");
      return;
    }

    if (_startDate == null) {
      ToastService.showError(context, "Please select Start Date");
      return;
    }

    if (_endDate == null) {
      ToastService.showError(context, "Please select End Date");
      return;
    }

    // Trim and get phone text
    final phoneText = _phoneCtrl.text.trim();

    // Validate phone number: must be exactly 10 digits
    if (phoneText.isEmpty) {
      ToastService.showError(context, "Please enter Contact Number");
      return;
    }

    if (phoneText.length != 10) {
      ToastService.showError(context, "Contact Number must be 10 digits");
      return;
    }

    // Ensure it's numeric
    if (!RegExp(r'^\d{10}$').hasMatch(phoneText)) {
      ToastService.showError(
        context,
        "Contact Number must contain only digits",
      );
      return;
    }

    // Now parse safely
    final contactNo = int.parse(phoneText);

    final startDateOnly = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
    );
    final endDateOnly = DateTime(
      _endDate!.year,
      _endDate!.month,
      _endDate!.day,
    );

    if (endDateOnly.isBefore(startDateOnly) ||
        endDateOnly.isAtSameMomentAs(startDateOnly)) {
      ToastService.showError(context, "End Date must be after Start Date");
      return;
    }

    final updateModel = UpdateOrganizationModel(
      contactNo: contactNo ?? 0,
      userCount: int.tryParse(_userCountCtrl.text.trim()) ?? 0,
      endDate: _endDate!,
      branchCount: int.tryParse(_branchCountCtrl.text.trim()) ?? 0,
      organizationType: _typeCtrl.text.trim(),
      organizationId: widget.organizationId,
      removeLogo: _removeLogo,
      startDate: _startDate!,
      socialMediaLink: _socialMediaCtrl.text.trim(),
      status: roomstatus,
      roomCount: int.tryParse(_roomCountCtrl.text.trim()) ?? 0,
      websiteUrl: _websiteCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      organizationName: _nameCtrl.text.trim(),
      hotelLogo: _selectedImageFile,
    );

    final provider = Provider.of<UpdateOrganizationProvider>(
      context,
      listen: false,
    );
    try {
      final success = await provider.updateOrganization(updateModel);

      if (success) {
        ToastService.showSuccess(context, provider.successMessage!);
        final fetchProvider = Provider.of<OrganizationListProvider>(
          context,
          listen: false,
        );
        await fetchProvider.fetchOrganizations(refresh: true);
        pushFast(context, OrganisationManagementScreen(), ms: 100);
      } else {
        ToastService.showError(
          context,
          provider.errorMessage ?? "Failed to update Organization",
        );
      }
    } catch (e) {
      ToastService.showError(context, "An error occurred: $e");
    }
  }

  Future<void> _pickDate(
    BuildContext context,
    DateTime? initialDate,
    Function(DateTime) onPicked,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      useRootNavigator: false,

      builder: (context, child) {
        return Center(
          child: SizedBox(
            height: 520.h,
            child: Transform.scale(
              scale: 0.92,
              child: Theme(
                data: Theme.of(context).copyWith(
                  dialogBackgroundColor: Colors.white,
                  colorScheme: const ColorScheme.light(
                    primary: Color(0xFF75985E),
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF000000),
                    ),
                  ),
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UpdateOrganizationProvider>(
      builder: (context, provider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final bool isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            return GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: GradientAppBar(
                  title: "Edit Organization",
                  onBack: () => Navigator.pop(context),
                ),
                body: Stack(
                  children: [
                    Column(
                      children: [
                        _buildDescriptionBox(isTablet),
                        _buildTabBar(isTablet),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildGeneralInfoTab(isTablet),
                              _buildSubscriptionTab(isTablet),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (provider.isLoading)
                      Container(
                        color: Colors.black.withOpacity(0.5),
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF75985E),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                bottomNavigationBar: _buildUpdateButton(isTablet, provider),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDescriptionBox(bool isTablet) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF4F5F4),
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: Text(
        "Update your Organization details with ease",
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 13.sp,
          height: 1.4,
          color: const Color(0xFF303030),
        ),
      ),
    );
  }

  Widget _buildTabBar(bool isTablet) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF4F5F4),
      padding: EdgeInsets.only(left: 16.w, top: 0.h, bottom: 10.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: isTablet ? 240.w : 290.w,
          height: isTablet ? 28.h : 35.h,
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: TabBar(
            controller: _tabController,
            isScrollable: false,
            labelPadding: EdgeInsets.zero,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: Colors.transparent,
            dividerColor: Colors.transparent,
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            labelColor: Colors.white,
            unselectedLabelColor: const Color(0xFF000000),
            labelStyle: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              fontWeight: FontWeight.w600,
            ),
            indicator: BoxDecoration(
              color: const Color(0xFF75985E),
              borderRadius: BorderRadius.circular(5.r),
            ),
            tabs: const [
              Tab(text: "General Information"),
              Tab(text: "Subscription Details"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralInfoTab(bool isTablet) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildLabelFieldWithIcon(
              label: "Organization Name",
              hint: "--Enter Name--",
              controller: _nameCtrl,
              iconPath: "assets/images/organization.png",
              isRequired: true,
            ),
            SizedBox(height: 12.h),

            buildLabelFieldWithIcon(
              label: "Organization Type",
              hint: "--Enter Type--",
              controller: _typeCtrl,
              iconPath: "assets/images/organization.png",
              isRequired: true,
            ),
            SizedBox(height: 12.h),

            buildLabelFieldWithIcon(
              label: "Website URL",
              hint: "--Enter--",
              controller: _websiteCtrl,
              iconPath: "assets/images/organize_weblink.png",
              keyboardType: TextInputType.url,
              isRequired: false,
            ),
            SizedBox(height: 12.h),
            buildLabelFieldWithIcon(
              label: "Social Media Link",
              hint: "--Enter--",
              controller: _socialMediaCtrl,
              iconPath: "assets/images/organize_weblink.png",
              keyboardType: TextInputType.url,
              isRequired: false,
            ),
            SizedBox(height: 12.h),

            buildLabelFieldWithIcon(
              label: "Contact Number",
              hint: "--Enter--",
              controller: _phoneCtrl,
              iconPath: "assets/images/organize_contact.png",
              keyboardType: TextInputType.phone,
              isRequired: false,
              length: 10,
            ),
            SizedBox(height: 12.h),

            buildLabelFieldWithIcon(
              label: "Contact Email ",
              hint: "--Enter--",
              controller: _emailCtrl,
              iconPath: "assets/images/organize_mail.png",
              keyboardType: TextInputType.emailAddress,
              isRequired: false,
            ),
            SizedBox(height: 12.h),
            buildLabelFieldWithIcon(
              label: "User Count",
              hint: "0",
              controller: _userCountCtrl,
              iconPath: "assets/images/users.png",
              keyboardType: TextInputType.number,
              isRequired: false,
            ),
            SizedBox(height: 12.h),

            buildLabelFieldWithIcon(
              label: "Room Count",
              hint: "0",
              controller: _roomCountCtrl,
              iconPath: "assets/images/room.png",
              keyboardType: TextInputType.number,
              isRequired: false,
            ),

            Row(
              children: [
                Image.asset(
                  "assets/images/roomservice.png",
                  width: isTablet ? 15.w : 22.w,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    "Status",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
                Transform.scale(
                  scale: 0.9,
                  child: Switch(
                    value: roomstatus,
                    activeColor: Colors.white,
                    activeTrackColor: const Color.fromARGB(255, 14, 105, 240),
                    inactiveThumbColor: const Color.fromARGB(
                      255,
                      173,
                      163,
                      163,
                    ),
                    inactiveTrackColor: const Color(0xFFE0E0E0),
                    trackOutlineColor: WidgetStateProperty.all(
                      Colors.transparent,
                    ),
                    splashRadius: 0,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (v) => setState(() => roomstatus = v),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Upload Image",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF303030),
                  ),
                ),
                if (_removeLogo &&
                    widget.imagePath != null &&
                    widget.imagePath!.isNotEmpty)
                  GestureDetector(
                    onTap: _restoreImage,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF75985E),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        "Restore",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 6.h),

            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: isTablet ? 28.h : 30.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  color: Colors.white,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/images/organize_addattachment.png",
                      width: isTablet ? 12.w : 18.w,
                      height: isTablet ? 12.h : 18.h,
                      color: const Color(0xFF75985E),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Add Attachment",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10.h),
            if (_selectedImage != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.file(
                      File(_selectedImage!.path),
                      width: isTablet ? 60.w : 60.w,
                      height: isTablet ? 60.h : 60.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: _removeImage,
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: isTablet ? 8.sp : 12.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else if (!_removeLogo &&
                widget.imagePath != null &&
                widget.imagePath!.isNotEmpty)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: _buildExistingImage(widget.imagePath!, isTablet),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: _removeImage,
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: isTablet ? 8.sp : 12.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExistingImage(String path, bool isTablet) {
    ImageProvider provider;

    provider = NetworkImage('${BaseUrl.imageUrl}${path}'.trim());

    return Image(
      image: provider,
      width: isTablet ? 60.w : 80.w,
      height: isTablet ? 60.h : 80.h,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container();
      },
    );
  }

  Widget _buildSubscriptionTab(bool isTablet) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            buildHyphenDatePickerFields(
              context: context,
              label: "Start Date",
              labelFontWeight: FontWeight.w500,
              labelStyle: TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
              allowFutureDates: true,
              prefixImagePath: "assets/images/organize_startdate.png",
              value: _startDate,
              showCalendarIcon: false,
              isRequired: true,
              isTablet: isTablet,
              dateOnly: true,
              controller: startDateController,
              onChanged: (picked) {
                setState(() {
                  _startDate = DateTime(picked.year, picked.month, picked.day);
                  startDateController.text =
                      "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                });
              },
            ),
            buildHyphenDatePickerFields(
              context: context,
              label: "End Date",
              prefixImagePath: "assets/images/organize_enddate.png",
              value: _endDate,
              labelFontWeight: FontWeight.w500,
              labelStyle: TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
              showCalendarIcon: false,
              allowFutureDates: true,
              isRequired: true,
              isTablet: isTablet,
              dateOnly: true,
              controller: endDateController,
              onChanged: (picked) {
                setState(() {
                  _endDate = DateTime(picked.year, picked.month, picked.day);
                  endDateController.text =
                      "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                });
              },
            ),
            Row(
              children: [
                Image.asset(
                  "assets/images/branch.png",
                  width: isTablet ? 14.w : 20.w,
                  height: isTablet ? 14.h : 20.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 10.w),
                Text(
                  "Branch Count",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF303030),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 80.w,
                  child: TextField(
                    controller: _branchCountCtrl,
                    textAlign: TextAlign.end,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 13.sp,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: "0",
                      hintStyle: TextStyle(
                        fontSize: isTablet ? 7.sp : 13.sp,
                        color: Colors.grey,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomRow({
    required String iconPath,
    required String label,
    required Widget rightWidget,
    required bool isTablet,
  }) {
    return Row(
      children: [
        Image.asset(
          iconPath,
          width: isTablet ? 14.w : 20.w,
          height: isTablet ? 14.h : 20.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF303030),
          ),
        ),
        const Spacer(),
        rightWidget,
      ],
    );
  }

  Widget _buildCalendarWidget(
    BuildContext context,
    DateTime? date,
    Function(DateTime) onSelect,
    bool isTablet,
  ) {
    return GestureDetector(
      onTap: () => _pickDate(context, date, onSelect),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (date != null) ...[
            Text(
              DateFormat("dd MMM yyyy").format(date),
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(width: 8.w),
          ],
          Image.asset(
            "assets/images/organize_calender.png",
            width: isTablet ? 14.w : 18.w,
            height: isTablet ? 14.h : 18.h,
            color: const Color(0xFF303030),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateButton(
    bool isTablet,
    UpdateOrganizationProvider provider,
  ) {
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
          child: GestureDetector(
            onTap: provider.isLoading ? null : _updateOrganisation,
            child: Container(
              height: isTablet ? 30.h : 44.h,
              decoration: BoxDecoration(
                color: provider.isLoading
                    ? Colors.grey[400]
                    : const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: provider.isLoading
                  ? SizedBox(
                      width: isTablet ? 16.w : 20.w,
                      height: isTablet ? 16.h : 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      "Update Organization",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
