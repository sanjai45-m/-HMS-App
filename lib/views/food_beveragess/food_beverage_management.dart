// import 'dart:async';
//
// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:responsive_builder/responsive_builder.dart';
// import 'package:shimmer/shimmer.dart';
//
// import '../../models/food_beverage/food_beverage_model.dart';
// import '../../widgets/food_beverage/food_beverage_card.dart';
// import 'food_beverage_assign_page.dart';
// import 'new_food_beverage.dart';
//
// class _DatedFoodItem {
//   final String date;
//   final FoodBeverageModel item;
//
//   _DatedFoodItem({required this.date, required this.item});
// }
//
// class FoodBeverageManagementScreen extends StatefulWidget {
//   const FoodBeverageManagementScreen({super.key});
//
//   @override
//   State<FoodBeverageManagementScreen> createState() =>
//       _FoodBeverageManagementScreenState();
// }
//
// class _FoodBeverageManagementScreenState
//     extends State<FoodBeverageManagementScreen> {
//   static const String kBurgerImg = 'assets/images/sample.png';
//   static const String kHotelImg = 'assets/images/hotel.png';
//
//   String? _selectedStatus;
//   String? _selectedRestaurant;
//   bool _isSearching = false;
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _searchFocusNode = FocusNode();
//   Timer? _debounceTimer;
//   String? _selectedOrderBy;
//   String? _selectedOrder;
//
//   bool _isAddMenuOpen = false;
//
//   bool _isInitialLoading = true;
//   bool _isLoadMore = false;
//   bool _hasMore = true;
//   final ScrollController _scrollController = ScrollController();
//
//   final Map<String, List<FoodBeverageModel>> _allItemsByDate = {
//     "28 Oct 2025": [
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Cheese Burgers",
//         category: "Burgers",
//         price: 250,
//         hotelName: "Grand Inn",
//         status: "Active",
//         discountPercent: 0,
//         quantity: 8,
//       ),
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Veg Burgers",
//         category: "Burgers",
//         price: 220,
//         hotelName: "Grand Inn",
//         status: "Active",
//         discountPercent: 10,
//         quantity: 5,
//       )..updateDiscount(10),
//     ],
//     "29 Oct 2025": [
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Cheese Burgers",
//         category: "Burgers",
//         price: 250,
//         hotelName: "Blue Orchid",
//         status: "Active",
//         discountPercent: 0,
//         quantity: 8,
//       ),
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Paneer Burger",
//         category: "Burgers",
//         price: 260,
//         hotelName: "Blue Orchid",
//         status: "Inactive",
//         discountPercent: 5,
//         quantity: 6,
//       )..updateDiscount(5),
//     ],
//     "30 Oct 2025": [
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Cheese Burgers",
//         category: "Burgers",
//         price: 250,
//         hotelName: "Sunrise Suites",
//         status: "Inactive",
//         discountPercent: 0,
//         quantity: 10,
//       ),
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Double Patty Burger",
//         category: "Burgers",
//         price: 290,
//         hotelName: "Sunrise Suites",
//         status: "Active",
//         discountPercent: 15,
//         quantity: 3,
//       )..updateDiscount(15),
//     ],
//     "31 Oct 2025": [
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Cheese Burgers",
//         category: "Burgers",
//         price: 250,
//         hotelName: "Green Leaf",
//         status: "Active",
//         discountPercent: 0,
//         quantity: 8,
//       ),
//       FoodBeverageModel(
//         imageAsset: kBurgerImg,
//         name: "Spicy Burger",
//         category: "Burgers",
//         price: 270,
//         hotelName: "Green Leaf",
//         status: "Inactive",
//         discountPercent: 12,
//         quantity: 4,
//       )..updateDiscount(12),
//     ],
//   };
//
//   Map<String, List<FoodBeverageModel>> _displayItemsByDate = {};
//
//   @override
//   void initState() {
//     super.initState();
//     _setupSearchListener();
//     _setupScrollListener();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       await Future.delayed(const Duration(milliseconds: 600));
//       if (mounted) {
//         setState(() => _isInitialLoading = false);
//         _applyAllFilters();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _debounceTimer?.cancel();
//     _searchController.dispose();
//     _searchFocusNode.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   void _setupSearchListener() {
//     _searchController.addListener(() {
//       if (_searchController.text.isNotEmpty) {
//         _debounceSearch();
//       } else {
//         _debounceTimer?.cancel();
//         _resetSearch();
//       }
//     });
//   }
//
//   void _setupScrollListener() {
//     _scrollController.addListener(() {
//       if (_scrollController.position.pixels ==
//               _scrollController.position.maxScrollExtent &&
//           !_isLoadMore &&
//           _hasMore) {
//         _loadMoreData();
//       }
//     });
//   }
//
//   void _debounceSearch() {
//     _debounceTimer?.cancel();
//     _debounceTimer = Timer(const Duration(milliseconds: 450), _applyAllFilters);
//   }
//
//   void _resetSearch() => _applyAllFilters();
//
//   void _toggleSearch() {
//     setState(() {
//       _isSearching = !_isSearching;
//       if (!_isSearching) {
//         _searchController.clear();
//         _searchFocusNode.unfocus();
//         _resetSearch();
//       } else {
//         _searchFocusNode.requestFocus();
//       }
//     });
//   }
//
//   void _loadMoreData() async {
//     setState(() => _isLoadMore = true);
//     await Future.delayed(const Duration(milliseconds: 700));
//     if (mounted) {
//       final more = <String, List<FoodBeverageModel>>{};
//       _allItemsByDate.addAll(more);
//       _applyAllFilters();
//       setState(() {
//         _isLoadMore = false;
//         _hasMore = false;
//       });
//     }
//   }
//
//   void _applyAllFilters() {
//     // 1. Flatten + keep the date with each item
//     List<_DatedFoodItem> allItems = _allItemsByDate.entries
//         .expand(
//           (e) => e.value.map((it) => _DatedFoodItem(date: e.key, item: it)),
//         )
//         .toList();
//
//     // 2. Status filter
//     if (_selectedStatus != null &&
//         _selectedStatus!.isNotEmpty &&
//         _selectedStatus != "By Status") {
//       allItems = allItems
//           .where(
//             (e) =>
//                 (e.item.status).toLowerCase() == _selectedStatus!.toLowerCase(),
//           )
//           .toList();
//     }
//
//     // 3. Restaurant filter (hotelName)
//     if (_selectedRestaurant != null &&
//         _selectedRestaurant!.isNotEmpty &&
//         _selectedRestaurant != "By Restaurant") {
//       allItems = allItems
//           .where(
//             (e) =>
//                 (e.item.hotelName).toLowerCase() ==
//                 _selectedRestaurant!.toLowerCase(),
//           )
//           .toList();
//     }
//
//     // 4. Search (by food name + restaurant)
//     if (_searchController.text.isNotEmpty) {
//       final q = _searchController.text.toLowerCase();
//       allItems = allItems
//           .where(
//             (e) =>
//                 e.item.name.toLowerCase().contains(q) ||
//                 e.item.hotelName.toLowerCase().contains(q),
//           )
//           .toList();
//     }
//
//     // 5. Group by date (for fallback & per-date sorting)
//     final Map<String, List<FoodBeverageModel>> grouped = {};
//     for (final di in allItems) {
//       grouped.putIfAbsent(di.date, () => []).add(di.item);
//     }
//
//     // 6. Sorting
//     if (_selectedOrderBy == null) {
//       // Default: sort by date (created date style)
//       allItems.sort((a, b) => _parseDate(a.date).compareTo(_parseDate(b.date)));
//       if (_selectedOrder == 'desc') {
//         allItems = allItems.reversed.toList();
//       }
//
//       final Map<String, List<FoodBeverageModel>> byDateOrdered = {};
//       for (final di in allItems) {
//         byDateOrdered.putIfAbsent(di.date, () => []).add(di.item);
//       }
//       setState(() => _displayItemsByDate = byDateOrdered);
//       return;
//     }
//
//     if (_selectedOrderBy == 'foodName' ||
//         _selectedOrderBy == 'categoryName' ||
//         _selectedOrderBy == 'price') {
//       final Map<String, List<FoodBeverageModel>> byDateSorted = {};
//       grouped.forEach((date, items) {
//         var sortedItems = [...items];
//         sortedItems.sort((a, b) {
//           switch (_selectedOrderBy) {
//             case 'foodName':
//               return a.name.toLowerCase().compareTo(b.name.toLowerCase());
//             case 'categoryName':
//               return a.category.toLowerCase().compareTo(
//                 b.category.toLowerCase(),
//               );
//             case 'price':
//               return a.price.compareTo(b.price);
//             default:
//               return 0;
//           }
//         });
//         if (_selectedOrder == 'desc') {
//           sortedItems = sortedItems.reversed.toList();
//         }
//         byDateSorted[date] = sortedItems;
//       });
//
//       // Preserve original date order
//       final Map<String, List<FoodBeverageModel>> preserve = {};
//       for (final date in _allItemsByDate.keys) {
//         if (byDateSorted.containsKey(date)) {
//           preserve[date] = byDateSorted[date]!;
//         }
//       }
//       setState(() => _displayItemsByDate = preserve);
//       return;
//     }
//
//     // fallback – no sorting, only filters
//     setState(() => _displayItemsByDate = grouped);
//   }
//
//   DateTime _parseDate(String date) {
//     final parts = date.split(" ");
//     const months = [
//       "Jan",
//       "Feb",
//       "Mar",
//       "Apr",
//       "May",
//       "Jun",
//       "Jul",
//       "Aug",
//       "Sep",
//       "Oct",
//       "Nov",
//       "Dec",
//     ];
//     final day = int.parse(parts[0]);
//     final month = months.indexOf(parts[1]) + 1;
//     final year = int.parse(parts[2]);
//     return DateTime(year, month, day);
//   }
//
//   List<FoodBeverageModel> _getAllItemsForAssign() {
//     final source = _displayItemsByDate.isNotEmpty
//         ? _displayItemsByDate
//         : _allItemsByDate;
//     return source.values.expand((list) => list).toList();
//   }
//
//   Widget _buildShimmerLoading() {
//     return ListView.builder(
//       padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
//       physics: const BouncingScrollPhysics(),
//       itemCount: 6,
//       itemBuilder: (context, index) {
//         return Padding(
//           padding: EdgeInsets.only(bottom: 10.h),
//           child: Shimmer.fromColors(
//             baseColor: Colors.grey.shade300,
//             highlightColor: Colors.grey.shade100,
//             child: Container(
//               width: 382.w,
//               height: 106.h, // match FoodBeverageCard height
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12.r),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.04),
//                     blurRadius: 25,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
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
//                       // TOP WHITE AREA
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
//                               // Header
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
//                                           fontSize: 14.sp,
//                                           fontWeight: FontWeight.w600,
//                                           color: Colors.black,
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
//                                 field: "foodName",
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
//                                 title: "Category Name",
//                                 field: "categoryName",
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
//                       // FIXED BOTTOM BAR
//                       Container(
//                         width: 402.w,
//                         padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 12.h),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.zero,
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
//                             // Selected Sorting
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "Selected Sorting",
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     color: const Color(0xFF90929E),
//                                     fontWeight: FontWeight.w400,
//                                   ),
//                                 ),
//                                 SizedBox(height: 3.h),
//                                 Row(
//                                   children: [
//                                     Text(
//                                       selectedOrderBy == 'foodName'
//                                           ? "Food Name"
//                                           : selectedOrderBy == 'categoryName'
//                                           ? "Category Name"
//                                           : selectedOrderBy == 'price'
//                                           ? "Price"
//                                           : "None",
//                                       style: TextStyle(
//                                         fontSize: 13.sp,
//                                         color: Colors.black,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                     SizedBox(width: 6.w),
//                                     if (selectedOrderBy != null &&
//                                         selectedOrder != null)
//                                       Text(
//                                         () {
//                                           if (selectedOrderBy == 'foodName' ||
//                                               selectedOrderBy ==
//                                                   'categoryName') {
//                                             return selectedOrder == 'asc'
//                                                 ? "A–Z"
//                                                 : "Z–A";
//                                           } else if (selectedOrderBy ==
//                                               'price') {
//                                             return selectedOrder == 'asc'
//                                                 ? "Low–High"
//                                                 : "High–Low";
//                                           }
//                                           return "";
//                                         }(),
//                                         style: TextStyle(
//                                           fontSize: 12.sp,
//                                           color: Colors.black.withOpacity(0.6),
//                                           fontWeight: FontWeight.w400,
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
//                                 _applyAllFilters();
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
//                                     fontSize: 13.sp,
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
//           height: 30.h,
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
//                       fontWeight: FontWeight.w400,
//                       color: const Color(0xFF90929E),
//                       height: 1.1,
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
//   // ───────────── MAIN BUILD ─────────────
//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveBuilder(
//       builder: (context, sizingInfo) {
//         final bool isTablet =
//             sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//
//         final TextStyle ddHint = TextStyle(
//           fontSize: 11.sp,
//           color: const Color(0xFF121319),
//           fontWeight: FontWeight.w400,
//         );
//         final TextStyle ddItem = TextStyle(
//           fontSize: 11.sp,
//           color: const Color(0xFF121319),
//           fontWeight: FontWeight.w400,
//         );
//
//         return Scaffold(
//           backgroundColor: const Color(0xFFF4F5F4),
//           resizeToAvoidBottomInset: false,
//           appBar: PreferredSize(
//             preferredSize: Size.fromHeight(80.h),
//             child: Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF75985E), Color(0xFF567A3F)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               child: SafeArea(
//                 bottom: false,
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 16.w,
//                     vertical: 10.h,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       GestureDetector(
//                         onTap: () => _isSearching
//                             ? _toggleSearch()
//                             : Navigator.canPop(context)
//                             ? Navigator.pop(context)
//                             : null,
//                         child: Image.asset(
//                           'assets/images/white_back_button.png',
//                           width: 33.w,
//                           height: 33.h,
//                         ),
//                       ),
//                       Expanded(
//                         child: AnimatedSwitcher(
//                           duration: const Duration(milliseconds: 250),
//                           transitionBuilder: (child, animation) =>
//                               FadeTransition(opacity: animation, child: child),
//                           child: _isSearching
//                               ? Container(
//                                   key: const ValueKey('search'),
//                                   height: 30.h,
//                                   margin: EdgeInsets.symmetric(
//                                     horizontal: 10.w,
//                                   ),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 10.w,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: Colors.white.withOpacity(0.2),
//                                     borderRadius: BorderRadius.circular(8.r),
//                                   ),
//                                   child: TextField(
//                                     controller: _searchController,
//                                     focusNode: _searchFocusNode,
//                                     autofocus: true,
//                                     cursorColor: Colors.white,
//                                     textAlign: TextAlign.center,
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 14.sp,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                     decoration: InputDecoration(
//                                       hintText: "Search Food & Beverage",
//                                       hintStyle: TextStyle(
//                                         color: Colors.white70,
//                                         fontSize: 13.sp,
//                                       ),
//                                       border: InputBorder.none,
//                                       isDense: true,
//                                       contentPadding: EdgeInsets.symmetric(
//                                         vertical: 8.h,
//                                       ),
//                                       suffixIcon:
//                                           _searchController.text.isNotEmpty
//                                           ? GestureDetector(
//                                               onTap: () {
//                                                 _searchController.clear();
//                                                 _resetSearch();
//                                               },
//                                               child: const Icon(
//                                                 Icons.close,
//                                                 color: Colors.white,
//                                                 size: 18,
//                                               ),
//                                             )
//                                           : null,
//                                     ),
//                                   ),
//                                 )
//                               : Text(
//                                   "Food & Beverage Management",
//                                   key: const ValueKey('title'),
//                                   textAlign: TextAlign.center,
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 12.sp,
//                                   ),
//                                 ),
//                         ),
//                       ),
//                       GestureDetector(
//                         onTap: _toggleSearch,
//                         child: Image.asset(
//                           'assets/images/header_search.png',
//                           width: 33.w,
//                           height: 33.h,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           body: GestureDetector(
//             onTap: () {
//               if (_isSearching) {
//                 _toggleSearch();
//                 FocusScope.of(context).unfocus();
//               }
//             },
//             behavior: HitTestBehavior.translucent,
//             child: Stack(
//               children: [
//                 RefreshIndicator(
//                   onRefresh: () async {
//                     setState(() {
//                       _isInitialLoading = true;
//                       _hasMore = true;
//                     });
//                     await Future.delayed(const Duration(milliseconds: 600));
//                     if (mounted) {
//                       setState(() {
//                         _isInitialLoading = false;
//                         _applyAllFilters();
//                       });
//                     }
//                   },
//                   child: Column(
//                     children: [
//                       // Filters
//                       Container(
//                         color: Colors.white,
//                         padding: EdgeInsets.fromLTRB(15.w, 12.h, 15.w, 10.h),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Expanded(
//                                   child: Text(
//                                     "Add, edit, and organize your restaurant’s food and beverages for a seamless dining experience.",
//                                     style: TextStyle(
//                                       fontSize: 12.sp,
//                                       color: const Color(0xFF303030),
//                                       fontWeight: FontWeight.w400,
//                                     ),
//                                   ),
//                                 ),
//                                 GestureDetector(
//                                   onTap: _showSortBottomSheet,
//                                   child: Container(
//                                     height: 25.h,
//                                     width: 30.w,
//                                     decoration: BoxDecoration(
//                                       borderRadius: BorderRadius.circular(5.r),
//                                       border: Border.all(
//                                         color: const Color(0xFFEDEDED),
//                                       ),
//                                     ),
//                                     padding: EdgeInsets.all(6.w),
//                                     child: Image.asset(
//                                       'assets/images/sort.png',
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 10.h),
//
//                             // Dropdowns
//                             Row(
//                               children: [
//                                 // By Status
//                                 SizedBox(
//                                   height: 25.h,
//                                   child: DropdownButtonHideUnderline(
//                                     child: DropdownButton2<String>(
//                                       isExpanded: true,
//                                       value: _selectedStatus,
//                                       hint: Text("By Status", style: ddHint),
//                                       selectedItemBuilder: (context) {
//                                         return [
//                                               "By Status",
//                                               "Active",
//                                               "Inactive",
//                                             ]
//                                             .map(
//                                               (item) => Align(
//                                                 alignment: Alignment.centerLeft,
//                                                 child: Text(
//                                                   item,
//                                                   overflow:
//                                                       TextOverflow.ellipsis,
//                                                   style: ddItem,
//                                                 ),
//                                               ),
//                                             )
//                                             .toList();
//                                       },
//                                       items: [
//                                         DropdownMenuItem(
//                                           value: "By Status",
//                                           child: Text(
//                                             "By Status",
//                                             style: ddItem,
//                                           ),
//                                         ),
//                                         DropdownMenuItem(
//                                           value: "Active",
//                                           child: Text("Active", style: ddItem),
//                                         ),
//                                         DropdownMenuItem(
//                                           value: "Inactive",
//                                           child: Text(
//                                             "Inactive",
//                                             style: ddItem,
//                                           ),
//                                         ),
//                                       ],
//                                       onChanged: (v) {
//                                         setState(() => _selectedStatus = v);
//                                         _applyAllFilters();
//                                       },
//                                       buttonStyleData: ButtonStyleData(
//                                         height: 30.h,
//                                         width: 98.w,
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 10.w,
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: const Color(0xFFF9F9F9),
//                                           borderRadius: BorderRadius.circular(
//                                             8.r,
//                                           ),
//                                           border: Border.all(
//                                             color: const Color(0xFFE3E3E3),
//                                             width: 1,
//                                           ),
//                                         ),
//                                       ),
//                                       iconStyleData: IconStyleData(
//                                         icon: Icon(
//                                           Icons.keyboard_arrow_down_rounded,
//                                           size: 18.sp,
//                                           color: const Color(0xFF707070),
//                                         ),
//                                       ),
//                                       dropdownStyleData: DropdownStyleData(
//                                         maxHeight: 180.h,
//                                         decoration: BoxDecoration(
//                                           color: Colors.white,
//                                           borderRadius: BorderRadius.circular(
//                                             8.r,
//                                           ),
//                                           border: Border.all(
//                                             color: const Color(0xFFE3E3E3),
//                                             width: 1,
//                                           ),
//                                         ),
//                                       ),
//                                       menuItemStyleData: MenuItemStyleData(
//                                         height: 36.h,
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 10.w,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 8.w),
//
//                                 // By Restaurant
//                                 SizedBox(
//                                   height: 25.h,
//                                   child: DropdownButtonHideUnderline(
//                                     child: DropdownButton2<String>(
//                                       isExpanded: true,
//                                       value: _selectedRestaurant,
//                                       hint: Text(
//                                         "By Restaurant",
//                                         style: ddHint,
//                                       ),
//                                       selectedItemBuilder: (context) {
//                                         final items = [
//                                           "By Restaurant",
//                                           "Grand Inn",
//                                           "Blue Orchid",
//                                           "Sunrise Suites",
//                                           "Green Leaf",
//                                         ];
//                                         return items
//                                             .map(
//                                               (item) => Align(
//                                                 alignment: Alignment.centerLeft,
//                                                 child: Text(
//                                                   item,
//                                                   overflow:
//                                                       TextOverflow.ellipsis,
//                                                   style: ddItem,
//                                                 ),
//                                               ),
//                                             )
//                                             .toList();
//                                       },
//                                       items: [
//                                         DropdownMenuItem(
//                                           value: "By Restaurant",
//                                           child: Text(
//                                             "By Restaurant",
//                                             style: ddItem,
//                                           ),
//                                         ),
//                                         DropdownMenuItem(
//                                           value: "Grand Inn",
//                                           child: Text(
//                                             "Grand Inn",
//                                             style: ddItem,
//                                           ),
//                                         ),
//                                         DropdownMenuItem(
//                                           value: "Blue Orchid",
//                                           child: Text(
//                                             "Blue Orchid",
//                                             style: ddItem,
//                                           ),
//                                         ),
//                                         DropdownMenuItem(
//                                           value: "Sunrise Suites",
//                                           child: Text(
//                                             "Sunrise Suites",
//                                             style: ddItem,
//                                           ),
//                                         ),
//                                         DropdownMenuItem(
//                                           value: "Green Leaf",
//                                           child: Text(
//                                             "Green Leaf",
//                                             style: ddItem,
//                                           ),
//                                         ),
//                                       ],
//                                       onChanged: (v) {
//                                         setState(() => _selectedRestaurant = v);
//                                         _applyAllFilters();
//                                       },
//                                       buttonStyleData: ButtonStyleData(
//                                         height: 30.h,
//                                         width: 126.w,
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 10.w,
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: const Color(0xFFF9F9F9),
//                                           borderRadius: BorderRadius.circular(
//                                             8.r,
//                                           ),
//                                           border: Border.all(
//                                             color: const Color(0xFFE3E3E3),
//                                             width: 1,
//                                           ),
//                                         ),
//                                       ),
//                                       iconStyleData: IconStyleData(
//                                         icon: Icon(
//                                           Icons.keyboard_arrow_down_rounded,
//                                           size: 18.sp,
//                                           color: const Color(0xFF707070),
//                                         ),
//                                       ),
//                                       dropdownStyleData: DropdownStyleData(
//                                         maxHeight: 180.h,
//                                         decoration: BoxDecoration(
//                                           color: Colors.white,
//                                           borderRadius: BorderRadius.circular(
//                                             8.r,
//                                           ),
//                                           border: Border.all(
//                                             color: const Color(0xFFE3E3E3),
//                                             width: 1,
//                                           ),
//                                         ),
//                                       ),
//                                       menuItemStyleData: MenuItemStyleData(
//                                         height: 36.h,
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 10.w,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       // ─────── LIST / SHIMMER / EMPTY ───────
//                       Expanded(
//                         child: _isInitialLoading
//                             ? _buildShimmerLoading()
//                             : _displayItemsByDate.isEmpty
//                             ? _emptyStateWidget(
//                                 "No Food / Beverage Items Have Been Created",
//                               )
//                             : ListView.builder(
//                                 controller: _scrollController,
//                                 padding: EdgeInsets.fromLTRB(
//                                   15.w,
//                                   10.h,
//                                   15.w,
//                                   90.h,
//                                 ),
//                                 itemCount:
//                                     _displayItemsByDate.entries.length +
//                                     (_isLoadMore ? 1 : 0),
//                                 itemBuilder: (context, index) {
//                                   if (_isLoadMore &&
//                                       index ==
//                                           _displayItemsByDate.entries.length) {
//                                     return _buildLoadMoreIndicator();
//                                   }
//
//                                   final entry = _displayItemsByDate.entries
//                                       .elementAt(index);
//
//                                   return Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       // Date header
//                                       Padding(
//                                         padding: EdgeInsets.only(
//                                           bottom: 6.h,
//                                           top: 10.h,
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             Image.asset(
//                                               'assets/images/calender.png',
//                                               width: 16.w,
//                                               height: 16.h,
//                                             ),
//                                             SizedBox(width: 6.w),
//                                             Text(
//                                               entry.key,
//                                               style: TextStyle(
//                                                 fontSize: 13.sp,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF444444),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       // Cards
//                                       ...entry.value.map(
//                                         (item) => FoodBeverageCard(item: item),
//                                       ),
//                                     ],
//                                   );
//                                 },
//                               ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // ─────── BOTTOM ACTION BUTTON + MENU ───────
//                 Positioned(
//                   left: 0,
//                   right: 0,
//                   bottom: 0,
//                   child: SafeArea(
//                     child: Padding(
//                       padding: EdgeInsets.only(bottom: 20.h),
//                       child: Center(
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             if (_isAddMenuOpen)
//                               Container(
//                                 margin: EdgeInsets.only(bottom: 10.h),
//                                 width: isTablet ? 320.w : 260.w,
//                                 padding: EdgeInsets.symmetric(vertical: 10.h),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(12.r),
//                                   boxShadow: const [
//                                     BoxShadow(
//                                       color: Color(0x9575985E),
//                                       blurRadius: 30,
//                                       offset: Offset(0, 4),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     InkWell(
//                                       onTap: () {
//                                         setState(() => _isAddMenuOpen = false);
//                                         Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (_) =>
//                                                 FoodBeverageAssignPage(
//                                                   title:
//                                                       'Assign F&B Quantities',
//                                                   items:
//                                                       _getAllItemsForAssign(),
//                                                 ),
//                                           ),
//                                         );
//                                       },
//                                       child: Padding(
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 16.w,
//                                           vertical: 5.h,
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             Image.asset(
//                                               'assets/images/quantity.png',
//                                               width: 22.w,
//                                               height: 22.h,
//                                             ),
//                                             SizedBox(width: 10.w),
//                                             Expanded(
//                                               child: Text(
//                                                 'Assign F&B Quantities',
//                                                 style: TextStyle(
//                                                   fontSize: isTablet
//                                                       ? 14.sp
//                                                       : 12.sp,
//                                                   fontWeight: FontWeight.w500,
//                                                   color: const Color(
//                                                     0xFF222222,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                     InkWell(
//                                       onTap: () {
//                                         setState(() => _isAddMenuOpen = false);
//                                         Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (_) =>
//                                                 FoodBeverageAssignPage(
//                                                   title: 'Assign Discount',
//                                                   items:
//                                                       _getAllItemsForAssign(),
//                                                 ),
//                                           ),
//                                         );
//                                       },
//                                       child: Padding(
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 16.w,
//                                           vertical: 5.h,
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             Image.asset(
//                                               'assets/images/discount.png',
//                                               width: 22.w,
//                                               height: 22.h,
//                                             ),
//                                             SizedBox(width: 10.w),
//                                             Expanded(
//                                               child: Text(
//                                                 'Assign Discount',
//                                                 style: TextStyle(
//                                                   fontSize: isTablet
//                                                       ? 14.sp
//                                                       : 12.sp,
//                                                   fontWeight: FontWeight.w500,
//                                                   color: const Color(
//                                                     0xFF222222,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 // main green button
//                                 Material(
//                                   color: Colors.transparent,
//                                   child: InkWell(
//                                     borderRadius: BorderRadius.circular(5.r),
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (_) =>
//                                               const NewFoodBeverageScreen(),
//                                         ),
//                                       );
//                                     },
//                                     child: Ink(
//                                       width: isTablet ? 240.w : 200.w,
//                                       height: isTablet ? 45.h : 30.h,
//                                       decoration: BoxDecoration(
//                                         color: const Color(0xFF75985E),
//                                         borderRadius: BorderRadius.circular(
//                                           5.r,
//                                         ),
//                                         boxShadow: const [
//                                           BoxShadow(
//                                             color: Color(0x9575985E),
//                                             blurRadius: 30,
//                                             offset: Offset(0, 4),
//                                             spreadRadius: 0,
//                                           ),
//                                         ],
//                                       ),
//                                       child: Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         children: [
//                                           CircleAvatar(
//                                             radius: isTablet ? 9.r : 8.r,
//                                             backgroundColor: Colors.white,
//                                             child: Icon(
//                                               Icons.add,
//                                               size: isTablet ? 14.sp : 12.sp,
//                                               color: const Color(0xFF75985E),
//                                             ),
//                                           ),
//                                           SizedBox(width: 6.w),
//                                           Text(
//                                             "Add Food & Beverages",
//                                             style: TextStyle(
//                                               fontSize: isTablet
//                                                   ? 15.sp
//                                                   : 12.sp,
//                                               fontWeight: FontWeight.w500,
//                                               color: Colors.white,
//                                               height: 1.0,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 8.w),
//                                 // arrow button (with up/down asset)
//                                 GestureDetector(
//                                   onTap: () {
//                                     setState(() {
//                                       _isAddMenuOpen = !_isAddMenuOpen;
//                                     });
//                                   },
//                                   child: Container(
//                                     width: isTablet ? 45.w : 40.w,
//                                     height: isTablet ? 45.h : 30.h,
//                                     decoration: BoxDecoration(
//                                       color: Colors.white,
//                                       borderRadius: BorderRadius.circular(6.r),
//                                       boxShadow: const [
//                                         BoxShadow(
//                                           color: Color(0x9575985E),
//                                           blurRadius: 30,
//                                           offset: Offset(0, 4),
//                                         ),
//                                       ],
//                                     ),
//                                     child: Center(
//                                       child: Image.asset(
//                                         _isAddMenuOpen
//                                             ? 'assets/images/down.png'
//                                             : 'assets/images/up.png',
//                                         width: isTablet ? 18.w : 12.w,
//                                         height: isTablet ? 18.h : 12.h,
//                                         fit: BoxFit.contain,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ───────────── EMPTY STATE (interactive) ─────────────
//   Widget _emptyStateWidget(String message) {
//     return Padding(
//       padding: EdgeInsets.only(top: 60.h, bottom: 180.h),
//       child: Align(
//         alignment: Alignment.center,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Image.asset(
//               'assets/images/empty_foodbeverage.png',
//               width: 237.w,
//               height: 237.h,
//               fit: BoxFit.contain,
//             ),
//             SizedBox(height: 5.h),
//             SizedBox(
//               width: 320.w,
//               child: Column(
//                 children: [
//                   Text(
//                     message,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 13.sp,
//                       fontWeight: FontWeight.w600,
//                       letterSpacing: 0.3,
//                       height: 1.5,
//                       color: Colors.black,
//                     ),
//                   ),
//                   SizedBox(height: 5.h),
//                   Text(
//                     'No food or beverage items yet. Add items to start building your menu.',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 11.sp,
//                       fontWeight: FontWeight.w500,
//                       letterSpacing: 0.3,
//                       height: 1.4,
//                       color: const Color(0xff606A77),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ───────────── LOAD MORE INDICATOR ─────────────
//   Widget _buildLoadMoreIndicator() {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 16.h),
//       child: const Center(
//         child: CircularProgressIndicator(
//           strokeWidth: 2,
//           valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
//         ),
//       ),
//     );
//   }
// }
