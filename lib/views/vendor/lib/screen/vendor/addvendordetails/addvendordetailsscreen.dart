import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/addvendor/create_vendor.dart';
import 'package:hms_backoffice/models/addvendor/update_vendor_model.dart';
import 'package:hms_backoffice/providers/addvendor/create_vendor_provider.dart';
import 'package:hms_backoffice/providers/addvendor/update_vendor_provider.dart';
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/addvendordetails/widget/basicdetail.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/addvendordetails/widget/contactdetails.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/addvendordetails/widget/otherdetails.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/vendordetails.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/headerdetails.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendorscreen.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart';

class Addvendordetailsscreen extends StatefulWidget {
  final Vendor? data;
  final bool canEditAndDelete;

  const Addvendordetailsscreen({super.key, this.data,required this.canEditAndDelete,});

  @override
  State<Addvendordetailsscreen> createState() => _AddvendordetailsscreenState();
}

class _AddvendordetailsscreenState extends State<Addvendordetailsscreen> {
  bool? status;
  final TextEditingController firstname = TextEditingController();
  final TextEditingController lastname = TextEditingController();
  final TextEditingController companyName = TextEditingController();
  final TextEditingController emailaddress = TextEditingController();
  final TextEditingController mobilenumber = TextEditingController();
  final TextEditingController website = TextEditingController();
  final TextEditingController contactfirstname = TextEditingController();
  final TextEditingController contactlastname = TextEditingController();
  final TextEditingController contactmobilenumber = TextEditingController();
  final TextEditingController openingbalance = TextEditingController();
  final TextEditingController pandetails = TextEditingController();
  final TextEditingController paymentterms = TextEditingController();
  final TextEditingController description = TextEditingController();
  final TextEditingController gstnumber = TextEditingController();


  bool _isLoading = false;
  bool _isEditing = false;
  bool _isMsmeRegistered = false;
  bool _vendorstatus = false;
  @override
  void initState() {
    _loadVendorData();
    print('GST controller value: ${gstnumber.text}');
    super.initState();
  }

  final CreateVendorProvider _createVendorProvider = CreateVendorProvider();
  final UpdateVendorProvider _updateVendorProvider = UpdateVendorProvider();

  int? _safeParseInt(String value) {
    if (value.isEmpty) return null;
    try {
      return int.parse(value);
    } catch (e) {
      return null;
    }
  }

  void _loadVendorData() {
    if (widget.data != null) {
      setState(() {
        _isEditing = true;

        firstname.text = widget.data!.firstName;
        lastname.text = widget.data!.lastName;
        companyName.text = widget.data!.companyName;
        emailaddress.text = widget.data!.primaryEmail;
        mobilenumber.text = widget.data!.primaryPhoneString;
        gstnumber.text = widget.data!.gstIn ?? '';
        website.text = widget.data!.webSite ?? '';
        _vendorstatus = widget.data!.status ?? true;

        final contactPerson = widget.data!.contactPerson ?? '';
        if (contactPerson.isNotEmpty) {
          final contactParts = contactPerson.split(' ');
          contactfirstname.text = contactParts.isNotEmpty
              ? contactParts[0]
              : '';
          contactlastname.text = contactParts.length > 1
              ? contactParts.sublist(1).join(' ')
              : '';
        }

        contactmobilenumber.text = widget.data!.contactPersonPhoneString;

        openingbalance.text = widget.data!.openingBalanceString;
        pandetails.text = widget.data!.panNumber ?? '';
        paymentterms.text = widget.data!.paymentTerms ?? '';

        description.text = widget.data!.addressDetails ?? '';
        status = widget.data!.status;
        _isMsmeRegistered = widget.data!.isMsmeRegistered ?? false;
      });
    }
  }

