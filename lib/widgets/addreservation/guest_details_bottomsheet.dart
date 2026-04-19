import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/city/getall_cities_provider.dart';
import '../../providers/country/getall_country_provider.dart';
import '../../providers/state/getall_state_provider.dart';
import '../new_label_fields.dart';

class GuestDetailsBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final int? guestIndex;
  final List<Map<String, dynamic>> availableRooms;
  final bool isPrefilled;

  const GuestDetailsBottomSheet({
    super.key,
    this.initialData,
    this.guestIndex,
    required this.availableRooms,
    this.isPrefilled = false,
  });

  @override
  State<GuestDetailsBottomSheet> createState() =>
      _GuestDetailsBottomSheetState();
}

class _GuestDetailsBottomSheetState extends State<GuestDetailsBottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();

  // Image
  File? _guestImage;

  // Multi-room selection
  List<String> _selectedRooms = [];

  // Other fields
  String? _selectedCountry;
  String? _selectedState;
  String? _selectedCity;
  DateTime? _selectedDob;
  String? _selectedIdentityType;

  // Show/hide toggles
  bool _showNameField = true; // Always show by default
  bool _showEmailField = false;
  bool _showMobileField = false;
  bool _showDobField = false;
  bool _showAddressField = false;
  bool _showCountryField = false;
  bool _showStateField = false;
  bool _showCityField = false;
  bool _showIdentityTypeField = false;
  bool _showIdNumberField = false;

  // Sample identity types
  final List<String> _identityTypes = [
    'Aadhar Card',
    'Passport',
    'Driver License',
    'Voter ID',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  List<String> get _availableRooms {
    return widget.availableRooms
        .map((room) => room['roomNumber'] as String)
        .toList();
  }

  String _getRoomDisplayText(String roomNumber) {
    final room = widget.availableRooms.firstWhere(
      (r) => r['roomNumber'] == roomNumber,
      orElse: () => {'roomType': 'Unknown Type'},
    );
    final roomType = room['roomType'] ?? 'Unknown Type';
    return '$roomNumber - $roomType';
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeData();
    if (widget.isPrefilled) {
      _showAllFields();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Fetch all dropdown data in parallel to reduce loading time
      await Future.wait([
        Provider.of<GetAllCountriesProvider>(
          context,
          listen: false,
        ).fetchAllCountries(),
        Provider.of<GetAllStatesProvider>(
          context,
          listen: false,
        ).fetchAllStates(),
        Provider.of<GetAllCitiesProvider>(
          context,
          listen: false,
        ).fetchAllCities(),
      ]);

      // Populate fields after data is fetched
    });
  }

  void _showAllFields() {
    setState(() {
      _showNameField = true;
      _showEmailField = true;
      _showMobileField = true;
      _showDobField = true;
      _showAddressField = true;
      _showCountryField = true;
      _showStateField = true;
      _showCityField = true;
      _showIdentityTypeField = true;
      _showIdNumberField = true;
    });
  }

  void _initializeData() {
    if (widget.initialData != null) {
      // Load rooms as list
      final rooms = widget.initialData?['rooms'];
      if (rooms != null && rooms is List) {
        _selectedRooms = List<String>.from(rooms);
      }

      // name and email
      final name = widget.initialData!['name'];
      if (name != null) {
        _nameController.text = name;
        _showNameField = true;
      }

      final email = widget.initialData!['email'];
      if (email != null) {
        _emailController.text = email;
        _showEmailField = true;
      }
      // Other fields
      final mobile = widget.initialData!['mobile'];
      if (mobile != null) {
        _mobileController.text = mobile;
        _showMobileField = true;
      }

      final dobString = widget.initialData!['dob'];
      if (dobString != null) {
        try {
          _selectedDob = DateTime.parse(dobString);
          _dobController.text = _formatDob(_selectedDob!);
          _showDobField = true;
        } catch (e) {}
      }

      final address = widget.initialData!['address'];
      if (address != null) {
        _addressController.text = address;
        _showAddressField = true;
      }

      _selectedCountry = widget.initialData!['country'];
      if (_selectedCountry != null) _showCountryField = true;

      _selectedState = widget.initialData!['state'];
      if (_selectedState != null) _showStateField = true;

      _selectedCity = widget.initialData!['city'];
      if (_selectedCity != null) _showCityField = true;

      _selectedIdentityType = widget.initialData!['identityType'];
      if (_selectedIdentityType != null) _showIdentityTypeField = true;

      final idNumber = widget.initialData!['idNumber'];
      if (idNumber != null) {
        _idNumberController.text = idNumber;
        _showIdNumberField = true;
      }

      final imgPath = widget.initialData!['imagePath'];
      if (imgPath != null && imgPath is String && imgPath.isNotEmpty) {
        final f = File(imgPath);
        if (f.existsSync()) {
          _guestImage = f;
        }
      }
    } else {
      // Auto-select first room for new guest (optional)
      if (_availableRooms.isNotEmpty) {
        _selectedRooms = [_availableRooms.first];
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    _idNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (picked != null) {
        setState(() {
          _guestImage = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    } finally {
      Navigator.of(context).pop();
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () => _pickImage(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              if (_guestImage != null)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    setState(() {
                      _guestImage = null;
                    });
                    Navigator.of(context).pop();
                  },
                ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancel'),
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onAddGuest() {
    if (!_formKey.currentState!.validate()) return;

    if (_nameController.text.trim().isEmpty) {
      _showError("Guest name is required");
      return;
    }

    if (_mobileController.text.trim().isEmpty) {
      _showError("Mobile number is required");
      return;
    }

    if (_mobileController.text.trim().length != 10) {
      _showError("Enter a valid 10-digit mobile number");
      return;
    }

    // if (_selectedRooms.isEmpty) {
    //   _showError("Please select at least one room");
    //   return;
    // }
    //
    // if (_showIdNumberField && _idNumberController.text.trim().isEmpty) {
    //   _showError("ID number is required");
    //   return;
    // }

    if (_selectedIdentityType == 'Aadhar Card' &&
        _idNumberController.text.trim().isNotEmpty &&
        _idNumberController.text.trim().length != 12) {
      _showError("Enter a valid 12-digit Aadhar number");
      return;
    }

    final guestData = {
      'rooms': _selectedRooms,
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'dob': _selectedDob?.toIso8601String(),
      'address': _addressController.text.trim(),
      'country': _selectedCountry,
      'state': _selectedState,
      'city': _selectedCity,
      'identityType': _selectedIdentityType,
      'idNumber': _idNumberController.text.trim(),
      'imagePath': _guestImage?.path,
      'index': widget.guestIndex,
    };
    Navigator.pop(context, guestData);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDob(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 2.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDEE7D6),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: isTablet ? 20.w : 36.w,
                          height: isTablet ? 20.w : 34.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(
                            Icons.meeting_room_outlined,
                            color: Colors.teal,
                            size: isTablet ? 10.sp : 20.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            widget.initialData != null
                                ? "Edit Guest Details"
                                : "Guest Details",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: isTablet ? 8.sp : 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: isTablet ? 20.w : 30.w,
                            height: isTablet ? 20.w : 30.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Icon(
                              Icons.close,
                              color: Colors.teal,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tabs
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0.w),
                    child: Container(
                      decoration: BoxDecoration(color: const Color(0xFFDEE7D6)),
                      child: TabBar(
                        isScrollable: true,
                        dividerColor: Colors.transparent,
                        controller: _tabController,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(color: Colors.white),
                        labelColor: Colors.black,
                        unselectedLabelColor: Colors.grey,
                        labelStyle: TextStyle(
                          fontSize: isTablet ? 6.sp : 12.sp,
                        ),
                        unselectedLabelStyle: TextStyle(
                          fontSize: isTablet ? 8.sp : 14.sp,
                        ),
                        tabAlignment: TabAlignment.start,
                        tabs: [
                          Tab(text: "Personal Details"),
                          Tab(text: "Identity Verification"),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPersonalDetailsForm(scrollController),
                        _buildIdentityVerificationForm(scrollController),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: SizedBox(
                      width: double.infinity,
                      height: 32.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF75985E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              isTablet ? 5.r : 8.r,
                            ),
                          ),
                        ),
                        onPressed: _onAddGuest,
                        child: Text(
                          widget.initialData != null
                              ? "Update Guest Details"
                              : "Add Guest Details",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPersonalDetailsForm(ScrollController scrollController) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Multi-room selection UI
          // if (_availableRooms.isNotEmpty) ...[
          //   Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       Row(
          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //         children: [
          //           buildRequiredlabel("Room(s) Selected", true),
          //           GestureDetector(
          //             onTap: () {},
          //             child: Text(
          //               _selectedRooms.isEmpty
          //                   ? "Tap to Select Rooms"
          //                   : "${_selectedRooms.length} room(s) selected",
          //               style: TextStyle(
          //                 color: const Color(0xFF64748B),
          //                 fontSize: isTablet ? 8.sp : 13.sp,
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //       SizedBox(height: 8.h),
          //       Wrap(
          //         spacing: 8.w,
          //         runSpacing: 8.h,
          //         children: _availableRooms.map((roomNumber) {
          //           final displayText = _getRoomDisplayText(roomNumber);
          //           final isSelected = _selectedRooms.contains(roomNumber);
          //           return FilterChip(
          //             label: Text(displayText),
          //             selected: isSelected,
          //             onSelected: (bool selected) {
          //               setState(() {
          //                 if (selected) {
          //                   _selectedRooms.add(roomNumber);
          //                 } else {
          //                   _selectedRooms.remove(roomNumber);
          //                 }
          //               });
          //             },
          //             selectedColor: const Color(0xFF75985E),
          //             checkmarkColor: Colors.white,
          //           );
          //         }).toList(),
          //       ),
          //     ],
          //   ),
          //   SizedBox(height: 12.h),
          // ] else ...[
          //   Container(
          //     padding: EdgeInsets.all(16.w),
          //     decoration: BoxDecoration(
          //       color: Colors.orange[50],
          //       borderRadius: BorderRadius.circular(8.r),
          //       border: Border.all(color: Colors.orange[200]!),
          //     ),
          //     child: Row(
          //       children: [
          //         Icon(Icons.warning, color: Colors.orange[800], size: 20.w),
          //         SizedBox(width: 8.w),
          //         Expanded(
          //           child: Text(
          //             "No rooms available. Please go back and select rooms first.",
          //             style: TextStyle(
          //               fontSize: isTablet ? 8.sp : 12.sp,
          //               color: Colors.orange[800],
          //             ),
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          //   SizedBox(height: 12.h),
          // ],

          // Rest of the form
          Row(
            children: [
              GestureDetector(
                onTap: _showImageSourceActionSheet,
                child: Container(
                  width: 64.w,
                  height: 64.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F1F1),
                    borderRadius: BorderRadius.circular(8.r),
                    image: _guestImage != null
                        ? DecorationImage(
                            image: FileImage(_guestImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _guestImage == null
                      ? const Icon(Icons.image_outlined)
                      : null,
                ),
              ),
              SizedBox(width: 12.w),
              OutlinedButton(
                onPressed: _showImageSourceActionSheet,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF75985E)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
                child: const Text("Capture Image"),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          buildLabelField(
            label: "Guest Name",
            hint: "Tap to Enter Name",
            controller: _nameController,
            keyboardType: TextInputType.name,
          ),
          SizedBox(height: 12.h),

          buildNewLabelField(
            label: "Email",
            hint: "Tap to Enter Email",
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            maxLines: 1,
            isRequired: false,
            showField: _showEmailField,
            onTapToggle: () {
              setState(() {
                _showEmailField = !_showEmailField;
              });
            },
          ),
          SizedBox(height: 12.h),
          buildNewLabelField(
            label: "Mobile Number",
            hint: "Tap to Enter",
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            maxLines: 1,
            length: 10,
            isRequired: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            // validator: (val) {
            //   if (val == null || val.trim().isEmpty)
            //     return "Mobile is required";
            //   if (val.trim().length != 10)
            //     return "Enter a valid 10 digit number";
            //   return null;
            // },
            showField: _showMobileField,
            onTapToggle: () {
              setState(() {
                _showMobileField = !_showMobileField;
              });
            },
          ),
          SizedBox(height: 12.h),

          _buildDobField(),
          SizedBox(height: 12.h),

          buildDescriptionField(
            label: "Address",
            hint: "Complete Address Required",
            controller: _addressController,
            maxLines: 3,
            isRequired: false,
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return "Address is required";
              }
              return null;
            },
            showField: _showAddressField,
            onTapToggle: () {
              setState(() {
                _showAddressField = !_showAddressField;
              });
            },
          ),
          SizedBox(height: 12.h),

          Consumer<GetAllCountriesProvider>(
            builder: (context, provider, _) {
              final countries = provider.countries;
              final countryNames = countries.map((e) => e.countryName).toList();
              return buildNewDropdown<String>(
                label: "Country",
                hint: "Select",
                value: _selectedCountry,
                items: countryNames,
                isRequired: false,
                getItemLabel: (s) => s,
                onChanged: (val) {
                  setState(() {
                    _selectedCountry = val;
                  });
                },
                showField: _showCountryField,
                onTapToggle: () {
                  setState(() {
                    _showCountryField = !_showCountryField;
                  });
                },
              );
            },
          ),
          SizedBox(height: 12.h),

          Consumer<GetAllStatesProvider>(
            builder: (context, provider, _) {
              final states = provider.states;
              final statesNames = states.map((e) => e.stateName).toList();
              return buildNewDropdown<String>(
                label: "State",
                hint: "Select",
                value: _selectedState,
                items: statesNames,
                isRequired: false,
                getItemLabel: (s) => s,
                onChanged: (val) {
                  setState(() {
                    _selectedState = val;
                  });
                },
                showField: _showStateField,
                onTapToggle: () {
                  setState(() {
                    _showStateField = !_showStateField;
                  });
                },
              );
            },
          ),
          SizedBox(height: 12.h),

          Consumer<GetAllCitiesProvider>(
            builder: (context, provider, _) {
              final cities = provider.cities;
              final citiesNames = cities.map((e) => e.cityName).toList();
              return buildNewDropdown<String>(
                label: "City",
                hint: "Select",
                value: _selectedCity,
                items: citiesNames,
                isRequired: false,
                getItemLabel: (s) => s,
                onChanged: (val) {
                  setState(() {
                    _selectedCity = val;
                  });
                },
                showField: _showCityField,
                onTapToggle: () {
                  setState(() {
                    _showCityField = !_showCityField;
                  });
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDobField() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            buildRequiredlabel("Date of Birth", false),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showDobField = !_showDobField;
                });
              },
              child: Text(
                _showDobField
                    ? "Hide"
                    : (_selectedDob != null
                          ? _formatDob(_selectedDob!)
                          : "Tap to Enter"),
                style: TextStyle(
                  color: const Color(0xFF64748B),
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        if (_showDobField)
          buildDatePickerField(
            context: context,
            label: "",
            value: _selectedDob,
            onChanged: (newDate) {
              setState(() {
                _selectedDob = newDate;
                _dobController.text = _formatDob(newDate);
              });
            },
            controller: _dobController,
            displayTextBuilder: (date) {
              if (date == null) return 'DD/MM/YYYY';
              return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
            },
          ),
      ],
    );
  }

  Widget _buildIdentityVerificationForm(ScrollController scrollController) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildNewDropdown<String>(
            label: "Identity Type",
            hint: "Select Identity Type",
            value: _selectedIdentityType,
            items: _identityTypes,
            isRequired: false,
            getItemLabel: (s) => s,
            onChanged: (val) {
              setState(() {
                _selectedIdentityType = val;
              });
            },
            // validator: (val) {
            //   if (val == null || val.isEmpty)
            //     return "Please select identity type";
            //   return null;
            // },
            showField: _showIdentityTypeField,
            onTapToggle: () {
              setState(() {
                _showIdentityTypeField = !_showIdentityTypeField;
              });
            },
          ),
          SizedBox(height: 12.h),
          buildNewLabelField(
            label: "ID Number",
            hint: "Tap Enter ID",
            controller: _idNumberController,
            keyboardType: TextInputType.text,
            maxLines: 1,
            isRequired: false,
            length: 30,
            inputFormatters: [],
            // validator: (val) {
            //   if (val == null || val.trim().isEmpty)
            //     return "ID number is required";
            //   if (_selectedIdentityType == 'Aadhar Card' &&
            //       val.trim().length != 12) {
            //     return "Enter a valid 12 digit Aadhar number";
            //   }
            //   return null;
            // },
            showField: _showIdNumberField,
            onTapToggle: () {
              setState(() {
                _showIdNumberField = !_showIdNumberField;
              });
            },
          ),
        ],
      ),
    );
  }

}
