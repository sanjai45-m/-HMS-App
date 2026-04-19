import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/branch/branch_list_response_model.dart';
import '../../models/branch/update_branch_model.dart';
import '../../providers/branch/branch_list_provider.dart';
import '../../providers/branch/update_branch_provider.dart';
import '../../providers/organization/getall_organization_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class UpdateBranchScreen extends StatefulWidget {
  final BranchItem? branchItem;

  const UpdateBranchScreen({super.key, this.branchItem});

  @override
  State<UpdateBranchScreen> createState() => _UpdateBranchScreenState();
}

class _UpdateBranchScreenState extends State<UpdateBranchScreen> {
  File? _selectedImage;
  late TextEditingController _branchNameController;
  late TextEditingController _emailController;
  late TextEditingController _gstController;
  late TextEditingController _addressLine1Controller;
  late TextEditingController _addressLine2Controller;
  late TextEditingController _countryController;
  late TextEditingController _stateController;
  late TextEditingController _cityController;
  String? _selectedOrganization;
  bool _organizationField = false;
  final double fieldGap = 6.h;
  List<File> _hotelImages = [];
  late bool _isActive;

  @override
  void initState() {
    super.initState();

    _branchNameController = TextEditingController();
    _emailController = TextEditingController();
    _gstController = TextEditingController();
    _addressLine1Controller = TextEditingController();
    _addressLine2Controller = TextEditingController();
    _countryController = TextEditingController();
    _stateController = TextEditingController();
    _cityController = TextEditingController();

    _populateFormData();

    Future.microtask(() {
      final orgProvider = context.read<GetAllOrganizationsProvider>();
      if (orgProvider.organizations.isEmpty) {
        orgProvider.fetchAllOrganizations();
      }
    });
  }

  void _populateFormData() {
    if (widget.branchItem != null) {
      final branch = widget.branchItem!;
      _branchNameController.text = branch.branchName;
      _emailController.text = branch.email;
      _gstController.text = branch.gstnumber;
      _selectedOrganization = branch.organizationName;
      _isActive = branch.branchIsActive;
      if (branch.address != null) {
        _addressLine1Controller.text = branch.address!.addressLine1;
        _addressLine2Controller.text = branch.address!.addressLine2;
        _countryController.text = branch.address!.countryName;
        _stateController.text = branch.address!.stateName;
        _cityController.text = branch.address!.cityName;
      }
    }
  }