  @override
  void dispose() {
    _createVendorProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
     _isEditing==true? Navigator.pushReplacement(
       context,
       MaterialPageRoute(builder: (context) => MyVendorDetails(data: widget.data!,canEditAndDelete: widget.canEditAndDelete,)),
     ):     Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => VendorScreen()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF4F5F4),
        resizeToAvoidBottomInset: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            headerdetails(context, title:_isEditing==false? 'Add Vendor':'Update Vendor',ontap: (){  _isEditing==true? Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MyVendorDetails(data: widget.data!,canEditAndDelete: widget.canEditAndDelete,))
            ):     Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => VendorScreen()),
            );}),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(15, 0, 15, isTablet ? 60.h : 80.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: isTablet ? 6.h : 11.h),
                    Text(
                      'Enter vendor details to manage procurement and payments',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: isTablet ? 6.h : 10.h),
                    Text(
                      'BASIC DETAILS',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: isTablet ? 6.h : 10.h),
                    BasicDetail(
                      firstname,
                      lastname,
                      companyName,
                      emailaddress,
                      mobilenumber,
                      website,
                    ),
                    SizedBox(height: isTablet ? 6.h : 10.h),
                    Text(
                      'OTHER DETAILS',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: isTablet ? 6.h : 10.h),
                    OtherDetail(
                          (val) {
                        setState(() {
                          _isMsmeRegistered = val!;
                        });
                      },
                      _isMsmeRegistered ,
                      openingbalance,
                      gstnumber,

                      pandetails,
                      paymentterms,
                      description,
                    ),
                    SizedBox(height: isTablet ? 10.h : 20),
                    Text(
                      'CONTACT PERSON',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: isTablet ? 6.h : 10.h),
                    contactdetails(
                      contactfirstname,
                      contactlastname,
                      contactmobilenumber,
                    ),
                    if(_isEditing)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset(
                          'assets/images/status.png',
                          width: isTablet ? 16.w : 22.w,
                          height: isTablet ? 16.h : 22.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          "Status",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 13.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Switch(
                              value: _vendorstatus,
                              onChanged: (value) {
                                setState(() {
                                  _vendorstatus = value;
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
                    )

                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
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
                onTap: _saveFoodItem,
                child: Container(
                  height: isTablet ? 30.h : 42.h,
                  decoration: BoxDecoration(
                    color: _isLoading ? Colors.grey : Apptheme.appbarbackgroundcolor,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  alignment: Alignment.center,
                  child: _isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.0,
                          ),
                        )
                      : Text(
                          "Save",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _validateForm() {
    if (firstname.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter first Name");
      return false;
    }


    if (companyName.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter CompanyName");
      return false;
    }
    if (mobilenumber.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter Mobile Number");
      return false;
    }
    if(openingbalance.text.isEmpty){
      ToastService.showError(context, "Please enter Opening Balance");
      return false;

    }

    final mobileNumber = _safeParseInt(mobilenumber.text);
    if (mobileNumber == null) {
      ToastService.showError(context, "Please enter a valid mobile number");
      return false;
    }
    if(mobileNumber.toString().length!=10){
      ToastService.showError(context, "Please enter a valid mobile number");
      return false;
    }

    if (contactmobilenumber.text.trim().isNotEmpty) {
      final contactMobile = _safeParseInt(contactmobilenumber.text);
      if (contactMobile == null || contactMobile.toString().length != 10) {
        ToastService.showError(
          context,
          "Please enter a valid contact mobile number",
        );
        return false;
      }
    }

    return true;
  }

  void _saveFoodItem() async {
    if (!_validateForm()) return;

    setState(() {
      _isLoading = true;
    });

    double _safeParseDouble(String value, {double defaultValue = 0.0}) {
      if (value.isEmpty) return defaultValue;
      try {
        return double.parse(value);
      } catch (e) {
        return defaultValue;
      }
    }

    int _safeParseInt(String value, {int defaultValue = 0}) {
      if (value.isEmpty) return defaultValue;
      try {
        return int.parse(value);
      } catch (e) {
        return defaultValue;
      }
    }


    if (_isEditing) {
      final vendordetails = UpdateVendorModel(
        vendorId: widget.data?.vendorId,
        firstName: firstname.text.trim(),
        lastName: lastname.text.trim(),
        companyName: companyName.text.trim(),
        primaryEmail: emailaddress.text.trim(),
        primaryPhone: _safeParseInt(mobilenumber.text),
        webSite: website.text.trim().isEmpty ? null : website.text.trim(),
        openingBalance: _safeParseDouble(
          openingbalance.text,
        ),
        panNumber: pandetails.text.trim().isEmpty
            ? null
            : pandetails.text.trim(),
        gstIn:  gstnumber.text.trim().isEmpty ? null : gstnumber.text.trim(),
        paymentTerms: paymentterms.text.trim().isEmpty
            ? null
            : paymentterms.text.trim(),
        isMsmeRegistered: _isMsmeRegistered,
        addressDetails: description.text.trim().isEmpty
            ? null
            : description.text.trim(),
        contactPerson:
        contactfirstname.text.trim().isEmpty &&
            contactlastname.text.trim().isEmpty
            ? null
            : '${contactfirstname.text.trim()} ${contactlastname.text.trim()}'
            .trim(),
        contactPersonPhone: contactmobilenumber.text.trim().isEmpty
            ? null
            : _safeParseInt(contactmobilenumber.text.trim()),
        status: _vendorstatus,
      );
      print('Sending JSON: ${vendordetails.toJson()}');

      final success = await _updateVendorProvider.UpdateVendorDetails(
        vendordetails,
        context,
      );

      setState(() {
        _isLoading = false;
      });

      if (success) {
        ToastService.showSuccess(
          context,
          _createVendorProvider.successMessage ?? "Vendor Updated Successfully",
        );

        _resetForm();
//
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => VendorScreen()),
            );
          }
        });
      } else {
        ToastService.showError(
          context,
          _createVendorProvider.errorMessage ?? "Failed to update vendor",
        );
      }
    } else {
      final vendordetails = CreateVendorModel(
        firstName: firstname.text.trim(),
        lastName: lastname.text.trim(),
        companyName: companyName.text.trim(),
        primaryEmail: emailaddress.text.trim(),
        primaryPhone: _safeParseInt(mobilenumber.text),
        webSite: website.text.trim().isEmpty ? null : website.text.trim(),
        openingBalance: _safeParseDouble(
          openingbalance.text,
        ),
        panNumber: pandetails.text.trim().isEmpty
            ? null
            : pandetails.text.trim(),
        gstIn:  gstnumber.text.trim().isEmpty ?null : gstnumber.text.trim(),
        paymentTerms: paymentterms.text.trim().isEmpty
            ? null
            : paymentterms.text.trim(),
        isMsmeRegistered: status ?? false,
        addressDetails: description.text.trim().isEmpty
            ? null
            : description.text.trim(),
        contactPerson:
        contactfirstname.text.trim().isEmpty &&
            contactlastname.text.trim().isEmpty
            ? null
            : '${contactfirstname.text.trim()} ${contactlastname.text.trim()}'
            .trim(),
        contactPersonPhone: contactmobilenumber.text.trim().isEmpty
            ? null
            : _safeParseInt(contactmobilenumber.text.trim()),
        status: true,
      );

      print('Sending JSON: ${vendordetails.toJson()}');

      final success = await _createVendorProvider.CreateVendorDetails(
        vendordetails,
        context,
      );

      setState(() {
        _isLoading = false;
      });

      if (success) {
        ToastService.showSuccess(
          context,
          _createVendorProvider.successMessage ?? "Vendor Created Successfully",
        );

        _resetForm();

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => VendorScreen()),
            );
          }
        });
      } else {
        ToastService.showError(
          context,
          _createVendorProvider.errorMessage ?? "Failed to create vendor",
        );
      }
    }
  }

  void _resetForm() {
    firstname.clear();
    lastname.clear();
    companyName.clear();
    emailaddress.clear();
    mobilenumber.clear();
    website.clear();
    openingbalance.clear();
    pandetails.clear();
    paymentterms.clear();
    description.clear();
    contactfirstname.clear();
    contactlastname.clear();
    contactmobilenumber.clear();
  }
}
