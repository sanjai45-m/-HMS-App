import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/vendor/vendor_create_request.dart';
import '../../providers/vendor/create_vendor_provider.dart';
import '../../widgets/new_label_fields.dart';

class CreateVendorScreen extends StatefulWidget {
  const CreateVendorScreen({super.key});

  @override
  State<CreateVendorScreen> createState() => _CreateVendorScreenState();
}

class _CreateVendorScreenState extends State<CreateVendorScreen> {
  String selectedPayment = "Cash";

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController openingBalanceController =
      TextEditingController();
  final TextEditingController panDetailsController = TextEditingController();
  final TextEditingController contactPersonFirstNameController =
      TextEditingController();
  final TextEditingController contactPersonLastNameController =
  TextEditingController();
  final TextEditingController contactMobileController = TextEditingController();

  bool _isGstRegistered = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width > 600;

    return ChangeNotifierProvider(
      create: (_) => CreateVendorProvider(),
      child: Consumer<CreateVendorProvider>(
        builder: (context, vendorProvider, _) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Scaffold(
              backgroundColor: const Color(0xffF9F9F9),
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(120.h),
                child: Container(
                  decoration: const BoxDecoration(color: Color(0xFF75985E)),
                  padding: EdgeInsets.only(
                    top: 45.h,
                    left: 12.w,
                    right: 12.w,
                    bottom: 5.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          height: isTablet ? 20.h : 30.h,
                          width: isTablet ? 20.w : 29.w,
                          child: Image.asset('assets/images/green_back.png'),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          "Add Vendor",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 29.w, height: 30.h),
                    ],
                  ),
                ),
              ),

