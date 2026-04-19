import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../providers/laundry_vendor/create_edit_laundry_vendor_provider.dart';
import '../../../providers/laundry_vendor/laundry_vendor_provider.dart';
import '../../../widgets/new_label_fields.dart';
import 'laundry_vendor_main_screen.dart';

class CreateLaundryVendor extends StatefulWidget {
  const CreateLaundryVendor({super.key});

  @override
  State<CreateLaundryVendor> createState() => _CreateLaundryVendorState();
}

class _CreateLaundryVendorState extends State<CreateLaundryVendor> {
  final TextEditingController _vendorNameController = TextEditingController();
  final TextEditingController _contactPersonNameController =
      TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();

  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _gstNumberController = TextEditingController();
  final TextEditingController _emailNameController = TextEditingController();

  final double fieldGap = 12.0;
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
  String? selectedAgentType;
  String? selectedCommissionType;
  String? selectedCommissionAppliedOn;
  String? selectedBillingCycle;
  String? selectedSettlementType;
  String? selectedPaymentTerms;
  @override
  void initState() {
    super.initState();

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

  @override
  void dispose() {
    _vendorNameController.dispose();
    _contactPersonNameController.dispose();
    _contactNumberController.dispose();
    _addressController.dispose();
    _gstNumberController.dispose();
    _emailNameController.dispose();
    _mobileNumberFocusNode.dispose();
    _contactFocusNode.dispose();
    _vendorNameFocusNode.dispose();
    _emailFocusNode.dispose();
    _gstFocusNode.dispose();

    super.dispose();
  }

  Future<void> _createLaundryVendor() async {
    final provider = Provider.of<CreateLaundryVendorProvider>(
      context,
      listen: false,
    );

    if (_vendorNameController.text.isEmpty) {
      ToastService.showError(context, 'Please enter Vendor Name');
      return;
    }

    if (_contactPersonNameController.text.isEmpty) {
      ToastService.showError(context, 'Please enter Contact Person Name');
      return;
    }

    if (_contactNumberController.text.isEmpty) {
      ToastService.showError(context, 'Please enter Contact Number');
      return;
    }

    if (_contactNumberController.text.length != 10) {
      ToastService.showError(context, 'Contact Number must be 10 digits');
      return;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(_contactNumberController.text)) {
      ToastService.showError(
        context,
        'Contact Number must contain only digits',
      );
      return;
    }
    if (_emailNameController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter Email');
      return;
    }

    final email = _emailNameController.text.trim();

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      ToastService.showError(context, 'Please enter a valid Email address');
      return;
    }

    final success = await provider.createVendor(
      vendorName: _vendorNameController.text.trim(),
      gstNumber: _gstNumberController.text.trim(),
      contactPersonName: _contactPersonNameController.text.isEmpty
          ? ''
          : _contactPersonNameController.text.trim(),
      contactNumber: _contactNumberController.text.trim(),
      address: _addressController.text.isEmpty
          ? ''
          : _addressController.text.trim(),
      email: _emailNameController.text.trim(),
    );

    if (success) {
      ToastService.showSuccess(
        context,
        provider.successMessage ?? 'Laundry Vendor Created Successfully',
      );
      final travelAgentProvider = Provider.of<LaundryVendorProvider>(
        context,
        listen: false,
      );

      String statusType = "all";

      await travelAgentProvider.fetchLaundryVendors(
        statusType: statusType,
        loadMore: false,
      );
      pushFast(context, LaundryVendorMainScreen(), ms: 100);
    } else {
      ToastService.showError(
        context,
        provider.errorMessage ?? 'Something went wrong',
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
            MaterialPageRoute(builder: (context) => LaundryVendorMainScreen()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: GradientAppBar(title: "Add Laundry Vendor"),
        body: Consumer<CreateLaundryVendorProvider>(
          builder: (context, provider, child) {
            return GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Stack(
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
                          "Enter Laundry Vendor details to create a new profile.",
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
                                    : "Enter Vendor Name",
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
                                label: "Contact Person ",
                                hint: _contactFieldFocusNode
                                    ? ""
                                    : "Enter Contact Person",
                                focusNode: _contactFocusNode,
                                controller: _contactPersonNameController,
                                iconPath:
                                    'assets/images/contact_person_name.png',
                                isRequired: true,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z ]'),
                                  ),
                                ],
                              ),
                              SizedBox(height: fieldGap.h),
                              buildLabelFieldWithIcon(
                                label: "Email ",
                                hint: _emailFieldFocusNode
                                    ? ""
                                    : "Enter Email ",
                                focusNode: _emailFocusNode,
                                controller: _emailNameController,
                                iconPath: 'assets/images/agent_name.png',
                                isRequired: true,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              SizedBox(height: fieldGap.h),

                              buildLabelFieldWithIcon(
                                label: "mobile Number",
                                hint: _mobileFieldFocused
                                    ? ""
                                    : "Enter mobile Number",
                                controller: _contactNumberController,
                                iconPath: 'assets/images/phone_icon.png',
                                isRequired: true,
                                focusNode: _mobileNumberFocusNode,
                                keyboardType: TextInputType.number,
                                length: 10,
                              ),
                              SizedBox(height: fieldGap.h),

                              buildLabelFieldWithIcon(
                                label: "Gst Number",
                                hint: _gstFieldFocusNode
                                    ? ""
                                    : "Enter GST Number ",
                                focusNode: _gstFocusNode,
                                controller: _gstNumberController,
                                iconPath:
                                    'assets/images/contact_person_name.png',
                                isRequired: false,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z0-9 ]'), // ✅ added 0-9
                                  ),
                                ],
                              ),
                              SizedBox(height: 15.h),

                              buildCommonDescriptionField(
                                controller: _addressController,
                                label: "Address",
                                hint: "Enter address",
                                isRequired: false,
                                maxlines: 3,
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
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            );
          },
        ),

        bottomNavigationBar: Consumer<CreateLaundryVendorProvider>(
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
                  onPressed: provider.isLoading ? null : _createLaundryVendor,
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
                          "Save Laundry Vendor",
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
