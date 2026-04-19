import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/providers/tax/tax_provider_with_pagination.dart';
import 'package:hms_backoffice/views/account/account_payment_detail_screen.dart';
import 'package:hms_backoffice/views/taxes/percentage_input_formatter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/account/account_list_model.dart';
import '../../models/account/create_account_model.dart';
import '../../models/account/update_account_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/account/create_account_provider.dart';
import '../../providers/account/update_account_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../../providers/tax/create_tax_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import 'account_list_screen.dart';

class UpdateAccountScreen extends StatefulWidget {
  final AccountModel account;

  const UpdateAccountScreen({super.key, required this.account});

  @override
  State<UpdateAccountScreen> createState() => _UpdateAccountScreenState();
}

class _UpdateAccountScreenState extends State<UpdateAccountScreen> {
  final _bankNameController = TextEditingController();
  final _bankAccountNoController = TextEditingController();
  final _bankNickNameController = TextEditingController();
  final _openingbalanceController = TextEditingController();
  final _closingbalanceController = TextEditingController();

  bool get isTablet => ScreenUtil().screenWidth > 600;
  late bool isActive;

  @override
  void initState() {
    super.initState();

    _bankNameController.text = widget.account.bankName;
    _bankAccountNoController.text = widget.account.bankAccountNo;
    _bankNickNameController.text = widget.account.bankNickName;
    isActive = widget.account.status;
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

  @override
  void dispose() {
    _bankNameController.dispose();
    _bankAccountNoController.dispose();
    _bankNickNameController.dispose();
    super.dispose();
  }

  Future<void> _updateBankAccount() async {
    if (_bankNameController.text.trim().isEmpty) {
      ToastService.showError(context, 'Please enter Bank name');

      return;
    }
    final accountNo = _bankAccountNoController.text.trim();

    if (accountNo.isEmpty) {
      ToastService.showError(context, 'Please enter Bank Account No');
      return;
    }

    if (accountNo.length < 5 || accountNo.length > 32) {
      ToastService.showError(
        context,
        "Bank Account No must be between 5 and 32 digits",
      );
      return;
    }

    FocusScope.of(context).unfocus();

    final branchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    final provider = Provider.of<UpdateAccountProvider>(context, listen: false);
    try {
      String base64Image = '';
      if (_pickedImage != null) {
        final bytes = await _pickedImage!.readAsBytes();
        base64Image = base64Encode(bytes);
      }
      final success = await provider.updateAccount(
        UpdateAccountModel(
          accountId: widget.account.accountId,
          bankName: _bankNameController.text.trim(),
          bankAccountNo: _bankAccountNoController.text.trim(),
          bankNickName: _bankNickNameController.text.trim(),
          status: isActive,
          bankImage: base64Image,
          removeBankImage: false,
        ),
      );

      if (mounted) {
        if (success) {
          ToastService.showSuccess(
            context,
            provider.successMessage ?? 'Bank Account Updated successfully',
          );

          // final bankProvider = Provider.of<AccountsListProvider>(
          //   context,
          //   listen: false,
          // );
          // bankProvider.fetchAccounts();

          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AccountListScreen()),
          );
        } else {
          ToastService.showError(
            context,
            provider.errorMessage ?? 'Failed to Update bank account',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(
          context,
          "An error occurred while Updating Bank Account",
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await handleBackAction(context, BackAction.pop);       }
      },
      child: Consumer<UpdateAccountProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final bool isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;
              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Scaffold(
                  backgroundColor: const Color(0xFFF4F5F4),
                  appBar: GradientAppBar(title: "Update Bank Account",
                      onBack: () async {
                        await handleBackAction(context, BackAction.pop);      }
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
                            "Update bank account details for payments and financial tracking.",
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
                                        child: _pickedImage != null
                                            ? ClipRRect(
                                          borderRadius: BorderRadius.circular(8.r),
                                          child: Image.file(
                                            File(_pickedImage!.path),
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                          ),
                                        )
                                            : (widget.account.bankImagePath != null && widget.account.bankImagePath!.isNotEmpty)
                                            ? ClipRRect(
                                          borderRadius: BorderRadius.circular(8.r),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: Image.network(
                                              '${BaseUrl.imageUrl}${widget.account.bankImagePath}',
                                              height: 10.h,
                                              width: 10.w,
                                              fit: BoxFit.contain,
                                              errorBuilder: (context, error, stackTrace) => const Icon(
                                                Icons.broken_image_outlined,
                                                size: 30,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                        )
                                            : const Icon(
                                          Icons.image_outlined,
                                          size: 30,
                                          color: Colors.grey,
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
                                              borderRadius: BorderRadius.circular(
                                                5.r,
                                              ),
                                              border: Border.all(
                                                color: const Color(0xFFDFDFDF),
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              "Upload",
                                              style: TextStyle(
                                                fontSize: isTablet ? 8.sp : 11.sp,
                                                fontWeight: FontWeight.w500,
                                                color: const Color(0xFF4B5563),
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
                                  hint: "--Enter--",
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(32),
                                  ],
                                  controller: _bankAccountNoController,
                                  keyboardType: TextInputType.numberWithOptions(),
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
                                  hint: "--Enter Bank Nick Name--",
                                  controller: _bankNickNameController,
                                  iconPath: 'assets/images/tag_icon.png',
                                  isRequired: false,
                                ),
                                SizedBox(height: 12.h),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 9.w,
                                    vertical: 2.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          text: 'Account Status ',
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 13.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xff474747),
                                          ),
                                          children: [
                                            TextSpan(
                                              text: isActive
                                                  ? '(Active)'
                                                  : '(Inactive)',
                                              style: TextStyle(
                                                fontSize: isTablet ? 8.sp : 12.sp,
                                                fontWeight: FontWeight.w500,
                                                color: isActive
                                                    ? const Color(0xFF0CB417)
                                                    : const Color(0xFFF82929),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Transform.scale(
                                        scale: 0.7,
                                        child: Material(
                                          type: MaterialType.transparency,
                                          child: SwitchTheme(
                                            data: SwitchThemeData(
                                              thumbColor:
                                                  MaterialStateProperty.all(
                                                    Colors.white,
                                                  ),
                                              trackColor:
                                                  MaterialStateProperty.resolveWith<
                                                    Color
                                                  >((states) {
                                                    return states.contains(
                                                          MaterialState.selected,
                                                        )
                                                        ? const Color(0xFF75985E)
                                                        : const Color(0xFFE0E0E0);
                                                  }),
                                              trackOutlineColor:
                                                  MaterialStateProperty.all(
                                                    Colors.transparent,
                                                  ),
                                              trackOutlineWidth:
                                                  MaterialStateProperty.all(0.0),
                                            ),
                                            child: Switch(
                                              value: isActive,
                                              onChanged: (value) {
                                                setState(() {
                                                  isActive = value;
                                                });
                                              },
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize.padded,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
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
                        const BoxShadow(color: Color(0x12000000), blurRadius: 32),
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
                                  color: const Color(0xFF75985E).withOpacity(0.7),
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
                                onTap: _updateBankAccount,
                                child: Container(
                                  height: isTablet ? 30.h : 35.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF567A3F),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Update Bank Account",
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
      ),
    );
  }
}
