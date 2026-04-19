import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../providers/expense_category/create_expense_category_provider.dart';
import '../../providers/expense_category/expense_category_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../../widgets/custom/gradient_app_bar.dart';


class AddExpenseCategoryScreen extends StatefulWidget {
  const AddExpenseCategoryScreen({super.key});

  @override
  State<AddExpenseCategoryScreen> createState() =>
      _AddExpenseCategoryScreenState();
}

class _AddExpenseCategoryScreenState extends State<AddExpenseCategoryScreen> {
  String? selectedDepartment;
  final TextEditingController _categoryNameController = TextEditingController();
  final TextEditingController _categoryCodeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool get isTablet => ScreenUtil().screenWidth > 600;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreateExpenseCategoryProvider>().clearMessages();
    });
  }

  @override
  void dispose() {
    _categoryNameController.dispose();
    _categoryCodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to pick image: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;

    ToastService.showError(context, message);
  }

  Future<void> _saveExpenseCategory() async {
    if (_categoryNameController.text.isEmpty) {
      _showErrorDialog('Please enter category name');
      return;
    }

    // if (_categoryNameController.text.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text("Please enter category name"),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    //   return;
    // }

    // if (_categoryCodeController.text.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text("Please enter category code"),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    //   return;
    // }

    final provider = context.read<CreateExpenseCategoryProvider>();
    provider.clearMessages();

    final success = await provider.createExpenseCategory(
      expenseCategoryName: _categoryNameController.text.trim(),
      //categoryCode: _categoryCodeController.text.trim(),
      description: _descriptionController.text.trim(),
      image: _selectedImage,
      context: context
    );

    if (success) {
      final ExpProvider = Provider.of<ExpenseCategoryProvider>(context, listen: false,);
      await ExpProvider.fetchExpenseCategories();
      ToastService.showSuccess(context, provider.successMessage ?? "Category created successfully");
      Navigator.of(context).pop();
    } else {
      ToastService.showError(context, provider.errorMessage ?? "Failed to create category");
    }
  }

  void _clearForm() {
    _categoryNameController.clear();
    _categoryCodeController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CreateExpenseCategoryProvider>(
      builder: (context, provider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            return GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: GradientAppBar(
                  title: "Create New Expense Category",
                  onBack: () => Navigator.pop(context),
                ),

                body: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Fill Expense Category Details",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF383A41),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Container(
                            width: 370.w,
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildHypenLabeledField(
                                  "Category Name",
                                  "--Enter Category Name--",

                                  controller: _categoryNameController,
                                  hintImagePath: 'assets/images/categoryname.png',
                                  isRequired: true,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            width: 370.w,
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Description",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    height: 1.4,
                                    color: const Color(0xFF1D1B20),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: TextField(
                                    controller: _descriptionController,
                                    maxLines: 3,
                                    textAlignVertical: TextAlignVertical.top,
                                    decoration: InputDecoration(
                                      hintText:
                                      "Eg: All expenses related to restaurant and kitchen supplies",
                                      hintStyle: TextStyle(
                                        color: const Color(0xFF999999),
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                      border: InputBorder.none,
                                      isCollapsed: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 60.h),
                        ],
                      ),
                    ),

                    // Loading overlay
                    if (provider.isLoading)
                      Container(
                        color: Colors.black.withOpacity(0.3),
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
                          ),
                        ),
                      ),
                  ],
                ),

                bottomNavigationBar: SafeArea(
                  child: Container(
                    color: Colors.white,
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                    child: SizedBox(
                      width: double.infinity,
                      height: isTablet ? 30.h : 33.h,
                      child: ElevatedButton(
                        onPressed: provider.isLoading ? null : _saveExpenseCategory,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFF75985E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                        ),
                        child: provider.isLoading
                            ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : Text(
                          "Save Category",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.w600,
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

  // 🔹 Text Field Row (Category Name / Code)
  Widget _buildTextFieldRow({
    required String iconAsset,
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          iconAsset,
          width: isTablet ? 12.w : 22.w,
          height: isTablet ? 12.w : 22.w,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF999999),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 🔹 Image Picker Row
  // Widget _buildImagePickerRow() {
  //   return Row(
  //     children: [
  //       Image.asset(
  //         'assets/images/category_image.png', // You'll need to add this asset
  //         width: 22.w,
  //         height: 22.h,
  //         fit: BoxFit.contain,
  //       ),
  //       SizedBox(width: 10.w),
  //       Expanded(
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Text(
  //               "Category Image",
  //               style: TextStyle(
  //                 fontSize: 13.sp,
  //                 fontWeight: FontWeight.w500,
  //                 color: Colors.black,
  //               ),
  //             ),
  //             SizedBox(width: 10.w),
  //             Expanded(
  //               child: GestureDetector(
  //                 onTap: _pickImage,
  //                 child: Container(
  //                   padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
  //                   decoration: BoxDecoration(
  //                     border: Border.all(color: const Color(0xFFDDDDDD)),
  //                     borderRadius: BorderRadius.circular(4.r),
  //                   ),
  //                   child: Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                     children: [
  //                       Expanded(
  //                         child: Text(
  //                           _selectedImage?.name ?? "Select Image",
  //                           style: TextStyle(
  //                             fontSize: 11.sp,
  //                             fontWeight: FontWeight.w400,
  //                             color: _selectedImage != null
  //                                 ? Colors.black
  //                                 : const Color(0xFF999999),
  //                             overflow: TextOverflow.ellipsis,
  //                           ),
  //                         ),
  //                       ),
  //                       Icon(
  //                         Icons.photo_library_outlined,
  //                         size: 16.w,
  //                         color: const Color(0xFF75985E),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }
}