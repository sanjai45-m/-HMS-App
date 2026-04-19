import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/providers/tax/tax_provider_with_pagination.dart';
import 'package:hms_backoffice/views/taxes/percentage_input_formatter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../models/account/create_account_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/account/create_account_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../../providers/tax/create_tax_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class NewAccountScreen extends StatefulWidget {
  const NewAccountScreen({super.key});

  @override
  State<NewAccountScreen> createState() => _NewAccountScreenState();
}

class _NewAccountScreenState extends State<NewAccountScreen> {
  final _bankNameController = TextEditingController();
  final _bankAccountNoController = TextEditingController();
  final _bankNickNameController = TextEditingController();
  final _openingbalanceController = TextEditingController();
  final _closingbalanceController = TextEditingController();


  bool get isTablet => ScreenUtil().screenWidth > 600;

  @override
  void dispose() {
    _bankNameController.dispose();
    _bankAccountNoController.dispose();
    _bankNickNameController.dispose();
    super.dispose();
  }

  Future<void> _saveBankAccount() async {
    if (_bankNameController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter Bank name");

      return;
    }


    final accountNo = _bankAccountNoController.text.trim();

    if (accountNo.isEmpty) {
      ToastService.showError(context, "Please enter Bank Account No");
      return;
    }

    if (accountNo.length < 5 || accountNo.length > 32) {
      ToastService.showError(
        context,
        "Bank Account No must be between 5 and 32 digits",
      );
      return;
    }

    // if (_openingbalanceController.text.trim().isEmpty) {
    //   ToastService.showError(context, "Please enter Opening Balance");
    //
    //   return;
    // }
    // if (_closingbalanceController.text.trim().isEmpty) {
    //   ToastService.showError(context, "Please enter Closing Balance");
    //
    //   return;
    // }

    FocusScope.of(context).unfocus();

    final branchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    final provider = Provider.of<CreateAccountProvider>(context, listen: false);

    try {
      String base64Image = '';
      if (_pickedImage != null) {
        final bytes = await _pickedImage!.readAsBytes();
        base64Image = base64Encode(bytes);
      }
      final success = await provider.createAccount(
        CreateAccountModel(
          bankName: _bankNameController.text.trim(),
          bankAccountNo: _bankAccountNoController.text.trim(),
          bankNickName: _bankNickNameController.text.trim(),
          bankImage: base64Image,
        ),
      );


      if (mounted) {
        if (success) {
          ToastService.showSuccess(context, provider.successMessage ?? 'Bank Account created successfully');

          final bankProvider = Provider.of<AccountsListProvider>(context, listen: false);
          bankProvider.fetchAccounts();

          Navigator.pop(context);
        } else {
          ToastService.showError(context, provider.errorMessage ?? 'Failed to create bank account');

        }
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(context, provider.errorMessage ?? 'An error occurred while creating tax');
      }
    }
  }

  void _showSuccessToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20.r),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E8D44),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.all(16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }
  XFile? _pickedImage;
  ImagePicker _picker = ImagePicker();
  Future<void> _pickImage() async {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _pickedImage = file);
    }
  }

  void _showErrorToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white, size: 20.r),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFD92D20),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.all(16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CreateAccountProvider>(
      builder: (context, provider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final bool isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;
            return GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: const GradientAppBar(
                  title: "Add New Bank Account",
                ),
                body: SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Add bank account details for payments and financial tracking.",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xFF383A41),
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 18.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: _pickImage,
                                    child: Container(
                                      width: isTablet ? 45.w : 56.w,
                                      height: isTablet ? 50.h : 56.w,
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(
                                          255,
                                          235,
                                          237,
                                          235,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: _pickedImage == null
                                          ? const Icon(
                                        Icons.image_outlined,
                                        size: 30,
                                        color: Colors.grey,
                                      )
                                          : ClipRRect(
                                        borderRadius:
                                        BorderRadius.circular(
                                          8.r,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Image.file(
                                            File(_pickedImage!.path),
                                            height: 15.h,
                                            width: 15.w,
                                            fit: BoxFit.fill,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      GestureDetector(
                                        onTap: _pickImage,
                                        child: Container(
                                          width: isTablet ? 45.w : 58.w,
                                          height: isTablet ? 20.h : 24.h,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                            BorderRadius.circular(5.r),
                                            border: Border.all(
                                              color: const Color(
                                                0xFFDFDFDF,
                                              ),
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            "Upload",
                                            style: TextStyle(
                                              fontSize: isTablet
                                                  ? 8.sp
                                                  : 11.sp,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(
                                                0xFF4B5563,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        "PNG/JPEG (Max 5mb)",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 11.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF75985E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              buildLabelFieldWithIcon(
                                label: "Bank Name",
                                hint: "--Enter Bank Name--",
                                controller: _bankNameController,
                                iconPath: 'assets/images/tag_icon.png',
                                isRequired: true,
                              ),
                              buildLabelFieldWithIcon(
                                label: "Bank Account No",
                                hint: "--Enter Account No--",
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(32),
                                ],
                                controller: _bankAccountNoController,
                                keyboardType: TextInputType.number,
                                iconPath: 'assets/images/percent_icon.png',
                                isRequired: true,
                              ),
                              // buildLabelFieldWithIcon(
                              //   label: "Opening Balance",
                              //   hint: "--Enter Opening Balance--",
                              //   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              //   controller: _openingbalanceController,
                              //   keyboardType: TextInputType.numberWithOptions(),
                              //   iconPath: 'assets/images/opening_balance.png',
                              //   isRequired: true,
                              // ),
                              // buildLabelFieldWithIcon(
                              //   label: "Closing Balance",
                              //   hint: "--Enter Closing Balance--",
                              //   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              //   controller: _closingbalanceController,
                              //   keyboardType: TextInputType.numberWithOptions(),
                              //   iconPath: 'assets/images/closing_balance.png',
                              //   isRequired: true,
                              // ),
                              buildLabelFieldWithIcon(
                                label: "Bank Nick Name",
                                hint: "--Enter Nick Name--",
                                controller: _bankNickNameController,
                                iconPath: 'assets/images/tag_icon.png',
                                isRequired: false,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                bottomNavigationBar: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      const BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 32,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
                      child: provider.isLoading
                          ? Container(
                        height: 35.h,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF75985E,
                          ).withOpacity(0.7),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        alignment: Alignment.center,
                        child: SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                          : GestureDetector(
                        onTap: _saveBankAccount,
                        child: Container(
                          height: isTablet ? 30.h : 35.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF567A3F),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "Save Bank Account",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
