import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/booking/new_getall_booking_response_model.dart';
import '../../models/guest/update_guest_model.dart';
import '../../models/stay_view/stay_view_model.dart';
import '../../providers/city/getall_cities_provider.dart';
import '../../providers/country/getall_country_provider.dart';
import '../../providers/guest/update_guest_details_provider.dart';
import '../../providers/state/getall_state_provider.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../views/stay_view/stay_view_ui.dart';
import '../new_label_fields.dart';
import '../reservation_detail/guest_card.dart';

class EditGuestDetailScreen extends StatefulWidget {
  final RoomDetail room;

  const EditGuestDetailScreen({super.key, required this.room});

  @override
  State<EditGuestDetailScreen> createState() => _EditGuestDetailScreenState();
}

class _EditGuestDetailScreenState extends State<EditGuestDetailScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  final TextEditingController _identityTypeController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _specialRequestController =
      TextEditingController();

  final List<String> _documentTypes = [
    'Aadhar Card',
    'Passport',
    'Driving License',
    'Voter ID',
    'PAN Card',
    'Others',
  ];
  String? _selectedDocumentType;

  File? selectedFile;
  bool _isLoading = false;
  int? _guestDetailId;
  int? _bookRoomMapId;
  int? _bookingId;
  bool _primaryGuest = false;
  List<StayViewDocumentDetails>? _initialfile;
  List<int> _documentIdsToDelete = [];

  @override
  void initState() {
    super.initState();
    _extractGuestDetailId();
    _prefillFromInitialGuest();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureDropdownUpdate();
    });

    Future.microtask(() {
      final countryProvider = context.read<GetAllCountriesProvider>();
      final stateProvider = context.read<GetAllStatesProvider>();
      final cityProvider = context.read<GetAllCitiesProvider>();
      if (countryProvider.countries.isEmpty) {
        countryProvider.fetchAllCountries();
      }
      if (stateProvider.states.isEmpty) stateProvider.fetchAllStates();
      if (cityProvider.cities.isEmpty) cityProvider.fetchAllCities();
    });
  }

  void _ensureDocumentValuesSet() {
    if (_selectedDocumentType != null || _idNumberController.text.isNotEmpty) {
      setState(() {});
    }
  }

  void _extractGuestDetailId() {
    final reservation = widget.room.reservation;
    final guest = reservation?.customerDetailDto;

    if (guest != null && guest.guestDetailId != 0) {
      _guestDetailId = guest.guestDetailId;
      _primaryGuest = guest.primaryGuest ?? false;
    }

    if (reservation != null) {
      _bookingId = reservation.roomDetail.bookingId;
      _bookRoomMapId = reservation.roomDetail.bookRoomMapId;
    }

    setState(() {});
  }


  void _prefillFromInitialGuest() {
    final guest = widget.room.reservation?.customerDetailDto ;
    if (guest == null) return;

    _guestDetailId = guest.guestDetailId ?? _guestDetailId;
    _primaryGuest = guest.primaryGuest ?? _primaryGuest;

    _nameController.text = guest.name ?? '';
    _mobileController.text = (guest.mobile?.toString() ?? '').replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    _emailController.text = guest.email ?? '';
    if (guest.dateOfBirth != null && guest.dateOfBirth!.isNotEmpty) {
      try {
        final parsedDate = DateTime.parse(guest.dateOfBirth!);
        _dobController.text = DateFormat('yyyy-MM-dd').format(parsedDate);
      } catch (e) {
        _dobController.text = guest.dateOfBirth ?? '';
      }
    }
    _addressController.text = guest.address ?? '';
    _specialRequestController.text = guest.specialRequest ?? '';
    _countryController.text = guest.country ?? '';
    _stateController.text = guest.state ?? '';
    _cityController.text = guest.city ?? '';
    _idNumberController.text = guest.documents.isNotEmpty
        ? guest.documents.first.idNumber ?? ''
        : '';

    _selectedDocumentType = guest.documents
        .map((doc) => doc.documentType)
        .firstOrNull;

    _initialfile = guest.documents;

    if (guest.gender != null) {
      final genderLower = guest.gender!.toLowerCase();
      _genderController.text = genderLower.startsWith('m')
          ? 'Male'
          : genderLower.startsWith('f')
          ? 'Female'
          : genderLower.startsWith('o')
          ? 'Other'
          : guest.gender ?? '';
    }
    _extractDocumentInfo(guest);
    setState(() {});
  }

  void _extractDocumentInfo(CustomerDetail guest) {
    if (guest.documents != null && guest.documents.isNotEmpty) {
      for (var doc in guest.documents) {
        final documentMap = _parseDocument(doc);
        if (documentMap == null) continue;
        final documentType =
            documentMap['documentType'] ??
            documentMap['documenttype'] ??
            documentMap['type'];
        final idNumber =
            documentMap['idNumber'] ??
            documentMap['idnumber'] ??
            documentMap['id'];
        if (documentType != null && idNumber != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              _selectedDocumentType = documentType.toString();
              _idNumberController.text = idNumber.toString();
            });
          });
          return;
        }
      }
    }
  }

  void _checkAlternativeDocumentStructures(CustomerDetail guest) {
    final reservation = widget.room.reservation;
    if (reservation != null) {
      print("Checking alternative document locations...");
    }
  }

  Map<String, dynamic>? _parseDocument(dynamic document) {
    if (document == null) return null;

    if (document is Map<String, dynamic>) {
      return document;
    } else if (document is String) {
      try {
        return json.decode(document);
      } catch (e) {
        print('Error parsing document string: $e');
        return null;
      }
    }
    return null;
  }

  Future<void> _saveGuestDetails() async {
    // if (selectedFile != null) {
    //   if (_selectedDocumentType == null) {
    //     ToastService.showError(context, 'Please Select Document Type');
    //     return;
    //   }
    //   if (_idNumberController.text.trim().isEmpty) {
    //     ToastService.showError(context, 'Please Enter Document Number');
    //     return;
    //   }
    // }

    if (_nameController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter full name');
      return;
    }

    if (_mobileController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter phone number');
      return;
    }

    if (_formKey.currentState?.validate() != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_guestDetailId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No guest details ID found'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final provider = Provider.of<GuestDetailUpdateProvider>(
      context,
      listen: false,
    );

    setState(() => _isLoading = true);

    List<GuestDocument> guestDocuments = [];

    if (selectedFile != null) {
      String? documentBase64 = await _convertFileToBase64(selectedFile!);

      if (documentBase64 != null) {
        double? fileSize;
        try {
          final fileBytes = await selectedFile!.readAsBytes();
          fileSize = fileBytes.length / 1024.0;
        } catch (e) {
          print('Error getting file size: $e');
          fileSize = null;
        }

        guestDocuments.add(
          GuestDocument(
            documentType: _selectedDocumentType,
            idNumber: _idNumberController.text.trim(),
            document: documentBase64,
            size: fileSize,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to process the selected file'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }
    }

    final customerDetails = widget.room.reservation?.customerDetailDto;
    if (customerDetails == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Customer details not found.'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isLoading = false);
      return;
    }
    final customerId = customerDetails.customerId;

    final model = GuestDetailUpdateModel(
      guestDetailId: _guestDetailId,
      customerId: customerId == 0 ? null : customerId,
      bookRoomMapId: _bookRoomMapId,
      bookingId: _bookingId,
      name: _nameController.text.trim(),
      mobileNo: int.tryParse(_mobileController.text.trim()),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      gender: _genderController.text.trim().isEmpty
          ? null
          : _genderController.text.trim(),
      dateOfBirth: _dobController.text.trim().isEmpty
          ? null
          : _dobController.text.trim(),
      specialRequest: _specialRequestController.text.trim().isEmpty
          ? null
          : _specialRequestController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      country: _countryController.text.trim().isEmpty
          ? null
          : _countryController.text.trim(),
      state: _stateController.text.trim().isEmpty
          ? null
          : _stateController.text.trim(),
      city: _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      primaryGuest: _primaryGuest,
      guestDocuments: guestDocuments,
      // Send empty list or list with document
      documentIdsToDelete: _documentIdsToDelete.isEmpty
          ? null
          : _documentIdsToDelete,
    );
    log(model.toJson().toString());
    final success = await provider.updateGuestDetail(model: model);

    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.successMessage ?? 'Guest details updated successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );

      final stayViewProvider = Provider.of<StayViewProvider>(
        context,
        listen: false,
      );
      await stayViewProvider.fetchStayView();

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const StayViewScreen()),
        (Route<dynamic> route) => route.isFirst,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Failed to update guest details',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _ensureDropdownUpdate() {
    if (_selectedDocumentType != null) {
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<String?> _convertFileToBase64(File file) async {
    try {
      List<int> fileBytes = await file.readAsBytes();
      String base64String = base64Encode(fileBytes);

      String extension = path.extension(file.path).toLowerCase();
      String mimeType;

      switch (extension) {
        case '.pdf':
          mimeType = 'application/pdf';
          break;
        case '.jpg':
        case '.jpeg':
          mimeType = 'image/jpeg';
          break;
        case '.png':
          mimeType = 'image/png';
          break;
        case '.doc':
          mimeType = 'application/msword';
          break;
        case '.docx':
          mimeType =
              'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
          break;
        default:
          mimeType = 'application/octet-stream';
      }

      return 'data:$mimeType;base64,$base64String';
    } catch (e) {
      print('Error converting file to base64: $e');
      return null;
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      useRootNavigator: false,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF75985E),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF75985E),
              ),
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _idNumberController.dispose();
    _identityTypeController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _genderController.dispose();
    _specialRequestController.dispose();
    super.dispose();
  }

  void _newViewAllDocuments(
    BuildContext context,
    List<NewBookingGuestDocument> documents,
    int index,
  ) {
    pushFast(
      context,
      NewMultiDocumentViewerScreen(documents: documents, initialIndex: index),
      ms: 100,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            elevation: 0,
            toolbarHeight: 40.h,
            backgroundColor: const Color(0xFFD6EFE0),
            title: Row(
              children: [
                Container(
                  height: isTablet ? 20.h : 30.h,
                  width: isTablet ? 20.w : 30.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.black87,
                      size: isTablet ? 8.sp : 14.sp,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Edit Guest Details',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      if (_guestDetailId != null)
                        Text(
                          'ID: $_guestDetailId',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 10.sp,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: isTablet ? 10.h : 8.h,
              ),
              child: SizedBox(
                width: double.infinity,
                height: isTablet ? 30.h : 33.h,
                child: _isLoading
                    ? ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFF75985E,
                          ).withOpacity(0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                        ),
                        child: SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: _saveGuestDetails,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF75985E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                        ),
                        child: Text(
                          "Save Details",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildLabelField(
                        label: "Full Name",
                        hint: "e.g., Anil Verma",
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                      ),
                      SizedBox(height: 12.h),
                      buildLabelField(
                        label: "Phone Number",
                        hint: "+91 94585 45546",
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        length: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      SizedBox(height: 12.h),
                      buildLabelField(
                        label: "Email Address",
                        hint: "Tap to Enter Email",
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),

                      // Gender
                      buildLabelField(
                        label: "Gender",
                        hint: "e.g., Male",
                        controller: _genderController,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),
                      GestureDetector(
                        onTap: _selectDate,
                        child: AbsorbPointer(
                          child: buildLabelField(
                            label: "Date of Birth",
                            hint: "YYYY-MM-DD",
                            controller: _dobController,
                            isRequired: false,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      buildLabelField(
                        label: "Special Request",
                        hint: "Any special requirements",
                        controller: _specialRequestController,
                        maxLines: 3,
                        length: 250,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),
                      buildLabelField(
                        label: "Address",
                        hint: "Write Address",
                        controller: _addressController,
                        maxLines: 3,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),
                      buildCommonDropdown<String>(
                        label: "ID Document Type",
                        hint: "Select ID Proof",
                        value: _selectedDocumentType,
                        items: _documentTypes,
                        isRequired: false,
                        getItemLabel: (s) => s,
                        onChanged: (val) {
                          setState(() {
                            _selectedDocumentType = val;
                            _idNumberController.clear();
                          });
                        },
                        context: context,
                      ),
                      SizedBox(height: 12.h),
                      buildLabelField(
                        label: "ID Number",
                        hint: "Enter ID Number",
                        controller: _idNumberController,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),

                      buildLabelField(
                        label: "Country of Residence",
                        hint: "e.g., India",
                        controller: _countryController,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),

                      buildLabelField(
                        label: "State",
                        hint: "e.g., Delhi",
                        controller: _stateController,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),

                      buildLabelField(
                        label: "City",
                        hint: "e.g., New Delhi",
                        controller: _cityController,
                        isRequired: false,
                      ),
                      SizedBox(height: 12.h),

                      // File Upload
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Upload ID Scan (Optional)",
                            style: AppTextStyles.baseTextStyle().copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          GestureDetector(
                            onTap: () async {
                              FilePickerResult? result = await FilePicker
                                  .platform
                                  .pickFiles(
                                    type: FileType.custom,
                                    allowedExtensions: [
                                      'pdf',
                                      'doc',
                                      'docx',
                                      'jpg',
                                      'jpeg',
                                      'png',
                                    ],
                                  );
                              if (result?.files.single.path != null) {
                                setState(
                                  () => selectedFile = File(
                                    result!.files.single.path!,
                                  ),
                                );
                              }
                            },
                            child: CustomPaint(
                              foregroundPainter: DashedRRectPainter(
                                color: const Color(0xffEBEBEB),
                                strokeWidth: 1,
                                dashLength: 7,
                                gapLength: 4,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Container(
                                width: double.infinity,
                                height: 80.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Upload a file or drag and drop",
                                      style: AppTextStyles.baseTextStyle()
                                          .copyWith(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                          ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      "PNG,JPG upto 200KB",
                                      style: AppTextStyles.baseTextStyle()
                                          .copyWith(
                                            fontSize: isTablet ? 6.sp : 11.sp,
                                            color: Colors.grey,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (_initialfile != null && _initialfile!.isNotEmpty)
                            for (
                              int index = 0;
                              index < _initialfile!.length;
                              index++
                            )
                              if (_initialfile![index].documentUrl != null &&
                                  _initialfile![index]
                                      .documentUrl!
                                      .isNotEmpty) ...[
                                SizedBox(height: 8.h),
                                Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF9F9F9),
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: const Color(0xffE9E9E9),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/file.png',
                                            width: 24.w,
                                            height: 24.h,
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Text(
                                              _initialfile![index]
                                                          .documentType ==
                                                      ''
                                                  ? 'Document'
                                                  : _initialfile![index]
                                                        .documentType!,

                                              style:
                                                  AppTextStyles.baseTextStyle()
                                                      .copyWith(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 13.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                final idToDelete =
                                                    _initialfile![index]
                                                        .documentId;
                                                if (idToDelete != null) {
                                                  _documentIdsToDelete.add(
                                                    idToDelete,
                                                  );
                                                }
                                                _initialfile!.removeAt(index);
                                              });
                                            },
                                            child: Image.asset(
                                              'assets/images/trash.png',
                                              width: 24.w,
                                              height: 24.h,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 4.h),
                                      Padding(
                                        padding: EdgeInsets.only(left: 36.w),
                                        child: GestureDetector(
                                          onTap: () {
                                            final typedList = _initialfile!.map(
                                              (doc) {
                                                return NewBookingGuestDocument(
                                                  documentUrl:
                                                      doc.documentUrl ?? '',
                                                  documentId: doc.documentId,
                                                  documentType:
                                                      doc.documentType,
                                                  size: doc.size.toString(),
                                                  idNumber: doc.idNumber,
                                                );
                                              },
                                            ).toList();
                                            _newViewAllDocuments(
                                              context,
                                              typedList,
                                              index,
                                            );
                                          },
                                          child: Text(
                                            "Click to view",
                                            style: AppTextStyles.baseTextStyle()
                                                .copyWith(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  color: const Color(
                                                    0xffE85829,
                                                  ),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                          if (selectedFile != null) ...[
                            SizedBox(height: 8.h),
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: const Color(0xffF9F9F9),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: const Color(0xffE9E9E9),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/file.png',
                                        width: 24.w,
                                        height: 24.h,
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Text(
                                          path.basename(selectedFile!.path),
                                          style: AppTextStyles.baseTextStyle()
                                              .copyWith(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            setState(() => selectedFile = null),
                                        child: Image.asset(
                                          'assets/images/trash.png',
                                          width: 24.w,
                                          height: 24.h,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4.h),
                                  Padding(
                                    padding: EdgeInsets.only(left: 36.w),
                                    child: GestureDetector(
                                      onTap: () =>
                                          OpenFile.open(selectedFile!.path),
                                      child: Text(
                                        "Click to view",
                                        style: AppTextStyles.baseTextStyle()
                                            .copyWith(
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
                          ],
                        ],
                      ),
                      SizedBox(height: 28.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class DashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  final BorderRadius borderRadius;

  DashedRRectPainter({
    required this.color,
    this.strokeWidth = 1,
    this.dashLength = 5,
    this.gapLength = 3,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, size.width, size.height),
      topLeft: borderRadius.topLeft,
      topRight: borderRadius.topRight,
      bottomRight: borderRadius.bottomRight,
      bottomLeft: borderRadius.bottomLeft,
    );
    final path = Path()..addRRect(rrect);
    final dashPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final len = dashLength;
        final next = distance + len;
        final extract = metric.extractPath(distance, next);
        canvas.drawPath(extract, dashPaint);
        distance = next + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dashLength != dashLength;
}