  Future<void> _handleFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: false,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result == null) return;

    final file = result.files.single;
    if (file.path == null) {
      ToastService.showError(context, "Selected file path is not available.");
      return;
    }

    setState(() {
      _selectedImage = File(file.path!);
      _hotelImages = [_selectedImage!];
    });
    ToastService.showSuccess(context, "Attachment added.");
  }

  @override
  void dispose() {
    _branchNameController.dispose();
    _emailController.dispose();
    _gstController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final green = const Color(0xFF75985E);

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(title: "Update Branch"),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Update Branch Details",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF303030),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: _handleFile,
                            child: Container(
                              width: isTablet ? 45.w : 60.w,
                              height: isTablet ? 40.w : 55.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.rectangle,
                                color: const Color(0xFFEAEAEA),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: _selectedImage != null
                                  ? Image.file(_selectedImage!,
                                      fit: BoxFit.cover,)
                                  : (widget.branchItem?.hotelImageUrl != null && widget.branchItem!.hotelImageUrl!.isNotEmpty)
                                  ? Image.network(
                                      widget.branchItem!.hotelImageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _buildDefaultImage(),
                                    ) : _buildDefaultImage(),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: _handleFile,
                                child: Container(
                                  width: 60.w,
                                  height: 17.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4.r),
                                    border: Border.all(color: const Color(0xFFDFDFDF),),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Upload",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      color: const Color(0xFF4B5563),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                "PNG/JPEG (Max 5mb)",
                                style: TextStyle(
                                  color: const Color(0xFF75985E),
                                  fontSize: isTablet ? 7.sp : 10.sp,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _buildIconFieldRow(
                        icon: 'assets/images/branch_name.png',
                        label: "Branch Name",
                        hint: "--Enter Branch--",
                        isRequired: true,
                        controller: _branchNameController,
                        labelColor: Color(0xff3A3C43),
                        hintColor: Color(0xff6F7176),
                      ),
                      SizedBox(height: fieldGap),
                      _buildIconFieldRow(
                        icon: 'assets/images/email_icons.png',
                        label: "Email",
                        hint: "--Enter Email--",
                        controller: _emailController,
                        labelColor: Color(0xff3A3C43),
                        hintColor: Color(0xff6F7176),
                      ),
                      SizedBox(height: fieldGap),
                      _buildIconFieldRow(
                        icon: 'assets/images/gst.png',
                        label: "GST Number",
                        hint: "--Enter GST--",
                        controller: _gstController,
                        labelColor: Color(0xff3A3C43),
                        hintColor: Color(0xff6F7176),
                      ),
                      SizedBox(height: 10.h),
                      Consumer<GetAllOrganizationsProvider>(
                        builder: (context, provider, _) {
                          final org = provider.organizations;
                          final orgNames = org.map((e) => e.organizationName).toList();
                          return buildDropdownWithIcon<String>(
                            label: "Organization",
                            hint: "Select",
                            value: _selectedOrganization,
                            iconPath: 'assets/images/department.png',
                            items: orgNames,
                            isRequired: true,
                            getItemLabel: (s) => s,
                            onChanged: (val) {
                              setState(() {
                                _selectedOrganization = val;
                              });
                            },
                            showField: _organizationField,
                            onTapToggle: () {
                              setState(() {
                                _organizationField = !_organizationField;
                              });
                            },
                          );
                        },
                      ),
                      SizedBox(height: 10.h),
                      _buildBoxedAddressField(
                        icon: 'assets/images/location.png',
                        label: "Address Line 1",
                        hint: "Street address, building name, etc.",
                        controller: _addressLine1Controller,
                      ),
                      SizedBox(height: 6.h),
                      _buildBoxedAddressField(
                        icon: 'assets/images/location.png',
                        label: "Address Line 2",
                        hint: "Apartment, suite, unit, etc.",
                        controller: _addressLine2Controller,
                      ),
                      SizedBox(height: 10.h),

                      _buildIconFieldRow(
                        icon: 'assets/images/country.png',
                        label: "Country",
                        hint: "--Enter Country--",
                        controller: _countryController,
                        labelColor: Color(0xff3A3C43),
                        hintColor: Color(0xff6F7176),
                      ),
                      SizedBox(height: fieldGap),
                      _buildIconFieldRow(
                        icon: 'assets/images/department.png',
                        label: "State",
                        hint: "--Enter State--",
                        controller: _stateController,
                        labelColor: Color(0xff3A3C43),
                        hintColor: Color(0xff6F7176),
                      ),
                      SizedBox(height: fieldGap),
                      _buildIconFieldRow(
                        icon: 'assets/images/city.png',
                        label: "City",
                        hint: "--Enter City--",
                        controller: _cityController,
                        labelColor: Color(0xff3A3C43),
                        hintColor: Color(0xff6F7176),
                      ),
                      SizedBox(height: 12.h),
                      _buildStatusToggleRow(),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
              ],
            ),
          ),

          bottomNavigationBar: Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 6.h),
            child: SafeArea(
              child: Consumer<UpdateBranchProvider>(
                builder: (context, updateProvider, _) {
                  return SizedBox(
                    width: double.infinity,
                    height:  isTablet ? 30.h : 40.h,
                    child: ElevatedButton(
                      onPressed: updateProvider.isLoading
                          ? null
                          : () async {
                              _updateBranch(updateProvider);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: updateProvider.isLoading
                          ? SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              "Update Branch",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp :  13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  );
                },
              ),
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
          width: isTablet ? 15.w :22.w,
          height: isTablet ? 15.h :22.h,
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
                  fontSize: isTablet ? 8.sp :13.sp,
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

  Widget _buildDefaultImage() {
    return Image.asset('assets/images/dummy.png', fit: BoxFit.cover);
  }

  void _updateBranch(UpdateBranchProvider updateProvider) async {

    if (_branchNameController.text.isEmpty) {
      ToastService.showError(context, "Please enter branch name");
      return;
    }

    if (_selectedOrganization == null) {
      ToastService.showError(context, "Please select organization");
      return;
    }

    final orgProvider = context.read<GetAllOrganizationsProvider>();
    final selectedOrg = orgProvider.organizations.firstWhere(
      (org) => org.organizationName == _selectedOrganization,
      orElse: () => orgProvider.organizations.first,
    );

    final updateBranchModel = UpdateBranchModel(
      branchId: widget.branchItem?.branchId ?? 0,
      branchName: _branchNameController.text,
      description: widget.branchItem?.description ?? '',
      starRating: widget.branchItem?.starRating ?? 0.0,
      countryCode: widget.branchItem?.countryCode ?? '+91',
      telephoneNumber: widget.branchItem?.telephoneNumber ?? '',
      email: _emailController.text,
      isActive: _isActive,
      gstNumber: _gstController.text,
      organizationId: selectedOrg.organizationId,
      address: UpdateBranchAddress(
        addressId: widget.branchItem?.address?.addressId ?? 0,
        country: _countryController.text,
        state: _stateController.text,
        city: _cityController.text,
        addressLine1: _addressLine1Controller.text,
        addressLine2: _addressLine2Controller.text.isNotEmpty
            ? _addressLine2Controller.text : null,
        addressLine3: widget.branchItem?.address?.addressLine3,
        latitude: widget.branchItem?.address?.latitude,
        longitude: widget.branchItem?.address?.longitude,
        isActive: widget.branchItem?.address?.isActive ?? true,
      ),
      bankDetailsJson: [],
      imageIdsToDelete: null,
    );

    final success = await updateProvider.updateBranch(
      updateBranchModel, _hotelImages.isNotEmpty ? _hotelImages : null,);

    if (success) {
      final provider = context.read<BranchListProvider>();
      provider.fetchBranchList(statusType: "all");
      Navigator.pop(context, true);
      ToastService.showSuccess(context,
        updateProvider.successMessage ?? "Branch updated successfully!",);
    } else {
      ToastService.showError(context,
        updateProvider.errorMessage ?? "Failed to update branch",
      );
    }
  }

  Widget _buildIconFieldRow({
    required String icon,
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isRequired = false,
    Color? labelColor,
    Color? hintColor,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(icon, width: isTablet ? 10.w :  18.w, height:  isTablet ? 10.h :18.h),
        SizedBox(width: 6.w),
        Expanded(
          child: buildHyphenNewLabelField(
              label: label,
              hint: hint,
              controller: controller,
              labelColor: labelColor,
              hintColor: hintColor,
              isRequired: isRequired
          ),
        ),
      ],
    );
  }


  Widget _buildBoxedAddressField({
    required String icon,
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(icon, width:  isTablet ? 12.w :19.w, height: isTablet ? 12.h : 19.h),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize:  isTablet ? 8.sp : 12.5.sp,
                color: const Color(0xFF3A3C43),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(6.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
          child: TextField(
            controller: controller,
            maxLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(250)],
            style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp,),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              hintStyle: TextStyle(
                color: const Color(0xFF666666),
                fontSize:  isTablet ? 8.sp :12.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
