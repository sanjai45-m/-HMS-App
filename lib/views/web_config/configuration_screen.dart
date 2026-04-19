import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/web_config/get_web_config_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:signature/signature.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../widgets/new_label_fields.dart';

class ConfigurationScreen extends StatefulWidget {
  final WebConfiguration? configuration_data;

  const ConfigurationScreen({super.key, this.configuration_data});

  @override
  State<ConfigurationScreen> createState() => ConfigurationScreenState();
}

class ConfigurationScreenState extends State<ConfigurationScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _maxReservationController = TextEditingController();
  final _invoiceAddressController = TextEditingController();
  final TextEditingController _rateManagementController =
      TextEditingController();
  final TextEditingController _taxDisplayController = TextEditingController();
  final TextEditingController _openforbookingController =
      TextEditingController();
  String? existingImage;
  @override
  void initState() {
    super.initState();
    _populateFields();
  }

  Future<void> _viewImage(File imageFile) async {
    final isTablet = ScreenUtil().screenWidth > 600;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.file(
                    imageFile,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 300.h,
                        width: 300.w,
                        color: Colors.grey[200],
                        child: Center(
                          child: Text(
                            'Unable to load image',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 8.w,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _populateFields() {
    if (widget.configuration_data != null) {
      final config = widget.configuration_data!.config;

      setState(() {
        _nameController.text = config.invoiceHeading;
        _codeController.text = config.invoiceName;
        _contactController.text = config.gstin;
        _emailController.text = config.email;
        _maxReservationController.text = config.maximumReservation.toString();
        _invoiceAddressController.text = config.invoiceAddress;
        _checkInTime = TimeOfDay(
          hour: int.parse(config.checkInTime.split(':')[0]),
          minute: int.parse(config.checkInTime.split(':')[1]),
        );
        _isCheckInTimeSet = true;
        _checkOutTime = TimeOfDay(
          hour: int.parse(config.checkOutTime.split(':')[0]),
          minute: int.parse(config.checkOutTime.split(':')[1]),
        );
        _isCheckOutTimeSet = true;
        _rateManagement = config.averageRate
            ? 'Average Rate'
            : config.minimumRate
            ? 'Minimum Rate'
            : 'Maximum Rate';
        _rateManagementController.text = _rateManagement!;

        _taxDisplay = config.taxSplitUp ? 'Split Taxes' : 'Combine Taxes';
        _taxDisplayController.text = _taxDisplay!;
        _openforbooking = config.openForBooking == true ? 'Yes' : 'No';
        _openforbookingController.text = _openforbooking!;

        existingImage = config.invoiceLogo;
      });
    }
  }

  String? _rateManagement;
  String? _taxDisplay;
  bool openforbooking = false;
  String? _openforbooking;

  TimeOfDay? _checkInTime;
  TimeOfDay? _checkOutTime;

  bool _isCheckInTimeSet = false;
  bool _isCheckOutTimeSet = false;

  File? _logoImage;
  File? existingimage;
  File? _signatureImage;

  final ImagePicker _picker = ImagePicker();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );

  Map<String, dynamic> getConfigurationData() {
    return {
      'invoiceHeading': _nameController.text.trim(),
      'invoiceName': _codeController.text.trim(),
      'gstin': _contactController.text.trim(),
      'checkInTime': _checkInTime != null
          ? '${_checkInTime!.hour.toString().padLeft(2, '0')}:${_checkInTime!.minute.toString().padLeft(2, '0')}'
          : '09:00',
      'checkOutTime': _checkOutTime != null
          ? '${_checkOutTime!.hour.toString().padLeft(2, '0')}:${_checkOutTime!.minute.toString().padLeft(2, '0')}'
          : '21:00',
      'maximumReservation':
          int.tryParse(_maxReservationController.text.trim()) ?? 0,
      'invoiceAddress': _invoiceAddressController.text.trim(),
      'rateManagement': _rateManagement,
      'taxDisplay': _taxDisplay,
      'logoImage': _logoImage,
      'existingImage': existingImage,
      'signatureImage': _signatureImage,
      'averageRate': _rateManagement == 'Average Rate',
      'minimumRate': _rateManagement == 'Minimum Rate',
      'maximumRate': _rateManagement == 'Maximum Rate',
      'taxSplitUp': _taxDisplay == 'Split Taxes',
      'OpenForBooking': _openforbooking,
    };
  }

  bool validateConfiguration() {
    return true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    _maxReservationController.dispose();
    _invoiceAddressController.dispose();
    _signatureController.dispose();
    _rateManagementController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isLogo) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (isLogo) {
          _logoImage = File(image.path);
        } else {
          _signatureImage = File(image.path);
        }
      });
    }
  }

  void _openSignaturePad() {
    final isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Add Digital Signature",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, size: isTablet ? 16 : 24),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Container(
                height: 200.h,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Signature(
                  controller: _signatureController,
                  backgroundColor: Colors.white,
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _signatureController.clear(),
                      child: Text(
                        "Clear",
                        style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7FA66A),
                      ),
                      onPressed: () async {
                        final data = await _signatureController.toPngBytes();
                        if (data != null) {
                          final tempDir = Directory.systemTemp;
                          final file = await File(
                            '${tempDir.path}/signature.png',
                          ).writeAsBytes(data);
                          setState(() => _signatureImage = file);
                          Navigator.pop(context);
                        }
                      },
                      child: Text(
                        "Save",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 14.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRadioBottomSheet({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String) onConfirm,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    String? tempValue = selectedValue;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: isTablet ? 16 : 24),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  ...options.map((e) {
                    final isSelected = tempValue == e;
                    return ListTile(
                      title: Text(
                        e,
                        style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp),
                      ),
                      trailing: Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: isSelected
                            ? const Color(0xFF7FA66A)
                            : Colors.grey,
                        size: isTablet ? 18 : 24,
                      ),
                      onTap: () => setStateModal(() => tempValue = e),
                    );
                  }),
                  SizedBox(height: 12.h),
                  SizedBox(
                    width: double.infinity,
                    height: isTablet ? 32.h : 44.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7FA66A),
                      ),
                      onPressed: () {
                        if (tempValue != null) {
                          onConfirm(tempValue!);
                          Navigator.pop(context);
                        }
                      },
                      child: Text(
                        "Confirm",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 14.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _removeImage() {
    setState(() {
      _logoImage = null;
      existingImage = null;
    });
  }

  void _openRateManagement() {
    _showRadioBottomSheet(
      title: "Rate Management",
      options: const ["Average Rate", "Minimum Rate", "Maximum Rate"],
      selectedValue: _rateManagement,
      onConfirm: (val) {
        setState(() {
          _rateManagement = val;
          _rateManagementController.text = val;
        });
      },
    );
  }

  void _openTaxesDisplay() {
    _showRadioBottomSheet(
      title: "Taxes Display",
      options: const ["Split Taxes", "Combine Taxes"],
      selectedValue: _taxDisplay,
      onConfirm: (val) {
        setState(() {
          _taxDisplay = val;
          _taxDisplayController.text = val;
        });
      },
    );
  }

  void _openForBooking() {
    _showRadioBottomSheet(
      title: "Open For Booking",
      options: const ["Yes", "No"],
      selectedValue: _openforbooking,
      onConfirm: (val) {
        setState(() {
          _openforbooking = val;
          openforbooking = val == "Yes" ? true : false;
          _openforbookingController.text = val;
        });
      },
    );
  }

  Future<void> _selectCheckInTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _checkInTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _checkInTime) {
      setState(() {
        _checkInTime = picked;
        _isCheckInTimeSet = true;
      });
    }
  }

  Future<void> _selectCheckOutTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _checkOutTime ?? const TimeOfDay(hour: 21, minute: 0),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _checkOutTime) {
      setState(() {
        _checkOutTime = picked;
        _isCheckOutTimeSet = true;
      });
    }
  }

  Widget _buildTimeField({
    required BuildContext context,
    required String label,
    required TimeOfDay? time,
    required bool isTimeSet,
    required VoidCallback onTap,
    required String defaultTime,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/checkin&checkout.png',
              height: isTablet ? 11.h : 18.h,
              width: isTablet ? 11.w : 18.w,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 6.w),
            buildRequiredlabel(label, false),
          ],
        ),

        GestureDetector(
          onTap: onTap,
          child: SizedBox(
            child: Text(
              isTimeSet && time != null
                  ? '${time.hourOfPeriod}:${time.minute.toString().padLeft(2, '0')} ${time.period == DayPeriod.am ? 'AM' : 'PM'}'
                  : defaultTime,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: isTimeSet && time != null
                    ? Colors.black
                    : const Color(0xFF64748B),
                overflow: TextOverflow.ellipsis,
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: isTimeSet && time != null
                    ? FontWeight.w400
                    : FontWeight.normal,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isTablet = ScreenUtil().screenWidth > 600;
    return Scaffold(
      backgroundColor: Color(0xFFF4F5F4),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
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
                    Text(
                      "Hotel Information & Rules",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3A3C43),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    buildRowField(
                      iconPath: 'assets/images/payment_termss.png',
                      label: "Invoice Heading",
                      controller: _nameController,
                      hint: "--Enter Heading--",
                      isRequired: true,
                      isTablet: isTablet,
                      context: context,
                    ),
                    SizedBox(height: 12.h),
                    buildRowField(
                      iconPath: 'assets/images/payment_termss.png',
                      label: "Invoice Name",
                      controller: _codeController,
                      hint: "--Enter Name--",
                      isRequired: true,
                      isTablet: isTablet,
                      context: context,
                    ),
                    SizedBox(height: 12.h),
                    buildRowField(
                      iconPath: 'assets/images/discount_green.png',
                      label: "GSTIN",
                      controller: _contactController,
                      hint: "--Enter GSTIN--",
                      // keyboardType: TextInputType.phone,
                      isRequired: false,
                      inputformatter: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                        LengthLimitingTextInputFormatter(15),
                        UpperCaseTextFormatter(),
                      ],
                      length: 15,
                      isTablet: isTablet,
                      context: context,
                    ),
                    SizedBox(height: 12.h),

                    _buildTimeField(
                      context: context,
                      label: "Check In Time",
                      time: _checkInTime,
                      isTimeSet: _isCheckInTimeSet,
                      onTap: () => _selectCheckInTime(context),
                      defaultTime: "9:00 AM",
                    ),

                    SizedBox(height: 12.h),

                    _buildTimeField(
                      context: context,
                      label: "Check Out Time",
                      time: _checkOutTime,
                      isTimeSet: _isCheckOutTimeSet,
                      onTap: () => _selectCheckOutTime(context),
                      defaultTime: "9:00 PM",
                    ),

                    SizedBox(height: 12.h),
                    buildRowField(
                      iconPath: 'assets/images/attendance_out.png',
                      label: "Max Reservation",
                      controller: _maxReservationController,
                      hint: "--Enter Max--",
                      keyboardType: TextInputType.number,
                      isRequired: false,
                      length: 10,
                      isTablet: isTablet,
                      context: context,
                    ),
                    SizedBox(height: 12.h),

                    buildRowField(
                      context: context,
                      iconPath: 'assets/images/price.png',
                      label: 'Rate Management',
                      controller: _rateManagementController,
                      hint: "--Select--",
                      onTap: _openRateManagement,
                      isTablet: isTablet,
                      suffixicon: true,
                    ),
                    SizedBox(height: 12.h),

                    buildRowField(
                      context: context,
                      iconPath: 'assets/images/tag_icon.png',
                      label: 'Taxes Display',
                      controller: _taxDisplayController,
                      hint: "--Select--",
                      onTap: _openTaxesDisplay,
                      isTablet: isTablet,
                      suffixicon: true,
                    ),

                    SizedBox(height: 12.h),
                    buildRowField(
                      iconPath: 'assets/images/payment_termss.png',
                      label: "Invoice Address",
                      controller: _invoiceAddressController,
                      hint: "--Enter Address--",
                      keyboardType: TextInputType.multiline,
                      isRequired: false,
                      isTablet: isTablet,
                      context: context,
                    ),
                    SizedBox(height: 12.h),

                    buildRowField(
                      context: context,
                      iconPath: 'assets/images/tag_icon.png',
                      label: 'Open For Booking',
                      controller: _openforbookingController,
                      hint: "--Select--",
                      onTap: _openForBooking,
                      isTablet: isTablet,
                      suffixicon: true,
                    ),

                    SizedBox(height: 20.h),

                    Row(
                      children: [
                        Text("Upload Logo"),
                        Text(
                          ' *',
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.baseTextStyle().copyWith(
                            color: const Color(0xffEF4444),
                            fontSize: isTablet ? 8.sp : 13.sp,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    _uploadBox(
                      onTap: () => _pickImage(true),
                      file: _logoImage,
                      existingimage: existingImage,
                    ),

                    SizedBox(height: 16.h),

                    // Text("Upload Signature"),
                    // SizedBox(height: 8.h),
                    // _uploadBox(
                    //   onTap: () => _pickImage(false),
                    //   file: _signatureImage,
                    // ),
                    //
                    // SizedBox(height: 8.h),
                    // const Center(child: Text("Or")),
                    // SizedBox(height: 8.h),
                    //
                    // _uploadBox(
                    //   onTap: _openSignaturePad,
                    //   icon: Icons.edit,
                    //   text: "Add Digital Signature",
                    // ),
                  ],
                ),
              ),
              SizedBox(height: isTablet ? 80.h : 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _uploadBox({
    VoidCallback? onTap,
    File? file,
    String text = "Add Attachments",
    IconData icon = Icons.attach_file,
    String? existingimage,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            height: isTablet ? 32.h : 36.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF7FA66A),
                  size: isTablet ? 20 : 16,
                ),
                SizedBox(width: 8.w),
                Text(text, style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp)),
              ],
            ),
          ),
        ),
        SizedBox(height: 8.h),
        if (file != null) ...[
          Stack(
            children: [
              Container(
                padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xffF9F9F9).withOpacity(0.8),
                  borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
                  border: Border.all(color: const Color(0xffE9E9E9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/file.png',
                          width: isTablet ? 16.w : 24.w,
                          height: isTablet ? 16.h : 24.h,
                        ),
                        SizedBox(width: isTablet ? 8.w : 12.w),
                        Expanded(
                          child: Text(
                            path.basename(file!.path),
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: isTablet ? 24.w : 36.w),
                      child: GestureDetector(
                        onTap: () => _viewImage(file),
                        child: Text(
                          "Click to view",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xffE85829),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: _removeImage,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        if ((existingimage != null && existingimage!.isNotEmpty) &&
            _logoImage == null) ...[
          Stack(
            children: [
              Container(
                padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xffF9F9F9),
                  borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
                  border: Border.all(color: const Color(0xffE9E9E9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/file.png',
                          width: isTablet ? 16.w : 24.w,
                          height: isTablet ? 16.h : 24.h,
                        ),
                        SizedBox(width: isTablet ? 8.w : 12.w),
                        Expanded(
                          child: Text(
                            existingimage!.split('/').last,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: isTablet ? 24.w : 36.w),
                      child: GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => Dialog(
                              backgroundColor: Colors.black,
                              child: Image.network(
                                BaseUrl.imageUrl + existingimage!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          "Click to view",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xffE85829),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: _removeImage,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

Widget buildRequiredlabel(String label, bool isRequired) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return RichText(
    text: TextSpan(
      children: [
        TextSpan(
          text: label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 13.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF383A41),
          ),
        ),
        if (isRequired)
          TextSpan(
            text: ' *',
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 13.sp,
              color: Colors.red,
            ),
          ),
      ],
    ),
  );
}
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    return newValue.copyWith(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}