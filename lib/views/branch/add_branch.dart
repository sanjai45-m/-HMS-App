import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/branch/create_branch_model.dart';
import '../../providers/branch/branch_list_provider.dart';
import '../../providers/branch/create_branch_provider.dart';
import '../../providers/organization/getall_organization_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class AddBranchScreen extends StatefulWidget {
  const AddBranchScreen({super.key});

  @override
  State<AddBranchScreen> createState() => _AddBranchScreenState();
}

class _AddBranchScreenState extends State<AddBranchScreen> {
  File? _selectedImage;

  final _branchNameController = TextEditingController();
  final _branchCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _gstController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _countryController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  String? _selectedOrganization;
  bool _organizationField = false;
  final double fieldGap = 6.h;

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
    });
    ToastService.showSuccess(context, "Attachment added.");
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GetAllOrganizationsProvider>(
        context,
        listen: false,
      ).fetchAllOrganizations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final green = const Color(0xFF75985E);

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(title: "Add New Branch"),

          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Fill Branch Details",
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
                                width: isTablet ? 35.w : 60.w,
                                height: isTablet ? 35.w : 55.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.rectangle,
                                  color: const Color(0xFFEAEAEA),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: _selectedImage != null
                                    ? Image.file(
                                        _selectedImage!,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        'assets/images/dummy.png',
                                        fit: BoxFit.cover,
                                      ),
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
                                      border: Border.all(
                                        color: const Color(0xFFDFDFDF),
                                      ),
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
                          controller: _branchNameController,
                          labelColor: Color(0xff3A3C43),
                          hintColor: Color(0xff6F7176),
                          isRequired: true
                        ),
                        SizedBox(height: fieldGap),
                        _buildIconFieldRow(
                          icon: 'assets/images/branch_name.png',
                          label: "Branch Code",
                          hint: "--Enter Branch Code--",
                          controller: _branchCodeController,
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
                            final orgNames = org
                                .map((e) => e.organizationName)
                                .toList();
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
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                ],
              ),
            ),
          ),

          bottomNavigationBar: Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 6.h),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height:  isTablet ? 30.h : 40.h,
                child: ElevatedButton(
                  onPressed: () async {

                    final createBranchProvider = context.read<CreateBranchProvider>();
                    final orgProvider = context.read<GetAllOrganizationsProvider>();

                    if (_branchNameController.text.isEmpty ||
                        _selectedOrganization == null) {
                      ToastService.showError(context, "Please fill all required fields.",);
                      return;
                    }
                    final selectedOrg = orgProvider.organizations.firstWhere((org) => org.organizationName ==
                        _selectedOrganization,);
                    final bool _isAddressProvided = _addressLine1Controller.text.trim().isNotEmpty ||
                        _addressLine2Controller.text.trim().isNotEmpty ||
                        _countryController.text.trim().isNotEmpty ||
                        _stateController.text.trim().isNotEmpty ||
                        _cityController.text.trim().isNotEmpty;

                    final branchModel = CreateBranchModel(
                      branchName: _branchNameController.text.trim(),
                      description: '',
                      starRating: 1,
                      countryCode: '',
                      telephoneNumber: '',
                      email: _emailController.text.trim(),
                      gstNumber: _gstController.text.trim(),
                      organizationId: selectedOrg.organizationId,
                      address: _isAddressProvided
                          ? BranchAddress(
                        country: _countryController.text.trim(),
                        state: _stateController.text.trim(),
                        city: _cityController.text.trim(),
                        addressLine1: _addressLine1Controller.text.trim(),
                        addressLine2: _addressLine2Controller.text.trim().isNotEmpty
                            ? _addressLine2Controller.text.trim()
                            : null,
                        addressLine3: null,
                        latitude: null,
                        longitude: null,
                        isActive: true,
                      ) : null,
                      bankDetailsJson: [],
                    );
                    print(branchModel.toJson());
                    final success = await createBranchProvider.createBranch(
                      branchModel,
                      _selectedImage != null ? [_selectedImage!] : null,
                    );

                    if (success) {
                      final provider = context.read<BranchListProvider>();
                      provider.fetchBranchList(statusType: "all");
                      ToastService.showSuccess(context, "Branch created successfully.",);
                      Navigator.pop(context);
                    } else {
                      ToastService.showError(context,
                        createBranchProvider.errorMessage ?? 'Failed to create branch.',
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    "Save Branch",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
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
            Image.asset(icon, width:  isTablet ? 10.w : 19.w, height:  isTablet ? 10.h : 19.h),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.5.sp,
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
            inputFormatters: [
              LengthLimitingTextInputFormatter(250),
            ],
            style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              hintStyle: TextStyle(
                color: const Color(0xFF666666),
                fontSize: isTablet ? 8.sp : 12.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIconDropdown<T>({
    required String icon,
    required String label,
    required String hint,
    required T? value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(icon, width: 18.w, height: 18.h),
        SizedBox(width: 6.w),
        Expanded(
          child: buildHyphenNewDropdown<T>(
            label: label,
            hint: hint,
            value: value,
            items: items,
            onChanged: onChanged,
            getItemLabel: (item) => item.toString(),
          ),
        ),
      ],
    );
  }
}
