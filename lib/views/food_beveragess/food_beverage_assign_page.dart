// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../models/food_beverage/food_beverage_model.dart';
//
// class FoodBeverageAssignPage extends StatefulWidget {
//   final String title;
//   final List<FoodBeverageModel> items;
//
//   const FoodBeverageAssignPage({
//     super.key,
//     required this.title,
//     required this.items,
//   });
//
//   @override
//   State<FoodBeverageAssignPage> createState() => _FoodBeverageAssignPageState();
// }
//
// class _FoodBeverageAssignPageState extends State<FoodBeverageAssignPage> {
//   String _selectedStatus = "By Status";
//   String _selectedCategory = "By Category";
//   String _selectedRestaurant = "By Restaurant";
//   bool _isDynamic = false;
//   bool _selectAll = false;
//   double _globalValue = 10;
//   final TextEditingController _globalCtrl = TextEditingController();
//   late List<FoodBeverageModel> _filtered;
//   final Map<int, TextEditingController> _controllers = {};
//
//   String? _selectedOrderBy;
//   String? _selectedOrder;
//
//   bool get isQuantityMode => widget.title.toLowerCase().contains("quantit");
//
//   @override
//   void initState() {
//     super.initState();
//     _filtered = List.from(widget.items);
//     _globalCtrl.text = "10";
//     _globalValue = 10;
//
//     for (int i = 0; i < widget.items.length; i++) {
//       _controllers[i] = TextEditingController(
//         text: isQuantityMode
//             ? widget.items[i].quantity.toString()
//             : widget.items[i].discountPercent.toStringAsFixed(0),
//       );
//     }
//   }
//
//   @override
//   void dispose() {
//     _globalCtrl.dispose();
//     for (var c in _controllers.values) c.dispose();
//     super.dispose();
//   }
//
//   void _applyFilters() {
//     setState(() {
//       _filtered = widget.items.where((item) {
//         final st =
//             _selectedStatus == "By Status" ||
//             item.status.toLowerCase() == _selectedStatus.toLowerCase();
//         final ct =
//             _selectedCategory == "By Category" ||
//             item.category.toLowerCase() == _selectedCategory.toLowerCase();
//         final rt =
//             _selectedRestaurant == "By Restaurant" ||
//             item.hotelName.toLowerCase() == _selectedRestaurant.toLowerCase();
//         return st && ct && rt;
//       }).toList();
//       _applySort();
//     });
//   }
//
//   void _applySort() {
//     if (_selectedOrderBy == null) return;
//     setState(() {
//       final sorted = List<FoodBeverageModel>.from(_filtered);
//       sorted.sort((a, b) {
//         if (_selectedOrderBy == 'name') {
//           return a.name.toLowerCase().compareTo(b.name.toLowerCase());
//         } else {
//           return a.discountedPrice.compareTo(b.discountedPrice);
//         }
//       });
//       _filtered = _selectedOrder == 'desc' ? sorted.reversed.toList() : sorted;
//     });
//   }
//
//   void _showSortBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (_) {
//         String? selectedOrderBy = _selectedOrderBy;
//         String? selectedOrder = _selectedOrder;
//
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return Stack(
//               alignment: Alignment.topCenter,
//               clipBehavior: Clip.none,
//               children: [
//                 Positioned(
//                   top: -55.h,
//                   child: Material(
//                     color: Colors.transparent,
//                     child: InkWell(
//                       borderRadius: BorderRadius.circular(22.5.r),
//                       onTap: () => Navigator.pop(context),
//                       child: Container(
//                         width: 45.w,
//                         height: 45.h,
//                         decoration: const BoxDecoration(
//                           color: Color(0xFF484640),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Center(
//                           child: Icon(
//                             Icons.close,
//                             color: Colors.white,
//                             size: 16.sp,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SafeArea(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Container(
//                         width: 402.w,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.vertical(
//                             top: Radius.circular(13.r),
//                           ),
//                         ),
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 18.w,
//                           vertical: 15.h,
//                         ),
//                         child: SingleChildScrollView(
//                           physics: const BouncingScrollPhysics(),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Image.asset(
//                                         'assets/images/sort.png',
//                                         width: 18.w,
//                                         height: 18.h,
//                                       ),
//                                       SizedBox(width: 6.w),
//                                       Text(
//                                         "Sort By",
//                                         style: TextStyle(
//                                           fontSize: 12.sp,
//                                           fontWeight: FontWeight.w600,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   InkWell(
//                                     borderRadius: BorderRadius.circular(6.r),
//                                     onTap: () => Navigator.pop(context),
//                                     child: Padding(
//                                       padding: EdgeInsets.all(6.w),
//                                       child: Icon(Icons.close, size: 20.w),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               SizedBox(height: 26.h),
//                               _sortRow(
//                                 title: "Food Name",
//                                 field: "name",
//                                 ascText: "A to Z",
//                                 descText: "Z to A",
//                                 selectedOrderBy: selectedOrderBy,
//                                 selectedOrder: selectedOrder,
//                                 onChange: (by, ord) {
//                                   setModalState(() {
//                                     selectedOrderBy = by;
//                                     selectedOrder = ord;
//                                   });
//                                 },
//                               ),
//                               SizedBox(height: 12.h),
//                               _sortRow(
//                                 title: "Price",
//                                 field: "price",
//                                 ascText: "Low to High",
//                                 descText: "High to Low",
//                                 selectedOrderBy: selectedOrderBy,
//                                 selectedOrder: selectedOrder,
//                                 onChange: (by, ord) {
//                                   setModalState(() {
//                                     selectedOrderBy = by;
//                                     selectedOrder = ord;
//                                   });
//                                 },
//                               ),
//                               SizedBox(height: 20.h),
//                             ],
//                           ),
//                         ),
//                       ),
//                       Container(
//                         width: 402.w,
//                         padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 12.h),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: const [
//                             BoxShadow(
//                               color: Color(0x22000000),
//                               offset: Offset(0, -3),
//                               blurRadius: 6,
//                             ),
//                           ],
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "Selected Sorting",
//                                   style: TextStyle(
//                                     fontSize: 10.sp,
//                                     color: const Color(0xFF90929E),
//                                     fontWeight: FontWeight.w400,
//                                   ),
//                                 ),
//                                 SizedBox(height: 3.h),
//                                 Row(
//                                   children: [
//                                     Text(
//                                       selectedOrderBy == 'name'
//                                           ? "Food Name"
//                                           : selectedOrderBy == 'price'
//                                           ? "Price"
//                                           : "None",
//                                       style: TextStyle(
//                                         fontSize: 11.sp,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                     SizedBox(width: 6.w),
//                                     if (selectedOrderBy != null)
//                                       Text(
//                                         selectedOrder == 'asc'
//                                             ? (selectedOrderBy == 'name'
//                                                   ? "A–Z"
//                                                   : "Low–High")
//                                             : (selectedOrderBy == 'name'
//                                                   ? "Z–A"
//                                                   : "High–Low"),
//                                         style: TextStyle(
//                                           fontSize: 12.sp,
//                                           color: Colors.black.withValues(
//                                             alpha: 0.6,
//                                           ),
//                                         ),
//                                       ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             GestureDetector(
//                               onTap: () {
//                                 setState(() {
//                                   _selectedOrderBy = selectedOrderBy;
//                                   _selectedOrder = selectedOrder;
//                                 });
//                                 _applySort();
//                                 Navigator.pop(context);
//                               },
//                               child: Container(
//                                 height: 34.h,
//                                 padding: EdgeInsets.symmetric(horizontal: 20.w),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFF75985E),
//                                   borderRadius: BorderRadius.circular(6.r),
//                                 ),
//                                 alignment: Alignment.center,
//                                 child: Text(
//                                   "Apply",
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 11.sp,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _sortRow({
//     required String title,
//     required String field,
//     required String ascText,
//     required String descText,
//     required String? selectedOrderBy,
//     required String? selectedOrder,
//     required void Function(String by, String ord) onChange,
//   }) {
//     final isSelected = selectedOrderBy == field;
//     final nextOrder = isSelected
//         ? (selectedOrder == 'asc' ? 'desc' : 'asc')
//         : 'asc';
//
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(8.r),
//         onTap: () => onChange(field, nextOrder),
//         child: Ink(
//           width: 370.w,
//           height: 35.h,
//           padding: EdgeInsets.only(left: 10.w, right: 8.w),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(8.r),
//             border: Border.all(
//               color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
//               width: 1.5,
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: 12.sp,
//                   color: const Color(0xFF121319),
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//               Row(
//                 children: [
//                   Text(
//                     isSelected
//                         ? (selectedOrder == 'desc' ? descText : ascText)
//                         : "",
//                     style: TextStyle(
//                       fontSize: 12.sp,
//                       color: const Color(0xFF90929E),
//                     ),
//                   ),
//                   SizedBox(width: 4.w),
//                   if (isSelected)
//                     Icon(
//                       selectedOrder == 'desc'
//                           ? Icons.arrow_downward_rounded
//                           : Icons.arrow_upward_rounded,
//                       size: 14.sp,
//                       color: const Color(0xFF90929E),
//                     ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _applyUpdate() {
//     for (int i = 0; i < widget.items.length; i++) {
//       final item = widget.items[i];
//       if (_isDynamic && item.selected) {
//         if (isQuantityMode) {
//           item.updateQty(_globalValue.toInt());
//         } else {
//           item.updateDiscount(_globalValue);
//         }
//       } else {
//         final val = int.tryParse(_controllers[i]!.text) ?? 0;
//         if (isQuantityMode) {
//           item.updateQty(val);
//         } else {
//           item.updateDiscount(val.toDouble());
//         }
//       }
//     }
//     Navigator.pop(context, widget.items);
//   }
//
//   void _resetAll() {
//     setState(() {
//       for (int i = 0; i < widget.items.length; i++) {
//         widget.items[i].reset();
//         _controllers[i]!.text = "0";
//       }
//       _selectAll = false;
//     });
//   }
//
//   void _toggleSelectAll() {
//     setState(() {
//       _selectAll = !_selectAll;
//       for (int i = 0; i < widget.items.length; i++) {
//         widget.items[i].selected = _selectAll;
//         if (_isDynamic && _selectAll) {
//           final value = _globalValue.toInt();
//           if (isQuantityMode) {
//             widget.items[i].updateQty(value);
//             _controllers[i]!.text = value.toString();
//           } else {
//             widget.items[i].updateDiscount(_globalValue);
//             _controllers[i]!.text = value.toString();
//           }
//         }
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizingInfo) {
//         final bool isTablet =
//             sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//         return GestureDetector(
//           onTap: () => FocusScope.of(context).unfocus(),
//           behavior: HitTestBehavior.translucent,
//           child: Scaffold(
//             backgroundColor: const Color(0xFFF4F5F4),
//             appBar: PreferredSize(
//               preferredSize: Size.fromHeight(80.h),
//               child: _buildAppBar(isTablet),
//             ),
//             body: Column(
//               children: [
//                 _buildTopFilterSection(isTablet),
//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: 16.w,
//                       vertical: 10.h,
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _buildDynamicCard(isTablet),
//                         SizedBox(height: 8.h),
//                         ...List.generate(
//                           _filtered.length,
//                           (i) => _buildItem(_filtered[i], i, isTablet),
//                         ),
//                         SizedBox(height: 80.h),
//                       ],
//                     ),
//                   ),
//                 ),
//                 _buildBottomButtons(isTablet),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildAppBar(bool isTablet) => Container(
//     decoration: const BoxDecoration(
//       gradient: LinearGradient(
//         colors: [Color(0xFF75985E), Color(0xFF567A3F)],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ),
//     ),
//     child: SafeArea(
//       bottom: false,
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             GestureDetector(
//               onTap: () => Navigator.pop(context),
//               child: Image.asset(
//                 'assets/images/white_back_button.png',
//                 width: isTablet ? 40.w : 33.w,
//                 height: isTablet ? 40.h : 33.h,
//               ),
//             ),
//             Text(
//               "Food & Beverages Management",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 fontSize: isTablet ? 18.sp : 12.5.sp,
//               ),
//             ),
//             SizedBox(width: isTablet ? 40.w : 33.w),
//           ],
//         ),
//       ),
//     ),
//   );
//
//   Widget _buildTopFilterSection(bool isTablet) => Container(
//     child: Column(
//       children: [
//         Container(
//           padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
//
//           decoration: BoxDecoration(color: Colors.white),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   isQuantityMode
//                       ? "Set the quantity for your selected food and beverage items"
//                       : "Set the discount for your selected food and beverage items",
//                   style: TextStyle(
//                     fontSize: isTablet ? 16.sp : 12.sp,
//                     color: const Color(0xFF303030),
//                     fontWeight: FontWeight.w400,
//                     height: 1.4,
//                   ),
//                 ),
//               ),
//               SizedBox(width: 8.w),
//               GestureDetector(
//                 onTap: _showSortBottomSheet,
//                 child: Container(
//                   width: 36.w,
//                   height: 36.h,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(5.r),
//                     border: Border.all(color: const Color(0xFFDCDCDC)),
//                   ),
//                   alignment: Alignment.center,
//                   child: Image.asset(
//                     'assets/images/sort.png',
//                     width: 18.w,
//                     height: 18.h,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: 8.h),
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 10.h),
//           child: Row(
//             children: [
//               // STATUS — short
//               _buildDropdown(
//                 _selectedStatus,
//                 ["By Status", "Active", "Inactive"],
//                 (v) {
//                   setState(() {
//                     _selectedStatus = v!;
//                   });
//                   _applyFilters();
//                 },
//                 width: isTablet ? 160.w : 80.w,
//               ),
//               SizedBox(width: 6.w),
//               // CATEGORY — medium
//               _buildDropdown(
//                 _selectedCategory,
//                 ["By Category", "Burgers", "Snacks", "Beverages"],
//                 (v) {
//                   setState(() {
//                     _selectedCategory = v!;
//                   });
//                   _applyFilters();
//                 },
//                 width: isTablet ? 180.w : 100.w,
//               ),
//               SizedBox(width: 6.w),
//               // RESTAURANT — long
//               _buildDropdown(
//                 _selectedRestaurant,
//                 [
//                   "By Restaurant",
//                   "Grand Inn",
//                   "Blue Orchid",
//                   "Sunrise Suites",
//                   "Green Leaf",
//                 ],
//                 (v) {
//                   setState(() {
//                     _selectedRestaurant = v!;
//                   });
//                   _applyFilters();
//                 },
//                 width: isTablet ? 220.w : 120.w,
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
//
//   Widget _buildDropdown(
//     String value,
//     List<String> items,
//     ValueChanged<String?> onChanged, {
//     required double width,
//   }) {
//     return Container(
//       width: width,
//       height: 25.h,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8.r),
//         border: Border.all(color: const Color(0xFFDCDCDC)),
//       ),
//       padding: EdgeInsets.symmetric(horizontal: 6.w),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton2<String>(
//           isExpanded: true,
//           value: value,
//           onChanged: onChanged,
//           iconStyleData: IconStyleData(
//             icon: Padding(
//               padding: EdgeInsets.only(left: 2.w),
//               child: const Icon(
//                 Icons.keyboard_arrow_down_rounded,
//                 size: 16,
//                 color: Color(0xFF45474C),
//               ),
//             ),
//           ),
//           items: items
//               .map(
//                 (e) => DropdownMenuItem(
//                   value: e,
//                   child: Text(
//                     e,
//                     maxLines: 1,
//                     overflow: TextOverflow.visible,
//                     softWrap: false,
//                     style: TextStyle(
//                       fontSize: 11.sp,
//                       color: const Color(0xFF303030),
//                     ),
//                   ),
//                 ),
//               )
//               .toList(),
//           dropdownStyleData: DropdownStyleData(
//             width: width,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(8.r),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDynamicCard(bool isTablet) => Container(
//     margin: EdgeInsets.only(top: 4.h),
//     padding: EdgeInsets.all(12.w),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(10.r),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withValues(alpha: 0.04),
//           blurRadius: 5,
//           offset: const Offset(0, 2),
//         ),
//       ],
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               isQuantityMode ? "Dynamic Quantity" : "Dynamic Discount",
//               style: TextStyle(
//                 fontSize: isTablet ? 16.sp : 12.sp,
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF121319),
//               ),
//             ),
//             Transform.scale(
//               scale: 0.85,
//               child: Switch(
//                 value: _isDynamic,
//                 onChanged: (v) => setState(() => _isDynamic = v),
//                 activeColor: const Color(0xFF75985E),
//                 activeTrackColor: const Color(0xFFB8D6A2),
//                 inactiveThumbColor: const Color(0xFFE0E0E0),
//                 inactiveTrackColor: const Color(0xFFF2F2F2),
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 6.h),
//         Row(
//           children: [
//             _buildGlobalPercentBox(isTablet),
//             SizedBox(width: 8.w),
//             _buildActionButton("Select All", _toggleSelectAll, isTablet),
//             SizedBox(width: 8.w),
//             _buildActionButton("Reset", _resetAll, isTablet),
//           ],
//         ),
//         SizedBox(height: 6.h),
//         Text(
//           isQuantityMode
//               ? "Apply this quantity to all selected items."
//               : "Apply this discount to all selected items.",
//           style: TextStyle(
//             fontSize: isTablet ? 13.sp : 11.sp,
//             color: const Color(0xFF74777F),
//           ),
//         ),
//       ],
//     ),
//   );
//
//   Widget _buildGlobalPercentBox(bool isTablet) => Container(
//     width: isTablet ? 80.w : 70.w,
//     height: 25.h,
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(6.r),
//       border: Border.all(color: const Color(0xFFDCDCDC)),
//     ),
//     child: Row(
//       children: [
//         SizedBox(
//           width: isTablet ? 50.w : 42.w,
//           child: TextField(
//             controller: _globalCtrl,
//             keyboardType: TextInputType.number,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: isTablet ? 15.sp : 11.sp,
//               fontWeight: FontWeight.w600,
//             ),
//             decoration: const InputDecoration(
//               border: InputBorder.none,
//               isDense: true,
//               contentPadding: EdgeInsets.zero,
//             ),
//             onChanged: (val) {
//               final parsed = int.tryParse(val) ?? 0;
//               int clamped = parsed;
//               if (!isQuantityMode && clamped > 100) clamped = 100;
//               if (clamped < 0) clamped = 0;
//               _globalCtrl.text = clamped.toString();
//               _globalCtrl.selection = TextSelection.fromPosition(
//                 TextPosition(offset: clamped.toString().length),
//               );
//               setState(() => _globalValue = clamped.toDouble());
//               if (_isDynamic) {
//                 for (int i = 0; i < widget.items.length; i++) {
//                   if (widget.items[i].selected) {
//                     isQuantityMode
//                         ? widget.items[i].updateQty(clamped)
//                         : widget.items[i].updateDiscount(clamped.toDouble());
//                   }
//                 }
//               }
//             },
//           ),
//         ),
//         Container(
//           width: isTablet ? 28.w : 24.w,
//           alignment: Alignment.center,
//           child: Text(
//             isQuantityMode ? "Qty" : "%",
//             style: TextStyle(
//               fontSize: isTablet ? 14.sp : 12.sp,
//               fontWeight: FontWeight.w600,
//               color: Colors.black,
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
//
//   Widget _buildActionButton(String text, VoidCallback onTap, bool isTablet) {
//     final isReset = text == "Reset";
//     return Expanded(
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           height: 25.h,
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(6.r),
//             border: Border.all(color: const Color(0xFFDCDCDC)),
//           ),
//           child: isReset
//               ? Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Image.asset(
//                       'assets/images/reset.png',
//                       width: isTablet ? 20.w : 16.w,
//                       height: isTablet ? 20.h : 16.h,
//                     ),
//                     SizedBox(width: 4.w),
//                     Text(
//                       text,
//                       style: TextStyle(
//                         fontSize: isTablet ? 14.sp : 12.sp,
//                         fontWeight: FontWeight.w500,
//                         color: const Color(0xFF303030),
//                       ),
//                     ),
//                   ],
//                 )
//               : Text(
//                   text,
//                   style: TextStyle(
//                     fontSize: isTablet ? 14.sp : 12.sp,
//                     fontWeight: FontWeight.w500,
//                     color: const Color(0xFF303030),
//                   ),
//                 ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildItem(FoodBeverageModel item, int index, bool isTablet) {
//     final hasDiscount = !isQuantityMode && item.discountPercent > 0;
//     final iconPath = isQuantityMode
//         ? 'assets/images/quantity.png'
//         : 'assets/images/discount.png';
//     return Container(
//       margin: EdgeInsets.only(bottom: 8.h),
//       padding: EdgeInsets.all(8.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.04),
//             blurRadius: 5,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Checkbox(
//             value: item.selected,
//             activeColor: const Color(0xFF75985E),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(4.r),
//             ),
//             side: const BorderSide(color: Color(0xFF75985E), width: 1.5),
//             onChanged: (val) {
//               setState(() {
//                 item.selected = val ?? false;
//                 if (_isDynamic && val == true) {
//                   final value = _globalValue.toInt();
//                   isQuantityMode
//                       ? item.updateQty(value)
//                       : item.updateDiscount(_globalValue);
//                   _controllers[index]!.text = value.toString();
//                   _controllers[index]!.selection = TextSelection.fromPosition(
//                     TextPosition(offset: value.toString().length),
//                   );
//                 }
//               });
//             },
//           ),
//           SizedBox(width: 8.w),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(16.r),
//             child: Image.asset(
//               item.imageAsset,
//               width: isTablet ? 90.w : 70.w,
//               height: isTablet ? 90.h : 60.h,
//               fit: BoxFit.cover,
//             ),
//           ),
//           SizedBox(width: 12.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   item.name,
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: isTablet ? 16.sp : 12.sp,
//                     color: const Color(0xFF121319),
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                 ),
//                 SizedBox(height: 3.h),
//                 Text(
//                   item.category,
//                   style: TextStyle(
//                     fontSize: isTablet ? 14.sp : 10.sp,
//                     color: const Color(0xFF74777F),
//                   ),
//                 ),
//                 SizedBox(height: 5.h),
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFE8F5E8),
//                     borderRadius: BorderRadius.circular(10.r),
//                   ),
//                   child: Text(
//                     item.status,
//                     style: TextStyle(
//                       fontSize: isTablet ? 13.sp : 10.sp,
//                       color: const Color(0xFF2E7D32),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 "₹ ${item.discountedPrice.toStringAsFixed(0)}",
//                 style: TextStyle(
//                   color: const Color(0xFF3B7A57),
//                   fontWeight: FontWeight.w700,
//                   fontSize: isTablet ? 16.sp : 12.sp,
//                 ),
//               ),
//               if (hasDiscount)
//                 Text(
//                   "₹ ${item.price.toStringAsFixed(0)}",
//                   style: TextStyle(
//                     fontSize: isTablet ? 13.sp : 11.sp,
//                     color: const Color(0xFF9E9E9E),
//                     decoration: TextDecoration.lineThrough,
//                   ),
//                 ),
//               SizedBox(height: 6.h),
//               Container(
//                 width: isTablet ? 80.w : 70.w,
//                 height: isTablet ? 36.h : 25.h,
//                 decoration: BoxDecoration(
//                   border: Border.all(color: const Color(0xFF2196F3)),
//                   borderRadius: BorderRadius.circular(5.r),
//                 ),
//                 child: Row(
//                   children: [
//                     SizedBox(
//                       width: isTablet ? 54.w : 44.w,
//                       child: TextField(
//                         controller: _controllers[index],
//                         enabled: !_isDynamic,
//                         textAlign: TextAlign.center,
//                         keyboardType: TextInputType.number,
//                         style: TextStyle(
//                           fontSize: isTablet ? 14.sp : 12.sp,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         decoration: const InputDecoration(
//                           border: InputBorder.none,
//                           isDense: true,
//                           contentPadding: EdgeInsets.zero,
//                         ),
//                         onChanged: (val) {
//                           final parsed = int.tryParse(val.trim()) ?? 0;
//                           int clamped = parsed;
//                           if (!isQuantityMode && clamped > 100) clamped = 100;
//                           if (clamped < 0) clamped = 0;
//                           _controllers[index]!.text = clamped.toString();
//                           _controllers[index]!.selection =
//                               TextSelection.fromPosition(
//                                 TextPosition(offset: clamped.toString().length),
//                               );
//                           setState(() {
//                             isQuantityMode
//                                 ? item.updateQty(clamped)
//                                 : item.updateDiscount(clamped.toDouble());
//                           });
//                         },
//                       ),
//                     ),
//                     Container(
//                       width: isTablet ? 24.w : 22.w,
//                       alignment: Alignment.center,
//                       child: Image.asset(
//                         iconPath,
//                         width: isTablet ? 16.w : 14.w,
//                         height: isTablet ? 16.h : 14.h,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBottomButtons(bool isTablet) => Container(
//     padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withValues(alpha: 0.08),
//           blurRadius: 8,
//           offset: const Offset(0, -2),
//         ),
//       ],
//     ),
//     child: SafeArea(
//       child: Row(
//         children: [
//           Expanded(
//             child: SizedBox(
//               height: isTablet ? 40.h : 34.h, // FIXED HERE
//               child: OutlinedButton(
//                 onPressed: () => Navigator.pop(context),
//                 style: OutlinedButton.styleFrom(
//                   padding: EdgeInsets.symmetric(horizontal: 10.w),
//                   side: const BorderSide(color: Color(0xFFBDBDBD)),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8.r),
//                   ),
//                 ),
//                 child: Text(
//                   "Cancel",
//                   style: TextStyle(
//                     color: Colors.black,
//                     fontSize: isTablet ? 16.sp : 12.sp,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(width: 10.w),
//           Expanded(
//             child: SizedBox(
//               height: isTablet ? 40.h : 34.h, // FIXED HERE
//               child: ElevatedButton(
//                 onPressed: _applyUpdate,
//                 style: ElevatedButton.styleFrom(
//                   padding: EdgeInsets.symmetric(horizontal: 10.w),
//                   backgroundColor: const Color(0xFF75985E),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(6.r),
//                   ),
//                 ),
//                 child: Text(
//                   "Update",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: isTablet ? 16.sp : 12.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
