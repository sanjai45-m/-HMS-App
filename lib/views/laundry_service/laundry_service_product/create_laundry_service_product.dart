import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../models/laundry_service/laundry_service_product/create_laundry_service_product_model.dart';
import '../../../providers/laundry_service/laundry_service_product/create_laundry_service_product_provider.dart';
import '../../../widgets/custom/gradient_app_bar.dart';

class AddLaundryServiceProductScreen extends StatefulWidget {
  const AddLaundryServiceProductScreen({super.key});

  @override
  State<AddLaundryServiceProductScreen> createState() =>
      _AddLaundryServiceProductScreenState();
}

class _AddLaundryServiceProductScreenState
    extends State<AddLaundryServiceProductScreen> {
  final _productNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final FocusNode _productNameFocusNode = FocusNode();
  bool _productNameFocused = false;
  final double fieldGap = 6.h;

  @override
  Widget build(BuildContext context) {
    final green = const Color(0xFF75985E);

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(title: "Add Laundry Product"),

          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Fill Laundry Product Details",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF303030),
                    ),
                  ),
                  SizedBox(height: 8.h),

                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Column(
                      children: [
                        _buildIconFieldRow(
                          icon: 'assets/images/branch_name.png',
                          label: "Product Name",
                          hint: "--Enter Product Name--",
                          controller: _productNameController,
                          isRequired: true,
                        ),

                        _buildIconFieldRow(
                          icon: 'assets/images/price.png',
                          label: "Laundry Price",
                          hint: "--Enter Price--",
                          controller: _priceController,
                          isRequired: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        SizedBox(height: fieldGap),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/branch_name.png',
                              width: isTablet ? 10.w : 18.w,
                              height: isTablet ? 10.h : 18.h,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "Description",
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF333333),
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F9F9),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          child: TextField(
                            controller: _descriptionController,
                            maxLines: 3,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  color: const Color(0xFF2E2E2E),
                                ),
                            decoration: InputDecoration(
                              hintText: "Enter product or service description",
                              hintStyle: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: const Color(0xFF9E9E9E),
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                  ),
                              border: InputBorder.none,
                            ),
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
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 6.h),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: isTablet ? 30.h : 40.h,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_productNameController.text.trim().isEmpty ||
                        _priceController.text.trim().isEmpty) {
                      ToastService.showError(
                        context,
                        "Please fill required fields.",
                      );
                      return;
                    }

                    final price = double.tryParse(_priceController.text.trim());

                    if (price == null || price <= 0) {
                      ToastService.showError(context, "Invalid price value.");
                      return;
                    }
                    final provider = context
                        .read<CreateLaundryProductProvider>();

                    final model = CreateLaundryProductModel(
                      productName: _productNameController.text.trim(),
                      description: _descriptionController.text.trim(),
                      laundryPrice: price,
                    );

                    final success = await provider.createLaundryProduct(model);

                    if (success) {
                      ToastService.showSuccess(
                        context,
                        provider.successMessage ??
                            "Laundry product created successfully.",
                      );
                      Navigator.pop(context, true);
                    } else {
                      ToastService.showError(
                        context,
                        provider.errorMessage ??
                            "Failed to create laundry product.",
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    "Save Product",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIconFieldRow({
    required String icon,
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          icon,
          width: isTablet ? 10.w : 18.w,
          height: isTablet ? 10.h : 18.h,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: HyphenNewLabelField(
            label: label,
            hint: hint,
            controller: controller,
            isRequired: isRequired,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
          ),
        ),
      ],
    );
  }
}

