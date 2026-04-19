// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
// import 'package:provider/provider.dart';
//
// import '../../providers/amenity/amenity_provider.dart';
//
// class RoomTypeWidgets {
//   void _openRoomAmenitiesSheet() {
//     final Set<String> tempSelected = _selectedRoomAmenities.toSet();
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
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 8,
//                   offset: const Offset(0, -2),
//                 ),
//               ],
//             ),
//             child: Consumer<AmenityProvider>(
//               builder: (context, amenityProvider, child) {
//                 final amenities = amenityProvider.amenities;
//                 List<dynamic> filteredAmenities = List.from(amenities);
//                 final isLoading = amenityProvider.isLoading;
//
//                 return StatefulBuilder(
//                   builder: (context, setSheetState) {
//                     void filterAmenities(String query) {
//                       setSheetState(() {
//                         if (query.isEmpty) {
//                           filteredAmenities = List.from(amenities);
//                         } else {
//                           filteredAmenities = amenities
//                               .where(
//                                 (amenity) => amenity.amenityName
//                                     .toLowerCase()
//                                     .contains(query.toLowerCase()),
//                               )
//                               .toList();
//                         }
//                       });
//                     }
//
//                     return SingleChildScrollView(
//                       child: Padding(
//                         padding: EdgeInsets.only(
//                           bottom: MediaQuery.of(context).viewInsets.bottom,
//                         ),
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             // handle bar
//                             Container(
//                               margin: EdgeInsets.symmetric(vertical: 10.h),
//                               width: 45.w,
//                               height: 5.h,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey.shade300,
//                                 borderRadius: BorderRadius.circular(3.r),
//                               ),
//                             ),
//
//                             // header
//                             Padding(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 16.w,
//                                 vertical: 6.h,
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     "Select Room Amenities",
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.w600,
//                                       fontSize: 14.sp,
//                                       color: const Color(0xFF2D2D2D),
//                                     ),
//                                   ),
//                                   GestureDetector(
//                                     onTap: () => Navigator.pop(context),
//                                     child: const Icon(Icons.close, size: 20),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             Divider(height: 1.h, color: Colors.grey.shade200),
//
//                             // Search Field and Select All in same row with proper alignment
//                             Padding(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 16.w,
//                                 vertical: 8.h, // Reduced vertical padding
//                               ),
//                               child: Row(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//                                   Expanded(
//                                     child: Container(
//                                       height: 34.h, // Reduced height
//                                       child: TextField(
//                                         controller: _searchController,
//                                         onChanged: filterAmenities,
//                                         decoration: InputDecoration(
//                                           hintText: 'Search for amenities...',
//                                           hintStyle: TextStyle(
//                                             fontSize: 12.sp, // Smaller font
//                                             color: Colors.grey.shade500,
//                                           ),
//                                           prefixIcon: Icon(
//                                             Icons.search,
//                                             size: 18.w, // Smaller icon
//                                             color: Colors.grey.shade600,
//                                           ),
//                                           contentPadding: EdgeInsets.symmetric(
//                                             vertical: 8.h, // Adjusted padding
//                                             horizontal: 12.w,
//                                           ),
//                                           border: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(
//                                               6.r, // Smaller border radius
//                                             ),
//                                             borderSide: BorderSide(
//                                               color: Colors.grey.shade300,
//                                             ),
//                                           ),
//                                           enabledBorder: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(
//                                               6.r,
//                                             ),
//                                             borderSide: BorderSide(
//                                               color: Colors.grey.shade300,
//                                             ),
//                                           ),
//                                           focusedBorder: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(
//                                               6.r,
//                                             ),
//                                             borderSide: const BorderSide(
//                                               color: Color(0xFF75985E),
//                                               width: 1.5,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   SizedBox(width: 5.w), // Reduced spacing
//                                   GestureDetector(
//                                     onTap: () {
//                                       setSheetState(() {
//                                         bool allSelected =
//                                             tempSelected.length ==
//                                             amenities.length;
//                                         if (allSelected) {
//                                           tempSelected.clear();
//                                         } else {
//                                           tempSelected.addAll(
//                                             amenities.map((a) => a.amenityName),
//                                           );
//                                         }
//                                       });
//                                     },
//                                     child: Container(
//                                       height: 30
//                                           .h, // Match height of search field container
//                                       padding: EdgeInsets.symmetric(
//                                         horizontal: 12.w,
//                                         vertical: 0, // Remove vertical padding
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color: const Color(0xFFF0FDF4),
//                                         borderRadius: BorderRadius.circular(
//                                           6.r,
//                                         ),
//                                         border: Border.all(
//                                           color: const Color(0xFF75985E),
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           "Select All",
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             fontWeight: FontWeight.w600,
//                                             color: const Color(0xFF75985E),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//
//                             // Loading state
//                             if (isLoading)
//                               Padding(
//                                 padding: EdgeInsets.symmetric(
//                                   vertical: 12.h,
//                                 ), // Reduced padding
//                                 child: CircularProgressIndicator(
//                                   color: const Color(0xFF75985E),
//                                   strokeWidth: 2.w,
//                                 ),
//                               )
//                             else
//                               // list with fixed height
//                               ConstrainedBox(
//                                 constraints: BoxConstraints(maxHeight: 250.h),
//                                 child: filteredAmenities.isEmpty
//                                     ? Padding(
//                                         padding: EdgeInsets.symmetric(
//                                           vertical: 20.h,
//                                         ),
//                                         child: Text(
//                                           "No amenities found",
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             color: Colors.grey.shade600,
//                                           ),
//                                         ),
//                                       )
//                                     : ListView.separated(
//                                         shrinkWrap: true,
//                                         physics: const ClampingScrollPhysics(),
//                                         itemCount: filteredAmenities.length,
//                                         separatorBuilder: (_, __) => Divider(
//                                           height: 1,
//                                           color: Colors.grey.shade200,
//                                         ),
//                                         itemBuilder: (context, index) {
//                                           final amenity =
//                                               filteredAmenities[index];
//                                           final amenityName =
//                                               amenity.amenityName;
//                                           final isSelected = tempSelected
//                                               .contains(amenityName);
//
//                                           return InkWell(
//                                             onTap: () {
//                                               setSheetState(() {
//                                                 if (isSelected) {
//                                                   tempSelected.remove(
//                                                     amenityName,
//                                                   );
//                                                 } else {
//                                                   tempSelected.add(amenityName);
//                                                 }
//                                               });
//                                             },
//                                             child: Padding(
//                                               padding: EdgeInsets.symmetric(
//                                                 horizontal: 10.w,
//                                                 vertical: 10.h,
//                                               ),
//                                               child: Row(
//                                                 children: [
//                                                   Container(
//                                                     width: 20.w,
//                                                     height: 20.h,
//                                                     decoration: BoxDecoration(
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                             4.r,
//                                                           ),
//                                                       border: Border.all(
//                                                         color: isSelected
//                                                             ? const Color(
//                                                                 0xFF75985E,
//                                                               )
//                                                             : const Color(
//                                                                 0xFFCBD5E1,
//                                                               ),
//                                                         width: 1.4,
//                                                       ),
//                                                       color: isSelected
//                                                           ? const Color(
//                                                               0xFF75985E,
//                                                             )
//                                                           : Colors.white,
//                                                     ),
//                                                     child: isSelected
//                                                         ? const Icon(
//                                                             Icons.check,
//                                                             size: 14,
//                                                             color: Colors.white,
//                                                           )
//                                                         : null,
//                                                   ),
//                                                   SizedBox(width: 12.w),
//                                                   Expanded(
//                                                     child: Text(
//                                                       amenityName,
//                                                       style: TextStyle(
//                                                         fontSize: 13.5.sp,
//                                                         color: const Color(
//                                                           0xFF2D2D2D,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                               ),
//
//                             Divider(height: 1.h, color: Colors.grey.shade200),
//
//                             // done button
//                             Padding(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 16.w,
//                                 vertical: 12.h,
//                               ),
//                               child: GestureDetector(
//                                 onTap: () {
//                                   setState(() {
//                                     _selectedRoomAmenities = tempSelected
//                                         .toList();
//                                   });
//                                   Navigator.pop(context);
//                                 },
//                                 child: Container(
//                                   height: 40.h,
//                                   width: double.infinity,
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFF75985E),
//                                     borderRadius: BorderRadius.circular(8.r),
//                                   ),
//                                   alignment: Alignment.center,
//                                   child: Text(
//                                     "Done",
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.w600,
//                                       fontSize: 14.sp,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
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
// }
