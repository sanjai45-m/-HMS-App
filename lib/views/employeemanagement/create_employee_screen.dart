import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/views/employeemanagement/employe_details_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/employee/create_employee_model.dart';
import '../../models/employee/getall_employee_details_model.dart';
import '../../providers/department/getall_departments_Provider.dart';
import '../../providers/employee/create_employee_provider.dart';
import '../../providers/employee/getall_employees_provider.dart';
import '../../providers/employee/update_employee_provider.dart';
import '../../providers/employeetype/getall_employeetype_provider.dart';
import '../../providers/organization/getall_organization_provider.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';
import 'employee_management_screen.dart';

class CreateEmployeeScreen extends StatefulWidget {
  final EmployeeModel? employee;
  final bool canEditAndDelete;

  const CreateEmployeeScreen({
    super.key,
    this.employee,
    required this.canEditAndDelete,
  });

  @override
  State<CreateEmployeeScreen> createState() => _CreateEmployeeScreenState();
}

class _CreateEmployeeScreenState extends State<CreateEmployeeScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  late TabController _tabController;
  List<DocumentModel> _remainingExistingDocs = [];
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();
  final TextEditingController _baseSalaryController = TextEditingController();
  final TextEditingController _joiningDateController = TextEditingController();

  final TextEditingController _addressLine1Controller = TextEditingController();
  final TextEditingController _addressLine2Controller = TextEditingController();

  final TextEditingController _accountHolderNameController =
      TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _branchController = TextEditingController();
  final TextEditingController _ifscCodeController = TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _upiIdController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  String? _selectedGender;
  String? _selectedBloodGroup;
  String? _selectedEmployeeType;
  String? _selectedDepartment;
  String? _selectedSalaryType;

  // String? _selectedCountry;
  // String? _selectedState;
  // String? _selectedCity;

  // Image
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  // Attachments
  List<File> _attachmentFiles = [];

  bool _genderField = false;
  bool _bloodGroupField = false;
  bool _employeeTypeField = false;
  bool _departmentField = false;
  bool _salaryTypeField = false;

  // bool _countryField = false;
  // bool _stateField = false;
  // bool _cityField = false;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final employeetypeprovider = Provider.of<GetAllEmployeeTypeProvider>(
      context,
      listen: false,
    );

    _tabController = TabController(length: 3, vsync: this);
    if (widget.employee != null) {
      _remainingExistingDocs = List.from(widget.employee!.documents);
    }
    setState(() {
      _isLoading = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        Provider.of<GetAllEmployeeTypeProvider>(
          context,
          listen: false,
        ).fetchAllEmployeeTypes(),
        Provider.of<GetAllDepartmentsProvider>(
          context,
          listen: false,
        ).fetchAllDepartments(),
        // Provider.of<GetAllCountriesProvider>(
        //   context,
        //   listen: false,
        // ).fetchAllCountries(),
        // Provider.of<GetAllStatesProvider>(
        //   context,
        //   listen: false,
        // ).fetchAllStates(),
        // Provider.of<GetAllCitiesProvider>(
        //   context,
        //   listen: false,
        // ).fetchAllCities(),
        Provider.of<GetAllOrganizationsProvider>(
          context,
          listen: false,
        ).fetchAllOrganizations(),
      ]);

      if (widget.employee != null) {
        _populateFieldsFromEmployee(widget.employee!);
      }
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDateForDisplay(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return '';
    }

    try {
      if (dateString.contains('T')) {
        final date = DateTime.parse(dateString);
        return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
      } else {
        final date = DateTime.parse(dateString);
        return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
      }
    } catch (e) {
      return '';
    }
  } // Normalize Gender and Blood Group

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  final List<String> _salaryTypes = ['Monthly', 'Weekly', 'Daily', 'Hourly'];

  List<int> _documentsToDelete = [];

  bool employeestatus = true;

  void _populateFieldsFromEmployee(EmployeeModel emp) {
    // Name
    _firstNameController.text = emp.firstName ?? '';
    _lastNameController.text = emp.lastName ?? '';

    // Contact info
    _mobileNumberController.text = emp.mobileNumber ?? '';
    _emailController.text = emp.email ?? '';
    _designationController.text = emp.designation ?? '';
    _baseSalaryController.text = emp.salary?.toString() ?? '';
    _selectedSalaryType = emp.salaryType;
    employeestatus = emp.isActive ?? true;
    // In _populateFieldsFromEmployee method, update the joining date handling:
    _joiningDateController.text = _formatDateForDisplay(emp.joiningDate);

    // Update the _formatDateForDisplay method:
    _selectedGender = _normalizeGender(emp.gender);
    _selectedBloodGroup = _normalizeBloodGroup(emp.bloodGroup);

    // Employee type & department
    _selectedEmployeeType = emp.employeeTypeName;
    _selectedDepartment = emp.departmentName;

    // Address
    if (emp.addresses.isNotEmpty) {
      final addr = emp.addresses[0];
      _addressLine1Controller.text = addr.addressLine1?.trim() ?? '';
      _addressLine2Controller.text = addr.addressLine2?.trim() ?? '';
      _countryController.text = addr.countryName ?? '';
      _stateController.text = addr.stateName ?? '';
      _cityController.text = addr.cityName ?? '';

      // _selectedCountry = addr.countryName;
      // _selectedState = addr.stateName;
      // _selectedCity = addr.cityName;
    }

    // Bank
    if (emp.bankDetails.isNotEmpty) {
      final bank = emp.bankDetails[0];
      _accountHolderNameController.text = bank.accountHolderName ?? '';
      _bankNameController.text = bank.bankName ?? '';
      _branchController.text = bank.branchName ?? '';
      _ifscCodeController.text = bank.ifsc ?? '';
      _accountNumberController.text = bank.accountNumber ?? '';
      _upiIdController.text = bank.upiId ?? '';
    }

    // Update visibility toggles
    setState(() {
      _genderField = emp.gender != null;
      _bloodGroupField = emp.bloodGroup != null;
      _employeeTypeField = emp.employeeTypeName != null;
      _departmentField = emp.departmentName != null;
      // _countryField = _selectedCountry != null && _selectedCountry!.isNotEmpty;
      // _stateField = _selectedState != null && _selectedState!.isNotEmpty;
      // _cityField = _selectedCity != null && _selectedCity!.isNotEmpty;
    });
  }

  String? _normalizeGender(String? gender) {
    if (gender == null) return null;
    final lower = gender.toLowerCase().trim();
    if (lower == 'male') return 'Male';
    if (lower == 'female') return 'Female';
    if (['other', 'others', ''].contains(lower)) return 'Other';
    return null;
  }

  String? _normalizeBloodGroup(String? bg) {
    if (bg == null) return null;
    final normalized = bg.trim().toUpperCase();
    if (_bloodGroups.contains(normalized)) {
      return normalized;
    }
    final variant = normalized.replaceAll(' ', '');
    if (_bloodGroups.contains(variant)) {
      return variant;
    }
    return null;
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 70);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
    Navigator.of(context).pop();
  }

  Future<void> _pickAttachments(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 70);
    if (picked != null) {
      setState(() {
        _attachmentFiles.add(File(picked.path));
      });
    }
    Navigator.of(context).pop();
  }

  void _showError(String message) {
    ToastService.showError(context, message);
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Take Photo"),
                onTap: () async {
                  Navigator.of(context).pop();
                  await Future.delayed(const Duration(milliseconds: 300));

                  try {
                    final cameras = await availableCameras();
                    if (cameras.isEmpty) {
                      if (mounted) {
                        ToastService.showError(context, "No camera available");
                      }
                      return;
                    }

                    if (mounted) {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CameraScreen(
                            onImageCaptured: (File imageFile) {
                              setState(() {
                                _profileImage = imageFile;
                              });

                              ToastService.showSuccess(
                                context,
                                "Photo captured successfully",
                              );
                            },
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ToastService.showError(context, "Camera error: $e");
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Choose from Gallery"),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              if (_profileImage != null)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text("Remove Photo"),
                  onTap: () {
                    setState(() => _profileImage = null);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showAttachmentsPickerSheet() {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Take Photo"),
                onTap: () async {
                  Navigator.of(context).pop(); // Close bottom sheet
                  await Future.delayed(const Duration(milliseconds: 300));

                  try {
                    final cameras = await availableCameras();
                    if (cameras.isEmpty) {
                      if (mounted) {
                        ToastService.showError(context, "No camera available");
                      }
                      return;
                    }

                    if (mounted) {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CameraScreen(
                            onImageCaptured: (File imageFile) {
                              setState(() {
                                _attachmentFiles.add(imageFile);
                              });

                              ToastService.showSuccess(
                                context,
                                "Photo captured successfully",
                              );
                            },
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ToastService.showError(context, "Camera error: $e");
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Choose from Gallery"),
                onTap: () => _pickAttachments(ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  void _removeAttachment(int index) {
    setState(() {
      if (index < _remainingExistingDocs.length) {
        final docId = _remainingExistingDocs[index].documentId;
        if (docId != null) {
          _documentsToDelete.add(docId);
          print("Added document ID to delete: $docId");
        }
        _remainingExistingDocs.removeAt(index);
      } else {
        final fileIndex = index - _remainingExistingDocs.length;
        _attachmentFiles.removeAt(fileIndex);
      }
      print("Documents to delete: $_documentsToDelete");
    });
  }

  Widget _buildAttachmentPreview() {
    if (_attachmentFiles.isEmpty && _remainingExistingDocs.isEmpty) {
      return const SizedBox.shrink();
    }

    final bool isTablet =
        MediaQuery.of(context).size.width >
        600; // Assuming 600 is the breakpoint for tablet

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        Text(
          "Attachments (${_remainingExistingDocs.length + _attachmentFiles.length})",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: List.generate(
            _remainingExistingDocs.length + _attachmentFiles.length,
            (index) {
              final bool isExistingDoc = index < _remainingExistingDocs.length;

              return Stack(
                children: [
                  Container(
                    width: isTablet ? 50.w : 80.w,
                    height: isTablet ? 50.h : 80.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: isExistingDoc
                          ? Image.network(
                              '${BaseUrl.imageUrl}${_remainingExistingDocs[index].filePath}',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _errorPreview(),
                            )
                          : Image.file(
                              _attachmentFiles[index -
                                  _remainingExistingDocs.length],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _errorPreview(),
                            ),
                    ),
                  ),
                  Positioned(
                    top: -8,
                    right: -8,
                    child: IconButton(
                      icon: Container(
                        padding: EdgeInsets.all(isTablet ? 1.w : 2.w),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: Icon(
                          Icons.close,
                          size: isTablet ? 10.sp : 14.sp,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () {
                        _removeAttachment(index);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _errorPreview() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: const Icon(Icons.error),
    );
  }

  void _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_firstNameController.text.trim().isEmpty) {
      _showError("Please enter first name");
      return;
    }

    if (_selectedGender == null) {
      _showError("Please select gender");
      return;
    }

    final phone = _mobileNumberController.text.trim();
    if (phone.isEmpty) {
      _showError("Please enter mobile number");
      return;
    } else if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      _showError("Please enter a valid 10-digit mobile number");
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showError("Please enter email");
      return;
    } else if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$").hasMatch(email)) {
      _showError("Please enter a valid email");
      return;
    }

    if (_selectedEmployeeType == null || _selectedEmployeeType!.isEmpty) {
      _showError("Please select employee type");
      return;
    }

    if (_selectedDepartment == null || _selectedDepartment!.isEmpty) {
      _showError("Please select department");
      return;
    }

    if (_selectedSalaryType == null || _selectedSalaryType!.isEmpty) {
      _showError("Please select Salary Type");
      return;
    }
    setState(() {
      _isLoading = true;
    });

    final employeeTypeProvider = Provider.of<GetAllEmployeeTypeProvider>(
      context,
      listen: false,
    );
    final departmentProvider = Provider.of<GetAllDepartmentsProvider>(
      context,
      listen: false,
    );

    final organizationProvider = Provider.of<GetAllOrganizationsProvider>(
      context,
      listen: false,
    );

    final selectedEmployeeType = employeeTypeProvider.employeeTypes
        .firstWhereOrNull((type) => type.employeeType == _selectedEmployeeType);

    final selectedDepartment = departmentProvider.departments.firstWhereOrNull(
      (dept) => dept.department == _selectedDepartment,
    );

    final int organizationId;
    if (organizationProvider.organizations != null &&
        organizationProvider.organizations!.isNotEmpty) {
      organizationId = organizationProvider.organizations!.first.organizationId;
    } else {
      organizationId = 0;
    }

    final int branchId =
        selectedDepartment?.branchId ??
        departmentProvider.departments
            .firstWhereOrNull((d) => d.branchId != null)
            ?.branchId ??
        0;

    double salary = 0.0;
    if (_baseSalaryController.text.trim().isNotEmpty) {
      salary = double.tryParse(_baseSalaryController.text.trim()) ?? 0.0;
    }

    String formattedJoiningDate = '';
    if (_joiningDateController.text.trim().isNotEmpty) {
      final parts = _joiningDateController.text.split('/');
      if (parts.length == 3) {
        try {
          final day = int.tryParse(parts[0]) ?? 1;
          final month = int.tryParse(parts[1]) ?? 1;
          final year = int.tryParse(parts[2]) ?? DateTime.now().year;
          final date = DateTime(year, month, day);
          formattedJoiningDate =
              "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
          print('Parsed joining date: $formattedJoiningDate');
        } catch (e) {
          formattedJoiningDate = '';
          print('Error parsing joining date: $e');
        }
      } else {
        print('Invalid date format: ${_joiningDateController.text}');
      }
    } else if (widget.employee?.joiningDate != null &&
        widget.employee!.joiningDate!.isNotEmpty) {
      try {
        final existingDate = DateTime.parse(widget.employee!.joiningDate!);
        formattedJoiningDate =
            "${existingDate.year}-${existingDate.month.toString().padLeft(2, '0')}-${existingDate.day.toString().padLeft(2, '0')}";
        print('Using existing joining date: $formattedJoiningDate');
      } catch (e) {
        formattedJoiningDate = '';
        print('Error parsing existing joining date: $e');
      }
    }

    // Prepare address
    final List<Address> addresses = [];
    if (_addressLine1Controller.text.isNotEmpty ||
        _countryController.text.isNotEmpty ||
        _stateController.text.isNotEmpty ||
        _cityController.text.isNotEmpty) {
      addresses.add(
        Address(
          addressId:
              (widget.employee != null && widget.employee!.addresses.isNotEmpty)
              ? widget.employee!.addresses.first.addressId
              : null,

          addressLine1: _addressLine1Controller.text.trim(),
          addressLine2: _addressLine2Controller.text.trim(),
          emergencyContactName: '',
          emergencyContactNumber: _mobileNumberController.text,
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          country: _countryController.text.trim(),
          postalCode: '',
          emergencyContactRelation: '',
        ),
      );
    }

    // Prepare bank details
    final List<BankDetail> bankDetails = [];
    if (_accountHolderNameController.text.isNotEmpty ||
        _bankNameController.text.isNotEmpty ||
        _accountNumberController.text.isNotEmpty ||
        _branchController.text.isNotEmpty ||
        _ifscCodeController.text.isNotEmpty ||
        _upiIdController.text.isNotEmpty) {
      bankDetails.add(
        BankDetail(
          accountHolderName: _accountHolderNameController.text.trim(),
          bankName: _bankNameController.text.trim(),
          branchName: _branchController.text.trim(),
          ifscCode: _ifscCodeController.text.trim(),
          accountNumber: _accountNumberController.text.trim(),
          upiId: _upiIdController.text.trim(),
          isPrimary: true,
          bankDetailsId:
              (widget.employee != null &&
                  widget.employee!.bankDetails.isNotEmpty)
              ? widget.employee!.bankDetails.first.bankId
              : null,
        ),
      );
    }

    final employee = CreateEmployeeModel(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      designation: _designationController.text.trim(),
      mobileNumber: _mobileNumberController.text.trim(),
      email: _emailController.text.trim(),
      photo: _profileImage?.path ?? '',
      branchId: branchId,
      isActive: widget.employee != null ? employeestatus : true,
      employeeTypeId: selectedEmployeeType?.employeeTypeId ?? 0,
      departmentId: selectedDepartment?.departmentId ?? 0,
      gender: _selectedGender ?? '',
      bloodGroup: _selectedBloodGroup ?? '',
      organizationId: organizationId,
      salary: salary,
      salaryType: _selectedSalaryType,
      joiningDate: formattedJoiningDate,
      addressesJson: addresses,
      bankDetailsJson: bankDetails,
    );
    debugPrint(jsonEncode(employee.toJson()));

    final isEditing = widget.employee != null;
    bool success;
    String? message;
    if (isEditing) {
      final updateProvider = Provider.of<UpdateEmployeeProvider>(
        context,
        listen: false,
      );
      success = await updateProvider.updateEmployee(
        widget.employee!.employeeId,
        employee,
        isActive: employeestatus,
        photo: _profileImage,
        documentFiles: _attachmentFiles,
        documentIdsToDelete: _documentsToDelete.isNotEmpty
            ? _documentsToDelete
            : null,
      );

      message =
          updateProvider.successMessage ??
          updateProvider.errorMessage ??
          (success
              ? "Employee updated successfully!"
              : "Failed to update employee");
    } else {
      final createProvider = Provider.of<CreateEmployeeProvider>(
        context,
        listen: false,
      );
      success = await createProvider.createEmployee(
        employee,
        photo: _profileImage,
        documentFiles: _attachmentFiles,
      );
      message =
          createProvider.successMessage ??
          createProvider.errorMessage ??
          (success
              ? "Employee created successfully!"
              : "Failed to create employee");
    }

    if (success && mounted) {
      ToastService.showSuccess(context, message);

      final getAllUsersProvider = Provider.of<GetAllEmployeesProvider>(
        context,
        listen: false,
      );
      await getAllUsersProvider.fetchAllEmployees(context: context);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => EmployeeManagementScreen()),
        (Route<dynamic> route) => false,
      );
    } else if (mounted) {
      ToastService.showError(context, message);
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();

    // Clear controllers
    _firstNameController.clear();
    _lastNameController.clear();
    _mobileNumberController.clear();
    _emailController.clear();
    _designationController.clear();
    _baseSalaryController.clear();
    _joiningDateController.clear();
    _baseSalaryController.clear();
    _joiningDateController.clear();
    _addressLine1Controller.clear();
    _addressLine2Controller.clear();
    _accountHolderNameController.clear();
    _bankNameController.clear();
    _branchController.clear();
    _ifscCodeController.clear();
    _accountNumberController.clear();
    _upiIdController.clear();

    // Reset dropdowns
    setState(() {
      _selectedGender = null;
      _selectedBloodGroup = null;
      _selectedEmployeeType = null;
      _selectedDepartment = null;
      _selectedSalaryType = null;
      _countryController.clear();
      _stateController.clear();
      _cityController.clear();

      // Clear attachments
      _profileImage = null;
      _attachmentFiles.clear();

      // Reset field visibility
      _genderField = false;
      _bloodGroupField = false;
      _employeeTypeField = false;
      _departmentField = false;
      _salaryTypeField = false;
    });

    // Reset provider messages
    Provider.of<CreateEmployeeProvider>(context, listen: false).clearMessages();
  }

  Widget _buildEmployeeDetailsTab() {
    final isTablet = ScreenUtil().screenWidth > 600;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: _showImagePickerSheet,
                      child: CircleAvatar(
                        radius: isTablet ? 22.r : 32.r,
                        foregroundImage: _profileImage != null
                            ? FileImage(_profileImage!)
                            : (widget.employee?.photoUrl != null &&
                                  widget.employee!.photoUrl!.isNotEmpty)
                            ? NetworkImage(
                                '${BaseUrl.imageUrl}${widget.employee!.photoUrl}',
                              )
                            : null,
                        backgroundImage: AssetImage(
                          'assets/images/profile_imgg.png',
                        ),
                        // child:
                        //     _profileImage == null ||
                        //         widget.employee?.photoUrl == null
                        //     ? Icon(
                        //         Icons.person,
                        //         size: isTablet ? 25 : 32,
                        //         color: Colors.grey[400],
                        //       )
                        //     : null,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OutlinedButton(
                          onPressed: _showImagePickerSheet,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            side: const BorderSide(color: Color(0xFFDFDFDF)),
                          ),
                          child: Text(
                            "Upload Profile",
                            style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "PNG/JPEG (Max 5mb)",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 10.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8.h),

                buildLabelFieldWithIcon(
                  label: "First Name",
                  hint: "--Enter First Name--",
                  controller: _firstNameController,
                  keyboardType: TextInputType.text,
                  isRequired: true,
                  iconPath: 'assets/images/first_name.png',
                ),
                SizedBox(height: 8.h),

                // Last Name
                buildLabelFieldWithIcon(
                  label: "Last Name",
                  hint: "--Enter Last Name--",
                  controller: _lastNameController,
                  keyboardType: TextInputType.text,
                  iconPath: 'assets/images/last_name.png',
                ),
                SizedBox(height: 12.h),

                // Gender Dropdown
                buildDropdownWithIcon<String>(
                  label: "Gender",
                  hint: "Select",
                  value: _selectedGender,
                  items: _genders,
                  iconPath: 'assets/images/gender.png',
                  isRequired: true,
                  getItemLabel: (s) => s,
                  onChanged: (val) {
                    setState(() {
                      _selectedGender = val;
                    });
                  },
                  validator: (val) =>
                      val == null ? "Please select gender" : null,
                  showField: _genderField,
                  onTapToggle: () {
                    setState(() {
                      _genderField = !_genderField;
                    });
                  },
                ),

                SizedBox(height: 8.h),

                buildLabelFieldWithIcon(
                  label: "Email Address",
                  hint: "--Enter Email Address--",
                  controller: _emailController,
                  keyboardType: TextInputType.text,
                  isRequired: true,
                  iconPath: 'assets/images/email_icons.png',
                ),
                SizedBox(height: 8.h),

                buildLabelFieldWithIcon(
                  label: "Mobile Number",
                  hint: "--Enter Mobile Number--",
                  controller: _mobileNumberController,
                  keyboardType: TextInputType.number,
                  isRequired: true,
                  iconPath: 'assets/images/mobile_icon.png',
                ),

                SizedBox(height: 8.h),

                Consumer<GetAllEmployeeTypeProvider>(
                  builder: (context, provider, _) {
                    final employeeType = provider.employeeTypes;
                    final typeNames = employeeType
                        .where((type) => type.status == true)
                        .map((e) => e.employeeType ?? '')
                        .toList();
                    if (_selectedEmployeeType != null &&
                        !typeNames.contains(_selectedEmployeeType)) {
                      _selectedEmployeeType = null;
                    }

                    return buildDropdownWithIcon<String>(
                      label: "Employee Type",
                      hint: "Select",
                      value: _selectedEmployeeType,
                      items: typeNames,
                      iconPath: 'assets/images/department.png',
                      isRequired: true,
                      getItemLabel: (s) => s,
                      onChanged: (val) {
                        setState(() {
                          _selectedEmployeeType = val;
                        });
                      },
                      showField: _employeeTypeField,
                      onTapToggle: () {
                        setState(() {
                          _employeeTypeField = !_employeeTypeField;
                        });
                      },
                    );
                  },
                ),
                SizedBox(height: 8.h),

                Consumer<GetAllDepartmentsProvider>(
                  builder: (context, provider, _) {
                    final departments = provider.departments;
                    final departmentsNames = departments
                        .where((dept) => dept.status == true)
                        .map((e) => e.department)
                        .toList();
                    if (_selectedDepartment != null &&
                        !departmentsNames.contains(_selectedDepartment)) {
                      _selectedDepartment = null;
                    }

                    return buildDropdownWithIcon<String>(
                      label: "Department",
                      hint: "Select",
                      width: 174.w,
                      value: _selectedDepartment,
                      items: departmentsNames,
                      iconPath: 'assets/images/department.png',
                      // Add your icon path
                      isRequired: true,
                      getItemLabel: (s) => s,
                      onChanged: (val) {
                        setState(() {
                          _selectedDepartment = val;
                        });
                      },
                      showField: _departmentField,
                      onTapToggle: () {
                        setState(() {
                          _departmentField = !_departmentField;
                        });
                      },
                    );
                  },
                ),
                SizedBox(height: 8.h),

                // Designation
                buildLabelFieldWithIcon(
                  label: "Designation",
                  hint: "--Enter Designation--",
                  controller: _designationController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/department.png',
                ),
                SizedBox(height: 8.h),

                // Salary Type
                buildDropdownWithIcon<String>(
                  label: "Salary Type",
                  hint: "Select",
                  value: _selectedSalaryType,
                  items: _salaryTypes,
                  iconPath: 'assets/images/opening_balance.png',
                  isRequired: true,
                  getItemLabel: (s) => s,
                  onChanged: (val) {
                    setState(() {
                      _selectedSalaryType = val;
                    });
                  },
                  showField: _salaryTypeField,
                  onTapToggle: () {
                    setState(() {
                      _salaryTypeField = !_salaryTypeField;
                    });
                  },
                ),
                SizedBox(height: 8.h),

                // Base Salary
                buildLabelFieldWithIcon(
                  label: "Base Salary",
                  hint: "--Enter Salary--",
                  controller: _baseSalaryController,
                  keyboardType: TextInputType.number,
                  isRequired: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  iconPath: 'assets/images/opening_balance.png',
                ),
                SizedBox(height: 8.h),

                // Joining Date
                buildLabelFieldWithIcon(
                  label: "Joining Date",
                  hint: "--Select Date--",
                  controller: _joiningDateController,
                  keyboardType: TextInputType.datetime,
                  isRequired: false,
                  iconPath: 'assets/images/date.png',
                  readOnly: true,
                  onTap: () {
                    _selectJoiningDate(context);
                  },
                ),
                SizedBox(height: 8.h),

                // Add Attachments
                OutlinedButton(
                  onPressed: _showAttachmentsPickerSheet,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    side: const BorderSide(color: Color(0xFFDFDFDF)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/files.png',
                        // Tablet sizes lower than mobile (16)
                        width: isTablet ? 12.w : 16.w,
                        height: isTablet ? 12.h : 16.h,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        "Add Attachments",
                        style: TextStyle(
                          // Tablet: 8.sp, Mobile: 12.sp
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                // Attachments Preview
                _buildAttachmentPreview(),
                widget.employee != null
                    ? Row(
                        children: [
                          Image.asset(
                            "assets/images/status.png",
                            width: isTablet ? 15.w : 22.w,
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
                            scale: 0.9,
                            child: Switch(
                              value: employeestatus,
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
                              inactiveTrackColor: const Color(0xFFE0E0E0),
                              trackOutlineColor: WidgetStateProperty.all(
                                Colors.transparent,
                              ),
                              splashRadius: 0,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onChanged: (v) =>
                                  setState(() => employeestatus = v),
                            ),
                          ),
                        ],
                      )
                    : Container(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method for date selection
  Future<void> _selectJoiningDate(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      useRootNavigator: false,

      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) {
        return Center(
          child: SizedBox(
            height: 420.h,
            child: Transform.scale(
              scale: 0.85,
              child: Theme(
                data: Theme.of(context).copyWith(
                  dialogBackgroundColor: Colors.white,
                  colorScheme: const ColorScheme.light(
                    primary: Color(0xFF75985E),
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
    );

    if (pickedDate == null) return;

    setState(() {
      _joiningDateController.text =
          "${pickedDate.day.toString().padLeft(2, '0')}/"
          "${pickedDate.month.toString().padLeft(2, '0')}/"
          "${pickedDate.year}";
    });
  }

  Widget _buildAddressTab() {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final isTablet = width > 600;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/adds.png',
                      width: 16.w,
                      height: 16.h,
                    ),
                    SizedBox(width: 8.w),
                    RichText(
                      text: const TextSpan(
                        text: "Address Line 1",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4B5563),
                          // Ensure this matches the Text's style
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.008),
                SizedBox(
                  child: TextField(
                    controller: _addressLine1Controller,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Street address, building name, etc.",
                      hintStyle: TextStyle(
                        color: Color(0xFF666666),
                        // Tablet: 7.sp, Mobile: 11.sp
                        fontSize: isTablet ? 7.sp : 11.sp,
                      ),
                      filled: true,
                      fillColor: Color(0xFFF6F6F6),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 10.h,
                        horizontal: width * 0.04,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Image.asset(
                      'assets/images/adds.png',
                      width: 16.w,
                      height: 16.h,
                    ),
                    SizedBox(width: 8.w),
                    RichText(
                      text: const TextSpan(
                        text: "Address Line 2",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4B5563),
                          // Ensure this matches the Text's style
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.008),
                SizedBox(
                  child: TextField(
                    controller: _addressLine2Controller,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Street address, building name, etc.",
                      hintStyle: TextStyle(
                        color: Color(0xFF666666),
                        // Tablet: 7.sp, Mobile: 11.sp
                        fontSize: isTablet ? 7.sp : 11.sp,
                      ),
                      filled: true,
                      fillColor: Color(0xFFF6F6F6),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 10.h,
                        horizontal: width * 0.04,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 12.h),
                buildLabelFieldWithIcon(
                  label: "Country",
                  hint: "--Enter Country--",
                  controller: _countryController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/country.png',
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                ),
                SizedBox(height: 12.h),

                buildLabelFieldWithIcon(
                  label: "State",
                  hint: "--Enter State--",
                  controller: _stateController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/department.png',
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                ),
                SizedBox(height: 12.h),

                buildLabelFieldWithIcon(
                  label: "City",
                  hint: "--Enter City--",
                  controller: _cityController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/city.png',
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBankDetailsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Account Holder Name
                buildLabelFieldWithIcon(
                  label: "Account Holder Name",
                  hint: "--Tap to Enter--",
                  controller: _accountHolderNameController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/account.png',
                ),
                SizedBox(height: 12.h),

                // Bank Name
                buildLabelFieldWithIcon(
                  label: "Bank Name",
                  hint: "--Tap to Enter--",
                  controller: _bankNameController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/bank.png',
                ),
                SizedBox(height: 12.h),

                // Branch Name
                buildLabelFieldWithIcon(
                  label: "Branch Name",
                  hint: "--Tap to Enter--",
                  controller: _branchController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/branch.png',
                ),
                SizedBox(height: 12.h),

                // IFSC Code
                buildLabelFieldWithIcon(
                  label: "IFSC Code",
                  hint: "--Tap to Enter--",
                  controller: _ifscCodeController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/categorycode.png',
                ),
                SizedBox(height: 12.h),

                // Account Number
                buildLabelFieldWithIcon(
                  label: "Account Number",
                  hint: "--Tap to Enter--",
                  controller: _accountNumberController,
                  keyboardType: TextInputType.number,
                  isRequired: false,
                  iconPath: 'assets/images/accno.png',
                ),
                SizedBox(height: 12.h),

                // UPI ID (Optional)
                buildLabelFieldWithIcon(
                  label: "UPI ID (Optional)",
                  hint: "--Tap to Enter--",
                  controller: _upiIdController,
                  keyboardType: TextInputType.text,
                  isRequired: false,
                  iconPath: 'assets/images/upi.png',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.employee != null;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          isEditing == true
              ? Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EmployeeDetailScreen(
                      employee: widget.employee!,
                      canEditAndDelete: widget.canEditAndDelete,
                    ),
                  ),
                )
              : Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EmployeeManagementScreen(),
                  ),
                );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          if (_isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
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
                      onTap: () => isEditing == true
                          ? Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EmployeeDetailScreen(
                                  employee: widget.employee!,
                                  canEditAndDelete: widget.canEditAndDelete,
                                ),
                              ),
                            )
                          : Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EmployeeManagementScreen(),
                              ),
                            ),
                      child: SizedBox(
                        height: isTablet ? 20.h : 30.h,
                        width: isTablet ? 20.w : 29.w,
                        child: Image.asset('assets/images/green_back.png'),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        isEditing ? "Edit Employee" : "Add New Employee",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: isTablet ? 20.h : 30.h,
                      width: isTablet ? 20.w : 29.w,
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: SizedBox(
                width: double.infinity,
                height: 32.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    disabledBackgroundColor: const Color(
                      0xFF75985E,
                    ).withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        isTablet ? 5.r : 10.r,
                      ),
                    ),
                  ),
                  onPressed: _isLoading ? null : _onSave,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEditing ? "Update Employee" : "Save Employee",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            // Tablet: 8.sp, Mobile: 14.sp
                            fontSize: isTablet ? 8.sp : 14.sp,
                          ),
                        ),
                ),
              ),
            ),
            backgroundColor: const Color(0xFFF4F5F4),
            body: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: 8.h,
                        horizontal: 16.w,
                      ),
                      color: const Color(0xFFF4F5F4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Register a new employee and assign their department, designation, and role.",
                            style: TextStyle(
                              // Tablet: 8.sp, Mobile: 12.sp
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF383A41),
                            ),
                          ),
                          SizedBox(height: 8.h),

                          // Tab Bar - UI-matching design
                          Container(
                            // container height controls overall pill height visually
                            height: isTablet ? 28.h : 34.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                              boxShadow: [
                                // subtle shadow like the design
                                BoxShadow(
                                  color: const Color(
                                    0xFF000000,
                                  ).withOpacity(0.12),
                                  blurRadius: 32,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TabBar(
                              controller: _tabController,
                              overlayColor: MaterialStateProperty.all(
                                Colors.transparent,
                              ),
                              dividerColor: Colors.transparent,
                              indicator: BoxDecoration(
                                color: const Color(0xFF75985E),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              indicatorSize: TabBarIndicatorSize.tab,
                              indicatorPadding: EdgeInsets.symmetric(
                                vertical: 4.h,
                                horizontal: 4.w,
                              ),
                              labelPadding: EdgeInsets.symmetric(
                                horizontal: 18.w,
                              ),

                              // Label styles for selected / unselected
                              labelColor: Colors.white,
                              labelStyle: TextStyle(
                                // Tablet: 10.sp, Mobile: 9.sp
                                fontSize: isTablet ? 7.sp : 9.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              unselectedLabelColor: Colors.black,
                              unselectedLabelStyle: TextStyle(
                                // Tablet: 9.sp, Mobile: 9.sp
                                fontSize: isTablet ? 7.sp : 9.sp,
                                fontWeight: FontWeight.w500,
                              ),

                              // tabs
                              tabs: const [
                                Tab(text: "Employee Details"),
                                Tab(text: "Address"),
                                Tab(text: "Bank Details"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Tab content
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildEmployeeDetailsTab(),
                          _buildAddressTab(),
                          _buildBankDetailsTab(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
