import 'dart:io';

import 'package:camera/camera.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/employee/getall_employee_details_model.dart';
import '../../models/organization/getall_organizations_model.dart';
import '../../models/user/createuser_model.dart';
import '../../providers/branch/getall_branch_provider.dart';
import '../../providers/employee/getall_employees_provider.dart';
import '../../providers/organization/getall_organization_provider.dart';
import '../../providers/user/createuser_provider.dart';
import '../../providers/user_type/getall_usertypes_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _selectedRole;
  String? _selectedEmployee;
  String? _selectedBranch;
  int? _selectedRoleId;
  int? _selectedEmployeeId;
  int? _selectedBranchId;

  List<OrganizationModel> _organizations = [];
  OrganizationModel? _selectedOrganization;
  bool _isLoadingOrgs = false;

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  bool _assignRoleField = false;
  bool _branchField = false;
  bool _empField = false;

  @override
  void initState() {
    super.initState();
    Provider.of<GetAllUserTypesProvider>(
      context,
      listen: false,
    ).fetchAllUserTypes();
    Provider.of<GetAllBranchProvider>(
      context,
      listen: false,
    ).fetchAllBranches();
    _loadOrganizations();
    final provider = Provider.of<GetAllEmployeesProvider>(
      context,
      listen: false,
    );
    provider.fetchAllEmployees(
      filter: EmployeeFilter(getAll: true),
      context: context,
    );
  }

  Future<void> _loadOrganizations() async {
    try {
      setState(() => _isLoadingOrgs = true);
      final orgProvider = Provider.of<GetAllOrganizationsProvider>(
        context,
        listen: false,
      );
      final success = await orgProvider.fetchAllOrganizations();
      if (success && orgProvider.organizations.isNotEmpty) {
        setState(() {
          _organizations = orgProvider.organizations;
          _selectedOrganization = _organizations.first;
        });
      } else {
        setState(() {
          _organizations = [];
          _selectedOrganization = null;
        });
      }
    } catch (_) {
      setState(() {
        _organizations = [];
        _selectedOrganization = null;
      });
    } finally {
      setState(() => _isLoadingOrgs = false);
    }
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

  void _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_usernameController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter username");
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ToastService.showError(context, "Please enter email");

      return;
    }
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$");
    if (!emailRegex.hasMatch(email)) {
      ToastService.showError(context, "Please enter a valid email");

      return;
    }

    if (_passwordController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter password");

      return;
    }
    if (_passwordController.text.trim().length < 4) {
      ToastService.showError(context, "Password must be at least 4 characters");
      return;
    }

    if (_confirmPasswordController.text.trim().isEmpty) {
      ToastService.showError(context, "Please confirm password");
      return;
    }

    if (_passwordController.text.trim() !=
        _confirmPasswordController.text.trim()) {
      ToastService.showError(context, "Passwords do not match");
      return;
    }

    if (_selectedRoleId == null) {
      ToastService.showError(context, "Please select a role");
      return;
    }

    if (_selectedOrganization == null) {
      ToastService.showError(context, "Please select an organization");
      return;
    }

    List<int> branchIds = [];
    if (_selectedBranchId != null) branchIds.add(_selectedBranchId!);

    final newUser = CreateUserModel(
      userTypeId: _selectedRoleId!,
      userName: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
      phone: _phoneController.text.trim().isNotEmpty
          ? _phoneController.text.trim()
          : null,
      mail: _emailController.text.trim(),
      organizationId: _selectedOrganization!.organizationId,
      employeeId: _selectedEmployeeId,
      branchIds: branchIds,
    );

    final createUserProvider = Provider.of<CreateUserProvider>(
      context,
      listen: false,
    );
    final success = await createUserProvider.createUser(
      newUser,
      profileImage: _profileImage,
    );

    if (success) {
      final createdUserMap = {
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': _selectedRole ?? '',
        'image': _profileImage?.path,
        'organizationId': _selectedOrganization!.organizationId,
        'organizationName': _selectedOrganization!.organizationName,
      };

      ToastService.showSuccess(
        context,
        createUserProvider.successMessage ?? "User created successfully!",
      );

      Navigator.pop(context, createdUserMap);
    } else {
      ToastService.showError(
        context,
        createUserProvider.errorMessage ?? "Failed to create user",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          appBar: GradientAppBar(
            title: "Create User",
            onBack: () => Navigator.of(context).maybePop(),
          ),
          bottomNavigationBar: Consumer<CreateUserProvider>(
            builder: (context, createUserProvider, _) {
              return Padding(
                padding: EdgeInsets.all(16.w),
                child: SizedBox(
                  width: double.infinity,
                  height: isTablet ? 29.h : 35.h,
                  child: createUserProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF75985E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                isTablet ? 5.r : 10.r,
                              ),
                            ),
                          ),
                          onPressed: _onSave,
                          child: Text(
                            "Save User",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 8.sp : 14.sp,
                            ),
                          ),
                        ),
                ),
              );
            },
          ),
          backgroundColor: Colors.white,
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Create and manage user roles with granular permissions",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      "ACCESS SETTINGS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isTablet ? 7.sp : 12.sp,
                      ),
                    ),
                    SizedBox(height: 10.h),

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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              buildRequiredlabel("Organization", true),
                              Container(
                                width: 140.w,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 1.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0x1A00737F,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButtonFormField2<String>(
                                    isExpanded: true,
                                    value:
                                        _selectedOrganization?.organizationName,
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      border: InputBorder.none,
                                    ),
                                    hint: Text(
                                      'Select',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    items: _organizations.map((o) {
                                      return DropdownMenuItem<String>(
                                        value: o.organizationName,
                                        child: Text(
                                          o.organizationName,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: const Color(0xff00737F),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      setState(() {
                                        _selectedOrganization = _organizations
                                            .firstWhere(
                                              (o) => o.organizationName == val,
                                            );
                                      });
                                    },
                                    dropdownStyleData: DropdownStyleData(
                                      maxHeight: 200.h,
                                      width: 150.w,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          4.r,
                                        ),
                                        color: Colors.white,
                                      ),
                                    ),
                                    menuItemStyleData: MenuItemStyleData(
                                      height: 31.h,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 7.w,
                                      ),
                                    ),
                                    buttonStyleData: ButtonStyleData(
                                      height: 29.h,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2.w,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Consumer<GetAllUserTypesProvider>(
                            builder: (context, provider, _) {
                              final userTypes = provider.userTypes;
                              final roles = userTypes
                                  .map((e) => e.role)
                                  .toList();

                              return buildNewDropdown<String>(
                                label: "Assign Role",
                                hint: "Select Role",
                                value: _selectedRole,
                                items: roles,
                                isRequired: true,
                                getItemLabel: (s) => s,
                                onChanged: (val) {
                                  setState(() {
                                    _selectedRole = val;
                                    final selectedUserType = userTypes
                                        .firstWhere(
                                          (userType) => userType.role == val,
                                          orElse: () => userTypes.isNotEmpty
                                              ? userTypes.first
                                              : throw StateError(
                                                  'No user types',
                                                ),
                                        );
                                    _selectedRoleId =
                                        selectedUserType.userTypeId;
                                  });
                                },
                                validator: (val) =>
                                    val == null ? "Please select role" : null,
                                showField: _assignRoleField,
                                onTapToggle: () {
                                  setState(() {
                                    _assignRoleField = !_assignRoleField;
                                  });
                                },
                              );
                            },
                          ),
                          SizedBox(height: 12.h),
                          Consumer<GetAllBranchProvider>(
                            builder: (context, provider, _) {
                              final branches = provider.branches;
                              final branchNames = branches
                                  .map((e) => e.branchName)
                                  .toList();
                              return buildNewDropdown<String>(
                                label: "Branch",
                                hint: "Select Branch",
                                value: _selectedBranch,
                                items: branchNames,
                                isRequired: false,
                                getItemLabel: (s) => s,
                                onChanged: (val) {
                                  setState(() {
                                    _selectedBranch = val;
                                    if (val != null) {
                                      final selectedBranch = branches
                                          .firstWhere(
                                            (branch) =>
                                                branch.branchName == val,
                                            orElse: () => branches.first,
                                          );
                                      _selectedBranchId =
                                          selectedBranch.branchId;
                                    } else {
                                      _selectedBranchId = null;
                                    }
                                  });
                                },
                                showField: _branchField,
                                onTapToggle: () {
                                  setState(() {
                                    _branchField = !_branchField;
                                  });
                                },
                              );
                            },
                          ),
                          SizedBox(height: 12.h),
                          Consumer<GetAllEmployeesProvider>(
                            builder: (context, provider, _) {
                              final employees = provider.employees;
                              final ids = employees
                                  .map((e) => e.employeeId)
                                  .toList();
                              return buildNewDropdown<int>(
                                label: "Employee",
                                hint: "Select Employee",
                                value: _selectedEmployeeId,
                                items: ids,
                                isRequired: false,
                                showField: _empField,
                                onTapToggle: () {
                                  setState(() {
                                    _empField = !_empField;
                                  });
                                },
                                getItemLabel: (id) {
                                  if (employees.isEmpty) return '';
                                  final emp = employees.firstWhere(
                                    (e) => e.employeeId == id,
                                    orElse: () => employees.first,
                                  );
                                  return '${emp.firstName ?? ''} ${emp.lastName ?? ''}'
                                      .trim();
                                },
                                onChanged: (val) {
                                  setState(() {
                                    _selectedEmployeeId = val;
                                    if (val != null) {
                                      final selected = employees.firstWhere(
                                        (e) => e.employeeId == val,
                                        orElse: () => employees.first,
                                      );
                                      _selectedEmployee =
                                          '${selected.firstName ?? ''} ${selected.lastName ?? ''}'
                                              .trim();
                                    } else {
                                      _selectedEmployee = null;
                                    }
                                  });
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 12.h),
                    Text(
                      "USER DETAILS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isTablet ? 7.sp : 12.sp,
                      ),
                    ),
                    SizedBox(height: 10.h),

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
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: _showImagePickerSheet,
                                child: CircleAvatar(
                                  radius: isTablet ? 18.r : 32.r,
                                  backgroundImage: _profileImage != null
                                      ? FileImage(_profileImage!)
                                      : const AssetImage(
                                              'assets/images/profile_imgg.png',
                                            )
                                            as ImageProvider,
                                  child: _profileImage == null
                                      ? null // No icon when no image is picked
                                      : null,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  OutlinedButton(
                                    onPressed: _showImagePickerSheet,
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: Size(
                                        isTablet ? 60.w : 100.w,
                                        isTablet ? 20.h : 28.h,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isTablet ? 6.w : 10.w,
                                        vertical: isTablet ? 3.h : 6.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          5.r,
                                        ),
                                      ),
                                      side: const BorderSide(
                                        color: Color(0xFFDFDFDF),
                                      ),
                                    ),
                                    child: Text(
                                      "Upload Profile",
                                      style: TextStyle(
                                        fontSize: isTablet ? 6.sp : 12.sp,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    "PNG/JPEG (Max 5MB)",
                                    style: TextStyle(
                                      fontSize: isTablet ? 6.sp : 11.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          buildLabelFieldWithIcon(
                            label: "Username",
                            hint: "e.g. Hari",
                            controller: _usernameController,
                            keyboardType: TextInputType.text,
                            isRequired: true,
                            iconPath: 'assets/images/first_name.png',
                          ),
                          SizedBox(height: 12.h),

                          // Email
                          buildLabelFieldWithIcon(
                            label: "Email",
                            hint: "Enter Email",
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            isRequired: true,
                            iconPath: 'assets/images/email_icons.png',
                          ),
                          SizedBox(height: 12.h),

                          // Phone (Optional)
                          buildLabelFieldWithIcon(
                            label: "Phone",
                            hint: "Enter Number",
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            isRequired: false,
                            iconPath: 'assets/images/mobile_icon.png',
                          ),
                          SizedBox(height: 12.h),

                          // Password
                          buildLabelFieldWithIcon(
                            label: "Password",
                            hint: "Enter Password",
                            controller: _passwordController,
                            isRequired: true,
                            keyboardType: TextInputType.number,
                            iconPath: 'assets/images/password.png',
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(4),
                            ],
                            onChanged: (val) {
                              if (val.length > 4) {
                                setState(() {
                                  ToastService.showError(
                                    context,
                                    "Password must be dont exceed 4 characters",
                                  );
                                });
                              }
                            },
                          ),
                          SizedBox(height: 12.h),

                          // Confirm Password
                          buildLabelFieldWithIcon(
                            label: "Confirm Password",
                            hint: "Enter Confirm Password",
                            controller: _confirmPasswordController,
                            keyboardType: TextInputType.number,
                            isRequired: true,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(4),
                            ],
                            iconPath: 'assets/images/password.png',
                            onChanged: (val) {
                              if (val.length > 4) {
                                setState(() {
                                  ToastService.showError(
                                    context,
                                    "Confirm Password must be dont exceed 4 characters",
                                  );
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
