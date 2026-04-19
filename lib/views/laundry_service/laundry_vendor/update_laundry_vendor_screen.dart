import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/laundry_service/laundry_vendor/laundry_vendor_main_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';

import '../../../models/laundry_vendor/laundry_vendor_response_model.dart';
import '../../../providers/laundry_vendor/update_laundry_vendor_provider.dart';
import '../../../widgets/new_label_fields.dart';

class UpdateLaundryVendorScreen extends StatefulWidget {
  final LaundryVendorItem vendorData;

  const UpdateLaundryVendorScreen({super.key, required this.vendorData});

  @override
  State<UpdateLaundryVendorScreen> createState() =>
      _UpdateLaundryVendorScreenState();
}

class _UpdateLaundryVendorScreenState extends State<UpdateLaundryVendorScreen> {
  final TextEditingController _vendorNameController = TextEditingController();
  final TextEditingController _contactPersonNameController =
      TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _gstNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final FocusNode _mobileNumberFocusNode = FocusNode();
  bool _mobileFieldFocused = false;

  final FocusNode _vendorNameFocusNode = FocusNode();
  bool _vendorFieldFocusNode = false;

  final FocusNode _emailFocusNode = FocusNode();
  bool _emailFieldFocusNode = false;

  final FocusNode _contactFocusNode = FocusNode();
  bool _contactFieldFocusNode = false;

  final FocusNode _gstFocusNode = FocusNode();
  bool _gstFieldFocusNode = false;

  bool? _vendorStatus;

  final double fieldGap = 12.0;

  @override
  void initState() {
    super.initState();
    _populateFields();
    _mobileNumberFocusNode.addListener(() {
      setState(() {
        _mobileFieldFocused = _mobileNumberFocusNode.hasFocus;
      });
    });
    _vendorNameFocusNode.addListener(() {
      setState(() {
        _vendorFieldFocusNode = _vendorNameFocusNode.hasFocus;
      });
    });
    _contactFocusNode.addListener(() {
      setState(() {
        _contactFieldFocusNode = _contactFocusNode.hasFocus;
      });
    });
    _emailFocusNode.addListener(() {
      setState(() {
        _emailFieldFocusNode = _emailFocusNode.hasFocus;
      });
    });
    _gstFocusNode.addListener(() {
      setState(() {
        _gstFieldFocusNode = _gstFocusNode.hasFocus;
      });
    });
  }

  void _populateFields() {
    _vendorNameController.text = widget.vendorData.vendorName;
    _contactPersonNameController.text = widget.vendorData.contactPerson;
    _contactNumberController.text = widget.vendorData.mobileNumber;
    _addressController.text = widget.vendorData.address;
    _gstNumberController.text = widget.vendorData.gstNumber;
    _emailController.text = widget.vendorData.email;
    _vendorStatus = widget.vendorData.status;
  }

