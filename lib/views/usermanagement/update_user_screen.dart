import 'dart:io';

import 'package:camera/camera.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/usermanagement/user_management.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/utils/constant.dart';
import '../../models/organization/getall_organizations_model.dart';
import '../../models/user/getalluser_model.dart';
import '../../models/user/updateuser_model.dart';
import '../../providers/branch/getall_branch_provider.dart';
import '../../providers/organization/getall_organization_provider.dart';
import '../../providers/user/updateuser_provider.dart';
import '../../providers/user_type/getall_usertypes_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';

class UpdateUserScreen extends StatefulWidget {
  final UserModel user;

  const UpdateUserScreen({super.key, required this.user});

  @override
  State<UpdateUserScreen> createState() => _UpdateUserScreenState();
}

class _UpdateUserScreenState extends State<UpdateUserScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  late TextEditingController _phoneController;

  String? _selectedRole;
  String? _selectedBranch;
  int? _selectedRoleId;
  int? _selectedBranchId;

  // Organization state
  List<OrganizationModel> _organizations = [];
  OrganizationModel? _selectedOrganization;
  bool _isLoadingOrgs = false;

  // Image
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  // toggles for showing dropdown fields (same UX as Create)
  bool _assignRoleField = false;
  bool _branchField = false;
  // for status toggle
  late bool _isActive;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing user values
    _isActive = widget.user.status;
    _usernameController = TextEditingController(
      text: widget.user.userName ?? '',
    );
    _emailController = TextEditingController(text: widget.user.mail ?? '');
    _phoneController = TextEditingController(
      text: widget.user.phone?.toString() ?? '',
    );
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    // FIX: Use roleId from API response instead of userTypeId
    _selectedRoleId = widget.user.roleId; // This comes from API as 'roleId'
    _selectedRole = widget.user.role; // Set initial role name

    _selectedBranchId = widget.user.mappedBranches.isNotEmpty
        ? widget.user.mappedBranches.first.branchId
        : null;
    _selectedBranch = widget.user.mappedBranches.isNotEmpty
        ? widget.user.mappedBranches.first.branchName
        : null;

    // Fetch user types and map to correct role
    Provider.of<GetAllUserTypesProvider>(
      context,
      listen: false,
    ).fetchAllUserTypes().then((_) {
      final utProvider = Provider.of<GetAllUserTypesProvider>(
        context,
        listen: false,
      );
      if (mounted && _selectedRoleId != null) {
        try {
          // Try to find matching user type by roleId
          final matched = utProvider.userTypes.firstWhere(
            (u) => u.userTypeId == _selectedRoleId,
            orElse: () => utProvider.userTypes.firstWhere(
              (u) => u.role.toLowerCase() == widget.user.role.toLowerCase(),
              orElse: () => utProvider.userTypes.isNotEmpty
                  ? utProvider.userTypes.first
                  : throw StateError('No user types available'),
            ),
          );
          setState(() {
            _selectedRole = matched.role;
            _selectedRoleId = matched.userTypeId;
          });
        } catch (e) {
          print('Error mapping role: $e');
          // Fallback: use the role name from API
          if (mounted) {
            setState(() => _selectedRole = widget.user.role);
          }
        }
      } else if (mounted && _selectedRoleId == null) {
        // If roleId is null, try to find by role name
        try {
          final utProvider = Provider.of<GetAllUserTypesProvider>(
            context,
            listen: false,
          );
          final matched = utProvider.userTypes.firstWhere(
            (u) => u.role.toLowerCase() == widget.user.role.toLowerCase(),
            orElse: () => utProvider.userTypes.isNotEmpty
                ? utProvider.userTypes.first
                : throw StateError('No user types available'),
          );
          setState(() {
            _selectedRole = matched.role;
            _selectedRoleId = matched.userTypeId;
          });
        } catch (e) {
          print('Error finding role by name: $e');
        }
      }
    });

    // Fetch branches
    Provider.of<GetAllBranchProvider>(
      context,
      listen: false,
    ).fetchAllBranches().then((_) {
      final bProvider = Provider.of<GetAllBranchProvider>(
        context,
        listen: false,
      );
      if (mounted && _selectedBranchId != null) {
        try {
          final matched = bProvider.branches.firstWhere(
            (b) => b.branchId == _selectedBranchId,
          );
          setState(() => _selectedBranch = matched.branchName);
        } catch (e) {
          print('Error mapping branch: $e');
        }
      }
    });

    // Load organizations
    _loadOrganizations();
  }

  Future<void> _loadOrganizations() async {
    try {
      if (mounted) {
        setState(() => _isLoadingOrgs = true);
      }

      final orgProvider = Provider.of<GetAllOrganizationsProvider>(
        context,
        listen: false,
      );
      final success = await orgProvider.fetchAllOrganizations();

      if (mounted) {
        if (success && orgProvider.organizations.isNotEmpty) {
          setState(() {
            _organizations = orgProvider.organizations;
            // try to pick organization matching user.organizationId, fallback to first
            try {
              _selectedOrganization = _organizations.firstWhere(
                (o) => o.organizationId == widget.user.organizationId,
              );
            } catch (e) {
              _selectedOrganization = _organizations.first;
            }
          });
        } else {
          setState(() {
            _organizations = [];
            _selectedOrganization = null;
          });
        }
      }
    } catch (e) {
      print('Error loading organizations: $e');
      if (mounted) {
        setState(() {
          _organizations = [];
          _selectedOrganization = null;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingOrgs = false);
      }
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
                              // Update state with captured image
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

  void _onUpdate() async {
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

    if (_selectedOrganization == null) {
      ToastService.showError(context, "Please select an organization");

      return;
    }

    if (_selectedRoleId == null) {
      ToastService.showError(context, "Please select a role");

      return;
    }

    List<int> branchIds = [];
    if (_selectedBranchId != null) branchIds.add(_selectedBranchId!);

    final updatedUser = UpdateUserModel(
      userId: widget.user.userId,
      userTypeId: _selectedRoleId!,
      userName: _usernameController.text.trim(),
      phone: _phoneController.text.trim().isNotEmpty
          ? _phoneController.text.trim()
          : null,
      mail: _emailController.text.trim(),
      employeeId: widget.user.employeeId,
      organizationId: _selectedOrganization!.organizationId,
      branchIds: branchIds,
      status: _isActive,
    );

    final updateProvider = Provider.of<UpdateUserProvider>(
      context,
      listen: false,
    );

    // Call updateUser with the profile image file
    final success = await updateProvider.updateUser(
      widget.user.userId,
      updatedUser,
      profileImage: _profileImage, // Pass the selected image file
    );

    if (success) {
      ToastService.showSuccess(
        context,
        updateProvider.successMessage ?? "User updated successfully!",
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const UserManagementScreen()),
        (Route<dynamic> route) => route.isFirst,
      );
    } else {
      ToastService.showError(
        context,
        updateProvider.errorMessage ?? "Failed to update user",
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
            title: widget.user.userName,
            onBack: () => Navigator.of(context).maybePop(),
          ),

          bottomNavigationBar: Consumer<UpdateUserProvider>(
            builder: (context, provider, _) {
              return Padding(
                padding: EdgeInsets.all(16.w),
                child: SizedBox(
                  width: double.infinity,
                  height: isTablet ? 29.h : 35.h,
                  child: provider.isLoading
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
                          onPressed: _onUpdate,
                          child: Text(
                            "Update User",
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
          body: _buildForm(isTablet),
        );
      },
    );
  }

  Widget _buildForm(bool isTablet) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Update user details and roles",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 10.h),

              // -------- ACCESS SETTINGS --------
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
                            color: const Color(0x1A00737F).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: _isLoadingOrgs
                              ? Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    height: 29.h,
                                    width: 140.w,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                )
                              : _organizations.isEmpty
                              ? Text(
                                  "No orgs",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    color: Colors.grey[600],
                                  ),
                                )
                              : DropdownButtonHideUnderline(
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
                        final roles = userTypes.map((e) => e.role).toList();

                        return buildNewDropdown<String>(
                          label: "Assign Role",
                          hint: "Select Role",
                          value: _selectedRole,
                          items: roles,
                          isRequired: true,
                          getItemLabel: (s) => s,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedRole = val;
                                // Find the corresponding userTypeId
                                final selectedUserType = userTypes.firstWhere(
                                  (userType) => userType.role == val,
                                );
                                _selectedRoleId = selectedUserType.userTypeId;
                              });
                            }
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

                    // Branch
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
                                final selectedBranch = branches.firstWhere(
                                  (branch) => branch.branchName == val,
                                  orElse: () => branches.first,
                                );
                                _selectedBranchId = selectedBranch.branchId;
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
                  ],
                ),
              ),

              SizedBox(height: 12.h),

              // -------- USER DETAILS --------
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
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _showImagePickerSheet,
                          child: _profileImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.file(
                                    _profileImage!,
                                    width: 64.r,
                                    height: 64.r,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : (widget.user.image != null &&
                                        widget.user.image!.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          8.0,
                                        ),
                                        child: Image.network(
                                          '${BaseUrl.imageUrl}${widget.user.image}',
                                          width: 64.r,
                                          height: 64.r,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Image.asset(
                                                  'assets/images/profile_imgg.png',
                                                  height: isTablet
                                                      ? 36.h
                                                      : 60.h,
                                                  width: isTablet ? 36.w : 60.w,
                                                );
                                              },
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return Container(
                                              width: 64.r,
                                              height: 64.r,
                                              decoration: BoxDecoration(
                                                color: Colors.grey[200],
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                              ),
                                              child: Center(
                                                child: SizedBox(
                                                  width: 20.w,
                                                  height: 20.h,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    value:
                                                        loadingProgress
                                                                .expectedTotalBytes !=
                                                            null
                                                        ? loadingProgress
                                                                  .cumulativeBytesLoaded /
                                                              loadingProgress
                                                                  .expectedTotalBytes!
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      )
                                    : Image.asset(
                                        'assets/images/profile_imgg.png',
                                        height: isTablet ? 36.h : 60.h,
                                        width: isTablet ? 36.w : 60.w,
                                      )),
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
                                  borderRadius: BorderRadius.circular(5.r),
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

                    // Username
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
                    _buildStatusToggleRow(),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusToggleRow() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          'assets/images/status.png',
          width: isTablet ? 15.w : 22.w,
          height: isTablet ? 15.h : 22.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Switch(
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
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
          ),
        ),
      ],
    );
  }
}