class HyphenNewLabelField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLines;
  final bool obscure;
  final Widget? suffixIcon;
  final double? suffixIconHeight;
  final double? suffixIconWidth;
  final double? horizontalPadding;
  final bool readOnly;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? length;
  final bool isRequired;
  final void Function(String)? onChanged;
  final bool showField;
  final VoidCallback? onTapToggle;
  final bool enabled;
  final FocusNode? focusNode;
  final String? hintImagePath;
  final Color? labelColor;
  final Color? hintColor;
  final FontWeight labelFontWeight;
  final FontWeight valueFontWeight;

  const HyphenNewLabelField({
    Key? key,
    required this.label,
    required this.hint,
    required this.controller,
    this.maxLines = 1,
    this.obscure = false,
    this.suffixIcon,
    this.suffixIconHeight,
    this.suffixIconWidth,
    this.horizontalPadding,
    this.readOnly = false,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.length,
    this.isRequired = false,
    this.onChanged,
    this.showField = false,
    this.onTapToggle,
    this.enabled = true,
    this.focusNode,
    this.hintImagePath,
    this.labelColor,
    this.hintColor,
    this.labelFontWeight = FontWeight.w500,
    this.valueFontWeight = FontWeight.w400,
  }) : super(key: key);

  @override
  State<HyphenNewLabelField> createState() => _HyphenNewLabelFieldState();
}

class _HyphenNewLabelFieldState extends State<HyphenNewLabelField> {
  late FocusNode _focusNode;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_hasFocus != _focusNode.hasFocus) {
      setState(() {
        _hasFocus = _focusNode.hasFocus;
      });
    }
  }

  @override
  void didUpdateWidget(HyphenNewLabelField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _focusNode.removeListener(_onFocusChange);
      _focusNode = widget.focusNode ?? FocusNode();
      _focusNode.addListener(_onFocusChange);
      _hasFocus = _focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final double fontSize = isTablet ? 8.sp : 13.sp;
    final double verticalPadding = isTablet ? 6.h : 8.h;
    final double estimatedLineHeight = fontSize * 1.15;
    final double minFieldHeight =
        (estimatedLineHeight * widget.maxLines) + (verticalPadding * 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: widget.labelColor ?? const Color(0xff3A3C43),
                    fontWeight: widget.labelFontWeight,
                  ),
                ),
                if (widget.isRequired)
                  Padding(
                    padding: EdgeInsets.only(left: 3.w),
                    child: Text(
                      "*",
                      style: TextStyle(color: Colors.red, fontSize: 13.sp),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                focusNode: _focusNode,
                maxLines: widget.maxLines,
                obscureText: widget.obscure,
                maxLength: widget.length,
                keyboardType: widget.keyboardType,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\n')),
                  ...(widget.inputFormatters ?? []),
                ],
                onChanged: widget.onChanged,
                textInputAction: TextInputAction.done,
                enabled: widget.enabled,
                textAlign: TextAlign.end,
                textAlignVertical: TextAlignVertical.center,
                readOnly: widget.readOnly,
                style: TextStyle(
                  fontSize: fontSize,
                  color: const Color(0xff383A41),
                  fontWeight: widget.valueFontWeight,
                ),
                decoration: InputDecoration(
                  counterText: "",
                  // Show hint only when NOT focused AND the field is empty
                  hintText: (!_hasFocus && widget.controller.text.isEmpty)
                      ? widget.hint
                      : "",
                  isDense: true,
                  hintStyle: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: widget.hintColor ?? const Color(0xff727A84),
                    fontWeight: FontWeight.w400,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: widget.horizontalPadding ?? 4.w,
                    vertical: verticalPadding,
                  ),
                  border: InputBorder.none,
                  suffixIcon: widget.suffixIcon,
                  suffixIconConstraints:
                      (widget.suffixIconHeight != null &&
                          widget.suffixIconWidth != null)
                      ? BoxConstraints(
                          minHeight: widget.suffixIconHeight!,
                          minWidth: widget.suffixIconWidth!,
                          maxHeight: widget.suffixIconHeight!,
                          maxWidth: widget.suffixIconWidth!,
                        )
                      : BoxConstraints(minHeight: 12.h, minWidth: 12.w),
                ),
                onFieldSubmitted: (_) => widget.onTapToggle?.call(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
