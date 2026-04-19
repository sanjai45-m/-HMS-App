// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../core/services/toaster_message/toast_service.dart';
// import '../../widgets/new_label_fields.dart';
//
// class UpdateFoodBeverageScreen extends StatefulWidget {
//   final String initialName;
//   final String initialPrice;
//   final String initialFoodType;
//   final String initialFoodCategory;
//   final String initialDescription;
//   final String initialImage;
//
//   const UpdateFoodBeverageScreen({
//     super.key,
//     required this.initialName,
//     required this.initialPrice,
//     required this.initialFoodType,
//     required this.initialFoodCategory,
//     required this.initialDescription,
//     required this.initialImage,
//   });
//
//   @override
//   State<UpdateFoodBeverageScreen> createState() =>
//       _UpdateFoodBeverageScreenState();
// }
//
// class _UpdateFoodBeverageScreenState extends State<UpdateFoodBeverageScreen> {
//   final TextEditingController _foodNameController = TextEditingController();
//   final TextEditingController _priceController = TextEditingController();
//   final TextEditingController _descController = TextEditingController();
//
//   String? _selectedFoodType;
//   String? _selectedFoodCategory;
//
//   bool _openFoodType = false;
//   bool _openFoodCategory = false;
//
//   final ImagePicker _picker = ImagePicker();
//   XFile? _pickedImage;
//
//   final List<String> _foodTypes = ["Veg", "Non-Veg", "Vegan"];
//   final List<String> _foodCategories = [
//     "Burgers",
//     "Snacks",
//     "Beverages",
//     "Main Course",
//     "Desserts",
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _foodNameController.text = widget.initialName;
//     _priceController.text = widget.initialPrice;
//     _descController.text = widget.initialDescription;
//     _selectedFoodType = widget.initialFoodType.isEmpty
//         ? null
//         : widget.initialFoodType;
//     _selectedFoodCategory = widget.initialFoodCategory.isEmpty
//         ? null
//         : widget.initialFoodCategory;
//   }
//
//   Future<void> _pickImage() async {
//     final file = await _picker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 80,
//     );
//     if (file != null) setState(() => _pickedImage = file);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizingInfo) {
//         final bool isTablet =
//             sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//
//         return Scaffold(
//           backgroundColor: const Color(0xFFF4F5F4),
//           appBar: _buildAppBar(isTablet),
//           body: _buildBody(isTablet),
//           bottomNavigationBar: _buildSaveButton(isTablet),
//         );
//       },
//     );
//   }
//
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
//                   "Update Food & Beverages",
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
//   Widget _buildBody(bool isTablet) {
//     return SingleChildScrollView(
//       padding: EdgeInsets.symmetric(
//         horizontal: isTablet ? 24.w : 18.w,
//         vertical: isTablet ? 24.h : 18.h,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Update this food or beverage item to keep menu data accurate.",
//             style: TextStyle(
//               fontSize: isTablet ? 16.sp : 14.sp,
//               color: const Color(0xFF4A4A4A),
//               height: 1.35,
//             ),
//           ),
//           SizedBox(height: isTablet ? 22.h : 16.h),
//           _buildMainCard(isTablet),
//           SizedBox(height: isTablet ? 140.h : 100.h),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMainCard(bool isTablet) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(
//         horizontal: isTablet ? 20.w : 16.w,
//         vertical: isTablet ? 22.h : 18.h,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: isTablet ? 6 : 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           buildLabelFieldWithIcon(
//             label: "Food Name",
//             hint: "--Enter Food Name--",
//             controller: _foodNameController,
//             iconPath: "assets/images/foodname.png",
//             isRequired: false,
//           ),
//           SizedBox(height: isTablet ? 18.h : 12.h),
//
//           buildDropdownWithIcon<String>(
//             label: "Food Type",
//             iconPath: "assets/images/foodcategory.png",
//             hint: "Select",
//             value: _selectedFoodType,
//             items: _foodTypes,
//             showField: _openFoodType,
//             isRequired: false,
//             onTapToggle: () {
//               setState(() {
//                 _openFoodType = !_openFoodType;
//                 _openFoodCategory = false;
//               });
//             },
//             onChanged: (v) {
//               setState(() {
//                 _selectedFoodType = v;
//                 _openFoodType = false;
//               });
//             },
//             getItemLabel: (v) => v,
//           ),
//           SizedBox(height: isTablet ? 18.h : 12.h),
//
//           buildDropdownWithIcon<String>(
//             label: "Food Category",
//             iconPath: "assets/images/foodcategory.png",
//             hint: "Select",
//             value: _selectedFoodCategory,
//             items: _foodCategories,
//             showField: _openFoodCategory,
//             isRequired: false,
//             onTapToggle: () {
//               setState(() {
//                 _openFoodCategory = !_openFoodCategory;
//                 _openFoodType = false;
//               });
//             },
//             onChanged: (v) {
//               setState(() {
//                 _selectedFoodCategory = v;
//                 _openFoodCategory = false;
//               });
//             },
//             getItemLabel: (v) => v,
//           ),
//           SizedBox(height: isTablet ? 18.h : 12.h),
//
//           buildLabelFieldWithIcon(
//             label: "Price",
//             hint: "--Enter--",
//             controller: _priceController,
//             iconPath: "assets/images/price.png",
//             keyboardType: TextInputType.number,
//             isRequired: false,
//           ),
//           SizedBox(height: isTablet ? 18.h : 12.h),
//
//           _buildImageSection(isTablet),
//           SizedBox(height: isTablet ? 18.h : 12.h),
//
//           buildCommonDescriptionField(
//             controller: _descController,
//             label: "Description",
//             hint: "Eg: High-speed Wi-Fi available in all rooms.",
//             isRequired: false,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildImageSection(bool isTablet) {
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
//         GestureDetector(
//           onTap: _pickImage,
//           child: Container(
//             height: isTablet ? 52.h : 44.h,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(6.r),
//               border: Border.all(color: const Color(0xFFE0E0E0)),
//             ),
//             alignment: Alignment.center,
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
//         SizedBox(height: isTablet ? 14.h : 12.h),
//         SizedBox(
//           width: isTablet ? 85.w : 70.w,
//           height: isTablet ? 85.w : 70.w,
//           child: Stack(
//             clipBehavior: Clip.none,
//             children: [
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(8.r),
//                 child: _pickedImage != null
//                     ? Image.file(
//                         File(_pickedImage!.path),
//                         width: isTablet ? 85.w : 70.w,
//                         height: isTablet ? 85.w : 70.w,
//                         fit: BoxFit.cover,
//                       )
//                     : Image.asset(
//                         widget.initialImage,
//                         width: isTablet ? 85.w : 70.w,
//                         height: isTablet ? 85.w : 70.w,
//                         fit: BoxFit.cover,
//                       ),
//               ),
//               if (_pickedImage != null)
//                 Positioned(
//                   top: -6,
//                   right: -6,
//                   child: GestureDetector(
//                     onTap: () {
//                       setState(() => _pickedImage = null);
//                     },
//                     child: Container(
//                       padding: EdgeInsets.all(isTablet ? 5.w : 4.w),
//                       decoration: BoxDecoration(
//                         color: const Color.fromARGB(180, 255, 120, 120),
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
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSaveButton(bool isTablet) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
//           child: GestureDetector(
//             onTap: () {
//               ToastService.showSuccess(
//                 context,
//                 "Food / Beverage Updated Successfully",
//               );
//               // Navigator.pushAndRemoveUntil(
//               //   context,
//               //   MaterialPageRoute(
//               //     builder: (_) => const FoodBeverageManagementScreen(),
//               //   ),
//               //   (_) => false,
//               // );
//             },
//             child: Container(
//               height: isTablet ? 48.h : 38.h,
//               alignment: Alignment.center,
//               decoration: BoxDecoration(
//                 color: const Color(0xFF75985E),
//                 borderRadius: BorderRadius.circular(6.r),
//               ),
//               child: Text(
//                 "Save Food & Beverages",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                   fontSize: isTablet ? 16.sp : 14.sp,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
