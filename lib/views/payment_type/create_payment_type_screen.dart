import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../models/payment_method/payment_method_model.dart';
import '../../../providers/payment_method/create_edit_payment_method_provider.dart';
import '../../../providers/payment_method/payment_method_provider.dart';
import '../../../widgets/new_label_fields.dart';
import 'payment_type_list_screen.dart';

class CreatePaymentTypeScreen extends StatefulWidget {
  final PaymentMethodItem? paymentMethodData;
  final bool? canEditAndDelete;

  const CreatePaymentTypeScreen({
    super.key,
    this.paymentMethodData,
    this.canEditAndDelete,
  });

  @override
  State<CreatePaymentTypeScreen> createState() =>
      _CreatePaymentTypeScreenState();
}

class _CreatePaymentTypeScreenState extends State<CreatePaymentTypeScreen> {
  final TextEditingController _nameController = TextEditingController();

  final double fieldGap = 12.0;
  bool _isEditMode = false;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.paymentMethodData != null;

    if (_isEditMode) {
      _nameController.text = widget.paymentMethodData?.name ?? '';
      _isActive = widget.paymentMethodData?.isActive ?? true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _generateCodeFromName(String name) {
    return name
        .trim()
        .toUpperCase()
        .replaceAll(' ', '_')
        .replaceAll(RegExp(r'[^A-Z0-9_]'), '');
  }

  Future<void> _createPaymentMethod() async {
    final provider = Provider.of<CreateEditPaymentMethodProvider>(
      context,
      listen: false,
    );

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ToastService.showError(context, 'Please enter Payment Method Name');
      return;
    }

    final generatedCode = _generateCodeFromName(name);

    bool success;

    if (_isEditMode) {
      success = await provider.updatePaymentMethod(
        paymentMethodId: widget.paymentMethodData!.paymentMethodId,
        name: name,
        isActive: _isActive,
      );
    } else {
      success = await provider.createPaymentMethod(
        name: name,
        code: generatedCode,
      );
    }

    if (success && mounted) {
      ToastService.showSuccess(
        context,
        provider.successMessage ??
            (_isEditMode
                ? 'Payment Method Updated Successfully'
                : 'Payment Method Created Successfully'),
      );

      final paymentMethodProvider = Provider.of<PaymentMethodProvider>(
        context,
        listen: false,
      );

      await paymentMethodProvider.fetchPaymentMethods(statusType: "all");

      pushFast(context, const PaymentTypeListScreen(), ms: 100);
    } else if (mounted) {
      ToastService.showError(
        context,
        provider.errorMessage ?? 'Something went wrong',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const PaymentTypeListScreen(),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: GradientAppBar(
          title: _isEditMode ? "Edit Payment Method" : "Add Payment Method",
        ),
        body: Consumer<CreateEditPaymentMethodProvider>(
          builder: (context, provider, child) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditMode
                            ? "Edit payment method details."
                            : "Enter payment method name to create a new payment method.",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildLabelFieldWithIcon(
                              label: "Payment Name",
                              hint: "(e.g., GPay, Paytm, Cash)",
                              controller: _nameController,
                              iconPath: 'assets/images/agent_name.png',
                              isRequired: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z0-9 \-]')
                                ),
                              ],
                            ),

                            SizedBox(height: fieldGap.h),

                            if (_isEditMode) ...[
                              Row(
                                children: [
                                  Image.asset(
                                    "assets/images/status.png",
                                    width: isTablet ? 18.w : 22.w,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.info_outline,
                                        size: isTablet ? 12.sp : 16.sp,
                                        color: const Color(0xFF75985E),
                                      );
                                    },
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
                                      value: _isActive,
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
                                      inactiveTrackColor: const Color(
                                        0xFFE0E0E0,
                                      ),
                                      trackOutlineColor:
                                          WidgetStateProperty.all(
                                            Colors.transparent,
                                          ),
                                      splashRadius: 0,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      onChanged: (v) =>
                                          setState(() => _isActive = v),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: fieldGap.h),
                            ],

                            Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: isTablet ? 12.sp : 16.sp,
                                    color: Colors.blue,
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Code will be automatically generated from the name:",
                                          style: TextStyle(
                                            fontSize: isTablet ? 6.sp : 10.sp,
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        if (_nameController.text.isNotEmpty)
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 6.w,
                                              vertical: 3.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                              border: Border.all(
                                                color: Colors.blue.shade200,
                                              ),
                                            ),
                                            child: Text(
                                              _generateCodeFromName(
                                                _nameController.text,
                                              ),
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 7.sp
                                                    : 11.sp,
                                                color: Colors.blue.shade900,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.5,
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
                    ],
                  ),
                ),

                if (provider.isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),

        bottomNavigationBar: Consumer<CreateEditPaymentMethodProvider>(
          builder: (context, provider, child) {
            return Container(
              padding: EdgeInsets.all(16.w),
              color: Colors.white,
              child: SizedBox(
                height: isTablet ? 28.h : 35.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                  ),
                  onPressed: provider.isLoading ? null : _createPaymentMethod,
                  child: provider.isLoading
                      ? SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: const AlwaysStoppedAnimation(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          _isEditMode
                              ? "Update Payment Method"
                              : "Save Payment Method",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