  @override
  void dispose() {
    _vendorNameController.dispose();
    _contactPersonNameController.dispose();
    _contactNumberController.dispose();
    _addressController.dispose();
    _gstNumberController.dispose();
    _emailController.dispose();

    _mobileNumberFocusNode.dispose();
    _contactFocusNode.dispose();
    _vendorNameFocusNode.dispose();
    _emailFocusNode.dispose();
    _gstFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updateLaundryVendor() async {
    final provider = Provider.of<UpdateLaundryVendorProvider>(
      context,
      listen: false,
    );

    if (_vendorNameController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter Vendor Name');
      return;
    }

    if (_contactPersonNameController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter Contact Person Name');
      return;
    }

    if (_contactNumberController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter Contact Number');
      return;
    }

    if (_contactNumberController.text.trim().length != 10) {
      ToastService.showError(context, 'Contact Number must be 10 digits');
      return;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(_contactNumberController.text.trim())) {
      ToastService.showError(
        context,
        'Contact Number must contain only digits',
      );
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter Email');
      return;
    }

    final email = _emailController.text.trim();
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      ToastService.showError(context, 'Please enter a valid Email address');
      return;
    }

    if (_vendorStatus == null) {
      ToastService.showError(context, 'Please select status');
      return;
    }

    final success = await provider.updateVendor(
      id: widget.vendorData.laundryVendorId,
      vendorName: _vendorNameController.text.trim(),
      gstNumber: _gstNumberController.text.trim(),
      contactPersonName: _contactPersonNameController.text.trim(),
      contactNumber: _contactNumberController.text.trim(),
      address: _addressController.text.trim(),
      email: _emailController.text.trim(),
      status: _vendorStatus!,
    );

    if (success && mounted) {
      ToastService.showSuccess(
        context,
        provider.successMessage ?? 'Laundry Vendor Updated Successfully',
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LaundryVendorMainScreen(),
            ),
          );
        }
      });
    } else if (mounted) {
      ToastService.showError(
        context,
        provider.errorMessage ?? 'Failed to update laundry vendor',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LaundryVendorMainScreen(),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: GradientAppBar(title: "Update Laundry Vendor"),
        body: Consumer<UpdateLaundryVendorProvider>(
          builder: (context, provider, child) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Update laundry vendor details.",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildLabelFieldWithIcon(
                              label: "Vendor Name",
                              hint: _vendorFieldFocusNode
                                  ? ""
                                  : "Enter Vendor Name ",
                              focusNode: _vendorNameFocusNode,
                              controller: _vendorNameController,
                              iconPath: 'assets/images/agent_name.png',
                              isRequired: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z ]'),
                                ),
                              ],
                            ),
                            SizedBox(height: fieldGap.h),

                            buildLabelFieldWithIcon(
                              label: "Contact Person",
                              // hint: "Enter Contact Person",
                              hint: _contactFieldFocusNode
                                  ? ""
                                  : "Enter Contact Person",
                              focusNode: _contactFocusNode,
                              controller: _contactPersonNameController,
                              iconPath: 'assets/images/contact_person_name.png',
                              isRequired: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z ]'),
                                ),
                              ],
                            ),
                            SizedBox(height: fieldGap.h),

                            buildLabelFieldWithIcon(
                              label: "Email",
                              // hint: "Enter Email",
                              hint: _emailFieldFocusNode
                                  ? ""
                                  : "Enter Email ",
                              focusNode: _emailFocusNode,
                              controller: _emailController,
                              iconPath: 'assets/images/agent_name.png',
                              isRequired: true,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            SizedBox(height: fieldGap.h),

                            buildLabelFieldWithIcon(
                              label: "Mobile Number",
                              // hint: "Enter Mobile Number",
                              hint: _mobileFieldFocused
                                  ? ""
                                  : "Enter mobile Number",
                              focusNode: _mobileNumberFocusNode,
                              controller: _contactNumberController,
                              iconPath: 'assets/images/phone_icon.png',
                              isRequired: true,
                              keyboardType: TextInputType.number,
                              length: 10,
                            ),
                            SizedBox(height: fieldGap.h),

                            buildLabelFieldWithIcon(
                              label: "GST Number",
                              // hint: "Enter GST Number",
                              hint: _gstFieldFocusNode
                                  ? ""
                                  : "Enter GST Number ",
                              focusNode: _gstFocusNode,
                              controller: _gstNumberController,
                              iconPath: 'assets/images/contact_person_name.png',
                              isRequired: false,
                            ),
                            SizedBox(height: 15.h),

                            buildCommonDescriptionField(
                              controller: _addressController,
                              label: "Address",
                              hint: "Enter address",
                              isRequired: false,
                              maxlines: 3,
                            ),

                            SizedBox(height: 20.h),

                            Container(
                              padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9F9F9),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: const Color(0xFFE0E0E0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Image.asset(
                                    "assets/images/status.png",
                                    width: isTablet ? 14.w : 22.w,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.info_outline,
                                        size: isTablet ? 12.sp : 16.sp,
                                        color: const Color(0xFF75985E),
                                      );
                                    },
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
                                    scale: isTablet ? 0.7 : 0.9,
                                    child: Switch(
                                      value: _vendorStatus ?? false,
                                      activeColor: Colors.white,
                                      activeTrackColor: const Color.fromARGB(
                                        255,
                                        14,
                                        105,
                                        240,
                                      ),
                                      inactiveThumbColor: const Color.fromARGB(
                                        255,
                                        173,
                                        163,
                                        163,
                                      ),
                                      inactiveTrackColor: const Color(
                                        0xFFE0E0E0,
                                      ),
                                      trackOutlineColor:
                                          WidgetStateProperty.all(
                                            Colors.transparent,
                                          ),
                                      splashRadius: 0,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      onChanged: (v) =>
                                          setState(() => _vendorStatus = v),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (provider.isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),

        bottomNavigationBar: Consumer<UpdateLaundryVendorProvider>(
          builder: (context, provider, child) {
            return Container(
              padding: EdgeInsets.all(16.w),
              color: Colors.white,
              child: SizedBox(
                height: isTablet ? 28.h : 35.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                  ),
                  onPressed: provider.isLoading ? null : _updateLaundryVendor,
                  child: provider.isLoading
                      ? SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          "Update Laundry Vendor",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