              body: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("BASIC DETAILS"),
                    _buildBasicDetailsCard(),
                    _buildSectionTitle("OTHER DETAILS"),
                    _buildOtherDetailsCard(),
                    _buildSectionTitle("CONTACT PERSON"),
                    _buildContactDetailsCard(),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),

              bottomNavigationBar: Container(
                height: isTablet ? 55.h : 70.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      spreadRadius: 0,
                      blurRadius: 2,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    height: isTablet ? 35.h : 45.h,
                    margin: EdgeInsets.only(bottom: isTablet ? 5.h : 8.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: isTablet ? 3.h : 5.h,
                    ),
                    child: ElevatedButton(
                      onPressed: vendorProvider.isLoading
                          ? null
                          : () async {
                              await _handleSaveVendor(context, vendorProvider);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff75985E),
                        minimumSize: Size(double.infinity, isTablet ? 30.h : 40.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: vendorProvider.isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            )
                          : Text(
                              'Save',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleSaveVendor(
    BuildContext context,
    CreateVendorProvider provider,
  ) async {
    final String fName = firstNameController.text.trim();
    final String cName = companyNameController.text.trim();
    final String mobile = mobileController.text.trim();
    final String lName = lastNameController.text.trim();
    final String contactMobile = contactMobileController.text.trim();
    final String opening_balance = openingBalanceController.text.trim();


    // Validate required fields
    if (fName.isEmpty ) {
      ToastService.showError(context, "First Name is required");
      return;
    }
    if (cName.isEmpty) {
      ToastService.showError(context, "Company Name is required");
      return;
    }
    if(mobile.isEmpty){
      ToastService.showError(context, "Mobile Number is required");
      return;
    }
    if(opening_balance.isEmpty){
      ToastService.showError(context, "Opening Balance is required");
      return;
    }

    // Validate primary mobile number format
    if (!_isValidMobileNumber(mobile)) {
      ToastService.showError(
        context,
        "Primary Mobile Number must be exactly 10 digits",
      );
      return;
    }



    // Additional validation for numeric check
    if (!_isNumeric(mobile)) {
      ToastService.showError(
        context,
        "Primary Mobile Number must contain only numbers",
      );
      return;
    }


    if (contactMobile.isNotEmpty && !_isNumeric(contactMobile)) {
      ToastService.showError(
        context,
        "Contact Person Mobile Number must contain only numbers",
      );
      return;
    }

    final vendor = CreateVendorModel(
      firstName: fName,
      lastName: lName,
      companyName: cName,
      primaryPhone: int.parse(mobile),
      primaryEmail: emailController.text.trim(),
      webSite: websiteController.text.trim(),
      openingBalance:
          double.tryParse(openingBalanceController.text.trim()) ?? 0.0,
      panNumber: panDetailsController.text.trim(),
      paymentTerms: selectedPayment,
      isMsmeRegistered: _isGstRegistered,
      contactPerson: contactPersonFirstNameController.text.trim() + " " + contactPersonLastNameController.text.trim(),
      contactPersonPhone: contactMobile.isNotEmpty
          ? (int.tryParse(contactMobile) ?? 0)
          : 0,
      addressDetails: addressController.text.trim(),
    );

    final success = await provider.CreateVendorDetails(vendor, context);

    if (success) {
      ToastService.showSuccess(
        context,
        provider.successMessage ?? "Vendor created successfully!",
      );
        Navigator.pop(context, true);
    } else {
      ToastService.showError(
        context,
        provider.errorMessage ?? "Failed to create vendor.",
      );
    }
  }

  // Helper method to validate mobile number
  bool _isValidMobileNumber(String mobile) {
    // Check if it's exactly 10 digits
    if (mobile.length != 10) {
      return false;
    }

    // Check if it contains only digits
    return RegExp(r'^[0-9]+$').hasMatch(mobile);
  }

  // Helper method to check if string is numeric
  bool _isNumeric(String str) {
    return double.tryParse(str) != null;
  }

  Widget _buildSectionTitle(String title) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Padding(
      padding: EdgeInsets.all(8.w),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isTablet ? 8.sp : 12.sp,
          color: const Color(0xff383A41),
        ),
      ),
    );
  }

  Widget _buildBasicDetailsCard() {
    return _buildCard(
      children: [
        _buildHypenLabeledField(
          "First Name",
          "--Enter First Name--",

          controller: firstNameController,
          isRequired: true,
          hintImagePath: "assets/images/first_name.png",
        ),
        _buildHypenLabeledField(
          "Last Name",
          "--Enter Last Name--",
          controller: lastNameController,
          isRequired: false,
          hintImagePath: "assets/images/last_name.png",
        ),
        _buildHypenLabeledField(
          "Company Name",
          "--Enter Company Name--",
          controller: companyNameController,
          isRequired: true,
          hintImagePath: "assets/images/company.png",
        ),
        _buildHypenLabeledField(
          "Email Address",
          "--Enter Email Address--",
          controller: emailController,
          isRequired: false,
          hintImagePath: "assets/images/email_icons.png",
        ),
        _buildHypenLabeledField(
          "Mobile Number",
          "--Enter Mobile Number--",
          controller: mobileController,
          isRequired: true,
          keyboardtype: TextInputType.number,
          hintImagePath: "assets/images/mobile_icon.png",
        ),
        _buildHypenLabeledField(
          "Website",
          "--Enter Website--",
          controller: websiteController,
          isRequired: false,
          hintImagePath: "assets/images/website_icon.png",
        ),
      ],
    );
  }

  Widget _buildOtherDetailsCard() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return _buildCard(
      children: [
        _buildHypenLabeledField(
          "Opening Balance",
          "--Enter Balance--",
          controller: openingBalanceController,
          keyboardtype: TextInputType.number,
          hintImagePath: "assets/images/opening_balance.png",
          suffixIcon: Image.asset("assets/images/rupees_sym.png"),
          suffixIconHeight: 16.h,
          suffixIconWidth: 16.w,
        ),
        _buildHypenLabeledField(
          "PAN Details",
          "--Enter PAN Details--",
          controller: panDetailsController,
          isRequired: false,
          hintImagePath: "assets/images/pan_details.png",
        ),
        Row(
          children: [
            Image.asset(
              "assets/images/payment_terms.png",
              height: 20.h,
              width: 20.w,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: buildHyphenNewDropdown<String>(
                label: "Payment Terms",
                hint: "--Select Payment Term--",
                value: selectedPayment,
                items: ["Cash", "Credit"],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => selectedPayment = val);
                  }
                },
                getItemLabel: (item) => item,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            SizedBox(
              width: 24.w,
              height: 24.h,
              child: Checkbox(
                activeColor: const Color(0xFF12B28C),
                value: _isGstRegistered,
                onChanged: (v) => setState(() => _isGstRegistered = v ?? false),
              ),
            ),
            SizedBox(width: 5.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MSME Registered ?',
                  style: TextStyle(
                    color: const Color(0xFF3A3C43),
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                ),
                Text(
                  "This vendor is GST Registered",
                  style: TextStyle(
                    color: const Color(0xFF6F7176),
                    fontSize: isTablet ? 7.sp : 13.sp,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 8.h),
        buildCommonDescriptionField(
          controller: addressController,
          label: "Billing Address",
          hint: "Enter Billing Address",
          isRequired: false,
        ),
      ],
    );
  }

  Widget _buildContactDetailsCard() {
    return _buildCard(
      children: [
        _buildHypenLabeledField(
          "First Name",
          "--Enter First Name--",
          controller: contactPersonFirstNameController,
          hintImagePath: "assets/images/first_name.png",
          isRequired: false
        ),
        _buildHypenLabeledField(
            "Last Name",
            "--Enter Last Name--",
            controller: contactPersonLastNameController,
            hintImagePath: "assets/images/first_name.png",
            isRequired: false
        ),
        _buildHypenLabeledField(
          "Mobile Number",
          "--Enter Mobile Number--",
          controller: contactMobileController,
          keyboardtype: TextInputType.number,
          isRequired: false,


          hintImagePath: "assets/images/mobile_icon.png",
        ),
      ],
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildHypenLabeledField(
    String label,
    String hint, {
    required TextEditingController controller,
    String? hintImagePath,
    Widget? suffixIcon,
    bool isRequired = true,
    double? suffixIconHeight,
    double? suffixIconWidth,
    bool readOnly = false,
        TextInputType? keyboardtype
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (hintImagePath != null)
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Image.asset(hintImagePath, height: 20.h, width: 20.w),
          ),
        Expanded(
          child: buildHyphenNewLabelField(
            label: label,
            hint: hint,
            controller: controller,
            suffixIcon: suffixIcon,
            suffixIconHeight: suffixIconHeight,
            suffixIconWidth: suffixIconWidth,
            readOnly: readOnly,
            hintImagePath: hintImagePath,
            isRequired: isRequired,
            keyboardType: keyboardtype ?? TextInputType.text
          ),
        ),
      ],
    );
  }
}
