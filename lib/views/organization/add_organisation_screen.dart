import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/organization_model/create_organization_model.dart';
import 'package:hms_backoffice/providers/organization_model/create_organization_service.dart';
import 'package:hms_backoffice/widgets/new_label_fields.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../providers/organization_model/organization_list_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class AddOrganisationScreen extends StatefulWidget {
  const AddOrganisationScreen({super.key});

  @override
  State<AddOrganisationScreen> createState() => _AddOrganisationScreenState();
}

class _AddOrganisationScreenState extends State<AddOrganisationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _typeCtrl = TextEditingController();
  final TextEditingController _websiteCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _dbNameCtrl = TextEditingController();
  final TextEditingController _socialMediaCtrl = TextEditingController();
  final TextEditingController _userCountCtrl = TextEditingController();
  final TextEditingController _branchCountCtrl = TextEditingController();
  final TextEditingController _roomCountCtrl = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  XFile? _selectedImage;
  DateTime? _startDate;
  DateTime? _endDate;
  File? _hotelLogoFile;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _userCountCtrl.text;
    _branchCountCtrl.text;
    _roomCountCtrl.text;

    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = DateTime(now.year + 1, now.month, now.day);

    startDateController.text =
        "${_startDate!.year}-${_startDate!.month.toString().padLeft(2, '0')}-${_startDate!.day.toString().padLeft(2, '0')}";
    endDateController.text =
        "${_endDate!.year}-${_endDate!.month.toString().padLeft(2, '0')}-${_endDate!.day.toString().padLeft(2, '0')}";

    _dbNameCtrl.text = 'hmstest';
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
    _socialMediaCtrl.dispose();
    _userCountCtrl.dispose();
    _branchCountCtrl.dispose();
    _roomCountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = image;
        _hotelLogoFile = File(image.path);
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _hotelLogoFile = null;
    });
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

  Future<void> _saveOrganisation() async {
    if (_nameCtrl.text.isEmpty) {
      ToastService.showError(context, "Please enter Organization Name");
      return;
    }

    if (_typeCtrl.text.isEmpty) {
      ToastService.showError(context, "Please enter Organization Type");
      return;
    }

    if (_dbNameCtrl.text.isEmpty) {
      ToastService.showError(context, "Please enter Database Name");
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

    final contactNo = int.tryParse(_phoneCtrl.text.trim()) ?? 0;
    final userCount = int.tryParse(_userCountCtrl.text.trim()) ?? 0;
    final branchCount = int.tryParse(_branchCountCtrl.text.trim()) ?? 0;
    final roomCount = int.tryParse(_roomCountCtrl.text.trim()) ?? 0;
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

    final model = OrganizationCreateModel(
      contactNo: contactNo,
      userCount: userCount,
      dbName: _dbNameCtrl.text.trim(),
      endDate: _endDate!,
      branchCount: branchCount,
      organizationType: _typeCtrl.text.trim(),
      startDate: _startDate!,
      socialMediaLink: _socialMediaCtrl.text.trim(),
      roomCount: roomCount,
      websiteUrl: _websiteCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      organizationName: _nameCtrl.text.trim(),
      hotelLogo: _hotelLogoFile,
    );

    final provider = Provider.of<CreateOrganizationProvider>(
      context,
      listen: false,
    );
    provider.resetMessages();
    final success = await provider.CreateOrganization(model);
    if (success && provider.successMessage != null) {
      ToastService.showSuccess(context, provider.successMessage!);
      _clearForm();
      final fetchProvider = Provider.of<OrganizationListProvider>(
        context,
        listen: false,
      );
      await fetchProvider.fetchOrganizations(refresh: true);
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pop(context, true);
      });
    } else if (provider.errorMessage != null) {
      ToastService.showError(context, provider.errorMessage!);
    }
  }

  void _clearForm() {
    _nameCtrl.clear();
    _typeCtrl.clear();
    _websiteCtrl.clear();
    _phoneCtrl.clear();
    _emailCtrl.clear();
    _dbNameCtrl.clear();
    _socialMediaCtrl.clear();
    _userCountCtrl.text;
    _branchCountCtrl.text;
    _roomCountCtrl.text;
    _startDate = null;
    _endDate = null;
    _selectedImage = null;
    _hotelLogoFile = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: GradientAppBar(
              title: "Add New Organization",
              onBack: () => Navigator.pop(context),
            ),
            body: Consumer<CreateOrganizationProvider>(
              builder: (context, provider, child) {
                return Column(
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
                );
              },
            ),
            bottomNavigationBar: Consumer<CreateOrganizationProvider>(
              builder: (context, provider, child) {
                return _buildSaveButton(isTablet, provider.isLoading);
              },
            ),
          ),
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
        "Add a new Organization and configure its information with ease.",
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
              isRequired: true,
              length: 10,
            ),
            SizedBox(height: 12.h),

            buildLabelFieldWithIcon(
              label: "Contact Email",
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
            SizedBox(height: 16.h),

            Text(
              "Upload Logo",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF303030),
              ),
            ),
            SizedBox(height: 6.h),

            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: isTablet ? 28.h : 45.h,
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

            if (_selectedImage != null) ...[
              SizedBox(height: 10.h),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.file(
                      File(_selectedImage!.path),
                      width: isTablet ? 60.w : 80.w,
                      height: isTablet ? 60.h : 80.h,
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
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionTab(bool isTablet) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            buildHyphenDatePickerFields(
              context: context,
              label: "Start Date",
              isTablet: isTablet,
              allowFutureDates: true,
              prefixImagePath: "assets/images/organize_startdate.png",
              value: _startDate,
              showCalendarIcon: false,
              isRequired: true,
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
              isTablet: isTablet,
              label: "End Date",
              prefixImagePath: "assets/images/organize_enddate.png",
              value: _endDate,
              showCalendarIcon: false,
              allowFutureDates: true,
              isRequired: true,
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
            SizedBox(height: 5.h),
            buildLabelFieldWithIcon(
              label: "Database Name",
              hint: "--Enter Name--",
              controller: _dbNameCtrl,
              iconPath: "assets/images/organize_database.png",
              isRequired: true,
              readOnly: true,
              enabled: false,
            ),
            SizedBox(height: 20.h),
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

  Widget _buildSaveButton(bool isTablet, bool isLoading) {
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
            onTap: isLoading ? null : _saveOrganisation,
            child: Container(
              height: isTablet ? 30.h : 44.h,
              decoration: BoxDecoration(
                color: isLoading ? Colors.grey : const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: isLoading
                  ? SizedBox(
                      width: isTablet ? 16.w : 20.w,
                      height: isTablet ? 16.h : 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      "Save Organization",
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
