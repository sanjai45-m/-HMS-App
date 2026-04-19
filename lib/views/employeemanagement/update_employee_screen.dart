// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:collection/collection.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:provider/provider.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../payroll/employee/create_employee_model.dart';
// import '../../providers/city/getall_cities_provider.dart';
// import '../../providers/country/getall_country_provider.dart';
// import '../../providers/department/getall_departments_Provider.dart';
// import '../../providers/employee/create_employee_provider.dart';
// import '../../providers/employeetype/getall_employeetype_provider.dart';
// import '../../providers/organization/getall_organization_provider.dart';
// import '../../providers/state/getall_state_provider.dart';
// import '../../widgets/new_label_fields.dart';
//
// class UpdateEmployeeScreen extends StatefulWidget {
//   /// Existing employee model to prefill the form
//   final CreateEmployeeModel employee;
//   /// The employee id (if your API needs it separately)
//   final int employeeId;
//
//   const UpdateEmployeeScreen({
//     super.key,
//     required this.employee,
//     required this.employeeId,
//   });
//
//   @override
//   State<UpdateEmployeeScreen> createState() => _UpdateEmployeeScreenState();
// }
//
// class _UpdateEmployeeScreenState extends State<UpdateEmployeeScreen> {
//   final _formKey = GlobalKey<FormState>();
//
//   // Personal & Employment Controllers
//   final TextEditingController _fullNameController = TextEditingController();
//   final TextEditingController _mobileNumberController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _designationController = TextEditingController();
//
//   // Address Controllers
//   final TextEditingController _addressLine1Controller = TextEditingController();
//   final TextEditingController _addressLine2Controller = TextEditingController();
//
//   // Bank Details Controllers
//   final TextEditingController _accountHolderNameController = TextEditingController();
//   final TextEditingController _bankNameController = TextEditingController();
//   final TextEditingController _branchController = TextEditingController();
//   final TextEditingController _ifscCodeController = TextEditingController();
//   final TextEditingController _accountNumberController = TextEditingController();
//   final TextEditingController _upiIdController = TextEditingController();
//
//   // Dropdown selections (store displayed text like before)
//   String? _selectedGender;
//   String? _selectedBloodGroup;
//   String? _selectedEmployeeType;
//   String? _selectedDepartment;
//   String? _selectedCountry;
//   String? _selectedState;
//   String? _selectedCity;
//
//   // Image
//   File? _profileImage;
//   final ImagePicker _picker = ImagePicker();
//   String? _existingPhotoUrl; // if your model stores a remote URL, optionally
//
//   // Field visibility toggles
//   bool _genderField = false;
//   bool _bloodGroupField = false;
//   bool _employeeTypeField = false;
//   bool _departmentField = false;
//   bool _countryField = false;
//   bool _stateField = false;
//   bool _cityField = false;
//
//   final List<String> _genders = ['Male', 'Female', 'Other'];
//   final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
//
//   bool _validateRequiredDropdowns() {
//     if (_selectedEmployeeType == null || _selectedEmployeeType!.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select Employee Type")),
//       );
//       return false;
//     }
//     if (_designationController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Designation is required")),
//       );
//       return false;
//     }
//     if (_fullNameController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Full Name is required")),
//       );
//       return false;
//     }
//     if (_selectedGender == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select Gender")),
//       );
//       return false;
//     }
//     if (_mobileNumberController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Mobile Number is required")),
//       );
//       return false;
//     }
//     if (_selectedDepartment == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select Department")),
//       );
//       return false;
//     }
//     return true;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Start fetching reference lists (employee types, departments, countries, states, cities)
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<GetAllEmployeeTypeProvider>(context, listen: false).fetchAllEmployeeTypes();
//       Provider.of<GetAllDepartmentsProvider>(context, listen: false).fetchAllDepartments();
//       Provider.of<GetAllCountriesProvider>(context, listen: false).fetchAllCountries();
//       Provider.of<GetAllStatesProvider>(context, listen: false).fetchAllStates();
//       Provider.of<GetAllCitiesProvider>(context, listen: false).fetchAllCities();
//
//       _prefillBasicFields();
//       // Try to map IDs -> display names (best-effort). Providers might not be ready yet; these calls are safe because firstWhereOrNull will return null.
//       _mapIdsToNames();
//     });
//   }
//
//   void _prefillBasicFields() {
//     final emp = widget.employee;
//     // Build the full name back
//     final fullName = '${emp.firstName}${emp.lastName != null && emp.lastName!.isNotEmpty ? ' ${emp.lastName}' : ''}';
//     _fullNameController.text = fullName;
//     _mobileNumberController.text = emp.mobileNumber ?? '';
//     _emailController.text = emp.email ?? '';
//     _designationController.text = emp.designation ?? '';
//     _selectedGender = (emp.gender != null && emp.gender!.isNotEmpty) ? emp.gender : null;
//     _selectedBloodGroup = (emp.bloodGroup != null && emp.bloodGroup!.isNotEmpty) ? emp.bloodGroup : null;
//
//     // Addresses: if present, prefill first address fields
//     if (emp.addresses != null && emp.addresses!.isNotEmpty) {
//       final addr = emp.addresses!.first;
//       _addressLine1Controller.text = (addr['addressLine1'] ?? '') as String;
//       _addressLine2Controller.text = (addr['addressLine2'] ?? '') as String;
//       // Keep country/state/city IDs to map to names later
//     }
//
//     // BankDetails
//     if (emp.bankDetails != null && emp.bankDetails!.isNotEmpty) {
//       final bank = emp.bankDetails!.first;
//       _accountHolderNameController.text = (bank['accountHolderName'] ?? '') as String;
//       _bankNameController.text = (bank['bankName'] ?? '') as String;
//       _branchController.text = (bank['branch'] ?? '') as String;
//       _ifscCodeController.text = (bank['ifscCode'] ?? '') as String;
//       _accountNumberController.text = (bank['accountNumber'] ?? '') as String;
//       _upiIdController.text = (bank['upiId'] ?? '') as String;
//     }
//
//     // Photo handling:
//     // If your model contains a remote photo URL field (not File), store it to show preview.
//     // I'm assuming `photo` in CreateEmployeeModel might be a File or null; if it's a URL string adapt accordingly.
//     if (emp.photo is File) {
//       _profileImage = emp.photo as File?;
//     } else {
//       // If your model exposes photoUrl as String you can set _existingPhotoUrl
//       // _existingPhotoUrl = emp.photoUrl;
//       _profileImage = null;
//     }
//   }
//
//   void _mapIdsToNames() {
//     final emp = widget.employee;
//
//     // Employee Type
//     final employeeTypeProvider = Provider.of<GetAllEmployeeTypeProvider>(context, listen: false);
//     final departmentsProvider = Provider.of<GetAllDepartmentsProvider>(context, listen: false);
//     final countriesProvider = Provider.of<GetAllCountriesProvider>(context, listen: false);
//     final statesProvider = Provider.of<GetAllStatesProvider>(context, listen: false);
//     final citiesProvider = Provider.of<GetAllCitiesProvider>(context, listen: false);
//
//     // If your model has numeric ids, try mapping them to displayed names (best effort)
//     if (emp.employeeTypeId != null && emp.employeeTypeId != 0) {
//       final et = employeeTypeProvider.employeeTypes.firstWhereOrNull((e) => e.employeeTypeId == emp.employeeTypeId);
//       if (et != null) _selectedEmployeeType = et.employeeType;
//     }
//
//     if (emp.departmentId != null && emp.departmentId != 0) {
//       final dp = departmentsProvider.departments.firstWhereOrNull((d) => d.departmentId == emp.departmentId);
//       if (dp != null) _selectedDepartment = dp.department;
//     }
//
//     // Addresses - map country/state/city ids to names if available
//     if (emp.addresses != null && emp.addresses!.isNotEmpty) {
//       final addr = emp.addresses!.first;
//       final countryId = addr['countryId'] as int?;
//       final stateId = addr['stateId'] as int?;
//       final cityId = addr['cityId'] as int?;
//
//       if (countryId != null && countryId != 0) {
//         final c = countriesProvider.countries.firstWhereOrNull((c) => c.countryId == countryId);
//         if (c != null) _selectedCountry = c.countryName;
//       }
//       if (stateId != null && stateId != 0) {
//         final s = statesProvider.states.firstWhereOrNull((s) => s.stateId == stateId);
//         if (s != null) _selectedState = s.stateName;
//       }
//       if (cityId != null && cityId != 0) {
//         final ci = citiesProvider.cities.firstWhereOrNull((c) => c.cityId == cityId);
//         if (ci != null) _selectedCity = ci.cityName;
//       }
//     }
//
//     // force rebuild to show mapped names
//     setState(() {});
//   }
//
//   Future<void> _pickImage(ImageSource source) async {
//     final picked = await _picker.pickImage(source: source, imageQuality: 70);
//     if (picked != null) {
//       setState(() {
//         _profileImage = File(picked.path);
//         _existingPhotoUrl = null; // user replaced existing url
//       });
//     }
//     Navigator.of(context).pop();
//   }
//
//   void _showImagePickerSheet() {
//     showModalBottomSheet(
//       context: context,
//       builder: (_) {
//         return SafeArea(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               ListTile(
//                 leading: const Icon(Icons.camera_alt),
//                 title: const Text("Take Photo"),
//                 onTap: () => _pickImage(ImageSource.camera),
//               ),
//               ListTile(
//                 leading: const Icon(Icons.photo_library),
//                 title: const Text("Choose from Gallery"),
//                 onTap: () => _pickImage(ImageSource.gallery),
//               ),
//               if (_profileImage != null || _existingPhotoUrl != null)
//                 ListTile(
//                   leading: const Icon(Icons.delete),
//                   title: const Text("Remove Photo"),
//                   onTap: () {
//                     setState(() {
//                       _profileImage = null;
//                       _existingPhotoUrl = null;
//                     });
//                     Navigator.of(context).pop();
//                   },
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   void _onUpdate() async {
//     if (!_formKey.currentState!.validate()) return;
//     if (!_validateRequiredDropdowns()) return;
//
//     // Split full name into first/last (same heuristic as create)
//     final fullName = _fullNameController.text.trim();
//     final nameParts = fullName.split(' ');
//     final firstName = nameParts.isNotEmpty ? nameParts.first : '';
//     final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;
//
//     // Providers for mapping displayed names back to ids
//     final employeeTypeProvider = Provider.of<GetAllEmployeeTypeProvider>(context, listen: false);
//     final departmentsProvider = Provider.of<GetAllDepartmentsProvider>(context, listen: false);
//     final countriesProvider = Provider.of<GetAllCountriesProvider>(context, listen: false);
//     final statesProvider = Provider.of<GetAllStatesProvider>(context, listen: false);
//     final citiesProvider = Provider.of<GetAllCitiesProvider>(context, listen: false);
//
//     final employeeTypeObj = employeeTypeProvider.employeeTypes.firstWhereOrNull(
//           (e) => e.employeeType == _selectedEmployeeType,
//     );
//     final departmentObj = departmentsProvider.departments.firstWhereOrNull(
//           (d) => d.department == _selectedDepartment,
//     );
//     final countryObj = countriesProvider.countries.firstWhereOrNull(
//           (c) => c.countryName == _selectedCountry,
//     );
//     final stateObj = statesProvider.states.firstWhereOrNull(
//           (s) => s.stateName == _selectedState,
//     );
//     final cityObj = citiesProvider.cities.firstWhereOrNull(
//           (c) => c.cityName == _selectedCity,
//     );
//
//     final organizationId = Provider.of<GetAllOrganizationsProvider>(context, listen: false)
//         .organizations
//         ?.first
//         .organizationId ??
//         0;
//
//     final int branchId = departmentObj?.branchId ??
//         departmentsProvider.departments.firstWhereOrNull((d) => d.branchId != null)?.branchId ??
//         0;
//
//     final List<Map<String, dynamic>> addresses = [
//       {
//         "addressLine1": _addressLine1Controller.text.trim().isNotEmpty ? _addressLine1Controller.text.trim() : null,
//         "addressLine2": _addressLine2Controller.text.trim().isNotEmpty ? _addressLine2Controller.text.trim() : null,
//         "countryId": countryObj != null ? countryObj.countryId : null,
//         "stateId": stateObj != null ? stateObj.stateId : null,
//         "cityId": cityObj != null ? cityObj.cityId : null,
//       }
//     ];
//
//     final List<Map<String, dynamic>> bankDetails = [
//       {
//         "accountHolderName": _accountHolderNameController.text.trim().isNotEmpty ? _accountHolderNameController.text.trim() : null,
//         "bankName": _bankNameController.text.trim().isNotEmpty ? _bankNameController.text.trim() : null,
//         "branch": _branchController.text.trim().isNotEmpty ? _branchController.text.trim() : null,
//         "ifscCode": _ifscCodeController.text.trim().isNotEmpty ? _ifscCodeController.text.trim() : null,
//         "accountNumber": _accountNumberController.text.trim().isNotEmpty ? _accountNumberController.text.trim() : null,
//         "upiId": _upiIdController.text.trim().isNotEmpty ? _upiIdController.text.trim() : null,
//       }
//     ];
//
//     final List<String> documents = <String>[];
//
//     final int employeeTypeId = employeeTypeObj != null ? employeeTypeObj.employeeTypeId : 0;
//     final int departmentId = departmentObj != null ? departmentObj.departmentId : 0;
//
//     // Build updated model (you can include fields that your API expects)
//     final updatedModel = CreateEmployeeModel(
//       branchId: branchId,
//       departmentId: departmentId,
//       designation: _designationController.text.trim(),
//       employeeTypeId: employeeTypeId,
//       firstName: firstName,
//       lastName: lastName,
//       gender: _selectedGender ?? '',
//       mobileNumber: _mobileNumberController.text.trim(),
//       organizationId: organizationId,
//       email: _emailController.text.trim(),
//       photo: _profileImage,
//       bloodGroup: _selectedBloodGroup ?? '',
//       addresses: addresses,
//       bankDetails: bankDetails,
//       documents: documents,
//     );
//
//     final createProvider = Provider.of<CreateEmployeeProvider>(context, listen: false);
//     final success = await createProvider.updateEmployee(
//       widget.employeeId,
//       updatedModel,
//       photo: _profileImage,
//       documentFiles: null,
//     );
//
//     if (success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(createProvider.successMessage ?? 'Employee updated successfully')),
//       );
//       Navigator.of(context).pop(); // close update screen
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(createProvider.errorMessage ?? 'Failed to update employee')),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizingInfo) {
//         final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//
//         return Scaffold(
//           appBar: AppBar(
//             centerTitle: true,
//             title: Text(
//               "Update Employee",
//               style: TextStyle(
//                 fontSize: isTablet ? 10.sp : 16.sp,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             leading: IconButton(
//               icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: isTablet ? 8.sp : 15.sp),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//             backgroundColor: Colors.white,
//             elevation: 0,
//           ),
//           bottomNavigationBar: Padding(
//             padding: EdgeInsets.all(16.w),
//             child: SizedBox(
//               width: double.infinity,
//               height: 32.h,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF75985E),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(isTablet ? 5.r : 10.r),
//                   ),
//                 ),
//                 onPressed: _onUpdate,
//                 child: Text(
//                   "Update Employee",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w600,
//                     fontSize: isTablet ? 8.sp : 14.sp,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           backgroundColor: Colors.white,
//           body: GestureDetector(
//             onTap: () => FocusScope.of(context).unfocus(),
//             child: Form(
//               key: _formKey,
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildSectionHeader("PERSONAL & EMPLOYMENT"),
//                     SizedBox(height: 2.h),
//                     Padding(
//                       padding: EdgeInsets.all(16.w),
//                       child: Container(
//                         padding: EdgeInsets.all(12.w),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(8.r),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black12,
//                               blurRadius: 4,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           children: [
//                             // Profile Upload
//                             Row(
//                               children: [
//                                 GestureDetector(
//                                   onTap: _showImagePickerSheet,
//                                   child: CircleAvatar(
//                                     radius: isTablet ? 22.r : 32.r,
//                                     backgroundImage: _profileImage != null
//                                         ? FileImage(_profileImage!)
//                                         : (_existingPhotoUrl != null ? NetworkImage(_existingPhotoUrl!) as ImageProvider : null),
//                                     child: (_profileImage == null && _existingPhotoUrl == null)
//                                         ? Icon(Icons.person, size: isTablet ? 25 : 32)
//                                         : null,
//                                   ),
//                                 ),
//                                 SizedBox(width: 12.w),
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     OutlinedButton(
//                                       onPressed: _showImagePickerSheet,
//                                       style: OutlinedButton.styleFrom(
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(5.r),
//                                         ),
//                                         side: const BorderSide(color: Color(0xFFDFDFDF)),
//                                       ),
//                                       child: const Text("Upload Profile"),
//                                     ),
//                                     SizedBox(height: 4.h),
//                                     Text(
//                                       "PNG/JPEG (Max 5mb)",
//                                       style: TextStyle(
//                                         fontSize: isTablet ? 8.sp : 11.sp,
//                                         color: Colors.grey[600],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 16.h),
//
//                             // Full Name
//                             buildNewLabelField(
//                               label: "Full Name",
//                               hint: "e.g.Hari",
//                               controller: _fullNameController,
//                               keyboardType: TextInputType.text,
//                               isRequired: true,
//                               validator: (val) {
//                                 if (val == null || val.trim().isEmpty) {
//                                   return "Full name is required";
//                                 }
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Gender
//                             buildNewDropdown<String>(
//                               label: "Gender",
//                               hint: "Select Gender",
//                               value: _selectedGender,
//                               items: _genders,
//                               isRequired: true,
//                               getItemLabel: (s) => s,
//                               onChanged: (val) {
//                                 setState(() {
//                                   _selectedGender = val;
//                                 });
//                               },
//                               validator: (val) => val == null ? "Please select gender" : null,
//                               showField: _genderField,
//                               onTapToggle: () {
//                                 setState(() {
//                                   _genderField = !_genderField;
//                                 });
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Blood Group
//                             buildNewDropdown<String>(
//                               label: "Blood Group",
//                               hint: "Select Blood Group",
//                               value: _selectedBloodGroup,
//                               items: _bloodGroups,
//                               isRequired: false,
//                               getItemLabel: (s) => s,
//                               onChanged: (val) {
//                                 setState(() {
//                                   _selectedBloodGroup = val;
//                                 });
//                               },
//                               showField: _bloodGroupField,
//                               onTapToggle: () {
//                                 setState(() {
//                                   _bloodGroupField = !_bloodGroupField;
//                                 });
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Mobile Number
//                             buildNewLabelField(
//                               label: "Mobile Number",
//                               hint: "Enter Phone",
//                               controller: _mobileNumberController,
//                               keyboardType: TextInputType.phone,
//                               inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
//                               isRequired: true,
//                               validator: (val) {
//                                 if (val == null || val.trim().isEmpty) {
//                                   return "Mobile number is required";
//                                 }
//                                 final phoneRegex = RegExp(r'^\d{10}$');
//                                 if (!phoneRegex.hasMatch(val)) {
//                                   return "Enter 10-digit mobile number";
//                                 }
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Email
//                             buildNewLabelField(
//                               label: "Email",
//                               hint: "Enter Email",
//                               controller: _emailController,
//                               keyboardType: TextInputType.emailAddress,
//                               isRequired: true,
//                               validator: (val) {
//                                 if (val == null || val.trim().isEmpty) {
//                                   return "Email is required";
//                                 }
//                                 if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$").hasMatch(val)) {
//                                   return "Enter a valid email";
//                                 }
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Employee Type
//                             Consumer<GetAllEmployeeTypeProvider>(
//                               builder: (context, provider, _) {
//                                 final employeeType = provider.employeeTypes;
//                                 final typeNames = employeeType.map((e) => e.employeeType).toList();
//
//                                 return buildNewDropdown<String>(
//                                   label: "Employee Type",
//                                   hint: "Select",
//                                   value: _selectedEmployeeType,
//                                   items: typeNames,
//                                   isRequired: false,
//                                   getItemLabel: (s) => s,
//                                   onChanged: (val) {
//                                     setState(() {
//                                       _selectedEmployeeType = val;
//                                     });
//                                   },
//                                   showField: _employeeTypeField,
//                                   onTapToggle: () {
//                                     setState(() {
//                                       _employeeTypeField = !_employeeTypeField;
//                                     });
//                                   },
//                                 );
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Department
//                             Consumer<GetAllDepartmentsProvider>(
//                               builder: (context, provider, _) {
//                                 final departments = provider.departments;
//                                 final departmentsNames = departments.map((e) => e.department).toList();
//
//                                 return buildNewDropdown<String>(
//                                   label: "Department",
//                                   hint: "Select",
//                                   value: _selectedDepartment,
//                                   items: departmentsNames,
//                                   isRequired: false,
//                                   getItemLabel: (s) => s,
//                                   onChanged: (val) {
//                                     setState(() {
//                                       _selectedDepartment = val;
//                                     });
//                                   },
//                                   showField: _departmentField,
//                                   onTapToggle: () {
//                                     setState(() {
//                                       _departmentField = !_departmentField;
//                                     });
//                                   },
//                                 );
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Designation
//                             buildNewLabelField(
//                               label: "Designation",
//                               hint: "eg: Manager",
//                               controller: _designationController,
//                               keyboardType: TextInputType.text,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//
//                     SizedBox(height: 8.h),
//
//                     // -------- ADDRESS DETAILS --------
//                     _buildSectionHeader("ADDRESS DETAILS"),
//                     SizedBox(height: 2.h),
//
//                     Padding(
//                       padding: EdgeInsets.all(16.w),
//                       child: Container(
//                         padding: EdgeInsets.all(12.w),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(8.r),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black12,
//                               blurRadius: 4,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           children: [
//                             // Address Line 1
//                             buildNewLabelField(
//                               label: "Address Line 1",
//                               hint: "e.g. 123 Main Street",
//                               controller: _addressLine1Controller,
//                               keyboardType: TextInputType.streetAddress,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Address Line 2
//                             buildNewLabelField(
//                               label: "Address Line 2",
//                               hint: "e.g. Apartment, Suite",
//                               controller: _addressLine2Controller,
//                               keyboardType: TextInputType.streetAddress,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Country
//                             Consumer<GetAllCountriesProvider>(
//                               builder: (context, provider, _) {
//                                 final countries = provider.countries;
//                                 final countryNames = countries.map((e) => e.countryName).toList();
//                                 return buildNewDropdown<String>(
//                                   label: "Country",
//                                   hint: "Select",
//                                   value: _selectedCountry,
//                                   items: countryNames,
//                                   isRequired: false,
//                                   getItemLabel: (s) => s,
//                                   onChanged: (val) {
//                                     setState(() {
//                                       _selectedCountry = val;
//                                     });
//                                   },
//                                   showField: _countryField,
//                                   onTapToggle: () {
//                                     setState(() {
//                                       _countryField = !_countryField;
//                                     });
//                                   },
//                                 );
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // State
//                             Consumer<GetAllStatesProvider>(
//                               builder: (context, provider, _) {
//                                 final states = provider.states;
//                                 final statesNames = states.map((e) => e.stateName).toList();
//                                 return buildNewDropdown<String>(
//                                   label: "State",
//                                   hint: "Select",
//                                   value: _selectedState,
//                                   items: statesNames,
//                                   isRequired: false,
//                                   getItemLabel: (s) => s,
//                                   onChanged: (val) {
//                                     setState(() {
//                                       _selectedState = val;
//                                     });
//                                   },
//                                   showField: _stateField,
//                                   onTapToggle: () {
//                                     setState(() {
//                                       _stateField = !_stateField;
//                                     });
//                                   },
//                                 );
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // City
//                             Consumer<GetAllCitiesProvider>(
//                               builder: (context, provider, _) {
//                                 final cities = provider.cities;
//                                 final citiesNames = cities.map((e) => e.cityName).toList();
//                                 return buildNewDropdown<String>(
//                                   label: "City",
//                                   hint: "Select",
//                                   value: _selectedCity,
//                                   items: citiesNames,
//                                   isRequired: false,
//                                   getItemLabel: (s) => s,
//                                   onChanged: (val) {
//                                     setState(() {
//                                       _selectedCity = val;
//                                     });
//                                   },
//                                   showField: _cityField,
//                                   onTapToggle: () {
//                                     setState(() {
//                                       _cityField = !_cityField;
//                                     });
//                                   },
//                                 );
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//
//                     SizedBox(height: 8.h),
//
//                     // -------- BANK DETAILS --------
//                     _buildSectionHeader("BANK DETAILS"),
//                     SizedBox(height: 2.h),
//
//                     Padding(
//                       padding: EdgeInsets.all(16.w),
//                       child: Container(
//                         padding: EdgeInsets.all(12.w),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(8.r),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black12,
//                               blurRadius: 4,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           children: [
//                             // Account Holder Name
//                             buildNewLabelField(
//                               label: "Account Holder Name",
//                               hint: "e.g. John Doe",
//                               controller: _accountHolderNameController,
//                               keyboardType: TextInputType.text,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Bank Name
//                             buildNewLabelField(
//                               label: "Bank Name",
//                               hint: "Enter Bank Name",
//                               controller: _bankNameController,
//                               keyboardType: TextInputType.text,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Branch
//                             buildNewLabelField(
//                               label: "Branch",
//                               hint: "Enter Branch Name",
//                               controller: _branchController,
//                               keyboardType: TextInputType.text,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // IFSC Code
//                             buildNewLabelField(
//                               label: "IFSC Code",
//                               hint: "Enter IFSC Code",
//                               controller: _ifscCodeController,
//                               keyboardType: TextInputType.text,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // Account Number
//                             buildNewLabelField(
//                               label: "Account Number",
//                               hint: "Enter Account Number",
//                               controller: _accountNumberController,
//                               keyboardType: TextInputType.number,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                             SizedBox(height: 12.h),
//
//                             // UPI ID (Optional)
//                             buildNewLabelField(
//                               label: "UPI ID (Optional)",
//                               hint: "Enter UPI ID",
//                               controller: _upiIdController,
//                               keyboardType: TextInputType.text,
//                               isRequired: false,
//                               validator: (val) {
//                                 return null;
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 8.h),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildSectionHeader(String title) {
//     final isTablet = ScreenUtil().screenWidth > 600;
//     String iconPath;
//     if (title == "PERSONAL & EMPLOYMENT") {
//       iconPath = "assets/images/person.png";
//     } else if (title == "ADDRESS DETAILS") {
//       iconPath = "assets/images/address.png";
//     } else if (title == "BANK DETAILS") {
//       iconPath = "assets/images/bank.png";
//     } else {
//       iconPath = "assets/images/person.png";
//     }
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(vertical: 25.h, horizontal: 12.w),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [
//             Color(0xFFF1FDE8),
//             Color(0xFFFFFFFF),
//           ],
//         ),
//       ),
//       child: Row(
//         children: [
//           Image.asset(iconPath, width: isTablet ? 10.w : 20.w, height: isTablet ? 10.h : 20.h),
//           SizedBox(width: 8.w),
//           Text(
//             title,
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: isTablet ? 8.sp : 14.sp,
//               color: Colors.black87,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
