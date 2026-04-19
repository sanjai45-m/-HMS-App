import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/web_config/get_web_config_model.dart';
import '../../widgets/new_label_fields.dart';

class ContactDetailsScreen extends StatefulWidget {
  final WebConfiguration? contactdata;

  const ContactDetailsScreen({super.key, this.contactdata});

  @override
  State<ContactDetailsScreen> createState() => ContactDetailsScreenState();
}

class ContactDetailsScreenState extends State<ContactDetailsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _formKey = GlobalKey<FormState>();

  // Controllers for each field
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _facebookController = TextEditingController();
  final _instagramController = TextEditingController();
  final _twitterController = TextEditingController();
  final _googleMapController = TextEditingController();

  // Method to get contact details data
  Map<String, dynamic> getContactDetailsData() {
    return {
      'mobileNo': _mobileController.text.trim(),
      'email': _emailController.text.trim(),
      'facebook': _facebookController.text.trim(),
      'instagram': _instagramController.text.trim(),
      'twitter': _twitterController.text.trim(),
      'googleMapUrl': _googleMapController.text.trim(),
    };
  }

  // Method to validate contact details screen (no validation required)
  bool validateContactDetails() {
    return true;
  }

  @override
  void initState() {
    super.initState();
    _populateFields();
  }

  void _populateFields() {
    if (widget.contactdata != null) {
      final contact = widget.contactdata!.config;
      setState(() {
        _mobileController.text = contact.mobileNo?.toString()??'';
        _emailController.text = contact.email;
        _facebookController.text = contact.faceBook;
        _instagramController.text = contact.instagram;
        _twitterController.text = contact.twitter;
        _googleMapController.text = contact.googleMapUrl;

      });
    }
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _emailController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _twitterController.dispose();
    _googleMapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final isTablet = ScreenUtil().screenWidth > 600;

    return Scaffold(
      backgroundColor:Color(0xFFF4F5F4) ,

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  "Contact Information",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3A3C43),
                  ),
                ),
                SizedBox(height: 12.h),

                // Mobile No
                buildRowField(
                  iconPath: 'assets/images/phone_icon.png',
                  label: "Mobile No",
                  controller: _mobileController,
                  hint: "--Enter Mobile--",
                  keyboardType: TextInputType.phone,
                  isRequired: false,
                  length: 10,
                  isTablet: isTablet,
                  context: context,
                ),
                SizedBox(height: 12.h),

                // Email Address
                buildRowField(
                  iconPath: 'assets/images/email_icon.png',
                  label: "Email Address",
                  controller: _emailController,
                  hint: "--Enter Email--",
                  keyboardType: TextInputType.emailAddress,
                  isRequired: false,
                  isTablet: isTablet,
                  context: context,
                ),
                SizedBox(height: 12.h),

                // Facebook URL
                buildRowField(
                  iconPath: 'assets/images/organize_weblink.png',
                  label: "Facebook URL",
                  controller: _facebookController,
                  hint: "--Enter URL--",
                  keyboardType: TextInputType.url,
                  isRequired: false,
                  isTablet: isTablet,
                  context: context,
                ),
                SizedBox(height: 12.h),

                // Instagram URL
                buildRowField(
                  iconPath: 'assets/images/organize_weblink.png',
                  label: "Instagram URL",
                  controller: _instagramController,
                  hint: "--Enter URL--",
                  keyboardType: TextInputType.url,
                  isRequired: false,
                  isTablet: isTablet,
                  context: context,
                ),
                SizedBox(height: 12.h),

                // Twitter URL
                buildRowField(
                  iconPath: 'assets/images/organize_weblink.png',
                  label: "Twitter URL",
                  controller: _twitterController,
                  hint: "--Enter URL--",
                  keyboardType: TextInputType.url,
                  isRequired: false,
                  isTablet: isTablet,
                  context: context,
                ),
                SizedBox(height: 12.h),

                // Google Map URL
                buildRowField(
                  iconPath: 'assets/images/organize_weblink.png',
                  label: "Google Map URL",
                  controller: _googleMapController,
                  hint: "--Enter URL--",
                  keyboardType: TextInputType.url,
                  isRequired: false,
                  isTablet: isTablet,
                  context: context,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
