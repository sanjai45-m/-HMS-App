import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../models/laundry_service/laundry_service_product/list_laundry_service_product_model.dart';
import '../../../models/laundry_service/laundry_service_product/update_laundry_service_product_model.dart';
import '../../../providers/laundry_service/laundry_service_product/update_laundry_service_product_provider.dart';
import '../../../widgets/custom/gradient_app_bar.dart';
import 'create_laundry_service_product.dart';

class UpdateLaundryServiceProductScreen extends StatefulWidget {
  final LaundryProductItem product;

  const UpdateLaundryServiceProductScreen({super.key, required this.product});

  @override
  State<UpdateLaundryServiceProductScreen> createState() =>
      _UpdateLaundryServiceProductScreenState();
}

class _UpdateLaundryServiceProductScreenState
    extends State<UpdateLaundryServiceProductScreen> {
  final _productNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  bool isActive = true;
  final double fieldGap = 6.h;

  int? _productId;

  @override
  void initState() {
    super.initState();

    _productId = widget.product.laundryProductId;
    isActive = widget.product.status;

    _productNameController.text = widget.product.productName;
    _descriptionController.text = widget.product.description;
    _priceController.text = widget.product.laundryPrice.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final green = const Color(0xFF75985E);

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(title: "Update Laundry Product"),

          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Update Laundry Product Details",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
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
                            FilteringTextInputFormatter.digitsOnly, // ✅ safe, no wipe issue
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
                        SizedBox(height: 6.h),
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              RichText(
                                text: TextSpan(
                                  text: 'Laundry Product Status ',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xff474747),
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
                                      thumbColor: MaterialStateProperty.all(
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
                                          WidgetStateProperty.all(
                                            Colors.transparent,
                                          ),
                                      trackOutlineWidth:
                                          WidgetStateProperty.all(0.0),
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
                        .read<UpdateLaundryServiceProductProvider>();

                    final model = UpdateLaundryProductModel(
                      laundryProductId: _productId!,
                      productName: _productNameController.text.trim(),
                      description: _descriptionController.text.trim(),
                      laundryPrice: price,
                      status: isActive,
                    );

                    final success = await provider.updateLaundryServiceProduct(
                      model,
                    );
                    if (success) {
                      ToastService.showSuccess(
                        context,
                        provider.successMessage ??
                            "Laundry product updated successfully.",
                      );
                      Navigator.pop(context, true);
                    } else {
                      ToastService.showError(
                        context,
                        provider.errorMessage ??
                            "Failed to update laundry product.",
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
                    "Update Product",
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
