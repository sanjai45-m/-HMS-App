// // NEW FOOD / BEVERAGE PAGE - COMPLETE UPDATED VERSION
// import 'dart:io';
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
// import 'package:provider/provider.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../core/services/toaster_message/toast_service.dart';
// import '../../models/addon/addon_model_with_pagination.dart';
// import '../../models/food_beverage/create_food_item_model.dart';
// import '../../models/food_category/food_category_model.dart';
// import '../../models/food/food_type_model.dart';
// import '../../models/tax/tax_model.dart';
// import '../../providers/food/food_type_provider.dart';
// import '../../providers/food_beverage/create_food_item_provider.dart';
// import '../../providers/food_category/food_category_provider.dart';
// import '../../providers/tax/tax_provider_with_pagination.dart';
// import '../../widgets/new_label_fields.dart';
//
// class NewFoodBeverageScreen extends StatefulWidget {
//   const NewFoodBeverageScreen({super.key});
//
//   @override
//   State<NewFoodBeverageScreen> createState() => _NewFoodBeverageScreenState();
// }
//
// class _NewFoodBeverageScreenState extends State<NewFoodBeverageScreen> {
//   // --------------------------------------------------------------
//   // CONTROLLERS
//   // --------------------------------------------------------------
//   final TextEditingController _foodNameController = TextEditingController();
//   final TextEditingController _priceController = TextEditingController();
//   final TextEditingController _descController = TextEditingController();
//   final TextEditingController _kcalController = TextEditingController();
//
//   // DROPDOWNS
//   FoodType? _selectedFoodType;
//   FoodCategoryModel? _selectedFoodCategory;
//
//   bool _openFoodType = false;
//   bool _openFoodCategory = false;
//   List<AddOnTax> _selectedTaxes = [];
//   List<int> _selectedTaxIds = [];
//
//   // TOGGLE STATES
//   bool _isVeg = false;
//   bool _isActive = true;
//
//   // IMAGE PICKER
//   final ImagePicker _picker = ImagePicker();
//   final List<XFile> _pickedImages = [];
//
//   @override
//   void initState() {
//     super.initState();
//     // Fetch food categories and food types when screen loads
//     _fetchFoodCategories();
//     _fetchFoodTypes();
//   }
//
//   Future<void> _fetchFoodCategories() async {
//     final foodCategoryProvider = Provider.of<FoodCategoryProvider>(context, listen: false);
//     await foodCategoryProvider.fetchAllFoodCategories();
//   }
//
//   Future<void> _fetchFoodTypes() async {
//     final foodTypeProvider = Provider.of<FoodTypeProvider>(context, listen: false);
//     await foodTypeProvider.fetchAllFoodTypes();
//   }
//
//   @override
//   void dispose() {
//     _foodNameController.dispose();
//     _priceController.dispose();
//     _descController.dispose();
//     _kcalController.dispose();
//     super.dispose();
//   }
//
//   // Pick multiple images
//   Future<void> _pickImages() async {
//     final files = await _picker.pickMultiImage(imageQuality: 80);
//     if (files.isNotEmpty) {
//       setState(() => _pickedImages.addAll(files));
//     }
//   }
//
//   void _removeImage(int index) {
//     setState(() => _pickedImages.removeAt(index));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizingInfo) {
//         // Detect tablet
//         final bool isTablet =
//             sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//
//         return Scaffold(
//           backgroundColor: const Color(0xFFF4F5F4),
//           appBar: _buildAppBar(isTablet),
//           body: GestureDetector(
//             onTap: () => FocusScope.of(context).unfocus(),
//             child: SingleChildScrollView(
//               padding: EdgeInsets.symmetric(
//                 horizontal: isTablet ? 24.w : 18.w,
//                 vertical: isTablet ? 24.h : 18.h,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildDescriptionText(isTablet),
//                   SizedBox(height: isTablet ? 22.h : 16.h),
//
//                   _buildMainCard(isTablet),
//
//                   SizedBox(height: isTablet ? 22.h : 16.h),
//
//                   _buildApplicableTaxesCard(isTablet),
//
//                   SizedBox(height: isTablet ? 140.h : 100.h),
//                 ],
//               ),
//             ),
//           ),
//           bottomNavigationBar: _buildSaveButton(isTablet),
//         );
//       },
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // HEADER
//   // ----------------------------------------------------------------------
//   PreferredSizeWidget _buildAppBar(bool isTablet) {
//     return PreferredSize(
//       preferredSize: Size.fromHeight(isTablet ? 90.h : 80.h),
//       child: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFF75985E), Color(0xFF567A3F)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: SafeArea(
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 GestureDetector(
//                   onTap: () => Navigator.pop(context),
//                   child: Image.asset(
//                     'assets/images/white_back_button.png',
//                     width: isTablet ? 40.w : 33.w,
//                     height: isTablet ? 40.h : 33.h,
//                   ),
//                 ),
//                 Text(
//                   "Add new Food & Beverages",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w600,
//                     fontSize: isTablet ? 18.sp : 14.sp,
//                   ),
//                 ),
//                 SizedBox(width: isTablet ? 40.w : 33.w),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // SMALL DESCRIPTION TEXT BELOW HEADER
//   // ----------------------------------------------------------------------
//   Widget _buildDescriptionText(bool isTablet) {
//     return Text(
//       "Create and manage new food or beverage items to keep your menu updated and organized.",
//       style: TextStyle(
//         fontSize: isTablet ? 16.sp : 14.sp,
//         fontWeight: FontWeight.w400,
//         color: const Color(0xFF4A4A4A),
//         height: 1.35,
//       ),
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // MAIN WHITE CARD — ALL INPUTS
//   // ----------------------------------------------------------------------
//   Widget _buildMainCard(bool isTablet) {
//     return Consumer2<FoodCategoryProvider, FoodTypeProvider>(
//       builder: (context, foodCategoryProvider, foodTypeProvider, child) {
//         final activeCategories = foodCategoryProvider.foodCategories;
//         final isLoadingCategories = foodCategoryProvider.isLoading;
//
//         final foodTypes = foodTypeProvider.foodTypes;
//         final isLoadingFoodTypes = foodTypeProvider.isLoading;
//         final foodTypeError = foodTypeProvider.errorMessage;
//
//         return Container(
//           width: double.infinity,
//           padding: EdgeInsets.symmetric(
//             horizontal: isTablet ? 20.w : 16.w,
//             vertical: isTablet ? 22.h : 18.h,
//           ),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: isTablet ? 6 : 4,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               buildLabelFieldWithIcon(
//                 label: "Food Name",
//                 hint: "--Enter Food Name--",
//                 controller: _foodNameController,
//                 iconPath: "assets/images/foodname.png",
//                 isRequired: false,
//               ),
//               SizedBox(height: isTablet ? 18.h : 12.h),
//
//               // FOOD TYPE (UPDATED WITH PROVIDER)
//               _buildFoodTypeDropdown(isTablet, foodTypeProvider, foodTypes, isLoadingFoodTypes, foodTypeError),
//               SizedBox(height: isTablet ? 18.h : 12.h),
//
//               // FOOD CATEGORY (UPDATED WITH PROVIDER)
//               isLoadingCategories
//                   ? _buildLoadingFoodCategory(isTablet, "Food Category")
//                   : activeCategories.isEmpty
//                   ? _buildNoCategoriesAvailable(isTablet, "Food Category")
//                   : buildDropdownWithIcon<FoodCategoryModel>(
//                 label: "Food Category",
//                 iconPath: "assets/images/foodcategory.png",
//                 hint: "Select",
//                 value: _selectedFoodCategory,
//                 items: activeCategories,
//                 isRequired: false,
//                 showField: _openFoodCategory,
//                 onTapToggle: () {
//                   setState(() {
//                     _openFoodCategory = !_openFoodCategory;
//                     _openFoodType = false;
//                   });
//                 },
//                 onChanged: (v) {
//                   setState(() {
//                     _selectedFoodCategory = v;
//                     _openFoodCategory = false;
//                   });
//                 },
//                 getItemLabel: (v) => v?.foodCategoryName ?? '',
//               ),
//               SizedBox(height: isTablet ? 18.h : 12.h),
//
//               // PRICE
//               buildLabelFieldWithIcon(
//                 label: "Price",
//                 hint: "--Enter--",
//                 controller: _priceController,
//                 iconPath: "assets/images/price.png",
//                 keyboardType: TextInputType.number,
//                 isRequired: false,
//               ),
//               SizedBox(height: isTablet ? 18.h : 12.h),
//
//               // CALORIES
//               buildLabelFieldWithIcon(
//                 label: "Calories (Kcal)",
//                 hint: "--Enter Calories--",
//                 controller: _kcalController,
//                 iconPath: "assets/images/veg_icon.png",
//                 keyboardType: TextInputType.number,
//                 isRequired: false,
//               ),
//               SizedBox(height: isTablet ? 18.h : 12.h),
//
//               // VEGETARIAN TOGGLE
//               _buildToggleField(
//                 isTablet: isTablet,
//                 label: "Vegetarian",
//                 value: _isVeg,
//                 onChanged: (value) {
//                   setState(() {
//                     _isVeg = value;
//                   });
//                 },
//                 iconPath: "assets/images/veg_icon.png",
//                 trueText: "Vegetarian",
//                 falseText: "Non-Vegetarian",
//               ),
//
//               SizedBox(height: isTablet ? 18.h : 12.h),
//
//               _buildUploadSection(isTablet),
//               SizedBox(height: isTablet ? 18.h : 12.h),
//
//               // DESCRIPTION
//               buildCommonDescriptionField(
//                 controller: _descController,
//                 label: "Description",
//                 hint: "Eg: High-speed Wi-Fi available in all rooms.",
//                 isRequired: false,
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // TOGGLE FIELD WIDGET
//   // ----------------------------------------------------------------------
//   Widget _buildToggleField({
//     required bool isTablet,
//     required String label,
//     required bool value,
//     required ValueChanged<bool> onChanged,
//     required String iconPath,
//     required String trueText,
//     required String falseText,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: isTablet ? 16.sp : 14.sp,
//             fontWeight: FontWeight.w500,
//             color: const Color(0xFF303030),
//           ),
//         ),
//         SizedBox(height: isTablet ? 8.h : 6.h),
//         Container(
//           height: isTablet ? 52.h : 44.h,
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(6.r),
//             border: Border.all(color: const Color(0xFFE0E0E0)),
//           ),
//           child: Row(
//             children: [
//               Image.asset(
//                 iconPath,
//                 width: isTablet ? 22.w : 18.w,
//                 height: isTablet ? 22.h : 18.h,
//                 color: Colors.grey.shade400,
//               ),
//               SizedBox(width: 12.w),
//               Expanded(
//                 child: Text(
//                   value ? trueText : falseText,
//                   style: TextStyle(
//                     fontSize: isTablet ? 15.sp : 13.sp,
//                     color: const Color(0xFF303030),
//                   ),
//                 ),
//               ),
//               Switch(
//                 value: value,
//                 onChanged: onChanged,
//                 activeColor: const Color(0xFF75985E),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // FOOD TYPE DROPDOWN WIDGET
//   // ----------------------------------------------------------------------
//   Widget _buildFoodTypeDropdown(
//       bool isTablet,
//       FoodTypeProvider foodTypeProvider,
//       List<FoodType> foodTypes,
//       bool isLoading,
//       String? error
//       ) {
//     // Show error state
//     if (error != null) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Food Type",
//             style: TextStyle(
//               fontSize: isTablet ? 16.sp : 14.sp,
//               fontWeight: FontWeight.w500,
//               color: const Color(0xFF303030),
//             ),
//           ),
//           SizedBox(height: isTablet ? 8.h : 6.h),
//           Container(
//             height: isTablet ? 52.h : 44.h,
//             padding: EdgeInsets.symmetric(horizontal: 12.w),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(6.r),
//               border: Border.all(color: Colors.red.shade300),
//             ),
//             child: Row(
//               children: [
//                 Image.asset(
//                   "assets/images/foodcategory.png",
//                   width: isTablet ? 22.w : 18.w,
//                   height: isTablet ? 22.h : 18.h,
//                   color: Colors.grey.shade400,
//                 ),
//                 SizedBox(width: 12.w),
//                 Expanded(
//                   child: Text(
//                     "Failed to load food types",
//                     style: TextStyle(
//                       fontSize: isTablet ? 15.sp : 13.sp,
//                       color: Colors.red.shade600,
//                     ),
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: () => foodTypeProvider.fetchAllFoodTypes(),
//                   child: Container(
//                     padding: EdgeInsets.all(6.w),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF75985E),
//                       borderRadius: BorderRadius.circular(4.r),
//                     ),
//                     child: Icon(
//                       Icons.refresh,
//                       size: isTablet ? 18.w : 16.w,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       );
//     }
//
//     // Show loading state
//     if (isLoading) {
//       return _buildLoadingFoodCategory(isTablet, "Food Type");
//     }
//
//     // Show empty state
//     if (foodTypes.isEmpty) {
//       return _buildNoCategoriesAvailable(isTablet, "Food Type");
//     }
//
//     // Show food types dropdown
//     return buildDropdownWithIcon<FoodType>(
//       label: "Food Type",
//       iconPath: "assets/images/foodcategory.png",
//       hint: "Select",
//       value: _selectedFoodType,
//       items: foodTypes,
//       isRequired: false,
//       showField: _openFoodType,
//       onTapToggle: () {
//         setState(() {
//           _openFoodType = !_openFoodType;
//           _openFoodCategory = false;
//         });
//       },
//       onChanged: (v) {
//         setState(() {
//           _selectedFoodType = v;
//           _openFoodType = false;
//         });
//       },
//       getItemLabel: (v) => v?.foodTypeName ?? '',
//     );
//   }
//
//   Widget _buildLoadingFoodCategory(bool isTablet, String label) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: isTablet ? 16.sp : 14.sp,
//             fontWeight: FontWeight.w500,
//             color: const Color(0xFF303030),
//           ),
//         ),
//         SizedBox(height: isTablet ? 8.h : 6.h),
//         Container(
//           height: isTablet ? 52.h : 44.h,
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(6.r),
//             border: Border.all(color: const Color(0xFFE0E0E0)),
//           ),
//           child: Row(
//             children: [
//               Image.asset(
//                 "assets/images/foodcategory.png",
//                 width: isTablet ? 22.w : 18.w,
//                 height: isTablet ? 22.h : 18.h,
//                 color: Colors.grey.shade400,
//               ),
//               SizedBox(width: 12.w),
//               SizedBox(
//                 width: 18.w,
//                 height: 18.w,
//                 child: const CircularProgressIndicator(strokeWidth: 2),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildNoCategoriesAvailable(bool isTablet, String label) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: isTablet ? 16.sp : 14.sp,
//             fontWeight: FontWeight.w500,
//             color: const Color(0xFF303030),
//           ),
//         ),
//         SizedBox(height: isTablet ? 8.h : 6.h),
//         Container(
//           height: isTablet ? 52.h : 44.h,
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           decoration: BoxDecoration(
//             color: Colors.grey.shade100,
//             borderRadius: BorderRadius.circular(6.r),
//             border: Border.all(color: const Color(0xFFE0E0E0)),
//           ),
//           child: Row(
//             children: [
//               Image.asset(
//                 "assets/images/foodcategory.png",
//                 width: isTablet ? 22.w : 18.w,
//                 height: isTablet ? 22.h : 18.h,
//                 color: Colors.grey.shade400,
//               ),
//               SizedBox(width: 12.w),
//               Text(
//                 "No $label available",
//                 style: TextStyle(
//                   fontSize: isTablet ? 15.sp : 13.sp,
//                   color: Colors.grey.shade500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // SINGLE IMAGE UPLOAD – OVERLAY CLOSE ICON + SOFT RED
//   // ----------------------------------------------------------------------
//   Widget _buildUploadSection(bool isTablet) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           "Upload Image",
//           style: TextStyle(
//             fontSize: isTablet ? 16.sp : 14.sp,
//             fontWeight: FontWeight.w500,
//             color: const Color(0xFF303030),
//           ),
//         ),
//         SizedBox(height: isTablet ? 10.h : 8.h),
//
//         // PICK IMAGE BUTTON
//         GestureDetector(
//           onTap: () async {
//             final file = await _picker.pickImage(
//               source: ImageSource.gallery,
//               imageQuality: 80,
//             );
//             if (file != null) {
//               setState(() {
//                 _pickedImages
//                   ..clear()
//                   ..add(file);
//               });
//             }
//           },
//           child: Container(
//             height: isTablet ? 52.h : 44.h,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(6.r),
//               border: Border.all(color: const Color(0xFFE0E0E0)),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Image.asset(
//                   "assets/images/addattachment.png",
//                   width: isTablet ? 22.w : 18.w,
//                   height: isTablet ? 22.h : 18.h,
//                   fit: BoxFit.contain,
//                 ),
//                 SizedBox(width: 8.w),
//                 Text(
//                   "Add Image",
//                   style: TextStyle(
//                     fontSize: isTablet ? 15.sp : 13.sp,
//                     fontWeight: FontWeight.w500,
//                     color: const Color(0xFF75985E),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//         if (_pickedImages.isNotEmpty) ...[
//           SizedBox(height: isTablet ? 14.h : 12.h),
//           SizedBox(
//             width: isTablet ? 85.w : 70.w,
//             height: isTablet ? 85.w : 70.w,
//             child: Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(8.r),
//                   child: Image.file(
//                     File(_pickedImages.first.path),
//                     width: isTablet ? 85.w : 70.w,
//                     height: isTablet ? 85.w : 70.w,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//                 Positioned(
//                   top: -6,
//                   right: -6,
//                   child: GestureDetector(
//                     onTap: () {
//                       setState(() => _pickedImages.clear());
//                     },
//                     child: Container(
//                       padding: EdgeInsets.all(isTablet ? 5.w : 4.w),
//                       decoration: BoxDecoration(
//                         color: const Color.fromARGB(255, 239, 119, 119),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Icon(
//                         Icons.close,
//                         size: isTablet ? 18.sp : 14.sp,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // TAX SECTION
//   // ----------------------------------------------------------------------
//   Widget _buildApplicableTaxesCard(bool isTablet) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "Applicable Taxes",
//                 style: TextStyle(
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF2D2D2D),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: _openTaxSheet,
//                 child: Container(
//                   width: 26.w,
//                   height: 26.h,
//                   decoration: const BoxDecoration(
//                     color: Color(0xFFD43C3C),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.add,
//                     size: 16,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 8.h),
//           _selectedTaxes.isEmpty
//               ? Text(
//             "No taxes have been applied",
//             style: TextStyle(
//               fontSize: 12.sp,
//               color: const Color(0xFF6B6B6B),
//             ),
//           )
//               : Wrap(
//             spacing: 10.w,
//             runSpacing: 8.h,
//             children: _selectedTaxes.map((tax) {
//               return Container(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: 10.w,
//                   vertical: 6.h,
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEAF8FA),
//                   borderRadius: BorderRadius.circular(8.r),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       tax.taxName,
//                       style: TextStyle(
//                         fontSize: 12.sp,
//                         color: const Color(0xFF2D2D2D),
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     SizedBox(width: 6.w),
//                     GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           _selectedTaxIds.remove(tax.taxId);
//                           _selectedTaxes.remove(tax);
//                         });
//                       },
//                       child: CircleAvatar(
//                         radius: 10.r,
//                         backgroundColor: Color(0xFF4B8C96),
//                         child: const Icon(
//                           Icons.close,
//                           size: 16,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // TAX BOTTOM SHEET
//   // ----------------------------------------------------------------------
//   void _openTaxSheet() {
//     final Set<int> tempSelectedIds = _selectedTaxIds.toSet();
//     final Set<AddOnTax> tempSelectedTaxes = _selectedTaxes.toSet();
//     final _searchController = TextEditingController();
//
//     showMaterialModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       expand: false,
//       builder: (ctx) {
//         return SafeArea(
//           top: false,
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
//             ),
//             child: Consumer<TaxProvider>(
//               builder: (context, taxProvider, child) {
//                 final taxes = taxProvider.activeTaxes;
//                 List<TaxModel> filteredTaxes = List.from(taxes);
//                 final isLoading = taxProvider.isLoading;
//                 if (taxes.isEmpty && !isLoading) {
//                   WidgetsBinding.instance.addPostFrameCallback((_) {
//                     taxProvider.fetchTaxes();
//                   });
//                 }
//
//                 return StatefulBuilder(
//                   builder: (context, setSheetState) {
//                     void filterTaxes(String query) {
//                       setSheetState(() {
//                         if (query.isEmpty) {
//                           filteredTaxes = List.from(taxes);
//                         } else {
//                           filteredTaxes = taxes
//                               .where(
//                                 (tax) => tax.taxName.toLowerCase().contains(
//                               query.toLowerCase(),
//                             ),
//                           )
//                               .toList();
//                         }
//                       });
//                     }
//
//                     return Padding(
//                       padding: EdgeInsets.only(
//                         bottom: MediaQuery.of(context).viewInsets.bottom,
//                       ),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Container(
//                             margin: EdgeInsets.symmetric(vertical: 10.h),
//                             width: 45.w,
//                             height: 5.h,
//                             decoration: BoxDecoration(
//                               color: Colors.grey.shade300,
//                               borderRadius: BorderRadius.circular(3.r),
//                             ),
//                           ),
//                           Padding(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: 16.w,
//                               vertical: 6.h,
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   "Select Applicable Taxes",
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 12.sp,
//                                     color: const Color(0xFF2D2D2D),
//                                   ),
//                                 ),
//                                 GestureDetector(
//                                   onTap: () => Navigator.pop(context),
//                                   child: const Icon(Icons.close, size: 20),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Divider(height: 1.h, color: Colors.grey.shade200),
//                           Padding(
//                             padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
//                             child: Row(
//                               children: [
//                                 Expanded(
//                                   child: SizedBox(
//                                     height: 34.h,
//                                     child: TextField(
//                                       controller: _searchController,
//                                       onChanged: filterTaxes,
//                                       decoration: InputDecoration(
//                                         hintText: 'Search for taxes...',
//                                         hintStyle: TextStyle(
//                                           fontSize: 12.sp,
//                                           color: Colors.grey.shade500,
//                                         ),
//                                         prefixIcon: Icon(
//                                           Icons.search,
//                                           size: 18.w,
//                                           color: Colors.grey.shade600,
//                                         ),
//                                         contentPadding: EdgeInsets.symmetric(
//                                           vertical: 8.h,
//                                           horizontal: 12.w,
//                                         ),
//                                         border: OutlineInputBorder(
//                                           borderRadius: BorderRadius.circular(
//                                             6.r,
//                                           ),
//                                           borderSide: BorderSide(
//                                             color: Colors.grey.shade300,
//                                           ),
//                                         ),
//                                         enabledBorder: OutlineInputBorder(
//                                           borderRadius: BorderRadius.circular(
//                                             6.r,
//                                           ),
//                                           borderSide: BorderSide(
//                                             color: Colors.grey.shade300,
//                                           ),
//                                         ),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderRadius: BorderRadius.circular(
//                                             6.r,
//                                           ),
//                                           borderSide: const BorderSide(
//                                             color: Color(0xFF75985E),
//                                             width: 1.5,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 10.w),
//                                 GestureDetector(
//                                   onTap: () => setSheetState(() {
//                                     bool allSelected =
//                                         tempSelectedIds.length == taxes.length;
//                                     if (allSelected) {
//                                       tempSelectedIds.clear();
//                                       tempSelectedTaxes.clear();
//                                     } else {
//                                       tempSelectedIds.addAll(
//                                         taxes.map((tax) => tax.taxId),
//                                       );
//                                       tempSelectedTaxes.addAll(
//                                         taxes.map(
//                                               (tax) => AddOnTax(
//                                             taxId: tax.taxId,
//                                             taxName: tax.taxName,
//                                             taxPercentage: tax.percentage,
//                                           ),
//                                         ),
//                                       );
//                                     }
//                                   }),
//                                   child: Container(
//                                     padding: EdgeInsets.symmetric(
//                                       horizontal: 12.w,
//                                       vertical: 8.h,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       color:
//                                       tempSelectedIds.length == taxes.length
//                                           ? const Color(0xFF75985E)
//                                           : Colors.white,
//                                       borderRadius: BorderRadius.circular(5.r),
//                                       border: Border.all(
//                                         color:
//                                         tempSelectedIds.length == taxes.length
//                                             ? const Color(0xFF75985E)
//                                             : Colors.black,
//                                       ),
//                                     ),
//                                     child: Text(
//                                       "Select All",
//                                       style: TextStyle(
//                                         fontSize: 12.sp,
//                                         fontWeight: FontWeight.w600,
//                                         color:
//                                         tempSelectedIds.length == taxes.length
//                                             ? Colors.white
//                                             : Colors.black,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           if (isLoading)
//                             Padding(
//                               padding: EdgeInsets.symmetric(vertical: 12.h),
//                               child: CircularProgressIndicator(
//                                 color: const Color(0xFF75985E),
//                                 strokeWidth: 2.w,
//                               ),
//                             )
//                           else if (filteredTaxes.isEmpty)
//                             Padding(
//                               padding: EdgeInsets.symmetric(vertical: 20.h),
//                               child: Column(
//                                 children: [
//                                   Icon(
//                                     Icons.receipt_long_outlined,
//                                     size: 40.w,
//                                     color: Colors.grey.shade400,
//                                   ),
//                                   SizedBox(height: 8.h),
//                                   Text(
//                                     'No taxes available',
//                                     style: TextStyle(
//                                       fontSize: 12.sp,
//                                       color: Colors.grey.shade600,
//                                     ),
//                                   ),
//                                   SizedBox(height: 4.h),
//                                   Text(
//                                     'Add taxes in tax management first',
//                                     style: TextStyle(
//                                       fontSize: 11.sp,
//                                       color: Colors.grey.shade500,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             )
//                           else
//                             ConstrainedBox(
//                               constraints: BoxConstraints(maxHeight: 300.h),
//                               child: ListView.separated(
//                                 shrinkWrap: true,
//                                 padding: EdgeInsets.zero,
//                                 physics: const ClampingScrollPhysics(),
//                                 itemCount: filteredTaxes.length,
//                                 separatorBuilder: (_, __) => Divider(
//                                   height: 1,
//                                   color: Colors.grey.shade200,
//                                 ),
//                                 itemBuilder: (context, index) {
//                                   final tax = filteredTaxes[index];
//                                   final isSelected = tempSelectedIds.contains(
//                                     tax.taxId,
//                                   );
//
//                                   return InkWell(
//                                     onTap: () {
//                                       setSheetState(() {
//                                         if (isSelected) {
//                                           tempSelectedIds.remove(tax.taxId);
//                                           tempSelectedTaxes.removeWhere(
//                                                 (t) => t.taxId == tax.taxId,
//                                           );
//                                         } else {
//                                           tempSelectedIds.add(tax.taxId);
//                                           tempSelectedTaxes.add(
//                                             AddOnTax(
//                                               taxId: tax.taxId,
//                                               taxName: tax.taxName,
//                                               taxPercentage: tax.percentage,
//                                             ),
//                                           );
//                                         }
//                                       });
//                                     },
//                                     child: Padding(
//                                       padding: EdgeInsets.symmetric(
//                                         horizontal: 16.w,
//                                         vertical: 10.h,
//                                       ),
//                                       child: Row(
//                                         children: [
//                                           Container(
//                                             width: 20.w,
//                                             height: 20.h,
//                                             decoration: BoxDecoration(
//                                               borderRadius:
//                                               BorderRadius.circular(4.r),
//                                               border: Border.all(
//                                                 color: isSelected
//                                                     ? const Color(0xFF75985E)
//                                                     : const Color(0xFFCBD5E1),
//                                                 width: 1.4,
//                                               ),
//                                               color: isSelected
//                                                   ? const Color(0xFF75985E)
//                                                   : Colors.white,
//                                             ),
//                                             child: isSelected
//                                                 ? const Icon(
//                                               Icons.check,
//                                               size: 14,
//                                               color: Colors.white,
//                                             )
//                                                 : null,
//                                           ),
//                                           SizedBox(width: 12.w),
//                                           Expanded(
//                                             child: Column(
//                                               crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(
//                                                   tax.taxName,
//                                                   style: TextStyle(
//                                                     fontSize: 12.sp,
//                                                     color: const Color(
//                                                       0xFF2D2D2D,
//                                                     ),
//                                                     fontWeight: FontWeight.w500,
//                                                   ),
//                                                 ),
//                                                 SizedBox(height: 2.h),
//                                                 Text(
//                                                   "${tax.percentage.toStringAsFixed(1)}%",
//                                                   style: TextStyle(
//                                                     fontSize: 11.sp,
//                                                     color: const Color(
//                                                       0xFF667085,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           Divider(height: 1.h, color: Colors.grey.shade200),
//                           Padding(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: 16.w,
//                               vertical: 12.h,
//                             ),
//                             child: GestureDetector(
//                               onTap: () {
//                                 setState(() {
//                                   _selectedTaxIds = tempSelectedIds.toList();
//                                   _selectedTaxes = tempSelectedTaxes.toList();
//                                 });
//                                 Navigator.pop(context);
//                               },
//                               child: Container(
//                                 height: 40.h,
//                                 width: double.infinity,
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFF75985E),
//                                   borderRadius: BorderRadius.circular(8.r),
//                                 ),
//                                 alignment: Alignment.center,
//                                 child: Text(
//                                   "Done",
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 12.sp,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // SAVE BUTTON
//   // ----------------------------------------------------------------------
//   Widget _buildSaveButton(bool isTablet) {
//     return Consumer<CreateFoodItemProvider>(
//       builder: (context, createFoodProvider, child) {
//         return Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 8,
//                 offset: const Offset(0, -2),
//               ),
//             ],
//           ),
//           child: SafeArea(
//             child: Padding(
//               padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
//               child: GestureDetector(
//                 onTap: createFoodProvider.isLoading ? null : _saveFoodItem,
//                 child: Container(
//                   height: isTablet ? 48.h : 38.h,
//                   alignment: Alignment.center,
//                   decoration: BoxDecoration(
//                     color: createFoodProvider.isLoading
//                         ? Colors.grey.shade400
//                         : const Color(0xFF75985E),
//                     borderRadius: BorderRadius.circular(6.r),
//                   ),
//                   child: createFoodProvider.isLoading
//                       ? SizedBox(
//                     width: isTablet ? 24.w : 20.w,
//                     height: isTablet ? 24.w : 20.w,
//                     child: const CircularProgressIndicator(
//                       strokeWidth: 2,
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                     ),
//                   )
//                       : Text(
//                     "Add New Food & Beverages",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                       fontSize: isTablet ? 16.sp : 14.sp,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ----------------------------------------------------------------------
//   // FORM VALIDATION
//   // ----------------------------------------------------------------------
//   bool _validateForm() {
//     if (_foodNameController.text.trim().isEmpty) {
//       ToastService.showError(context, "Please enter food name");
//       return false;
//     }
//
//     if (_selectedFoodType == null) {
//       ToastService.showError(context, "Please select food type");
//       return false;
//     }
//
//     if (_selectedFoodCategory == null) {
//       ToastService.showError(context, "Please select food category");
//       return false;
//     }
//
//     if (_priceController.text.trim().isEmpty) {
//       ToastService.showError(context, "Please enter price");
//       return false;
//     }
//
//     if (_kcalController.text.trim().isEmpty) {
//       ToastService.showError(context, "Please enter calories");
//       return false;
//     }
//
//     final price = double.tryParse(_priceController.text.trim());
//     if (price == null || price <= 0) {
//       ToastService.showError(context, "Please enter a valid price");
//       return false;
//     }
//
//     final kcal = double.tryParse(_kcalController.text.trim());
//     if (kcal == null || kcal < 0) {
//       ToastService.showError(context, "Please enter valid calories");
//       return false;
//     }
//
//     return true;
//   }
//
//   // ----------------------------------------------------------------------
//   // SAVE FOOD ITEM - WITH API INTEGRATION
//   // ----------------------------------------------------------------------
//   void _saveFoodItem() async {
//     if (!_validateForm()) return;
//
//     // Prepare tax data
//     final restaurantTaxJson = _prepareRestaurantTaxJson();
//     final roomServiceTaxes = _prepareRoomServiceTaxes();
//
//     // Create the food item model
//     final foodItem = CreateFoodItemModel(
//       restaurantId: 5, // You might want to get this from your app state
//       foodCategoryId: _selectedFoodCategory!.foodCategoryId!,
//       foodName: _foodNameController.text.trim(),
//       kcal: double.parse(_kcalController.text.trim()),
//       price: double.parse(_priceController.text.trim()),
//       description: _descController.text.trim(),
//       isVeg: _isVeg,
//       isActive: _isActive,
//       foodTypeIds: [_selectedFoodType!.foodTypeId!],
//       restaurantTaxJson: restaurantTaxJson,
//       roomServiceTaxes: roomServiceTaxes,
//     );
//
//     final createFoodProvider = Provider.of<CreateFoodItemProvider>(context, listen: false);
//
//     final success = await createFoodProvider.createFoodItem(foodItem);
//
//     if (success) {
//       ToastService.showSuccess(
//         context,
//         createFoodProvider.successMessage ?? "Food / Beverage Created Successfully",
//       );
//
//       // Clear form
//       _resetForm();
//
//       // Navigate back after success
//       Future.delayed(const Duration(seconds: 2), () {
//         if (mounted) {
//           Navigator.pop(context);
//         }
//       });
//     } else {
//       ToastService.showError(
//         context,
//         createFoodProvider.errorMessage ?? "Failed to create food item",
//       );
//     }
//   }
//
//   // ----------------------------------------------------------------------
//   // PREPARE TAX DATA
//   // ----------------------------------------------------------------------
//   String _prepareRestaurantTaxJson() {
//     final taxList = _selectedTaxes.map((tax) {
//       return {
//         'taxId': tax.taxId,
//         'taxName': tax.taxName,
//         'percentage': tax.taxPercentage,
//       };
//     }).toList();
//
//     return json.encode(taxList);
//   }
//
//   String _prepareRoomServiceTaxes() {
//     final roomServiceTaxList = _selectedTaxes.map((tax) {
//       return {
//         'taxId': tax.taxId,
//         'taxName': tax.taxName,
//         'percentage': tax.taxPercentage,
//       };
//     }).toList();
//
//     return json.encode(roomServiceTaxList);
//   }
//
//   // ----------------------------------------------------------------------
//   // RESET FORM
//   // ----------------------------------------------------------------------
//   void _resetForm() {
//     _foodNameController.clear();
//     _priceController.clear();
//     _descController.clear();
//     _kcalController.clear();
//     setState(() {
//       _selectedFoodType = null;
//       _selectedFoodCategory = null;
//       _selectedTaxes.clear();
//       _selectedTaxIds.clear();
//       _isVeg = false;
//       _isActive = true;
//       _pickedImages.clear();
//     });
//   }
// }