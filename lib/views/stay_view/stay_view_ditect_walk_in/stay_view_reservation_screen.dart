// import 'dart:convert';
// import 'dart:io';
//
// import 'package:calendar_date_picker2/calendar_date_picker2.dart';
// import 'package:collection/collection.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
// import 'package:hms_backoffice/models/booking/update_booking_model.dart';
// import 'package:hms_backoffice/providers/booking/update_booking_provider.dart';
// import 'package:hms_backoffice/views/new_reservation/select_more_screen.dart';
// import 'package:http/http.dart' as http;
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:open_file/open_file.dart';
// import 'package:provider/provider.dart';
// import 'package:responsive_builder/responsive_builder.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// import '../../../core/utils/constant.dart';
// import '../../../core/utils/helpers.dart';
// import '../../../models/booking/booking_model.dart' hide PaymentDetail;
// import '../../../models/booking/get_all_booking_model.dart' as get_all;
// import '../../../models/booking/new_getall_booking_response_model.dart';
// import '../../../models/service/service_model.dart';
// import '../../../models/stay_view/check_availablity_bybranch_model.dart';
// import '../../../providers/booking/getall_booking_provider.dart';
// import '../../../providers/booking/new_getall_booking_provider.dart';
// import '../../../providers/branch/selected_branch_provider.dart';
// import '../../../providers/packages/package_provider.dart';
// import '../../../providers/service/service_provider.dart';
// import '../../../providers/stay_view/check_availablity_bybranch_provider.dart';
// import '../../../widgets/directwalk_in/directwalk_in_cards.dart';
// import '../../../widgets/directwalk_in/reusable_textfield.dart';
// import '../../../widgets/new_label_fields.dart';
// import '../../../widgets/scanner/id_proof_scanner_page.dart';
// import '../../expenses/addexpense_screen.dart';
// import '../../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
// import '../../reservation_management/latest_reservation/new_checkout_list_screen.dart';
//
// class StayViewReservationScreen extends StatefulWidget {
//   final int bookingId;
//   const StayViewReservationScreen({super.key, required this.bookingId});
//
//   @override
//   State<StayViewReservationScreen> createState() =>
//       _StayViewReservationScreenState();
// }
//
// class _StayViewReservationScreenState extends State<StayViewReservationScreen> {
//   DateTime? checkInDate;
//   DateTime? checkOutDate;
//   bool _isModalOpen = false;
//   final FocusNode noOfRoomsFocusNode = FocusNode();
//   final TextEditingController noOfRoomsController = TextEditingController(text: '01',);
//   bool _prefilled = false;
//   List<PlatformFile> _selectedFiles = [];
//
//   get_all.Booking? _originalBooking;
//   final FocusNode amountFocusNode = FocusNode();
//   final TextEditingController guestNameController = TextEditingController();
//   final TextEditingController guestMobileController = TextEditingController();
//   final TextEditingController guestEmailController = TextEditingController();
//   final TextEditingController idNumberController = TextEditingController();
//   final TextEditingController notesController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();
//   final TextEditingController discountAmountController = TextEditingController();
//   final TextEditingController companyController = TextEditingController();
//   final TextEditingController refNoController = TextEditingController();
//   final TextEditingController gstController = TextEditingController();
//   final TextEditingController dateController = TextEditingController();
//   String userName = "";
//   String? selectedDiscountType = 'Amount';
//   DateTime? selectedDate;
//   String selectedTab = "Direct Walk -In";
//   List<Map<String, dynamic>> roomDetails = [];
//   int adultCount = 0;
//   int childrenCount = 0;
//   String? selectedRoomType;
//   String? selectedIdProof;
//   String? selectedRoom;
//   bool isExpanded = false;
//   Map<String, bool> expandedRoomTypes = {};
//   double _currentGrandTotal = 0.0;
//   File? _selectedFile;
//   String? _selectedFileName;
//   double _bookingGrandTotal = 0.0;
//   double _bookingTotalPaid = 0.0;
//   final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
//   bool _isEditing = false;
//   final List<String> _idProof = [
//     'Aadhar Card',
//     'Passport',
//     'PAN Card',
//     'Voter ID',
//     'Other',
//     '',
//   ];
//   bool _isSaving = false;
//   bool get _isAddressEmpty => notesController.text.trim().isEmpty;
//   bool get _isNameOrIdEmpty => guestNameController.text.trim().isEmpty || idNumberController.text.trim().isEmpty;
//
//   List<Map<String, dynamic>> paymentEntries = [
//     {
//       "amountController": TextEditingController(),
//       "paymentMethod": null,
//       "refController": TextEditingController(),
//     },
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     final now = DateTime.now();
//     checkInDate = now;
//     checkOutDate = now.add(const Duration(days: 1));
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _autofillFromBooking(widget.bookingId);
//     });
//     _updateRoomList();
//     noOfRoomsController.addListener(_updateRoomList);
//     amountFocusNode.addListener(() {
//       if (!amountFocusNode.hasFocus) {
//         final entered = double.tryParse(amountController.text) ?? 0.0;
//         final total = _currentGrandTotal;
//         if (entered > total) {
//           amountController.text = total.toStringAsFixed(2);
//           amountController.selection = TextSelection.collapsed(
//             offset: amountController.text.length,
//           );
//         }
//       }
//     });
//
//     _loadUserData();
//   }
//
//   Future<void> _autofillFromBooking(int bookingId) async {
//     final bookingProvider = Provider.of<RoomSeparatedBookingProvider>(
//       context,
//       listen: false,
//     );
//
//     bookingProvider.setFilters(getAll: true);
//     await bookingProvider.fetchBookings();
//     while (bookingProvider.hasMore) {
//       await bookingProvider.fetchBookings(loadMore: true);
//     }
//
//     if (bookingProvider.errorMessage != null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(bookingProvider.errorMessage!)),
//         );
//       }
//       return;
//     }
//
//     if (bookingProvider.bookings.isEmpty) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('No bookings returned from server')),
//         );
//       }
//       return;
//     }
//     NewBookingRoomMapItem? matchedBooking;
//     try {
//       matchedBooking = bookingProvider.bookings.firstWhere((b) => b.bookingId == bookingId,
//       );
//     } catch (_) {
//       matchedBooking = null;
//     }
//     if (matchedBooking == null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Booking not found')),
//         );
//       }
//       return;
//     }
//     setState(() {
//       _isEditing = true;
//       checkInDate = matchedBooking!.checkInDate;
//       checkOutDate = matchedBooking.checkOutDate;
//       _currentGrandTotal = matchedBooking.totalPrice;
//       _bookingGrandTotal = matchedBooking.totalPrice;
//       _bookingTotalPaid = matchedBooking.totalPaid;
//       guestNameController.text = matchedBooking.customerDetailDto.name ?? matchedBooking.customerDetailDto.customerName;
//       guestMobileController.text = (matchedBooking.customerDetailDto.mobile?.toString() ?? '');
//       guestEmailController.text = matchedBooking.customerDetailDto.email ?? '';
//       companyController.text = '';
//       notesController.text = matchedBooking.customerDetailDto.address ?? '';
//       noOfRoomsController.text = '01';
//       roomDetails.clear();
//
//       final items = <String, dynamic>{};
//
//       if (matchedBooking.addOnDetails.isNotEmpty) {
//         items['addOns'] = matchedBooking.addOnDetails.map((a) {
//           return {
//             "title": a.addOnName,
//             "price": a.basedPrice,
//             "totalPrice": a.totalPrice,
//             "taxAmount": a.taxes.fold(0.0, (s, t) => s + t.taxAmount),
//             "taxDetails": a.taxes.map((t) => {
//               "taxName": t.taxName,
//               "taxPercentage": t.taxPercentage,
//               "taxAmount": t.taxAmount,
//             }).toList(),
//           };
//         }).toList();
//       }
//
//       if (matchedBooking.serviceDetails.isNotEmpty) {
//         items['services'] = matchedBooking.serviceDetails.map((s) {
//           return {
//             "title": s.serviceName,
//             "price": s.basePrice,
//             "totalPrice": s.totalPrice,
//             "count": s.quantity,
//             "taxAmount": s.serviceTaxDetails.fold(0.0, (sum, t) => sum + t.taxAmount),
//             "taxDetails": s.serviceTaxDetails.map((t) => {
//               "taxName": t.taxName,
//               "taxPercentage": t.taxPercentage,
//               "taxAmount": t.taxAmount,
//             }).toList(),
//           };
//         }).toList();
//       }
//
//       if (matchedBooking.packageDetails.isNotEmpty) {
//         final pkg = matchedBooking.packageDetails.first;
//         final totalTax = pkg.taxes.fold(0.0, (s, t) => s + t.taxAmount);
//         final basePrice = pkg.basePrice * pkg.totalNoOfPerson;
//         items['package'] = {
//           "title": pkg.packageName,
//           "packageId": pkg.packageId,
//           "personCount": pkg.totalNoOfPerson,
//           "price": basePrice,
//           "totalPrice": basePrice + totalTax,
//           "taxAmount": totalTax,
//           "taxDetails": pkg.taxes.map((t) => {
//             "taxName": t.taxName,
//             "taxPercentage": t.taxPercentage,
//             "taxAmount": t.taxAmount,
//           }).toList(),
//         };
//       }
//
//       roomDetails.add({
//         "roomType": matchedBooking.roomTypeName,
//         "roomNumber": matchedBooking.roomNo,
//         "roomId": matchedBooking.roomId,
//         "adultCount": matchedBooking.noOfAdult,
//         "childrenCount": matchedBooking.noOfChild,
//         "maxAdultCount": matchedBooking.noOfAdult,
//         "maxChildCount": matchedBooking.noOfChild,
//         "selectedItems": items,
//       });
//
//       _handlePaymentAutofillFromNewProvider(matchedBooking);
//       _handleDocumentAutofillFromNewProvider(matchedBooking);
//     });
//   }
//
//   void _handlePaymentAutofillFromNewProvider(NewBookingRoomMapItem matched) {
//     paymentEntries.clear();
//     paymentEntries.add({
//       "amountController": TextEditingController(text: matched.totalPaid > 0 ? matched.totalPaid.toStringAsFixed(2) : ''),
//       "paymentMethod": null,
//       "refController": TextEditingController(),
//     });
//   }
//
//   void _handleDocumentAutofillFromNewProvider(NewBookingRoomMapItem matched) {
//     selectedIdProof = null;
//     idNumberController.clear();
//     _selectedFiles = [];
//     _selectedFileName = null;
//
//     final customer = matched.customerDetailDto;
//
//     if (customer.documents.isNotEmpty) {
//       if (_idProof.contains(customer.documents.first.documentType)) {
//         selectedIdProof = customer.documents.first.documentType;
//       } else {
//         selectedIdProof = "Other";
//       }
//       idNumberController.text = customer.documents.first.idNumber ?? '';
//       for (final document in customer.documents) {
//         if (document.documentUrl != null && document.documentUrl.isNotEmpty) {
//           final fullDocumentUrl = "${BaseUrl.imageUrl2}/${document.documentUrl}";
//           final platformFile = PlatformFile(
//             name: _getFileNameFromUrl(fullDocumentUrl),
//             size: 0,
//             path: fullDocumentUrl,
//             bytes: null,
//           );
//           _selectedFiles.add(platformFile);
//         }
//       }
//     }
//   }
//
//   void _handlePaymentAutofill(get_all.Booking matchedBooking) {
//     paymentEntries.clear();
//     paymentEntries.add({
//       "amountController": TextEditingController(),
//       "paymentMethod": null,
//       "refController": TextEditingController(),
//     });
//   }
//
//   void _showFilePreview(PlatformFile file) {
//     if (file.extension?.toLowerCase() == 'pdf') {
//       _showPdfPreview(file);
//     } else {
//       _showImagePreview(file);
//     }
//   }
//
//   void _showImagePreview(PlatformFile file) {
//     if (file.bytes == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Cannot preview ${file.name} - file data is missing'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           backgroundColor: Colors.black,
//           appBar: AppBar(
//             backgroundColor: Colors.transparent,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.delete, color: Colors.white),
//                 onPressed: () {
//                   Navigator.pop(context);
//                   setState(() {
//                     _selectedFiles.remove(file);
//                   });
//                 },
//               ),
//             ],
//           ),
//           body: Center(
//             child: InteractiveViewer(
//               panEnabled: true,
//               minScale: 0.5,
//               maxScale: 3.0,
//               child: Image.memory(
//                 file.bytes!,
//                 fit: BoxFit.contain,
//                 errorBuilder: (context, error, stackTrace) {
//                   debugPrint('Image loading error: $error');
//                   return Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.error_outline,
//                         size: 50.sp,
//                         color: Colors.white,
//                       ),
//                       SizedBox(height: 16.h),
//                       Text(
//                         'Failed to load image',
//                         style: TextStyle(fontSize: 16.sp, color: Colors.white),
//                       ),
//                       SizedBox(height: 8.h),
//                       Text(
//                         'Error: $error',
//                         style: TextStyle(fontSize: 12.sp, color: Colors.white),
//                         textAlign: TextAlign.center,
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showPdfPreview(PlatformFile file) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           backgroundColor: Colors.grey[900],
//           appBar: AppBar(
//             backgroundColor: Colors.black,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//             title: Text(file.name, style: const TextStyle(color: Colors.white)),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.delete, color: Colors.white),
//                 onPressed: () {
//                   Navigator.pop(context);
//                   setState(() {
//                     _selectedFiles.remove(file);
//                   });
//                 },
//               ),
//             ],
//           ),
//           body: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.picture_as_pdf, size: 80.sp, color: Colors.red),
//                 SizedBox(height: 16.h),
//                 Text(
//                   file.name,
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   'PDF Document',
//                   style: TextStyle(fontSize: 14.sp, color: Colors.white70),
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   'Size: ${(file.size / 1024).toStringAsFixed(2)} KB',
//                   style: TextStyle(fontSize: 12.sp, color: Colors.white54),
//                 ),
//                 SizedBox(height: 24.h),
//                 ElevatedButton(
//                   onPressed: () {
//                     // You can add functionality to share or download the PDF
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Text('PDF: ${file.name}'),
//                         backgroundColor: Colors.green,
//                       ),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                   child: const Text('PDF File - Cannot Preview'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _handleDocumentAutofill(get_all.Booking matchedBooking) {
//     // Reset document fields first
//     selectedIdProof = null;
//     idNumberController.clear();
//     _selectedFiles = []; // Clear all files
//     _selectedFileName = null;
//
//     // Check if there are customer details and documents
//     if (matchedBooking.customerDetails != null &&
//         matchedBooking.customerDetails!.isNotEmpty) {
//       final primaryGuest = matchedBooking.customerDetails!.firstWhere(
//         (guest) => guest.primaryGuest == true,
//         orElse: () => matchedBooking.customerDetails!.first,
//       );
//
//       if (primaryGuest.documents != null &&
//           primaryGuest.documents!.isNotEmpty) {
//         final firstDocument = primaryGuest.documents!.first;
//
//         // Set ID Proof dropdown if it matches available options
//         if (_idProof.contains(firstDocument.documentType)) {
//           selectedIdProof = firstDocument.documentType;
//         } else {
//           // If document type is not in standard list, set to "Other"
//           selectedIdProof = "Other";
//         }
//
//         // Set ID Number
//         idNumberController.text = firstDocument.idNumber ?? '';
//
//         // ✅ CORRECTED: Handle ALL documents, not just the first one
//         _selectedFiles.clear(); // Clear any existing files
//
//         for (final document in primaryGuest.documents!) {
//           if (document.documentUrl != null &&
//               document.documentUrl!.isNotEmpty) {
//             // Construct the full URL
//             final fullDocumentUrl =
//                 "${BaseUrl.imageUrl2}/${document.documentUrl}";
//
//             // Create a PlatformFile-like object to store the network document info
//             final platformFile = PlatformFile(
//               name: _getFileNameFromUrl(fullDocumentUrl),
//               size: document.size ?? 0,
//               path: fullDocumentUrl, // Store the URL as path for identification
//               bytes: null, // We don't have bytes for network files
//             );
//
//             _selectedFiles.add(platformFile);
//
//             print(
//               'Added document: ${platformFile.name}, URL: $fullDocumentUrl',
//             );
//           }
//         }
//
//         print('Total documents loaded: ${_selectedFiles.length}');
//       }
//     }
//   }
//
//   bool _isImageFile(String url) {
//     final lowerUrl = url.toLowerCase();
//     return lowerUrl.endsWith('.jpg') ||
//         lowerUrl.endsWith('.jpeg') ||
//         lowerUrl.endsWith('.png') ||
//         lowerUrl.endsWith('.gif') ||
//         lowerUrl.endsWith('.webp');
//   }
//
//   String _getFileNameFromUrl(String url) {
//     try {
//       final uri = Uri.parse(url);
//       final pathSegments = uri.pathSegments;
//       return pathSegments.isNotEmpty ? pathSegments.last : 'Document';
//     } catch (e) {
//       return 'Document';
//     }
//   }
//
//   // Method to show network document in dialog
//   void _showNetworkDocumentDialog(String documentUrl) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Document View'),
//         content: Container(
//           width: double.maxFinite,
//           height: 400,
//           child: _isImageFile(documentUrl)
//               ? Image.network(
//                   documentUrl,
//                   fit: BoxFit.contain,
//                   loadingBuilder: (context, child, loadingProgress) {
//                     if (loadingProgress == null) return child;
//                     return Center(
//                       child: CircularProgressIndicator(
//                         value: loadingProgress.expectedTotalBytes != null
//                             ? loadingProgress.cumulativeBytesLoaded /
//                                   loadingProgress.expectedTotalBytes!
//                             : null,
//                       ),
//                     );
//                   },
//                   errorBuilder: (context, error, stackTrace) {
//                     return Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.error, size: 48, color: Colors.red),
//                         SizedBox(height: 8),
//                         Text('Failed to load image'),
//                         SizedBox(height: 8),
//                         TextButton(
//                           onPressed: () {
//                             _launchInBrowser(documentUrl);
//                           },
//                           child: Text('Open in Browser'),
//                         ),
//                       ],
//                     );
//                   },
//                 )
//               : Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.description, size: 48, color: Colors.blue),
//                     SizedBox(height: 16),
//                     Text('Document: ${_getFileNameFromUrl(documentUrl)}'),
//                     SizedBox(height: 16),
//                     TextButton(
//                       onPressed: () {
//                         _launchInBrowser(documentUrl);
//                       },
//                       child: Text('Open in Browser'),
//                     ),
//                   ],
//                 ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _getFileIcon(PlatformFile file) {
//     if (file.extension?.toLowerCase() == 'pdf') {
//       return Image.asset(
//         'assets/images/doc.png', // You'll need to add a PDF icon asset
//         width: 16.w,
//         height: 16.h,
//         fit: BoxFit.contain,
//       );
//     } else {
//       return Image.asset(
//         'assets/images/doc.png',
//         width: 16.w,
//         height: 16.h,
//         fit: BoxFit.contain,
//       );
//     }
//   }
//
//   // Method to open URL in browser
//   Future<void> _launchInBrowser(String url) async {
//     try {
//       if (await canLaunch(url)) {
//         await launch(url);
//       } else {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Could not launch $url')));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error: $e')));
//     }
//   }
//
//   Map<String, dynamic>? _reconstructSelectedItems(get_all.RoomDetail room) {
//     final items = <String, dynamic>{};
//
//     // Add-Ons
//     if (room.addOnDetails != null && room.addOnDetails!.isNotEmpty) {
//       items["addOns"] = room.addOnDetails!.map((a) {
//         return {
//           "title": a.addOnName,
//           "price": a.basedPrice,
//           "totalPrice": a.totalPrice,
//           "taxAmount": a.taxes.fold(0.0, (sum, t) => sum + t.taxAmount),
//           "taxDetails": a.taxes
//               .map(
//                 (t) => ({
//                   "taxName": t.taxName,
//                   "taxPercentage": t.taxPercentage,
//                   "taxAmount": t.taxAmount,
//                 }),
//               )
//               .toList(),
//         };
//       }).toList();
//     }
//
//     // Services
//     if (room.serviceDetails.isNotEmpty) {
//       items["services"] = room.serviceDetails.map((s) {
//         return {
//           "title": s.serviceName,
//           "price": s.basePrice,
//           "totalPrice": s.totalPrice,
//           "count": s.quantity,
//           "taxAmount": s.serviceTaxDetails.fold(
//             0.0,
//             (sum, t) => sum + t.taxAmount,
//           ),
//           "taxDetails": s.serviceTaxDetails
//               .map(
//                 (t) => ({
//                   "taxName": t.taxName,
//                   "taxPercentage": t.taxPercentage,
//                   "taxAmount": t.taxAmount,
//                 }),
//               )
//               .toList(),
//         };
//       }).toList();
//     }
//
//     // Package - CORRECTED TAX CALCULATION
//     if (room.packageDetails != null && room.packageDetails!.isNotEmpty) {
//       for (final pkg in room.packageDetails!) {
//         // ✅ Calculate total tax amount for the package
//         final totalTaxAmount = pkg.taxes.fold(
//           0.0,
//           (sum, t) => sum + t.taxAmount,
//         );
//
//         // ✅ Calculate base price (price per person * number of persons)
//         final basePrice = pkg.basePrice * pkg.totalNoOfPerson;
//
//         // ✅ Calculate total price including tax
//         final totalPriceWithTax = basePrice + totalTaxAmount;
//
//         items["package"] = {
//           "title": pkg.packageName,
//           "packageId": pkg.packageId,
//           "personCount": pkg.totalNoOfPerson,
//           "price": basePrice, // Base price without tax
//           "totalPrice": totalPriceWithTax, // Total price with tax
//           "taxAmount": totalTaxAmount,
//           "taxDetails": pkg.taxes
//               .map(
//                 (t) => ({
//                   "taxName": t.taxName,
//                   "taxPercentage": t.taxPercentage,
//                   "taxAmount": t.taxAmount,
//                 }),
//               )
//               .toList(),
//         };
//         break; // Assuming only one package per room
//       }
//     }
//
//     return items.isEmpty ? null : items;
//   }
//
//   Future<void> _loadUserData() async {
//     try {
//       final user = await _secureStorage.read(key: 'userName') ?? "";
//
//       setState(() {
//         userName = user;
//       });
//     } catch (e) {
//       setState(() {
//         userName = "User";
//       });
//     }
//   }
//
//   void _updateRoomList() {
//     if (_isModalOpen) return;
//     final roomCount = int.tryParse(noOfRoomsController.text) ?? 0;
//     if (roomCount < 1) {
//       return;
//     }
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       setState(() {
//         if (roomCount > roomDetails.length) {
//           for (int i = roomDetails.length; i < roomCount; i++) {
//             roomDetails.add({
//               "roomType": null,
//               "roomNumber": null,
//               "adultCount": 1,
//               "childrenCount": 1,
//             });
//           }
//         } else if (roomCount < roomDetails.length) {
//           roomDetails.removeRange(roomCount, roomDetails.length);
//         }
//       });
//     });
//   }
//
//   Widget buildTab(String title) {
//     final bool isSelected = selectedTab == title;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () {
//           // Prevent changing tab when editing an existing booking
//           if (_isEditing) return;
//           setState(() {
//             selectedTab = title;
//           });
//         },
//         child: Container(
//           height: 28.h,
//           decoration: BoxDecoration(
//             color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
//             borderRadius: BorderRadius.circular(6.r),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             title,
//             style: TextStyle(
//               fontSize: 12.sp,
//               fontWeight: FontWeight.w600,
//               color: isSelected ? Colors.white : Colors.black,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     amountFocusNode.dispose();
//     noOfRoomsFocusNode.dispose();
//     noOfRoomsController.dispose();
//     guestNameController.dispose();
//     guestMobileController.dispose();
//     guestEmailController.dispose();
//     amountController.dispose();
//     companyController.dispose();
//     gstController.dispose();
//     super.dispose();
//   }
//
//   void _handleScanButtonTap() {
//     if (selectedIdProof == null || selectedIdProof!.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please select an ID Proof type first')),
//       );
//       return;
//     }
//
//     final bool scanOnlyAddress = !_isNameOrIdEmpty && _isAddressEmpty;
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => IDCardScannerWidget(
//           selectedIdProof: selectedIdProof,
//           scanOnlyAddress: scanOnlyAddress,
//           onScanComplete: (name, idNumber, address, dob, capturedImage) async {
//             setState(() {
//               if (name.isNotEmpty) guestNameController.text = name;
//               if (idNumber.isNotEmpty) idNumberController.text = idNumber;
//               if (address.isNotEmpty) notesController.text = address;
//               if (dob.isNotEmpty) {
//                 _setDateFromString(dob);
//               }
//
//               // Set the captured image
//               if (capturedImage != null) {
//                 _selectedFile = capturedImage as File?;
//                 _selectedFileName = capturedImage.name;
//               }
//             });
//           },
//           onClose: () => Navigator.pop(context),
//         ),
//       ),
//     );
//   }
//
//   void _setDateFromString(String dateString) {
//     try {
//       DateTime? parsedDate;
//
//       if (dateString.contains('/')) {
//         final parts = dateString.split('/');
//         if (parts.length == 3) {
//           final day = int.tryParse(parts[0]);
//           final month = int.tryParse(parts[1]);
//           final year = int.tryParse(parts[2]);
//           if (day != null && month != null && year != null) {
//             parsedDate = DateTime(year, month, day);
//           }
//         }
//       } else if (dateString.contains('-')) {
//         final parts = dateString.split('-');
//         if (parts.length == 3) {
//           final day = int.tryParse(parts[0]);
//           final month = int.tryParse(parts[1]);
//           final year = int.tryParse(parts[2]);
//           if (day != null && month != null && year != null) {
//             parsedDate = DateTime(year, month, day);
//           }
//         }
//       } else if (RegExp(r'\d{4}-\d{2}-\d{2}').hasMatch(dateString)) {
//         parsedDate = DateTime.tryParse(dateString);
//       }
//
//       if (parsedDate != null) {
//         setState(() {
//           selectedDate = parsedDate;
//           dateController.text =
//               "${parsedDate!.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}";
//         });
//       }
//     } catch (e) {
//       print('Error parsing date: $e');
//     }
//   }
//
//   Future<void> handleAttachDocument() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowMultiple: false,
//       allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
//     );
//
//     if (result == null) return;
//
//     final file = result.files.first;
//     if (file.path == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Selected file path is not available.'),
//           backgroundColor: Colors.red,
//           duration: Duration(seconds: 3),
//         ),
//       );
//       return;
//     }
//
//     setState(() {
//       // Use PlatformFile to store the new file
//       _selectedFiles.add(file);
//       // Keep _selectedFile for backward compatibility or direct capture.
//       _selectedFile = File(
//         file.path!,
//       ); // You might need to adjust this logic if it causes conflicts.
//     });
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Attachment added.'),
//         backgroundColor: Color(0xFF1FA155),
//         duration: Duration(seconds: 2),
//       ),
//     );
//   }
//
//   Future<void> _pickFromCamera() async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await picker.pickImage(source: ImageSource.camera);
//
//     if (image == null) return;
//
//     final bytes = await image.readAsBytes();
//     final size = bytes.length;
//
//     setState(() {
//       _selectedFiles.add(
//         PlatformFile(
//           name: image.name,
//           bytes: bytes,
//           size: size,
//           path: image.path,
//         ),
//       );
//       _selectedFile = File(image.path); // for existing logic
//     });
//   }
//
//   Future<void> _pickFromFile() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowMultiple: true,
//       allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
//     );
//
//     if (result == null) return;
//
//     setState(() {
//       _selectedFiles.addAll(result.files);
//     });
//   }
//
//   void _showAttachmentOptions() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       builder: (BuildContext context) {
//         return SafeArea(
//           child: Wrap(
//             children: <Widget>[
//               ListTile(
//                 leading: const Icon(Icons.camera_alt, color: Color(0xFF75985E)),
//                 title: const Text('Take a picture'),
//                 onTap: () async {
//                   Navigator.pop(context);
//                   await _pickFromCamera();
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(
//                   Icons.photo_library,
//                   color: Color(0xFF75985E),
//                 ),
//                 title: const Text('Pick from file'),
//                 onTap: () async {
//                   Navigator.pop(context);
//                   await _pickFromFile();
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.cancel, color: Colors.red),
//                 title: const Text('Cancel'),
//                 onTap: () {
//                   Navigator.pop(context);
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Future<void> openSelectedFile() async {
//     if (_selectedFile == null) return;
//
//     try {
//       await OpenFile.open(_selectedFile!.path);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Could not open file: $e'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }
//
//   int _calculateNights(DateTime? checkIn, DateTime? checkOut) {
//     if (checkIn == null || checkOut == null) return 0;
//     final inDate = DateTime(checkIn.year, checkIn.month, checkIn.day);
//     final outDate = DateTime(checkOut.year, checkOut.month, checkOut.day);
//     return outDate
//         .difference(inDate)
//         .inDays; // This gives 2 for Nov 10 → Nov 12
//   }
//
//   String getMimePrefix(String filePath) {
//     if (filePath.endsWith(".pdf")) return "data:application/pdf;base64,";
//     if (filePath.endsWith(".jpg") || filePath.endsWith(".jpeg")) {
//       return "data:image/jpeg;base64,";
//     }
//     if (filePath.endsWith(".png")) return "data:image/png;base64,";
//     if (filePath.endsWith(".doc")) return "data:application/msword;base64,";
//     if (filePath.endsWith(".docx"))
//       return "data:application/vnd.openxmlformats-officedocument.wordprocessingml.document;base64,";
//     return "data:application/octet-stream;base64,";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<CheckAvailablityBybranchProvider>(
//       builder: (context, availabilityProvider, _) {
//         double grandTotal = 0;
//         return ResponsiveBuilder(
//           builder: (context, sizingInfo) {
//             final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//             if (_isEditing) {
//               grandTotal = _currentGrandTotal;
//             }
//             if (checkInDate == null || checkOutDate == null) {
//               return const SizedBox.shrink();
//             }
//             final nights = _calculateNights(checkInDate, checkOutDate);
//             if (nights > 0) {
//               return GestureDetector(
//                 behavior: HitTestBehavior.translucent,
//                 onTap: () => FocusScope.of(context).unfocus(),
//                 child: Scaffold(
//                   backgroundColor: const Color(0xFFE3E8E3),
//                   bottomNavigationBar: SafeArea(
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(12.r),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.05),
//                             blurRadius: 4,
//                             offset: const Offset(0, -2),
//                           ),
//                         ],
//                       ),
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 16.w,
//                         vertical: 12.h,
//                       ),
//                       child: Consumer<CheckAvailablityBybranchProvider>(
//                         builder: (context, provider, _) {
//                           if (_isEditing) {
//                             grandTotal = _currentGrandTotal;
//                           }
//                           if (checkInDate == null || checkOutDate == null) {
//                             return const SizedBox.shrink();
//                           }
//                           _currentGrandTotal = grandTotal;
//                           final nights = checkOutDate!.difference(checkInDate!).inDays;
//                           double roomsBaseTotal = 0.0;
//                           double addonsTotal = 0.0;
//                           double servicesTotal = 0.0;
//                           double packagesTotal = 0.0;
//                           double roomTaxTotal = 0.0;
//                           double addonsBaseTotal = 0.0;
//                           double servicesBaseTotal = 0.0;
//                           double packagesBaseTotal = 0.0;
//                           final Map<String, Map<String, dynamic>> grouped = {};
//                           final List<Map<String, dynamic>> displayedAddOns = [];
//                           final List<Map<String, dynamic>> displayedServices = [];
//                           final List<Map<String, dynamic>> displayedPackages = [];
//                           for (var room in roomDetails) {
//                             if (room["roomType"] == null) continue;
//                             final roomType = provider.availabilityData?.availableCount.firstWhere(
//                                   (e) => e.roomTypeName == room["roomType"],
//                               orElse: () => AvailableByBranchRoomType(
//                                 roomTypeId: 0,
//                                 roomTypeName: '',
//                                 description: '',
//                                 adultCount: 0,
//                                 childCount: 0,
//                                 basePrice: 0.0,
//                                 discountDetails: [],
//                                 taxAmount: 0.0,
//                                 branchId: 0,
//                                 branchName: '',
//                                 squareFeet: '',
//                                 status: false,
//                                 totalAmount: 0.0,
//                                 totalAvailableRooms: 0,
//                                 roomDetails: [],
//                                 images: [],
//                                 taxDetails: [],
//                                 roomTypeAmenity: [],
//                                 addon: [],
//                               ),
//                             );
//                             if (roomType!.roomTypeName.isEmpty) continue;
//
//                             if (grouped.containsKey(roomType.roomTypeName)) {
//                               grouped[roomType.roomTypeName]!["count"]++;
//                             } else {
//                               grouped[roomType.roomTypeName] = {
//                                 "roomType": roomType,
//                                 "count": 1,
//                               };
//                             }
//
//                             double roomUnitPrice = roomType.basePrice;
//                             if (roomType.discountDetails.isNotEmpty) {
//                               final d = roomType.discountDetails.first;
//                               final dp = (d.discountedPrice ?? 0.0);
//                               if (dp > 0) roomUnitPrice = dp;
//                             }
//
//                             final ctrl = room["discountController"];
//                             double roomAdditionalDiscount = 0.0;
//                             if (ctrl is TextEditingController) {
//                               roomAdditionalDiscount = double.tryParse(ctrl.text.replaceAll(',', '').trim()) ?? 0.0;
//                             } else if (room["discount"] != null) {
//                               roomAdditionalDiscount = double.tryParse(room["discount"].toString()) ?? 0.0;
//                             }
//                             double roomPriceAfterAdditional = roomUnitPrice - roomAdditionalDiscount;
//                             if (roomPriceAfterAdditional < 0) roomPriceAfterAdditional = 0.0;
//
//                             final roomTaxForThisRoom = roomType.taxDetails.fold<double>(0.0, (sum, tax) {
//                               return sum + ((roomPriceAfterAdditional * nights * tax.taxPercentage) / 100);
//                             });
//
//                             roomTaxTotal += roomTaxForThisRoom;
//                             final roomBaseUi = roomPriceAfterAdditional * nights;
//                             roomsBaseTotal += roomBaseUi;
//
//                             if (room["selectedItems"] != null) {
//                               final items = room["selectedItems"];
//                               final addOns = (items["addOns"] ?? []) as List;
//                               final services = (items["services"] ?? []) as List;
//                               final pkg = items["package"];
//
//                               for (var a in addOns) {
//                                 final basePrice = (a["price"] ?? 0.0).toDouble();
//                                 final taxAmount = (a["taxAmount"] ?? 0.0).toDouble();
//                                 final totalWithTax = basePrice + taxAmount;
//                                 addonsTotal += totalWithTax;
//                                 addonsBaseTotal += basePrice;
//                                 displayedAddOns.add({
//                                   "title": "${a['title']} (Room ${roomDetails.indexOf(room) + 1})",
//                                   "price": basePrice,
//                                   "basePrice": basePrice,
//                                   "taxAmount": taxAmount,
//                                   "taxDetails": a["taxDetails"] ?? [],
//                                 });
//                               }
//                               for (var s in services) {
//                                 final basePrice = (s["price"] ?? 0.0).toDouble();
//                                 final taxAmount = (s["taxAmount"] ?? 0.0).toDouble();
//                                 final totalWithTax = basePrice + taxAmount;
//                                 final count = s["count"] ?? 1;
//                                 servicesTotal += totalWithTax;
//                                 servicesBaseTotal += basePrice;
//                                 displayedServices.add({
//                                   "title": "$count x ${s['title']} (Room ${roomDetails.indexOf(room) + 1})",
//                                   "price": basePrice,
//                                   "basePrice": basePrice,
//                                   "taxAmount": taxAmount,
//                                   "taxDetails": s["taxDetails"] ?? [],
//                                   "count": count,
//                                 });
//                               }
//
//                               if (pkg != null) {
//                                 final basePrice = (pkg["price"] ?? 0.0).toDouble();
//                                 final taxAmount = (pkg["taxAmount"] ?? 0.0).toDouble();
//                                 final totalWithTax = basePrice + taxAmount;
//                                 packagesTotal += totalWithTax;
//                                 packagesBaseTotal += basePrice;
//                                 displayedPackages.add({
//                                   "title": "${pkg['title']} (Room ${roomDetails.indexOf(room) + 1})",
//                                   "price": basePrice,
//                                   "basePrice": basePrice,
//                                   "taxAmount": taxAmount,
//                                   "taxDetails": pkg["taxDetails"] ?? [],
//                                   "personCount": pkg["personCount"] ?? 1,
//                                 });
//                               }
//                             }
//                           }
//
//                           double baseGrandTotal = roomsBaseTotal + roomTaxTotal + addonsTotal + servicesTotal + packagesTotal;
//                           final double discountValue = double.tryParse(discountAmountController.text.trim(),) ?? 0.0;
//                           final bool isPercentage = (selectedDiscountType ?? "") == "Percentage";
//
//                           double discountAmount = 0.0;
//                           if (isPercentage) {
//                             discountAmount = (baseGrandTotal * discountValue) / 100;
//                           } else {
//                             discountAmount = discountValue;
//                           }
//                           if (discountAmount > baseGrandTotal) {
//                             discountAmount = baseGrandTotal;
//                           }
//                           final newPaymentTotal = paymentEntries.fold<double>(0.0,
//                             (sum, entry) {
//                               final amt = double.tryParse(entry["amountController"].text.trim(),) ?? 0.0;
//                               return sum + (amt > 0 ? amt : 0.0);
//                             },
//                           );
//
//                           final totalPaid = newPaymentTotal > 0 ? (_originalBooking?.totalPaidAmount ?? 0.0) + newPaymentTotal : 0.0;
//
//                           grandTotal = roomsBaseTotal + roomTaxTotal + addonsTotal +
//                               servicesTotal + packagesTotal;
//                           _currentGrandTotal = grandTotal;
//                           final totalPayments = paymentEntries.fold<double>(0.0, (sum, entry) => sum +
//                                 (double.tryParse(entry["amountController"].text,) ?? 0.0),);
//
//                           final totalDue = _originalBooking != null
//                               ? _originalBooking!.grandTotal - _originalBooking!.totalPaidAmount : grandTotal - totalPayments;
//
//                           final subTotalForApi = roomsBaseTotal + addonsBaseTotal + servicesBaseTotal + packagesBaseTotal;
//                           return Column(
//                             mainAxisSize: MainAxisSize.min,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               GestureDetector(
//                                 onTap: () => setState(() => isExpanded = !isExpanded),
//                                 child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text(
//                                       selectedTab == "Reservation" ? "Total Due at Reservation" : "Total Due at Check-In",
//                                       style: TextStyle(
//                                         fontSize: 13.sp,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                     Icon(
//                                       isExpanded
//                                           ? Icons.keyboard_arrow_up_rounded
//                                           : Icons.keyboard_arrow_down_rounded,
//                                       size: 24.sp,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(height: 6.h),
//                               Text(
//                                 "₹${totalDue.toStringAsFixed(2)}",
//                                 style: TextStyle(
//                                   fontSize: 15.sp,
//                                   fontWeight: FontWeight.bold,
//                                   color: const Color(0xFFE13535),
//                                 ),
//                               ),
//                               if (isExpanded)
//                                 Padding(
//                                   padding: EdgeInsets.only(top: 8.h),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       ...grouped.entries.map((entry) {
//                                         final roomType = entry.value["roomType"] as AvailableByBranchRoomType;
//                                         final count = entry.value["count"] as int;
//                                         final nightsText = nights > 1 ? "($nights nights)" : "($nights night)";
//                                         final label = count > 1 ? "$count × ${roomType.roomTypeName} $nightsText" : "${roomType.roomTypeName} $nightsText";
//
//                                         final totalBase = roomType.basePrice * nights * count;
//                                         final taxAmount =
//                                             roomType.taxDetails.fold<double>(0.0, (sum, tax) {
//                                                 return sum + ((roomType.basePrice * nights * tax.taxPercentage) / 100);},) * count;
//
//                                         final expanded = expandedRoomTypes[roomType.roomTypeName] ?? false;
//                                         return Padding(
//                                           padding: EdgeInsets.only(bottom: 8.h),
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               GestureDetector(
//                                                 onTap: () => setState(() {
//                                                   expandedRoomTypes[roomType.roomTypeName] = !expanded;
//                                                 }),
//                                                 behavior: HitTestBehavior.translucent,
//                                                 child: Row(
//                                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                   children: [
//                                                     Row(
//                                                       children: [
//                                                         Text(
//                                                           label,
//                                                           style: TextStyle(fontSize: 12.sp,
//                                                             fontWeight: FontWeight.w600,
//                                                             color: Colors.black87,
//                                                           ),
//                                                         ),
//                                                         SizedBox(width: 4.w),
//                                                         Icon(
//                                                           expanded ? Icons.keyboard_arrow_up_rounded
//                                                               : Icons.keyboard_arrow_down_rounded,
//                                                           size: 18.sp,
//                                                           color: Colors.grey[700],
//                                                         ),
//                                                       ],
//                                                     ),
//                                                     Text(
//                                                       "₹${(totalBase + taxAmount).toStringAsFixed(2)}",
//                                                       style: TextStyle(
//                                                         fontSize: 12.sp,
//                                                         fontWeight: FontWeight.w500,
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               if (expanded)
//                                                 Padding(
//                                                   padding: EdgeInsets.only(
//                                                     left: 12.w,
//                                                     top: 6.h,
//                                                     bottom: 4.h,
//                                                   ),
//                                                   child: Column(
//                                                     children: [
//                                                       if (roomType.taxDetails.isEmpty)
//                                                         Padding(padding: EdgeInsets.only(bottom: 2.h,),
//                                                           child: Row(
//                                                             children: [
//                                                               Text("No taxes applicable",
//                                                                 style: TextStyle(
//                                                                   fontSize: 11.sp,
//                                                                   color: Colors.grey[600],
//                                                                   fontStyle: FontStyle.italic,
//                                                                 ),
//                                                               ),
//                                                             ],
//                                                           ),
//                                                         )
//                                                       else
//                                                         ...roomType.taxDetails.map((tax,) {
//                                                           final basePriceForCalc = roomType.basePrice * nights * count;
//                                                           final taxTotal = (basePriceForCalc * tax.taxPercentage) / 100;
//                                                           return Padding(
//                                                             padding: EdgeInsets.only(bottom: 2.h,),
//                                                             child: Row(
//                                                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                               children: [
//                                                                 Text("${tax.taxName} (${tax.taxPercentage.toStringAsFixed(0)}%)",
//                                                                   style: TextStyle(
//                                                                     fontSize: 11.sp,
//                                                                     color: Colors.grey[700],
//                                                                   ),
//                                                                 ),
//                                                                 Text(
//                                                                   "₹${taxTotal.toStringAsFixed(2)}",
//                                                                   style: TextStyle(
//                                                                     fontSize: 11.sp,
//                                                                     color: Colors.grey[700],
//                                                                   ),
//                                                                 ),
//                                                               ],
//                                                             ),
//                                                           );
//                                                         }).toList(),
//                                                     ],
//                                                   ),
//                                                 ),
//                                             ],
//                                           ),
//                                         );}).toList(),
//                                       if (displayedAddOns.isNotEmpty) ...[
//                                         SizedBox(height: 6.h),
//                                         Text(
//                                           "Add-Ons",
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             fontWeight: FontWeight.w700,
//                                             color: Colors.black87,
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         ...displayedAddOns.map((addon) {
//                                           final expanded = expandedRoomTypes["addon_${addon['title']}"] ?? false;
//                                           final hasTaxDetails = (addon['taxDetails'] as List?) != null &&
//                                               (addon['taxDetails'] as List).isNotEmpty;
//                                           return Column(
//                                             children: [
//                                               GestureDetector(
//                                                 onTap: () => setState(() {
//                                                   expandedRoomTypes["addon_${addon['title']}"] = !expanded;
//                                                 }),
//                                                 child: Row(
//                                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                   children: [
//                                                     Expanded(
//                                                       child: Text(
//                                                         addon['title'],
//                                                         style: TextStyle(
//                                                           fontSize: 11.5.sp,
//                                                           color: Colors.grey[700],
//                                                         ),
//                                                         overflow: TextOverflow.ellipsis,
//                                                       ),
//                                                     ),
//                                                     Row(
//                                                       children: [
//                                                         Text(
//                                                           "₹${addon['price'].toStringAsFixed(2)}",
//                                                           style: TextStyle(
//                                                             fontSize: 12.sp,
//                                                             fontWeight: FontWeight.w500,
//                                                           ),
//                                                         ),
//                                                         SizedBox(width: 4.w),
//                                                         if (hasTaxDetails)
//                                                           Icon(expanded ? Icons.keyboard_arrow_up_rounded
//                                                                 : Icons.keyboard_arrow_down_rounded,
//                                                             size: 18.sp,
//                                                             color: Colors.grey[700],
//                                                           ),
//                                                       ],
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               if (expanded && (addon['taxDetails'] as List?) != null && (addon['taxDetails'] as List).isNotEmpty)
//                                                 Padding(
//                                                   padding: EdgeInsets.only(left: 12.w, top: 4.h, bottom: 4.h,),
//                                                   child: Column(
//                                                     children:
//                                                         (addon['taxDetails'] as List?)?.map<Widget>((tax) {
//                                                           return Padding(
//                                                             padding: EdgeInsets.only(bottom: 2.h,),
//                                                             child: Row(
//                                                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                               children: [
//                                                                 Text(
//                                                                   "${tax['taxName']} (${tax['taxPercentage'].toStringAsFixed(0)}%)",
//                                                                   style: TextStyle(
//                                                                     fontSize: 11.sp,
//                                                                     color: Colors.grey[600],
//                                                                   ),
//                                                                 ),
//                                                                 Text(
//                                                                   "₹${tax['taxAmount'].toStringAsFixed(2)}",
//                                                                   style: TextStyle(
//                                                                     fontSize: 11.sp,
//                                                                     color: Colors.grey[600],
//                                                                   ),
//                                                                 ),
//                                                               ],
//                                                             ),
//                                                           );
//                                                         }).toList() ?? [],
//                                                   ),
//                                                 ),
//                                             ],
//                                           );
//                                         }),
//                                       ],
//                                       if (displayedServices.isNotEmpty) ...[
//                                         SizedBox(height: 6.h),
//                                         Text(
//                                           "Services",
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             fontWeight: FontWeight.w700,
//                                             color: Colors.black87,
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         ...displayedServices.map((service) {
//                                           final expanded = expandedRoomTypes["service_${service['title']}"] ?? false;
//                                           final hasTaxDetails = (service['taxDetails'] as List?) != null &&
//                                               (service['taxDetails'] as List).isNotEmpty;
//                                           return Column(
//                                             children: [
//                                               GestureDetector(
//                                                 onTap: () => setState(() {
//                                                   expandedRoomTypes["service_${service['title']}"] = !expanded;
//                                                 }),
//                                                 child: Row(
//                                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                   children: [
//                                                     Expanded(
//                                                       child: Text(
//                                                         service['title'] ?? 'Service',
//                                                         style: TextStyle(
//                                                           fontSize: 11.5.sp,
//                                                           color: Colors.grey[700],
//                                                         ), overflow: TextOverflow.ellipsis,
//                                                       ),
//                                                     ),
//                                                     Row(
//                                                       children: [
//                                                         Text(
//                                                           "₹${service['price'].toStringAsFixed(2)}",
//                                                           style: TextStyle(
//                                                             fontSize: 12.sp,
//                                                             fontWeight: FontWeight.w500,
//                                                           ),
//                                                         ),
//                                                         SizedBox(width: 4.w),
//                                                         if (hasTaxDetails)
//                                                           Icon(
//                                                             expanded ? Icons.keyboard_arrow_up_rounded
//                                                                 : Icons.keyboard_arrow_down_rounded,
//                                                             size: 18.sp,
//                                                             color: Colors.grey[700],
//                                                           ),
//                                                       ],
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               if (expanded && (service['taxDetails'] as List?) != null && (service['taxDetails'] as List).isNotEmpty)
//                                                 Padding(
//                                                   padding: EdgeInsets.only(left: 12.w, top: 4.h, bottom: 4.h,),
//                                                   child: Column(
//                                                     children:
//                                                         (service['taxDetails'] as List?)?.map<Widget>((tax,) {
//                                                               return Padding(
//                                                                 padding: EdgeInsets.only(bottom: 2.h,),
//                                                                 child: Row(
//                                                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                                   children: [
//                                                                     Text(
//                                                                       "${tax['taxName']} (${tax['taxPercentage'].toStringAsFixed(0)}%)",
//                                                                       style: TextStyle(
//                                                                         fontSize: 11.sp,
//                                                                         color: Colors.grey[600],
//                                                                       ),
//                                                                     ),
//                                                                     Text(
//                                                                       "₹${tax['taxAmount'].toStringAsFixed(2)}",
//                                                                       style: TextStyle(
//                                                                         fontSize: 11.sp,
//                                                                         color: Colors.grey[600],
//                                                                       ),
//                                                                     ),
//                                                                   ],
//                                                                 ),
//                                                               );
//                                                             }).toList() ?? [],
//                                                   ),
//                                                 ),
//                                             ],
//                                           );
//                                         }),
//                                       ],
//                                       if (displayedPackages.isNotEmpty) ...[
//                                         SizedBox(height: 6.h),
//                                         Text(
//                                           "Packages",
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             fontWeight: FontWeight.w700,
//                                             color: Colors.black87,
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         ...displayedPackages.map((pkg) {
//                                           final expanded = expandedRoomTypes["package_${pkg['title']}"] ?? false;
//                                           final hasTaxDetails = (pkg['taxDetails'] as List?) != null && (pkg['taxDetails'] as List).isNotEmpty;
//                                           final totalPriceWithTax = pkg['price'] ?? 0.0;
//                                           return Column(
//                                             children: [
//                                               GestureDetector(
//                                                 onTap: () => setState(() {
//                                                   expandedRoomTypes["package_${pkg['title']}"] = !expanded;
//                                                 }),
//                                                 child: Row(
//                                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                   children: [
//                                                     Expanded(
//                                                       child: Text(
//                                                         pkg['title'],
//                                                         style: TextStyle(
//                                                           fontSize: 12.sp,
//                                                           color: Colors.grey[700],
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     Row(
//                                                       children: [
//                                                         Text(
//                                                           "₹${totalPriceWithTax.toStringAsFixed(2)}",
//                                                           style: TextStyle(
//                                                             fontSize: 12.sp,
//                                                             fontWeight: FontWeight.w500,
//                                                           ),
//                                                         ),
//                                                         SizedBox(width: 4.w),
//                                                         if (hasTaxDetails)
//                                                           Icon(
//                                                             expanded ? Icons.keyboard_arrow_up_rounded
//                                                                 : Icons.keyboard_arrow_down_rounded,
//                                                             size: 18.sp,
//                                                             color: Colors.grey[700],
//                                                           ),
//                                                       ],
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               if (expanded && (pkg['taxDetails'] as List?) != null &&
//                                                   (pkg['taxDetails'] as List).isNotEmpty)
//                                                 Padding(
//                                                   padding: EdgeInsets.only(left: 12.w, top: 4.h, bottom: 4.h,),
//                                                   child: Column(
//                                                     children:
//                                                     (pkg['taxDetails'] as List?)?.map<Widget>((tax) {
//                                                           return Padding(
//                                                             padding: EdgeInsets.only(bottom: 2.h,),
//                                                             child: Row(
//                                                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                               children: [
//                                                                 Text(
//                                                                   "${tax['taxName']} (${tax['taxPercentage'].toStringAsFixed(0)}%)",
//                                                                   style: TextStyle(
//                                                                     fontSize: 11.sp,
//                                                                     color: Colors.grey[600],
//                                                                   ),
//                                                                 ),
//                                                                 Text(
//                                                                   "₹${tax['taxAmount'].toStringAsFixed(2)}",
//                                                                   style: TextStyle(
//                                                                     fontSize: 11.sp,
//                                                                     color: Colors.grey[600],
//                                                                   ),
//                                                                 ),
//                                                               ],
//                                                             ),
//                                                           );
//                                                         }).toList() ?? [],
//                                                   ),
//                                                 ),
//                                             ],
//                                           );
//                                         }),
//                                       ],
//                                       SizedBox(height: 7.h),
//                                       const DashedDivider(color: Color(0xffE1E5E1), dashSpace: 8, dashWidth: 8,),
//                                       SizedBox(height: 5.h),
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Text(
//                                             "Bill Total",
//                                             style: TextStyle(
//                                               fontSize: 13.sp,
//                                               fontWeight: FontWeight.w700,
//                                             ),
//                                           ),
//                                           Text(
//                                             "₹${grandTotal.toStringAsFixed(2)}",
//                                             style: TextStyle(
//                                               fontSize: 13.sp,
//                                               fontWeight: FontWeight.w700,
//                                               color: const Color(0xFF00A651),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       SizedBox(height: 5.h),
//                                       if (discountAmount > 0)
//                                         Padding(
//                                           padding: EdgeInsets.only(top: 4.h),
//                                           child: Row(
//                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                             children: [
//                                               Text(
//                                                 "Discount (${isPercentage ? "${discountValue.toStringAsFixed(2)}%" : "₹${discountValue.toStringAsFixed(2)}"})",
//                                                 style: TextStyle(
//                                                   fontSize: 12.sp,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: Colors.black87,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 "-₹${discountAmount.toStringAsFixed(2)}",
//                                                 style: TextStyle(
//                                                   fontSize: 12.sp,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: Colors.red,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       SizedBox(height: 5.h),
//                                       if (totalPayments > 0)
//                                         Padding(
//                                           padding: EdgeInsets.only(top: 4.h),
//                                           child: Row(
//                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                             children: [
//                                               Text(
//                                                 "Total Paid at Check-In",
//                                                 style: TextStyle(
//                                                   fontSize: 12.sp,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: Colors.black87,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 "₹${totalPayments.toStringAsFixed(2)}",
//                                                 style: TextStyle(
//                                                   fontSize: 12.sp,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: const Color(
//                                                     0xFF00A651,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       SizedBox(height: 5.h),
//                                       const DashedDivider(
//                                         color: Color(0xffE1E5E1),
//                                         dashSpace: 8,
//                                         dashWidth: 8,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               SizedBox(height: 13.h),
//                               SizedBox(
//                                 width: double.infinity,
//                                 height: 40.h,
//                                 child: ElevatedButton(
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: const Color(0xFF75985E),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(8.r),
//                                     ),
//                                   ),
//                                   onPressed: _isSaving ? null
//                                       : () async {
//                                           setState(() {_isSaving = true;});
//                                           if (amountFocusNode.hasFocus) {
//                                             amountFocusNode.unfocus();
//                                             await Future.delayed(
//                                               const Duration(milliseconds: 100),
//                                             );
//                                           }
//
//                                           final entered = double.tryParse(amountController.text,) ?? 0.0;
//                                           if (entered > _currentGrandTotal) {
//                                             amountController.text = _currentGrandTotal.toStringAsFixed(2);
//                                             amountController.selection = TextSelection.collapsed(offset: amountController.text.length,);
//                                           }
//
//                                           if (checkInDate == null || checkOutDate == null) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               const SnackBar(
//                                                 content: Text('Please select Check-In and Check-Out dates',),
//                                               ),
//                                             );
//                                             setState(() {
//                                               _isSaving = false;
//                                             });
//                                             return;
//                                           }
//                                           if (guestNameController.text.isEmpty) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               const SnackBar(
//                                                 content: Text('Guest name is mandatory',),
//                                                 backgroundColor: Colors.red,
//                                               ),
//                                             );
//                                             setState(() {
//                                               _isSaving = false;
//                                             });
//                                             return;
//                                           }
//
//                                           final totalGuests = roomDetails.fold<int>(0,
//                                                 (sum, room) => sum + ((room["adultCount"] ?? 0) as int) +
//                                                     ((room["childrenCount"] ?? 0) as int),);
//                                           if (totalGuests == 0) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               const SnackBar(
//                                                 content: Text('Please select at least one adult or child.',),
//                                                 backgroundColor: Colors.red,
//                                               ),
//                                             );
//                                             setState(() {
//                                               _isSaving = false;
//                                             });
//                                             return;
//                                           }
//                                           if (guestMobileController.text.isEmpty) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               const SnackBar(
//                                                 content: Text('Mobile number is mandatory',),
//                                                 backgroundColor: Colors.red,
//                                               ),
//                                             );
//                                             setState(() {
//                                               _isSaving = false;
//                                             });
//                                             return;
//                                           }
//                                           if (selectedIdProof == null) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               const SnackBar(
//                                                 content: Text('ID Proof is  Mandatory',),
//                                                 backgroundColor: Colors.red,
//                                               ),
//                                             );
//                                             setState(() {
//                                               _isSaving = false;
//                                             });
//                                             return;
//                                           }
//
//                                           if (idNumberController.text.isEmpty) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               const SnackBar(
//                                                 content: Text('ID Number is  Mandatory',),
//                                                 backgroundColor: Colors.red,
//                                               ),
//                                             );
//                                             setState(() {_isSaving = false;});
//                                             return;
//                                           }
//
//                                           final totalRooms = int.tryParse(noOfRoomsController.text,) ?? 0;
//                                           final totalAdults = roomDetails.fold<int>(0, (sum, room) => sum +
//                                                     ((room["adultCount"] ?? 0) as int),);
//                                           final totalChildren = roomDetails.fold<int>(0,
//                                                 (sum, room) => sum + ((room["childrenCount"] ?? 0) as int),);
//
//                                           final subTotal = subTotalForApi;
//                                           final grandTotalApi = grandTotal;
//                                           final bookingProvider = Provider.of<UpdateBookingProvider>(context, listen: false);
//                                           final availabilityProvider = Provider.of<CheckAvailablityBybranchProvider>(context, listen: false);
//                                           final bool isReservation = selectedTab == "Reservation";
//                                           final List<UpdateRoomDetail>
//                                           roomList = [];
//                                           for (var room in roomDetails) {
//                                             final roomType = availabilityProvider.availabilityData?.availableCount.firstWhere(
//                                                   (e) => e.roomTypeName == room["roomType"],
//                                                   orElse: () => AvailableByBranchRoomType(
//                                                         roomTypeId: 0,
//                                                         roomTypeName: '',
//                                                         description: '',
//                                                         adultCount: 0,
//                                                         childCount: 0,
//                                                         basePrice: 0.0,
//                                                         discountDetails: [],
//                                                         taxAmount: 0.0,
//                                                         branchId: 0,
//                                                         branchName: '',
//                                                         squareFeet: '',
//                                                         status: false,
//                                                         totalAmount: 0.0,
//                                                         totalAvailableRooms: 0,
//                                                         roomDetails: [],
//                                                         images: [],
//                                                         taxDetails: [],
//                                                         roomTypeAmenity: [],
//                                                         addon: [],
//                                                       ),
//                                                 );
//                                             if (roomType!.roomTypeId == 0)
//                                               continue;
//                                             int actualRoomId = 0;
//                                             String actualRoomNo = '';
//                                             if (room["roomNumber"] != null) {
//                                               final matchedRoom = roomType.roomDetails.firstWhere((d) => d.roomNo == room["roomNumber"],
//                                                     orElse: () => AvailableByBranchRoomDetail(
//                                                           roomId: 0,
//                                                           roomNo: '',
//                                                           roomStatusId: 0,
//                                                           roomStatus: '',
//                                                         ),
//                                                   );
//                                               actualRoomId = matchedRoom.roomId;
//                                               actualRoomNo = matchedRoom.roomNo;
//                                             }
//                                             if (actualRoomId == 0 && roomType.roomDetails.isNotEmpty) {
//                                               final firstRoom = roomType.roomDetails.first;
//                                               actualRoomId = firstRoom.roomId;
//                                               actualRoomNo = firstRoom.roomNo;
//                                             }
//                                             final discountPercentage = roomType.discountDetails.isNotEmpty
//                                                 ? roomType.discountDetails.first.discountPercentage
//                                                 : 0.0;
//                                             final discountAmount = roomType.discountDetails.isNotEmpty
//                                                 ? roomType.discountDetails.first.discountAmount
//                                                 : 0.0;
//
//                                             final basePrice = roomType.basePrice;
//                                             final totalTaxAmount = roomType.taxDetails.fold<double>(0.0,
//                                                   (sum, t) => sum + ((basePrice * nights) * (t.taxPercentage / 100)),);
//
//                                             final totalRoomPrice = (basePrice * nights) + totalTaxAmount;
//                                             List<AddOnDetails>
//                                             addOnDetailsList = [];
//
//                                             final selectedItems = room["selectedItems"];
//                                             if (selectedItems != null && selectedItems["addOns"] != null) {
//                                               final List addOns = selectedItems["addOns"] ?? [];
//                                               if (addOns.isNotEmpty) {
//                                                 final firstAddOn = addOns.first;
//                                                 final addOnTitle = firstAddOn["title"];
//                                                 final matchedAddOn = roomType.addon.firstWhere((a) =>
//                                                           a.addOnName == addOnTitle,
//                                                       orElse: () =>
//                                                           AvailableByBranchAddOnModel(
//                                                             addOnId: 0,
//                                                             addOnName: '',
//                                                             description: '',
//                                                             price: 0.0,
//                                                             addOnTaxAmount: 0.0,
//                                                             totalPrice: 0.0,
//                                                             roomPricewithExcludedTax: 0.0,
//                                                             totalPriceWithRoom: 0.0,
//                                                             tax: [],
//                                                           ),
//                                                     );
//                                                 if (matchedAddOn.addOnId != 0) {
//                                                   addOnDetailsList.add(
//                                                     AddOnDetails(
//                                                       addOnId: matchedAddOn.addOnId,
//                                                       basePrice: matchedAddOn.price,
//                                                       totalPrice: matchedAddOn.totalPrice,
//                                                       addOnTaxDetails: matchedAddOn.tax.map((t,) => AddOnTaxDetail(
//                                                               taxId: t.taxId,
//                                                               taxName: t.taxName,
//                                                               taxPercentage: t.taxPercentage,
//                                                               taxAmount: t.taxAmount,
//                                                             ),
//                                                           ).toList(),
//                                                     ),
//                                                   );
//                                                 }
//                                               }
//                                             }
//                                             List<ServiceBookingInfo>
//                                             serviceDetails = [];
//                                             if (selectedItems != null && selectedItems["services"] != null) {
//                                               final List services = selectedItems["services"] ?? [];
//                                               if (services.isNotEmpty) {
//                                                 final serviceProvider = Provider.of<GetAllServiceProvider>(context, listen: false);
//                                                 final List<ServiceModel>
//                                                 allServices = serviceProvider.serviceList;
//                                                 for (var s in services) {
//                                                   final serviceTitle = s["title"];
//                                                   final count = (s["count"] ?? 1).toInt();
//                                                   final matchedService = allServices.firstWhere((srv) => srv.serviceName == serviceTitle,
//                                                         orElse: () =>
//                                                             ServiceModel(
//                                                               serviceId: 0,
//                                                               serviceName: '',
//                                                               serviceCategoryId: 0,
//                                                               serviceCategoryName: '',
//                                                               isFreeService: false,
//                                                               description: '',
//                                                               tax: [],
//                                                               serviceCost: 0.0,
//                                                               totalPrice: 0.0,
//                                                               status: false,
//                                                             ),);
//
//                                                   if (matchedService.serviceId != 0) {
//                                                     final double unitPrice = matchedService.serviceCost;
//                                                     final double totalPrice = matchedService.serviceCost;
//                                                     final List<ServiceTaxInfo>
//                                                     taxDetails = matchedService.tax.map((t) {
//                                                           final taxAmount = (unitPrice * (t.taxPercentage / 100)) * count;
//                                                           return ServiceTaxInfo(
//                                                             taxId: t.taxId,
//                                                             taxName: t.taxName,
//                                                             taxPercentage: t.taxPercentage,
//                                                             taxAmount: taxAmount,
//                                                           );
//                                                         }).toList();
//
//                                                     serviceDetails.add(
//                                                       ServiceBookingInfo(
//                                                         bookingServiceMapId: null,
//                                                         serviceId: matchedService.serviceId,
//                                                         quantity: count,
//                                                         basePrice: unitPrice,
//                                                         totalPrice: totalPrice,
//                                                         serviceTaxDetails: taxDetails,
//                                                       ),
//                                                     );
//                                                   }
//                                                 }
//                                               }
//                                             }
//                                             UpdatePackageDetail? packageDetail;
//                                             if (selectedItems != null &&
//                                                 selectedItems["package"] != null) {
//                                               final pkgData = selectedItems["package"];
//                                               final int selectedPackageId = pkgData["packageId"] ?? 0;
//                                               if (selectedPackageId != 0) {
//                                                 final packageProvider = Provider.of<TouristPackageProvider>(context, listen: false);
//                                                 final allPackages = packageProvider.touristPackageList;
//                                                 final matchedPackage = allPackages.firstWhereOrNull((p) => p.packageId == selectedPackageId,);
//                                                 if (matchedPackage != null && matchedPackage.packageId != 0) {
//                                                   final int totalPersons = pkgData["personCount"] ?? 1;
//                                                   final double
//                                                   discountPercentage = matchedPackage.discounts.isNotEmpty
//                                                       ? matchedPackage.discounts.first.discountPercentage
//                                                       : 0.0;
//                                                   final double discountPrice = matchedPackage.discounts.isNotEmpty
//                                                       ? matchedPackage.discounts.first.discountAmount
//                                                       : 0.0;
//                                                   final List<UpdatePackageTaxDetail>
//                                                   taxDetails = matchedPackage.taxes.map((t,) {
//                                                     final taxAmount = (matchedPackage.packagePricePerPerson * (t.taxPercentage / 100)) * totalPersons;
//                                                     return UpdatePackageTaxDetail(
//                                                       taxId: t.taxId,
//                                                       taxName: t.taxName,
//                                                       taxPercentage: t.taxPercentage,
//                                                       taxAmount: taxAmount,
//                                                     );
//                                                   }).toList();
//
//                                                   final basePrice = matchedPackage.packagePricePerPerson * totalPersons;
//                                                   final totalTax = taxDetails.fold<double>(0.0,(sum, tax) => sum + tax.taxAmount,);
//                                                   final totalWithTax = basePrice + totalTax;
//
//                                                   packageDetail = UpdatePackageDetail(
//                                                         packageId: matchedPackage.packageId,
//                                                         totalNoOfPerson: totalPersons,
//                                                         discountPercentage: discountPercentage,
//                                                         discountPrice: discountPrice,
//                                                         basePrice: matchedPackage.packagePricePerPerson,
//                                                         totalPrice: totalWithTax,
//                                                         packageTaxDetails: taxDetails,
//                                                       );
//                                                 }
//                                               }
//                                             }
//                                             roomList.add(
//                                               UpdateRoomDetail(
//                                                 roomTypeId: roomType.roomTypeId,
//                                                 adultCount: room["adultCount"],
//                                                 childCount: room["childrenCount"],
//                                                 checkInDate: checkInDate!,
//                                                 checkOutDate: checkOutDate!,
//                                                 basePrice: basePrice,
//                                                 roomId: actualRoomId,
//                                                 roomsNo: actualRoomNo,
//                                                 discountPercentage: discountPercentage,
//                                                 discountAmount: discountAmount,
//                                                 totalPrice: totalRoomPrice,
//                                                 roomTaxDetails: roomType.taxDetails.map((t,) => UpdateRoomTaxDetail(
//                                                         taxId: t.taxId,
//                                                         taxName: t.taxName,
//                                                         taxPercentage: t.taxPercentage,
//                                                         taxAmount: (basePrice * nights) *(t.taxPercentage / 100),
//                                                       ),
//                                                     )
//                                                     .toList(),
//                                                 addOnDetails: null,
//                                                 serviceDetails: serviceDetails,
//                                                 packageDetail: packageDetail,
//                                                 checkedIn: !isReservation,
//                                               ),
//                                             );
//                                           }
//                                           final List<UpdateGuestDocument>
//                                           guestDocuments = [];
//                                           Future<String?> _downloadAndConvertToBase64(String imageUrl,) async {
//                                             try {
//                                               final http.Response response = await http.get(Uri.parse(imageUrl),);
//                                               if (response.statusCode == 200) {
//                                                 String mimeType = 'image/jpeg';
//                                                 if (imageUrl.toLowerCase().endsWith('.png')) {
//                                                   mimeType = 'image/png';
//                                                 } else if (imageUrl.toLowerCase().endsWith('.jpg') ||
//                                                     imageUrl.toLowerCase().endsWith('.jpeg')) {
//                                                   mimeType = 'image/jpeg';
//                                                 } else if (imageUrl.toLowerCase().endsWith('.pdf')) {
//                                                   mimeType = 'application/pdf';
//                                                 }
//                                                 final base64String = base64Encode(response.bodyBytes,);
//                                                 return "data:$mimeType;base64,$base64String";
//                                               } else {
//                                                 return null;
//                                               }
//                                             } catch (e) {
//                                               return null;
//                                             }
//                                           }
//                                           for (final file in _selectedFiles) {
//                                             String? documentBase64;
//                                             if (file.path?.startsWith('http') ==
//                                                 true) {
//                                               documentBase64 = await _downloadAndConvertToBase64(file.path!,);
//                                               if (documentBase64 == null) {
//                                                 continue;
//                                               }
//                                             } else if (file.bytes != null) {String mimeType = 'image/jpeg';
//                                               if (file.name.toLowerCase().endsWith('.png')) {
//                                                 mimeType = 'image/png';
//                                               } else if (file.name.toLowerCase().endsWith('.jpg') ||
//                                                   file.name.toLowerCase().endsWith('.jpeg')) {
//                                                 mimeType = 'image/jpeg';
//                                               } else if (file.name.toLowerCase().endsWith('.pdf')) {
//                                                 mimeType = 'application/pdf';
//                                               }
//                                               documentBase64 = "data:$mimeType;base64,${base64Encode(file.bytes!)}";
//                                             } else if (file.path != null) {
//                                               try {
//                                                 final fileBytes = await File(file.path!,).readAsBytes();
//                                                 String mimeType = 'image/jpeg';
//                                                 if (file.path!.toLowerCase().endsWith('.png')) {
//                                                   mimeType = 'image/png';
//                                                 } else if (file.path!.toLowerCase().endsWith('.jpg') ||
//                                                     file.path!.toLowerCase().endsWith('.jpeg')) {
//                                                   mimeType = 'image/jpeg';
//                                                 } else if (file.path!.toLowerCase().endsWith('.pdf')) {
//                                                   mimeType = 'application/pdf';
//                                                 }
//                                                 documentBase64 = "data:$mimeType;base64,${base64Encode(fileBytes)}";
//                                               } catch (e) {
//                                                 continue;
//                                               }
//                                             }
//                                             if (documentBase64 != null) {
//                                               guestDocuments.add(
//                                                 UpdateGuestDocument(
//                                                   guestDocumentId: 0,
//                                                   size: file.size.toDouble(),
//                                                   documentType: selectedIdProof ?? "",
//                                                   idNumber: idNumberController.text.toString(),
//                                                   document: documentBase64,
//                                                 ),
//                                               );
//                                             }
//                                           }
//                                           final customerList = [
//                                             UpdateCustomerDetail(
//                                               name: guestNameController.text,
//                                               gender: "",
//                                               email: guestEmailController.text,
//                                               mobileNo: guestMobileController.text,
//                                               specialRequest: "",
//                                               country: "",
//                                               state: "",
//                                               city: "",
//                                               address: notesController.text,
//                                               dateOfBirth: dateController.text.trim().isEmpty
//                                                   ? null
//                                                   : dateController.text.trim(),
//                                               primaryGuest: false,
//                                               guestDocuments: guestDocuments,
//                                             ),
//                                           ];
//                                           final List<PaymentDetail>
//                                           paymentList = [];
//                                           for (int i = 0; i < paymentEntries.length; i++) {
//                                             final entry = paymentEntries[i];
//                                             final isOriginal = entry["isOriginal"] == true;
//                                             final originalPayment = isOriginal && _originalBooking?.paymentDetails != null
//                                                 && i < _originalBooking!.paymentDetails.length ? _originalBooking!.paymentDetails[i]
//                                                 : null;
//
//                                             final amountText = entry["amountController"].text.trim();
//                                             final amount = double.tryParse(amountText) ?? 0.0;
//                                             final method = entry["paymentMethod"];
//                                             final ref = entry["refController"].text.trim();
//
//                                             if (isOriginal && amount == (originalPayment?.paidAmount ?? 0.0) && method == originalPayment?.paymentType &&
//                                                 ref == (originalPayment?.referenceId?.toString() ?? '')) {
//                                               continue;
//                                             }
//                                             if (amount > 0 && (method == null || method.isEmpty)) {
//                                               ScaffoldMessenger.of(context,
//                                               ).showSnackBar(
//                                                 SnackBar(
//                                                   content: Text(
//                                                     "Please select a payment method for Payment ${i + 1}",
//                                                   ),
//                                                   backgroundColor: Colors.red,
//                                                 ),
//                                               );
//                                               setState(() {_isSaving = false;});
//                                               return;
//                                             }
//
//                                             if (amount <= 0) continue;
//                                             paymentList.add(
//                                               PaymentDetail(
//                                                 amount: amount,
//                                                 paymentType: method ?? '',
//                                                 paymentReference: ref,
//                                               ),
//                                             );
//                                           }
//                                           final enteredAmount = double.tryParse(amountController.text,) ?? 0.0;
//                                           String paymentStatus;
//                                           if (enteredAmount <= 0) {
//                                             paymentStatus = "pending";
//                                           } else if (enteredAmount >= grandTotalApi) {
//                                             paymentStatus = "Paid";
//                                           } else {
//                                             paymentStatus = "partial";
//                                           }
//
//                                           final selectedBranchProvider = Provider.of<SelectedBranchProvider>(context, listen: false);
//                                           final branchId = int.tryParse(selectedBranchProvider.selectedBranchId ?? '',
//                                           );
//                                           if (branchId == null) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               const SnackBar(content: Text(
//                                                   "Please select a branch before creating an employee type.",),
//                                                 backgroundColor: Colors.red,
//                                               ),
//                                             );
//                                             setState(() {
//                                               _isSaving = false;
//                                             });
//                                             return;
//                                           }
//
//                                           final double discountPercentageValue = (selectedDiscountType ?? "") == "Percentage" ?
//                                           double.tryParse(discountAmountController.text,) ?? 0.0
//                                               : 0.0;
//                                           final booking = UpdateBookingModel(
//                                             bookingId: widget.bookingId,
//                                             branchId: branchId,
//                                             totalAdultCount: totalAdults,
//                                             totalChildCount: totalChildren,
//                                             totalNoOfRooms: totalRooms,
//                                             noOfDays: nights,
//                                             isCheckedIn: !isReservation,
//                                             source: "Check-in",
//                                             checkInDate: checkInDate!,
//                                             checkOutDate: checkOutDate!,
//                                             roomDetails: roomList,
//                                             customerDetails: customerList,
//                                             subTotal: subTotal,
//                                             grandTotal: grandTotalApi,
//                                             specialRequest: "",
//                                             paymentDetails: paymentList,
//                                             totalPaid: totalPaid,
//                                             bookedBy: userName,
//                                             paymentStatus: paymentStatus,
//                                             billTo: companyController.text,
//                                             discountPercentage: discountPercentageValue,
//                                             status: true,
//                                           );
//
//                                           final success = await bookingProvider.updateBooking(booking);
//                                           if (success) {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               SnackBar(
//                                                 content: Text(
//                                                   bookingProvider.successMessage ?? 'Booking created successfully',),
//                                                 backgroundColor: Colors.green,
//                                               ),
//                                             );
//                                             final bookingProviders = Provider.of<BookingProvider>(context, listen: false,);
//                                             bookingProviders.fetchAllBookingsWithoutFilter();
//                                             if (isReservation) {
//                                               Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LatestReservationListScreen(),),
//                                                 (Route<dynamic> route) => route.isFirst,);
//                                             }
//                                           } else {
//                                             ScaffoldMessenger.of(context,).showSnackBar(
//                                               SnackBar(content: Text(bookingProvider.errorMessage ?? 'Failed to create booking',), backgroundColor: Colors.red,),
//                                             );
//                                             setState(() {
//                                               _isSaving = false;
//                                             });
//                                           }
//                                         },
//                                   child: _isSaving
//                                       ? const SizedBox(
//                                           height: 20,
//                                           width: 20,
//                                           child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0,),)
//                                       : Text(
//                                           selectedTab == "Reservation" ? "Reserve All Guests" : "Confirm & Check-in All Guests",
//                                           style: TextStyle(fontSize: 14.sp, color: Colors.white,),),
//                                 ),
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                   appBar: AppBar(
//                     leading: IconButton(
//                       onPressed: () => Navigator.pop(context),
//                       icon: Image.asset(
//                         'assets/images/white_back_button.png',
//                         width: 28.w,
//                         height: 28.h,
//                       ),
//                     ),
//                     flexibleSpace: Container(
//                       decoration: const BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [Color(0xFF75985E), Color(0xFF75985E)],
//                         ),
//                       ),
//                     ),
//                     backgroundColor: Colors.transparent,
//                     title: Text(
//                       "Check-In",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: isTablet ? 11.sp : 14.sp,
//                       ),
//                     ),
//                     centerTitle: true,
//                   ),
//                   body: SingleChildScrollView(
//                     padding: EdgeInsets.all(14.w),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Container(
//                           width: 240.w,
//                           height: 32.h,
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFFFFFFF),
//                             borderRadius: BorderRadius.circular(6.r),
//                           ),
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 4.w,
//                             vertical: 4.h,
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               buildTab("Reservation"),
//                               buildTab("Direct Walk -In"),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: 14.h),
//
//                         Container(
//                           width: double.infinity,
//                           height: 70.h,
//                           padding: EdgeInsets.all(10.w),
//                           decoration: BoxDecoration(
//                             color: Color(0xffFFFFFF),
//                             borderRadius: BorderRadius.circular(6.r),
//                           ),
//                           child: Row(
//                             children: [
//                               Expanded(
//                                 child: GestureDetector(
//                                   onTap: () => _openCalendarDialog(),
//                                   child: buildDateColumn(
//                                     label: "Check In",
//                                     date: checkInDate,
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(width: 16.w),
//                               Expanded(
//                                 child: GestureDetector(
//                                   onTap: () => _openCalendarDialog(),
//                                   child: buildDateColumn(
//                                     label: "Check Out",
//                                     date: checkOutDate,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: 6.h),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Text(
//                               "Room Details",
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 13.sp,
//                                 color: const Color(0xff000000),
//                               ),
//                             ),
//                             ElevatedButton.icon(
//                               onPressed: () {
//                                 setState(() {
//                                   roomDetails.add({
//                                     "roomType": null,
//                                     "roomNumber": null,
//                                     "adultCount": 1,
//                                     "childrenCount": 1,
//                                   });
//                                   noOfRoomsController.text = roomDetails.length
//                                       .toString()
//                                       .padLeft(2, '0');
//                                 });
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xFF1FA155),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(6.r),
//                                 ),
//                                 padding: EdgeInsets.symmetric(horizontal: 6.w),
//                                 minimumSize: Size(0.w, 26.h),
//                                 elevation: 0,
//                               ),
//                               icon: Icon(
//                                 Icons.add,
//                                 color: Colors.white,
//                                 size: 16.sp,
//                               ),
//                               label: Text(
//                                 "Add Room",
//                                 style: TextStyle(
//                                   fontSize: 11.sp,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 3.h),
//                         Column(
//                           children: List.generate(roomDetails.length, (index) {
//                             final room = roomDetails[index];
//                             return Container(
//                               width: double.infinity,
//                               margin: EdgeInsets.only(bottom: 12.h),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(8.r),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Container(
//                                     width: double.infinity,
//                                     decoration: const BoxDecoration(
//                                       color: Color(0xFF75985E),
//                                       borderRadius: BorderRadius.only(
//                                         topLeft: Radius.circular(10),
//                                         topRight: Radius.circular(10),
//                                       ),
//                                     ),
//                                     padding: EdgeInsets.symmetric(
//                                       horizontal: 12.w,
//                                       vertical: 6.h,
//                                     ),
//                                     child: Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Text(
//                                           "Room ${(index + 1).toString().padLeft(2, '0')}",
//                                           style: TextStyle(
//                                             color: Colors.white,
//                                             fontWeight: FontWeight.w600,
//                                             fontSize: 12.sp,
//                                           ),
//                                         ),
//                                         GestureDetector(
//                                           onTap: () {
//                                             if (roomDetails.length == 1) {
//                                               ScaffoldMessenger.of(
//                                                 context,
//                                               ).showSnackBar(
//                                                 const SnackBar(
//                                                   content: Text(
//                                                     "At least one room is required.",
//                                                   ),
//                                                   backgroundColor:
//                                                       Colors.orange,
//                                                 ),
//                                               );
//                                               return;
//                                             }
//
//                                             setState(() {
//                                               roomDetails.removeAt(index);
//                                               final newCount =
//                                                   roomDetails.length;
//                                               noOfRoomsController.text =
//                                                   newCount.toString().padLeft(
//                                                     2,
//                                                     '0',
//                                                   );
//                                             });
//                                           },
//                                           child: Image.asset(
//                                             'assets/images/resclose.png',
//                                             width: 18.w,
//                                             height: 18.h,
//                                             fit: BoxFit.contain,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//
//                                   SizedBox(height: 8.h),
//                                   Padding(
//                                     padding: EdgeInsets.symmetric(
//                                       horizontal: 12.w,
//                                       vertical: 5.h,
//                                     ),
//                                     child: Row(
//                                       children: [
//                                         Expanded(
//                                           child: GestureDetector(
//                                             onTap: () async {
//                                               if (availabilityProvider
//                                                       .isLoading ||
//                                                   !availabilityProvider
//                                                       .isAvailable) {
//                                                 ScaffoldMessenger.of(
//                                                   context,
//                                                 ).showSnackBar(
//                                                   const SnackBar(
//                                                     content: Text(
//                                                       "Please check availability first.",
//                                                     ),
//                                                     backgroundColor:
//                                                         Colors.orange,
//                                                   ),
//                                                 );
//                                                 return;
//                                               }
//                                               setState(
//                                                 () => _isModalOpen = true,
//                                               );
//                                               FocusScope.of(context).unfocus();
//                                               final value =
//                                                   await showRoomTypeBottomSheetUI(
//                                                     context,
//                                                     room["roomType"],
//                                                   );
//                                               setState(
//                                                 () => _isModalOpen = false,
//                                               );
//                                               WidgetsBinding.instance
//                                                   .addPostFrameCallback((_) {
//                                                     if (mounted) {
//                                                       FocusScope.of(
//                                                         context,
//                                                       ).unfocus();
//                                                     }
//                                                   });
//                                               if (value != null) {
//                                                 final selectedType =
//                                                     availabilityProvider
//                                                         .availabilityData
//                                                         ?.availableCount
//                                                         .firstWhere(
//                                                           (e) =>
//                                                               e.roomTypeName ==
//                                                               value,
//                                                         );
//
//                                                 setState(() {
//                                                   room["roomType"] = value;
//                                                   room["roomNumber"] = null;
//                                                   room["selectedItems"] = null;
//                                                   room["adultCount"] =
//                                                       room["adultCount"] == 0
//                                                       ? 1
//                                                       : room["adultCount"];
//                                                   room["childrenCount"] =
//                                                       room["childrenCount"] == 0
//                                                       ? 1
//                                                       : room["childrenCount"];
//                                                   room["maxAdultCount"] =
//                                                       selectedType
//                                                           ?.adultCount ??
//                                                       0;
//                                                   room["maxChildCount"] =
//                                                       selectedType
//                                                           ?.childCount ??
//                                                       0;
//                                                 });
//                                               }
//                                             },
//                                             child: Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(
//                                                   "Room Type",
//                                                   style: TextStyle(
//                                                     fontSize: 11.sp,
//                                                     color: const Color(
//                                                       0xFF9B9B9B,
//                                                     ),
//                                                     fontWeight: FontWeight.w500,
//                                                   ),
//                                                 ),
//                                                 SizedBox(height: 4.h),
//                                                 Row(
//                                                   children: [
//                                                     Expanded(
//                                                       child: Text(
//                                                         room["roomType"] ??
//                                                             "Select Room Type",
//                                                         style: TextStyle(
//                                                           fontSize: 12.sp,
//                                                           fontWeight:
//                                                               FontWeight.w700,
//                                                           color: const Color(
//                                                             0xFF000000,
//                                                           ),
//                                                         ),
//                                                         overflow: TextOverflow
//                                                             .ellipsis,
//                                                       ),
//                                                     ),
//                                                     Icon(
//                                                       Icons
//                                                           .keyboard_arrow_down_rounded,
//                                                       color: Colors.black,
//                                                       size: 18.sp,
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(width: 22.w),
//                                         Expanded(
//                                           child: GestureDetector(
//                                             onTap: () async {
//                                               if (availabilityProvider
//                                                       .isLoading ||
//                                                   !availabilityProvider
//                                                       .isAvailable) {
//                                                 ScaffoldMessenger.of(
//                                                   context,
//                                                 ).showSnackBar(
//                                                   const SnackBar(
//                                                     content: Text(
//                                                       "Please check availability first.",
//                                                     ),
//                                                     backgroundColor:
//                                                         Colors.orange,
//                                                   ),
//                                                 );
//                                                 return;
//                                               }
//                                               if (room["roomType"] == null) {
//                                                 ScaffoldMessenger.of(
//                                                   context,
//                                                 ).showSnackBar(
//                                                   const SnackBar(
//                                                     content: Text(
//                                                       "Please select room type first.",
//                                                     ),
//                                                   ),
//                                                 );
//                                                 return;
//                                               }
//                                               setState(
//                                                 () => _isModalOpen = true,
//                                               );
//                                               FocusScope.of(context).unfocus();
//                                               final value =
//                                                   await showRoomNumberBottomSheetUI(
//                                                     context,
//                                                     room["roomType"],
//                                                   );
//                                               setState(
//                                                 () => _isModalOpen = false,
//                                               );
//                                               WidgetsBinding.instance
//                                                   .addPostFrameCallback((_) {
//                                                     if (mounted)
//                                                       FocusScope.of(
//                                                         context,
//                                                       ).unfocus();
//                                                   });
//                                               if (value != null) {
//                                                 setState(
//                                                   () => room["roomNumber"] =
//                                                       value,
//                                                 );
//                                               }
//                                             },
//
//                                             child: Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(
//                                                   "Room",
//                                                   style: TextStyle(
//                                                     fontSize: 11.sp,
//                                                     color: const Color(
//                                                       0xFF9B9B9B,
//                                                     ),
//                                                     fontWeight: FontWeight.w500,
//                                                   ),
//                                                 ),
//                                                 SizedBox(height: 4.h),
//                                                 Row(
//                                                   children: [
//                                                     Expanded(
//                                                       child: Text(
//                                                         room["roomNumber"] ??
//                                                             "Select Room",
//                                                         style: TextStyle(
//                                                           fontSize: 12.sp,
//                                                           fontWeight:
//                                                               FontWeight.w700,
//                                                           color: const Color(
//                                                             0xFF000000,
//                                                           ),
//                                                         ),
//                                                         overflow: TextOverflow
//                                                             .ellipsis,
//                                                       ),
//                                                     ),
//                                                     Icon(
//                                                       Icons
//                                                           .keyboard_arrow_down_rounded,
//                                                       color: Colors.black,
//                                                       size: 18.sp,
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   SizedBox(height: 6.h),
//                                   const Divider(
//                                     color: Color(0xffEEEEEE),
//                                     thickness: 1,
//                                     height: 1,
//                                   ),
//                                   SizedBox(height: 6.h),
//                                   _buildCounterRow(
//                                     img: 'assets/images/dirper.png',
//                                     iconColor: const Color(0xFFFFB74D),
//                                     label: "Adult",
//                                     count: room["adultCount"],
//                                     maxCount: room["maxAdultCount"] ?? 0,
//                                     roomTypeSelected:
//                                         room["roomType"] != null &&
//                                         room["roomNumber"] != null,
//                                     onIncrease: () {
//                                       if (room["roomType"] == null) {
//                                         ScaffoldMessenger.of(
//                                           context,
//                                         ).showSnackBar(
//                                           const SnackBar(
//                                             content: Text(
//                                               "Please select room type first.",
//                                             ),
//                                           ),
//                                         );
//                                         return;
//                                       }
//                                       if (room["adultCount"] <
//                                           (room["maxAdultCount"] ?? 0)) {
//                                         setState(() => room["adultCount"]++);
//                                       }
//                                     },
//                                     onDecrease: () {
//                                       if (room["adultCount"] > 0) {
//                                         setState(() => room["adultCount"]--);
//                                       }
//                                     },
//                                   ),
//
//                                   _buildCounterRow(
//                                     img: 'assets/images/dirchild.png',
//                                     iconColor: const Color(0xFF8E24AA),
//                                     label: "Children",
//                                     count: room["childrenCount"],
//                                     maxCount: room["maxChildCount"] ?? 0,
//                                     roomTypeSelected:
//                                         room["roomType"] != null &&
//                                         room["roomNumber"] != null,
//                                     onIncrease: () {
//                                       if (room["roomType"] == null) {
//                                         ScaffoldMessenger.of(
//                                           context,
//                                         ).showSnackBar(
//                                           const SnackBar(
//                                             content: Text(
//                                               "Please select room type first.",
//                                             ),
//                                           ),
//                                         );
//                                         return;
//                                       }
//                                       if (room["childrenCount"] <
//                                           (room["maxChildCount"] ?? 0)) {
//                                         setState(() => room["childrenCount"]++);
//                                       }
//                                     },
//                                     onDecrease: () {
//                                       if (room["childrenCount"] > 0) {
//                                         setState(() => room["childrenCount"]--);
//                                       }
//                                     },
//                                   ),
//
//                                   SizedBox(height: 6.h),
//                                   Padding(
//                                     padding: EdgeInsets.symmetric(
//                                       horizontal: 12.w,
//                                       vertical: 8.h,
//                                     ),
//                                     child: Column(
//                                       children: [
//                                         if (room["selectedItems"] == null)
//                                           GestureDetector(
//                                             onTap: () async {
//                                               final provider =
//                                                   Provider.of<
//                                                     CheckAvailablityBybranchProvider
//                                                   >(context, listen: false);
//                                               if (checkOutDate == null ||
//                                                   provider.isLoading ||
//                                                   !provider.isAvailable ||
//                                                   room["roomType"] == null ||
//                                                   room["roomNumber"] == null) {
//                                                 ScaffoldMessenger.of(
//                                                   context,
//                                                 ).showSnackBar(
//                                                   const SnackBar(
//                                                     content: Text(
//                                                       "Please select room type and room first.",
//                                                     ),
//                                                     backgroundColor:
//                                                         Colors.orange,
//                                                   ),
//                                                 );
//                                                 return;
//                                               }
//                                               final selectedType =
//                                                   availabilityProvider
//                                                       .availabilityData
//                                                       ?.availableCount
//                                                       .firstWhere(
//                                                         (e) =>
//                                                             e.roomTypeName ==
//                                                             room["roomType"],
//                                                         orElse: () =>
//                                                             AvailableByBranchRoomType(
//                                                               roomTypeId: 0,
//                                                               roomTypeName: '',
//                                                               description: '',
//                                                               adultCount: 0,
//                                                               childCount: 0,
//                                                               basePrice: 0.0,
//                                                               discountDetails:
//                                                                   [],
//                                                               taxAmount: 0.0,
//                                                               branchId: 0,
//                                                               branchName: '',
//                                                               squareFeet: '',
//                                                               status: false,
//                                                               totalAmount: 0.0,
//                                                               totalAvailableRooms:
//                                                                   0,
//                                                               roomDetails: [],
//                                                               images: [],
//                                                               taxDetails: [],
//                                                               roomTypeAmenity:
//                                                                   [],
//                                                               addon: [],
//                                                             ),
//                                                       );
//
//                                               final personCount =
//                                                   (room["adultCount"] ?? 0) +
//                                                   (room["childrenCount"] ?? 0);
//                                               final result = await pushFast(
//                                                 context,
//                                                 SelectMoreScreen(
//                                                   previousSelection:
//                                                       room["selectedItems"],
//                                                   addOnData:
//                                                       selectedType?.addon,
//                                                   personCount: personCount > 0
//                                                       ? personCount
//                                                       : 1,
//                                                 ),
//                                                 ms: 100,
//                                               );
//                                               if (result != null) {
//                                                 setState(() {
//                                                   room["selectedItems"] =
//                                                       result;
//                                                 });
//                                               }
//                                             },
//
//                                             child: Container(
//                                               width: double.infinity,
//                                               decoration: BoxDecoration(
//                                                 color: const Color(0xFFFFF5F5),
//                                                 borderRadius:
//                                                     BorderRadius.circular(6.r),
//                                               ),
//                                               padding: EdgeInsets.symmetric(
//                                                 vertical: 8.h,
//                                               ),
//                                               alignment: Alignment.center,
//                                               child: Row(
//                                                 mainAxisAlignment:
//                                                     MainAxisAlignment.center,
//                                                 children: [
//                                                   Text(
//                                                     "Select More",
//                                                     style: TextStyle(
//                                                       color: const Color(
//                                                         0xFFEB5569,
//                                                       ),
//                                                       fontWeight:
//                                                           FontWeight.w600,
//                                                       fontSize: 13.sp,
//                                                     ),
//                                                   ),
//                                                   SizedBox(width: 4.w),
//                                                   Image.asset(
//                                                     'assets/images/addred.png',
//                                                     width: 16.w,
//                                                     height: 16.h,
//                                                     fit: BoxFit.contain,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//                                         if (room["selectedItems"] != null)
//                                           _buildSelectedItemsCard(
//                                             room["selectedItems"],
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }),
//                         ),
//                         SizedBox(height: 3.h),
//
//                         Text(
//                           "Guest Details",
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 13.sp,
//                             color: const Color(0xff000000),
//                           ),
//                         ),
//
//                         SizedBox(height: 6.h),
//                         Container(
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(8.r),
//                           ),
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 12.w,
//                             vertical: 10.h,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Expanded(
//                                     child: AlwaysOnTopDropdownField<String>(
//                                       label: "ID Proof",
//                                       value: selectedIdProof,
//                                       items: _idProof,
//                                       onChanged: (v) {
//                                         setState(() {
//                                           selectedIdProof = v;
//                                           guestNameController.clear();
//                                           idNumberController.clear();
//                                           notesController.clear();
//                                           _selectedFiles.clear();
//                                           dateController.clear();
//                                         });
//                                         if (v != null) {
//                                           _handleScanButtonTap();
//                                         }
//                                       },
//                                       suffixImagePath:
//                                           "assets/images/dropdown_arrow.png",
//                                       validator: (value) {
//                                         if (value == null) {
//                                           return "Please select guest type";
//                                         }
//                                         return null;
//                                       },
//                                     ),
//                                   ),
//                                   SizedBox(width: 12.w),
//                                   Expanded(
//                                     child: AlwaysOnTopTextField(
//                                       label: "Id Number",
//                                       suffixImagePath:
//                                           "assets/images/id_icon.png",
//                                       controller: idNumberController,
//                                       validator: (value) {
//                                         if (value == null || value.isEmpty) {
//                                           return "Please enter guest name";
//                                         }
//                                         return null;
//                                       },
//                                       onSuffixTap: () {
//                                         print("Suffix icon clicked!");
//                                       },
//                                     ),
//                                   ),
//                                 ],
//                               ),
//
//                               // _selectedFiles.isEmpty
//                               //     ? GestureDetector(
//                               //         onTap: handleAttachDocument,
//                               //         child: Container(
//                               //           width: 150.w,
//                               //           height: 26.h,
//                               //           decoration: BoxDecoration(
//                               //             color: Colors.white,
//                               //             borderRadius: BorderRadius.circular(
//                               //               6.r,
//                               //             ),
//                               //             border: Border.all(
//                               //               color: const Color(0xFFE8E8E8),
//                               //               width: 1,
//                               //             ),
//                               //           ),
//                               //           child: Padding(
//                               //             padding: EdgeInsets.symmetric(
//                               //               horizontal: 8.w,
//                               //             ),
//                               //             child: Row(
//                               //               mainAxisAlignment:
//                               //                   MainAxisAlignment.center,
//                               //               children: [
//                               //                 Image.asset(
//                               //                   'assets/images/doc.png',
//                               //                   width: 16.w,
//                               //                   height: 16.h,
//                               //                   fit: BoxFit.contain,
//                               //                 ),
//                               //                 SizedBox(width: 6.w),
//                               //                 Text(
//                               //                   "Attach Document",
//                               //                   style: TextStyle(
//                               //                     fontSize: 12.sp,
//                               //                     fontWeight: FontWeight.w600,
//                               //                     color: const Color(0xFF263238),
//                               //                   ),
//                               //                 ),
//                               //               ],
//                               //             ),
//                               //           ),
//                               //         ),
//                               //       )
//                               //     : GestureDetector(
//                               //         onTap: () {
//                               //           _showFullScreenPhotoViewer();
//                               //         },
//                               //         child: Container(
//                               //           width: double.infinity,
//                               //           height: 29.h,
//                               //           decoration: BoxDecoration(
//                               //             color: const Color(0xFFE5EAE6),
//                               //             borderRadius: BorderRadius.circular(
//                               //               6.r,
//                               //             ),
//                               //           ),
//                               //           child: Padding(
//                               //             padding: EdgeInsets.symmetric(
//                               //               horizontal: 8.w,
//                               //             ),
//                               //             child: Row(
//                               //               mainAxisAlignment:
//                               //                   MainAxisAlignment.center,
//                               //               children: [
//                               //                 Image.asset(
//                               //                   'assets/images/doc.png',
//                               //                   width: 16.w,
//                               //                   height: 16.h,
//                               //                   fit: BoxFit.contain,
//                               //                 ),
//                               //                 SizedBox(width: 6.w),
//                               //                 Expanded(
//                               //                   child: Text(
//                               //                     _selectedFileName ?? '',
//                               //                     overflow: TextOverflow.ellipsis,
//                               //                     style: TextStyle(
//                               //                       fontSize: 12.sp,
//                               //                       fontWeight: FontWeight.w600,
//                               //                       color: const Color(
//                               //                         0xFF263238,
//                               //                       ),
//                               //                     ),
//                               //                   ),
//                               //                 ),
//                               //                 GestureDetector(
//                               //                   onTap: () {
//                               //                     setState(() {
//                               //                       _selectedFile = null;
//                               //                       _selectedFileName = null;
//                               //                     });
//                               //                   },
//                               //                   child: Icon(
//                               //                     Icons.close,
//                               //                     size: 14.sp,
//                               //                     color: const Color(0xFF263238),
//                               //                   ),
//                               //                 ),
//                               //               ],
//                               //             ),
//                               //           ),
//                               //         ),
//                               //       ),
//                               SizedBox(height: 10.h),
//
//                               // buildHypenLabeledField(
//                               //   "ID Number",
//                               //   "--Enter ID Number--",
//                               //   hintImagePath: 'assets/images/mobile_icon.png',
//                               //   controller: idNumberController,
//                               //   labelColor: Color(0xff3A3C43),
//                               //   hintColor: Color(0xff6F7176),
//                               //   labelFontWeight: FontWeight.w600,
//                               //   isRequired: true,
//                               // ),
//                               AlwaysOnTopTextField(
//                                 label: "Guest Name",
//                                 suffixImagePath: "assets/images/first_name.png",
//                                 controller: guestNameController,
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return "Please enter guest name";
//                                   }
//                                   return null;
//                                 },
//                                 onSuffixTap: () {
//                                   print("Suffix icon clicked!");
//                                 },
//                               ),
//
//                               //
//                               // buildHypenLabeledField(
//                               //   "Guest Name",
//                               //   "--Enter Guest Name--",
//                               //   hintImagePath: 'assets/images/first_name.png',
//                               //   controller: guestNameController,
//                               //   labelColor: Color(0xff3A3C43),
//                               //   hintColor: Color(0xff6F7176),
//                               //   labelFontWeight: FontWeight.w600,
//                               //   isRequired: true,
//                               // ),
//                               SizedBox(height: 10.h),
//                               AlwaysOnTopTextField(
//                                 label: "Mobile Number",
//                                 suffixImagePath:
//                                     "assets/images/email_icons.png",
//                                 controller: guestMobileController,
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return "Please enter Mobile Number";
//                                   }
//                                   return null;
//                                 },
//                                 onSuffixTap: () {
//                                   print("Suffix icon clicked!");
//                                 },
//                               ),
//                               SizedBox(height: 10.h),
//
//                               // buildHypenLabeledField(
//                               //   "Mobile Number",
//                               //   "--Enter Mobile Number--",
//                               //   hintImagePath: 'assets/images/email_icons.png',
//                               //   controller: guestMobileController,
//                               //   labelColor: Color(0xff3A3C43),
//                               //   hintColor: Color(0xff6F7176),
//                               //   keyboardType: TextInputType.number,
//                               //   length: 10,
//                               //   labelFontWeight: FontWeight.w600,
//                               //   isRequired: true,
//                               // ),
//                               AlwaysOnTopDatePickerField(
//                                 label: "DOB",
//                                 value: selectedDate,
//                                 controller: dateController,
//                                 suffixImagePath:
//                                     "assets/images/date_picker_direc.png",
//                                 allowFutureDates: true,
//                                 dateOnly: true,
//                                 onChanged: (picked) {
//                                   setState(() {
//                                     selectedDate = picked;
//                                     dateController.text =
//                                         "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
//                                   });
//                                 },
//                               ),
//                               SizedBox(height: 10.h),
//
//                               // buildHyphenDatePickerFields(
//                               //   context: context,
//                               //   label: "DOB",
//                               //   value: selectedDate,
//                               //   controller: dateController,
//                               //   showCalendarIcon: false,
//                               //   prefixImagePath: 'assets/images/email_icons.png',
//                               //   valueFontWeight: FontWeight.w500,
//                               //   valueColor: const Color(0xff6F7176),
//                               //   labelStyle: TextStyle(
//                               //     fontSize: isTablet ? 8.sp : 12.5.sp,
//                               //     color: const Color(0xff3A3C43),
//                               //     fontWeight: FontWeight.w600,
//                               //   ),
//                               //   dateOnly: true,
//                               //   onChanged: (picked) {
//                               //     setState(() {
//                               //       selectedDate = picked;
//                               //       dateController.text =
//                               //           "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
//                               //     });
//                               //   },
//                               // ),
//                               SizedBox(height: 10.h),
//
//                               AlwaysOnTopTextField(
//                                 label: "Email Address",
//                                 suffixImagePath:
//                                     "assets/images/mobile_icon.png",
//                                 controller: guestEmailController,
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return "Please enter guest name";
//                                   }
//                                   return null;
//                                 },
//                                 onSuffixTap: () {
//                                   print("Suffix icon clicked!");
//                                 },
//                               ),
//
//                               // buildHypenLabeledField(
//                               //   "Email Address",
//                               //   "--Enter Email Address--",
//                               //   hintImagePath: 'assets/images/mobile_icon.png',
//                               //   controller: guestEmailController,
//                               //   labelColor: Color(0xff3A3C43),
//                               //   hintColor: Color(0xff6F7176),
//                               //   labelFontWeight: FontWeight.w600,
//                               // ),
//                               // SizedBox(height: 7.h),
//                               SizedBox(height: 10.h),
//
//                               AlwaysOnTopTextField(
//                                 label: "Address",
//                                 maxLines: 4,
//                                 controller: notesController,
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return "Please enter guest name";
//                                   }
//                                   return null;
//                                 },
//                                 onSuffixTap: () {
//                                   print("Suffix icon clicked!");
//                                 },
//                               ),
//                               SizedBox(height: 10.h),
//                               Text(
//                                 "Attachments",
//                                 style: TextStyle(
//                                   color: Color(0xFF121319),
//                                   fontSize: 12.sp,
//                                 ),
//                               ),
//                               SizedBox(height: 5.h),
//                               Column(
//                                 children: [
//                                   for (
//                                     int i = 0;
//                                     i < _selectedFiles.length;
//                                     i++
//                                   )
//                                     Padding(
//                                       padding: EdgeInsets.only(bottom: 8.h),
//                                       child: GestureDetector(
//                                         onTap: () {
//                                           // Check if it's a network file (has path starting with http)
//                                           if (_selectedFiles[i].path
//                                                   ?.startsWith('http') ==
//                                               true) {
//                                             _showNetworkDocumentDialog(
//                                               _selectedFiles[i].path!,
//                                             );
//                                           } else if (_selectedFiles[i].bytes !=
//                                               null) {
//                                             _showFilePreview(_selectedFiles[i]);
//                                           } else {
//                                             ScaffoldMessenger.of(
//                                               context,
//                                             ).showSnackBar(
//                                               SnackBar(
//                                                 content: Text(
//                                                   'Cannot preview ${_selectedFiles[i].name}',
//                                                 ),
//                                                 backgroundColor: Colors.red,
//                                               ),
//                                             );
//                                           }
//                                         },
//                                         child: Container(
//                                           width: double.infinity,
//                                           height: 35.h,
//                                           decoration: BoxDecoration(
//                                             color: const Color(0xFFE5EAE6),
//                                             borderRadius: BorderRadius.circular(
//                                               6.r,
//                                             ),
//                                           ),
//                                           child: Padding(
//                                             padding: EdgeInsets.symmetric(
//                                               horizontal: 8.w,
//                                             ),
//                                             child: Row(
//                                               children: [
//                                                 // Different icon for network files
//                                                 _selectedFiles[i].path
//                                                             ?.startsWith(
//                                                               'http',
//                                                             ) ==
//                                                         true
//                                                     ? Icon(
//                                                         Icons.cloud_download,
//                                                         size: 16.sp,
//                                                       )
//                                                     : _getFileIcon(
//                                                         _selectedFiles[i],
//                                                       ),
//                                                 SizedBox(width: 6.w),
//                                                 Expanded(
//                                                   child: Column(
//                                                     mainAxisAlignment:
//                                                         MainAxisAlignment
//                                                             .center,
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .start,
//                                                     children: [
//                                                       Text(
//                                                         _selectedFiles[i].name,
//                                                         overflow: TextOverflow
//                                                             .ellipsis,
//                                                         style: TextStyle(
//                                                           fontSize: 12.sp,
//                                                           fontWeight:
//                                                               FontWeight.w600,
//                                                           color: const Color(
//                                                             0xFF263238,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                       if (_selectedFiles[i].path
//                                                               ?.startsWith(
//                                                                 'http',
//                                                               ) ==
//                                                           true)
//                                                         Text(
//                                                           'Network Document',
//                                                           style: TextStyle(
//                                                             fontSize: 10.sp,
//                                                             color: Colors.blue,
//                                                           ),
//                                                         ),
//                                                     ],
//                                                   ),
//                                                 ),
//                                                 GestureDetector(
//                                                   onTap: () {
//                                                     setState(() {
//                                                       _selectedFiles.removeAt(
//                                                         i,
//                                                       );
//                                                     });
//                                                   },
//                                                   child: Icon(
//                                                     Icons.close,
//                                                     size: 14.sp,
//                                                     color: const Color(
//                                                       0xFF263238,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   if (_selectedFiles.isEmpty)
//                                     // Your existing "no files" UI here
//                                     GestureDetector(
//                                       onTap: handleAttachDocument,
//                                       child: CustomPaint(
//                                         painter: DashedBorderPainter(),
//                                         child: Container(
//                                           width: double.infinity,
//                                           decoration: BoxDecoration(
//                                             color: Colors.white,
//                                             borderRadius: BorderRadius.circular(
//                                               8.r,
//                                             ),
//                                           ),
//                                           child: Center(
//                                             child: Column(
//                                               mainAxisSize: MainAxisSize.min,
//                                               children: [
//                                                 SizedBox(height: 10.h),
//                                                 Text(
//                                                   "Click to Upload",
//                                                   style: TextStyle(
//                                                     fontSize: 12.sp,
//                                                     fontWeight: FontWeight.w900,
//                                                     color: const Color(
//                                                       0xFF0B0B0B,
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 SizedBox(height: 2.h),
//                                                 Text(
//                                                   "Supports: JPG, PNG, PDF Up to 500KB",
//                                                   style: TextStyle(
//                                                     fontSize: 12.sp,
//                                                     fontWeight: FontWeight.w400,
//                                                     color: const Color(
//                                                       0xFF767676,
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 SizedBox(height: 10.h),
//                                                 Container(
//                                                   width: 88.w,
//                                                   height: 30.h,
//                                                   decoration: BoxDecoration(
//                                                     color: Colors.white,
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           6.r,
//                                                         ),
//                                                     border: Border.all(
//                                                       color: const Color(
//                                                         0xFF1FA155,
//                                                       ),
//                                                       width: 1,
//                                                     ),
//                                                   ),
//                                                   child: Center(
//                                                     child: Text(
//                                                       "Browse files",
//                                                       style: TextStyle(
//                                                         fontSize: 12.sp,
//                                                         fontWeight:
//                                                             FontWeight.w600,
//                                                         color: const Color(
//                                                           0xFF1FA155,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 SizedBox(height: 10.h),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     )
//                                   else
//                                     GestureDetector(
//                                       onTap: _showAttachmentOptions,
//                                       child: Container(
//                                         margin: EdgeInsets.only(top: 8.h),
//                                         width: double.infinity,
//                                         decoration: BoxDecoration(
//                                           color: const Color(0xFFFFF5F5),
//                                           borderRadius: BorderRadius.circular(
//                                             6.r,
//                                           ),
//                                         ),
//                                         padding: EdgeInsets.symmetric(
//                                           vertical: 8.h,
//                                         ),
//                                         alignment: Alignment.center,
//                                         child: Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.center,
//                                           children: [
//                                             Text(
//                                               "Select More Files",
//                                               style: TextStyle(
//                                                 color: const Color(0xFFEB5569),
//                                                 fontWeight: FontWeight.w600,
//                                                 fontSize: 13.sp,
//                                               ),
//                                             ),
//                                             SizedBox(width: 4.w),
//                                             Image.asset(
//                                               'assets/images/addred.png',
//                                               width: 16.w,
//                                               height: 16.h,
//                                               fit: BoxFit.contain,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: 14.h),
//                         Text(
//                           "Company Details",
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 13.sp,
//                             color: const Color(0xff000000),
//                           ),
//                         ),
//                         SizedBox(height: 6.h),
//                         Container(
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(8.r),
//                           ),
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 12.w,
//                             vertical: 10.h,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               buildHypenLabeledField(
//                                 "Company Name",
//                                 "--Enter Company--",
//                                 hintImagePath: 'assets/images/company.png',
//                                 controller: companyController,
//                                 labelColor: Color(0xff3A3C43),
//                                 hintColor: Color(0xff6F7176),
//                                 labelFontWeight: FontWeight.w600,
//                               ),
//
//                               buildHypenLabeledField(
//                                 "GST Number",
//                                 "--Enter GST No--",
//                                 hintImagePath: 'assets/images/gst.png',
//                                 controller: gstController,
//                                 labelColor: Color(0xff3A3C43),
//                                 hintColor: Color(0xff6F7176),
//                                 labelFontWeight: FontWeight.w600,
//                               ),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: 7.h),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               "Collect Payment",
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 13.sp,
//                                 color: const Color(0xff000000),
//                               ),
//                             ),
//                             ElevatedButton.icon(
//                               onPressed: () {
//                                 setState(() {
//                                   paymentEntries.add({
//                                     "amountController": TextEditingController(),
//                                     "paymentMethod": null,
//                                     "refController": TextEditingController(),
//                                     "isOriginal": false, // NEW ENTRY
//                                   });
//                                 });
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xFFFFFFFF),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(6.r),
//                                 ),
//                                 padding: EdgeInsets.symmetric(horizontal: 6.w),
//                                 minimumSize: Size(0.w, 26.h),
//                                 elevation: 0,
//                               ),
//                               icon: Padding(
//                                 padding: EdgeInsets.zero,
//                                 child: Icon(
//                                   Icons.add,
//                                   color: const Color(0xff2A2A2A),
//                                   size: 18.sp,
//                                   weight: 900,
//                                 ),
//                               ),
//                               label: Text(
//                                 "Add Payment",
//                                 style: TextStyle(
//                                   fontSize: 11.sp,
//                                   fontWeight: FontWeight.bold,
//                                   color: const Color(0xff2A2A2A),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//
//                         SizedBox(height: 3.h),
//                         Column(
//                           children: List.generate(paymentEntries.length, (
//                             index,
//                           ) {
//                             final payment = paymentEntries[index];
//                             return Container(
//                               margin: EdgeInsets.only(bottom: 10.h),
//                               width: double.infinity,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(8.r),
//                               ),
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 12.w,
//                                 vertical: 10.h,
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Payment ${index + 1}",
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: 12.sp,
//                                           color: const Color(0xFF000000),
//                                         ),
//                                       ),
//                                       if (paymentEntries.length > 1)
//                                         GestureDetector(
//                                           onTap: () {
//                                             setState(() {
//                                               paymentEntries.removeAt(index);
//                                             });
//                                           },
//                                           child: Image.asset(
//                                             'assets/images/resclose.png',
//                                             width: 18.w,
//                                             height: 18.h,
//                                             fit: BoxFit.contain,
//                                             color: Colors.black,
//                                           ),
//                                         ),
//                                     ],
//                                   ),
//                                   SizedBox(height: 8.h),
//                                   buildHypenLabeledField(
//                                     "Amount",
//                                     "--Enter Amount--",
//                                     hintImagePath:
//                                         'assets/images/first_name.png',
//                                     controller: payment["amountController"],
//                                     labelColor: const Color(0xff3A3C43),
//                                     keyboardType: TextInputType.number,
//                                     inputFormatters: [
//                                       FilteringTextInputFormatter.allow(
//                                         RegExp(r'^\d+\.?\d{0,2}'),
//                                       ),
//                                     ],
//                                     hintColor: const Color(0xff6F7176),
//                                     labelFontWeight: FontWeight.w600,
//                                     onChanged: (value) {
//                                       final enteredAmount =
//                                           double.tryParse(value) ?? 0.0;
//                                       final otherPayments = paymentEntries
//                                           .fold<double>(
//                                             0.0,
//                                             (sum, entry) => entry == payment
//                                                 ? sum
//                                                 : sum +
//                                                       (double.tryParse(
//                                                             entry["amountController"]
//                                                                 .text,
//                                                           ) ??
//                                                           0.0),
//                                           );
//                                       final totalDue =
//                                           (grandTotal -
//                                           _originalBooking!.totalPaidAmount);
//                                       // Round to 2 decimal places to avoid floating point inaccuracies
//                                       final roundedTotalDue =
//                                           (totalDue * 100).round() / 100.0;
//                                       if (enteredAmount > roundedTotalDue) {
//                                         payment["amountController"].text =
//                                             roundedTotalDue.toStringAsFixed(2);
//                                       }
//                                     },
//                                   ),
//                                   SizedBox(height: 6.h),
//                                   buildDirectWalkInDropdown(
//                                     label: "Payment Method",
//                                     value: payment["paymentMethod"],
//                                     items: const ['Cash', 'Card', 'UPI',],
//                                     onChanged: (v) => setState(
//                                       () => payment["paymentMethod"] = v,
//                                     ),
//                                     iconPath: 'assets/images/email_icons.png',
//                                     labelFontSize: 12.5.sp,
//                                     arrowIconSize: 20.sp,
//                                     labelFontWeight: FontWeight.w600,
//                                   ),
//                                   SizedBox(height: 6.h),
//                                   buildHypenLabeledField(
//                                     "Reference No",
//                                     "--Enter Reference No--",
//                                     hintImagePath: 'assets/images/company.png',
//                                     controller: payment["refController"],
//                                     labelColor: const Color(0xff3A3C43),
//                                     hintColor: const Color(0xff6F7176),
//                                     labelFontWeight: FontWeight.w600,
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }),
//                         ),
//                         SizedBox(height: 4.h),
//                         Text(
//                           "Discount",
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 13.sp,
//                             color: const Color(0xff000000),
//                           ),
//                         ),
//                         SizedBox(height: 6.h),
//                         Container(
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(8.r),
//                           ),
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 12.w,
//                             vertical: 10.h,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               buildHypenLabeledField(
//                                 "Discount by",
//                                 "--Enter discount--",
//                                 hintImagePath:
//                                     'assets/images/discount_green.png',
//                                 controller: TextEditingController(),
//                                 labelColor: const Color(0xff3A3C43),
//                                 hintColor: const Color(0xff6F7176),
//                                 labelFontWeight: FontWeight.w600,
//                                 radioOptions: ['Amount', 'Percentage'],
//                                 selectedRadioValue: selectedDiscountType,
//                                 onRadioChanged: (val) {
//                                   setState(() => selectedDiscountType = val);
//                                 },
//                               ),
//                               buildHypenLabeledField(
//                                 "Amount",
//                                 "--Enter Amount--",
//                                 hintImagePath: 'assets/images/gst.png',
//                                 controller: discountAmountController,
//                                 labelColor: Color(0xff3A3C43),
//                                 hintColor: Color(0xff6F7176),
//                                 labelFontWeight: FontWeight.w600,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             } else {
//               return const SizedBox.shrink();
//             }
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildSelectedItemsCard(Map<String, dynamic> selectedItems) {
//     final addOns = (selectedItems["addOns"] as List?) ?? [];
//     final services = (selectedItems["services"] as List?) ?? [];
//     final hasPackage = selectedItems["package"] != null;
//
//     if (addOns.isEmpty && services.isEmpty && !hasPackage) {
//       return GestureDetector(
//         onTap: () async {
//           final provider = Provider.of<CheckAvailablityBybranchProvider>(
//             context,
//             listen: false,
//           );
//
//           final selectedType = provider.availabilityData?.availableCount
//               .firstWhere(
//                 (e) => e.roomTypeName == roomDetails.first["roomType"],
//                 orElse: () => AvailableByBranchRoomType(
//                   roomTypeId: 0,
//                   roomTypeName: '',
//                   description: '',
//                   adultCount: 0,
//                   childCount: 0,
//                   basePrice: 0.0,
//                   discountDetails: [],
//                   taxAmount: 0.0,
//                   branchId: 0,
//                   branchName: '',
//                   squareFeet: '',
//                   status: false,
//                   totalAmount: 0.0,
//                   totalAvailableRooms: 0,
//                   roomDetails: [],
//                   images: [],
//                   taxDetails: [],
//                   roomTypeAmenity: [],
//                   addon: [],
//                 ),
//               );
//
//           final result = await pushFast(
//             context,
//             SelectMoreScreen(
//               previousSelection: selectedItems,
//               addOnData: selectedType?.addon,
//             ),
//             ms: 100,
//           );
//
//           if (result != null) {
//             setState(() {
//               selectedItems
//                 ..clear()
//                 ..addAll(result);
//             });
//           }
//         },
//         child: Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: const Color(0xFFFFF5F5),
//             borderRadius: BorderRadius.circular(6.r),
//           ),
//           padding: EdgeInsets.symmetric(vertical: 8.h),
//           alignment: Alignment.center,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 "Select More",
//                 style: TextStyle(
//                   color: const Color(0xFFEB5569),
//                   fontWeight: FontWeight.w600,
//                   fontSize: 13.sp,
//                 ),
//               ),
//               SizedBox(width: 4.w),
//               Image.asset(
//                 'assets/images/addred.png',
//                 width: 16.w,
//                 height: 16.h,
//                 fit: BoxFit.contain,
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     bool isExpanded = selectedItems["isExpanded"] ?? true;
//     final items = [
//       ...addOns,
//       ...services,
//       if (selectedItems["package"] != null) selectedItems["package"],
//     ];
//
//     return Column(
//       children: [
//         InkWell(
//           onTap: () {
//             setState(() {
//               selectedItems["isExpanded"] = !isExpanded;
//             });
//           },
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       width: 26.w,
//                       height: 22.h,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFE8EFE8),
//                         borderRadius: BorderRadius.circular(4.r),
//                       ),
//                       child: Icon(
//                         isExpanded
//                             ? Icons.keyboard_arrow_up_rounded
//                             : Icons.keyboard_arrow_down_rounded,
//                         size: 18.sp,
//                         color: const Color(0xFF000000),
//                       ),
//                     ),
//                     SizedBox(width: 4.w),
//                     Text(
//                       "Selected Items - ${items.length.toString().padLeft(2, '0')}",
//                       style: TextStyle(
//                         fontSize: 13.sp,
//                         fontWeight: FontWeight.w700,
//                         color: const Color(0xFF000000),
//                       ),
//                     ),
//                   ],
//                 ),
//                 GestureDetector(
//                   onTap: () async {
//                     final provider =
//                         Provider.of<CheckAvailablityBybranchProvider>(
//                           context,
//                           listen: false,
//                         );
//                     final selectedRoomTypeName = roomDetails.isNotEmpty
//                         ? roomDetails.first["roomType"]
//                         : null;
//
//                     if (selectedRoomTypeName == null) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text(
//                             "Please select room type and room first.",
//                           ),
//                           backgroundColor: Colors.orange,
//                         ),
//                       );
//                       return;
//                     }
//
//                     final selectedType = provider
//                         .availabilityData
//                         ?.availableCount
//                         .firstWhere(
//                           (e) => e.roomTypeName == selectedRoomTypeName,
//                           orElse: () => AvailableByBranchRoomType(
//                             roomTypeId: 0,
//                             roomTypeName: '',
//                             description: '',
//                             adultCount: 0,
//                             childCount: 0,
//                             basePrice: 0.0,
//                             discountDetails: [],
//                             taxAmount: 0.0,
//                             branchId: 0,
//                             branchName: '',
//                             squareFeet: '',
//                             status: false,
//                             totalAmount: 0.0,
//                             totalAvailableRooms: 0,
//                             roomDetails: [],
//                             images: [],
//                             taxDetails: [],
//                             roomTypeAmenity: [],
//                             addon: [],
//                           ),
//                         );
//
//                     final matchingRoom = roomDetails.firstWhere(
//                       (r) => r["roomType"] == selectedRoomTypeName,
//                       orElse: () => {},
//                     );
//
//                     final currentAdultCount = matchingRoom["adultCount"] ?? 0;
//                     final currentChildCount =
//                         matchingRoom["childrenCount"] ?? 0;
//                     final totalPersons = currentAdultCount + currentChildCount;
//
//                     final previousPackageCount =
//                         selectedItems["package"]?["personCount"] ?? 1;
//                     final effectivePersonCount = totalPersons > 0
//                         ? totalPersons
//                         : previousPackageCount;
//
//                     final result = await pushFast(
//                       context,
//                       SelectMoreScreen(
//                         previousSelection: selectedItems,
//                         addOnData: selectedType?.addon,
//                         personCount: effectivePersonCount,
//                       ),
//                       ms: 100,
//                     );
//
//                     if (result != null) {
//                       setState(() {
//                         selectedItems
//                           ..clear()
//                           ..addAll(result);
//                       });
//                     }
//                   },
//
//                   child: Row(
//                     children: [
//                       Text(
//                         "Select More",
//                         style: TextStyle(
//                           color: const Color(0xFFEB5569),
//                           fontWeight: FontWeight.w600,
//                           fontSize: 13.sp,
//                         ),
//                       ),
//                       SizedBox(width: 4.w),
//                       Image.asset(
//                         'assets/images/addred.png',
//                         width: 16.w,
//                         height: 16.h,
//                         fit: BoxFit.contain,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//         // Items section
//         if (isExpanded)
//           Padding(
//             padding: EdgeInsets.only(left: 3.w, right: 3.w, bottom: 10.h),
//             child: Column(
//               children: items.map((item) {
//                 final String title = item["title"] ?? "Unnamed Item";
//                 final String subtitle =
//                     item["description"] ??
//                     item["subtitle"] ??
//                     (item["type"] == "Service"
//                         ? "Additional service charge"
//                         : "Additional add-on charge");
//                 final double unitPrice = (item["price"] ?? 0.0).toDouble();
//                 final int count = (item["count"] ?? 1);
//                 final double total = (item["totalPrice"] ?? (unitPrice * count))
//                     .toDouble();
//                 final String type = item["type"] ?? "Add-On";
//
//                 return Container(
//                   margin: EdgeInsets.only(top: 8.h),
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 8.w,
//                     vertical: 10.h,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10.r),
//                     border: Border.all(color: const Color(0xFFE8E8E8)),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // 🔹 LEFT SIDE
//                       Expanded(
//                         flex: 3,
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               type == "Service" ? "$count × $title" : title,
//                               style: TextStyle(
//                                 fontSize: 12.sp,
//                                 fontWeight: FontWeight.w600,
//                                 color: const Color(0xFF000000),
//                               ),
//                               maxLines: 2,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             SizedBox(height: 4.h),
//                             Text(
//                               subtitle,
//                               style: TextStyle(
//                                 fontSize: 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       SizedBox(width: 10.w),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           Text(
//                             "₹${total.toStringAsFixed(0)}",
//                             style: TextStyle(
//                               fontSize: 12.sp,
//                               fontWeight: FontWeight.bold,
//                               color: const Color(0xFF00A651),
//                             ),
//                           ),
//                           SizedBox(height: 4.h),
//                           if (type == "Service")
//                             Text(
//                               "₹${unitPrice.toStringAsFixed(0)} per service",
//                               style: TextStyle(
//                                 fontSize: 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                             )
//                           else if (type == "Add-On")
//                             Text(
//                               "per add-on",
//                               style: TextStyle(
//                                 fontSize: 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                             )
//                           else if (type == "Package")
//                             Text(
//                               "₹${item["totalAmountWithTax"]?.toStringAsFixed(0) ?? "0"} ",
//                               style: TextStyle(
//                                 fontSize: 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                             ),
//                         ],
//                       ),
//
//                       SizedBox(width: 8.w),
//                       GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             if (type == "Add-On") {
//                               (selectedItems["addOns"] as List).removeWhere(
//                                 (a) => a["title"] == title,
//                               );
//                             } else if (type == "Service") {
//                               (selectedItems["services"] as List).removeWhere(
//                                 (a) => a["title"] == title,
//                               );
//                             } else if (type == "Package" &&
//                                 selectedItems["package"]?["title"] == title) {
//                               selectedItems["package"] = null;
//                             }
//
//                             if ((selectedItems["addOns"] as List).isEmpty &&
//                                 (selectedItems["services"] as List?)?.isEmpty !=
//                                     false &&
//                                 selectedItems["package"] == null) {
//                               selectedItems.clear();
//                             }
//                           });
//                         },
//                         child: Container(
//                           width: 30.w,
//                           height: 30.h,
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFFFF1F2),
//                             borderRadius: BorderRadius.circular(5.r),
//                           ),
//                           child: Padding(
//                             padding: EdgeInsets.all(4.w),
//                             child: Image.asset(
//                               'assets/images/trash.png',
//                               width: 18.w,
//                               height: 18.h,
//                               fit: BoxFit.contain,
//                               color: Color(0xffE13535),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//       ],
//     );
//   }
//
//   Future<String?> showRoomTypeBottomSheetUI(
//     BuildContext context,
//     String? currentSelection,
//   ) async {
//     final provider = Provider.of<CheckAvailablityBybranchProvider>(
//       context,
//       listen: false,
//     );
//     final availableRoomTypes = provider.availabilityData?.availableCount ?? [];
//
//     if (availableRoomTypes.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("No available room types found."),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return null;
//     }
//
//     return await showModalBottomSheet<String>(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (ctx) {
//         final isTablet = ScreenUtil().screenWidth > 600;
//         return Stack(
//           clipBehavior: Clip.none,
//           alignment: Alignment.topCenter,
//           children: [
//             Container(
//               padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 24.h),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(
//                   top: Radius.circular(isTablet ? 20.r : 16.r),
//                 ),
//               ),
//               child: SafeArea(
//                 top: false,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Row(
//                       children: [
//                         Image.asset(
//                           'assets/images/room.png',
//                           height: isTablet ? 15.w : 22.w,
//                           width: isTablet ? 15.w : 22.w,
//                         ),
//                         SizedBox(width: 12.w),
//                         Expanded(
//                           child: Text(
//                             'Select Room Type',
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 13.sp,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                           icon: Icon(
//                             Icons.close,
//                             size: isTablet ? 10.sp : 20.sp,
//                           ),
//                           onPressed: () => Navigator.pop(context),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 4.h),
//
//                     ConstrainedBox(
//                       constraints: BoxConstraints(maxHeight: 500.h),
//                       child: ListView.separated(
//                         shrinkWrap: true,
//                         itemCount: availableRoomTypes.length,
//                         separatorBuilder: (_, __) => SizedBox(height: 4.h),
//                         itemBuilder: (context, index) {
//                           final roomType = availableRoomTypes[index];
//                           final isSelected =
//                               roomType.roomTypeName == currentSelection;
//                           return GestureDetector(
//                             onTap: () =>
//                                 Navigator.pop(context, roomType.roomTypeName),
//                             child: Container(
//                               padding: EdgeInsets.symmetric(
//                                 vertical: 8.h,
//                                 horizontal: 14.w,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: isSelected
//                                     ? const Color(0xFFE9F3E3)
//                                     : Colors.white,
//                                 borderRadius: BorderRadius.circular(8.r),
//                                 border: Border.all(
//                                   color: isSelected
//                                       ? const Color(0xFF75985E)
//                                       : Colors.transparent,
//                                   width: 1.2,
//                                 ),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: const Color(
//                                       0xFF000000,
//                                     ).withOpacity(0.05),
//                                     blurRadius: 32,
//                                     offset: const Offset(0, 0),
//                                   ),
//                                 ],
//                               ),
//                               child: Row(
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: BorderRadius.circular(8.r),
//                                     child: Image.asset(
//                                       'assets/images/rooms.png',
//                                       height: isTablet ? 35.w : 50.w,
//                                       width: isTablet ? 35.w : 50.w,
//                                       fit: BoxFit.cover,
//                                     ),
//                                   ),
//                                   SizedBox(width: 14.w),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Text(
//                                               roomType.roomTypeName,
//                                               style: TextStyle(
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 12.sp,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF3B3B3B),
//                                               ),
//                                             ),
//                                             Text(
//                                               "₹${roomType.basePrice.toStringAsFixed(0)}",
//                                               style: TextStyle(
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 14.sp,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF14BA6D),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         SizedBox(height: 6.h),
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Flexible(
//                                               child: Text(
//                                                 roomType.description,
//                                                 maxLines: 1,
//                                                 overflow: TextOverflow.ellipsis,
//                                                 style: TextStyle(
//                                                   fontSize: isTablet
//                                                       ? 8.sp
//                                                       : 10.sp,
//                                                   color: const Color(
//                                                     0xFF9B9B9B,
//                                                   ),
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                               ),
//                                             ),
//                                             Text(
//                                               "Base Price",
//                                               style: TextStyle(
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 10.sp,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF667085),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             Positioned(
//               top: -50.h,
//               child: GestureDetector(
//                 onTap: () {
//                   Navigator.of(context).pop();
//                 },
//                 child: Container(
//                   width: 45.w,
//                   height: 45.w,
//                   decoration: const BoxDecoration(
//                     color: Color(0xFF484640),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black26,
//                         blurRadius: 6,
//                         spreadRadius: 1,
//                       ),
//                     ],
//                   ),
//                   child: Icon(Icons.close, color: Colors.white, size: 20.sp),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Future<String?> showRoomNumberBottomSheetUI(
//     BuildContext context,
//     String selectedRoomType,
//   ) async {
//     final provider = Provider.of<CheckAvailablityBybranchProvider>(
//       context,
//       listen: false,
//     );
//     final selectedType = provider.availabilityData?.availableCount.firstWhere(
//       (e) => e.roomTypeName == selectedRoomType,
//       orElse: () => AvailableByBranchRoomType(
//         roomTypeId: 0,
//         roomTypeName: '',
//         description: '',
//         adultCount: 0,
//         childCount: 0,
//         basePrice: 0.0,
//         discountDetails: [],
//         taxAmount: 0.0,
//         branchId: 0,
//         branchName: '',
//         squareFeet: '',
//         status: false,
//         totalAmount: 0.0,
//         totalAvailableRooms: 0,
//         roomDetails: [],
//         images: [],
//         taxDetails: [],
//         roomTypeAmenity: [],
//         addon: [],
//       ),
//     );
//
//     if (selectedType == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select a room type first."),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return null;
//     }
//
//     final usedRoomNumbers = roomDetails
//         .map((r) => r["roomNumber"])
//         .where((r) => r != null)
//         .cast<String>()
//         .toList();
//
//     final availableRooms = selectedType.roomDetails
//         .where(
//           (r) =>
//               r.roomStatus.toLowerCase() != "occupied" &&
//               !usedRoomNumbers.contains(r.roomNo),
//         )
//         .toList();
//
//     if (availableRooms.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("No rooms available for this type.")),
//       );
//       return null;
//     }
//
//     String? selectedRoom;
//     return await showModalBottomSheet<String>(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) {
//         final isTablet = ScreenUtil().screenWidth > 600;
//         final screenHeight = MediaQuery.of(context).size.height;
//
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return Stack(
//               clipBehavior: Clip.none,
//               alignment: Alignment.topCenter,
//               children: [
//                 Container(
//                   padding: EdgeInsets.fromLTRB(20.w, 7.h, 20.w, 35.h),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(isTablet ? 20.r : 24.r),
//                     ),
//                   ),
//                   child: SafeArea(
//                     top: false,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Image.asset(
//                               'assets/images/room.png',
//                               height: isTablet ? 16.w : 22.w,
//                               width: isTablet ? 16.w : 22.w,
//                             ),
//                             SizedBox(width: 10.w),
//                             Expanded(
//                               child: Text(
//                                 'Select Room Number',
//                                 style: TextStyle(
//                                   fontSize: isTablet ? 9.sp : 14.sp,
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF000000),
//                                 ),
//                               ),
//                             ),
//                             IconButton(
//                               onPressed: () => Navigator.pop(context),
//                               icon: Icon(
//                                 Icons.close,
//                                 color: Colors.black,
//                                 size: isTablet ? 12.sp : 22.sp,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 12.h),
//                         ConstrainedBox(
//                           constraints: BoxConstraints(
//                             maxHeight: screenHeight * 0.6,
//                           ),
//                           child: SingleChildScrollView(
//                             child: GridView.builder(
//                               shrinkWrap: true,
//                               physics: const NeverScrollableScrollPhysics(),
//                               itemCount: availableRooms.length,
//                               gridDelegate:
//                                   SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount: 5,
//                                     crossAxisSpacing: 8.w,
//                                     mainAxisSpacing: 8.h,
//                                     childAspectRatio: 2.2,
//                                   ),
//                               itemBuilder: (context, index) {
//                                 final room = availableRooms[index];
//                                 final isSelected = room.roomNo == selectedRoom;
//
//                                 return GestureDetector(
//                                   onTap: () {
//                                     setModalState(
//                                       () => selectedRoom = room.roomNo,
//                                     );
//                                     Future.delayed(
//                                       const Duration(milliseconds: 200),
//                                       () {
//                                         Navigator.pop(context, room.roomNo);
//                                       },
//                                     );
//                                   },
//                                   child: AnimatedContainer(
//                                     duration: const Duration(milliseconds: 200),
//                                     decoration: BoxDecoration(
//                                       color: isSelected
//                                           ? const Color(0xFF34AA65)
//                                           : const Color(0xFFFFFFFF),
//                                       borderRadius: BorderRadius.circular(6.r),
//                                       border: Border.all(
//                                         color: isSelected
//                                             ? const Color(0xFF34AA65)
//                                             : const Color(0xFFEFEFEF),
//                                         width: 1,
//                                       ),
//                                     ),
//                                     alignment: Alignment.center,
//                                     child: Text(
//                                       room.roomNo,
//                                       style: TextStyle(
//                                         fontSize: 12.sp,
//                                         fontWeight: FontWeight.w500,
//                                         color: isSelected
//                                             ? Colors.white
//                                             : const Color(0xFF000000),
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   top: -50.h,
//                   child: GestureDetector(
//                     onTap: () {
//                       Navigator.of(context).pop();
//                     },
//                     child: Container(
//                       width: 45.w,
//                       height: 45.w,
//                       decoration: const BoxDecoration(
//                         color: Color(0xFF484640),
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black26,
//                             blurRadius: 6,
//                             spreadRadius: 1,
//                           ),
//                         ],
//                       ),
//                       child: Icon(
//                         Icons.close,
//                         color: Colors.white,
//                         size: 20.sp,
//                       ),
//                     ),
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
//   Future<void> _openCalendarDialog() async {
//     final config = CalendarDatePicker2Config(
//       calendarType: CalendarDatePicker2Type.range,
//       firstDate: DateTime.now(),
//       selectedDayHighlightColor: const Color(0xFF75985E),
//       dayTextStyle: const TextStyle(color: Colors.black),
//       weekdayLabelTextStyle: const TextStyle(
//         fontWeight: FontWeight.w600,
//         color: Colors.black,
//       ),
//     );
//
//     // prepare initial
//     List<DateTime?> initialDates = [];
//     if (checkInDate != null) initialDates.add(checkInDate);
//     if (checkOutDate != null) initialDates.add(checkOutDate);
//
//     final result = await showDialog<List<DateTime?>>(
//       context: context,
//       builder: (ctx) {
//         List<DateTime?> selectedDates = List.from(initialDates);
//         // Separate time state for 'from' and 'to'
//         TimeOfDay fromTime = TimeOfDay.fromDateTime(
//           initialDates.isNotEmpty && initialDates[0] != null
//               ? initialDates[0]!
//               : DateTime.now(),
//         );
//         TimeOfDay toTime = TimeOfDay.fromDateTime(
//           initialDates.length > 1 && initialDates[1] != null
//               ? initialDates[1]!
//               : DateTime.now(),
//         );
//         return Center(
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(16.r),
//             child: Material(
//               elevation: 10,
//               color: Colors.white,
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(maxWidth: 340.w, maxHeight: 480.h),
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 8.w,
//                     vertical: 12.h,
//                   ),
//                   child: StatefulBuilder(
//                     builder: (contextSB, setStateSB) {
//                       return Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           SingleChildScrollView(
//                             physics: const BouncingScrollPhysics(),
//                             child: CalendarDatePicker2(
//                               config: config,
//                               value: selectedDates,
//                               onValueChanged: (dates) {
//                                 setStateSB(() {
//                                   selectedDates = List.from(dates);
//                                 });
//                               },
//                             ),
//                           ),
//
//                           const SizedBox(height: 12),
//
//                           Container(
//                             padding: EdgeInsets.symmetric(vertical: 5.h),
//                             margin: EdgeInsets.symmetric(horizontal: 10.w),
//                             decoration: BoxDecoration(
//                               color: Color(0xFFEBFAF2),
//                               borderRadius: BorderRadius.circular(8.r),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment
//                                   .spaceAround, // Center the items
//                               children: [
//                                 Expanded(
//                                   child: GestureDetector(
//                                     onTap: () async {
//                                       final pickedTime = await showTimePicker(
//                                         context: context,
//                                         initialTime: fromTime,
//                                       );
//                                       if (pickedTime != null) {
//                                         setStateSB(() {
//                                           fromTime = pickedTime;
//                                         });
//                                       }
//                                     },
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment
//                                           .center, // Center the content
//                                       children: [
//                                         Text(
//                                           selectedDates.isNotEmpty &&
//                                                   selectedDates[0] != null
//                                               ? 'From: ${DateFormat('dd MMM').format(selectedDates[0]!)}'
//                                               : 'From: -',
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             color: Colors.grey[700],
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.center,
//                                           children: [
//                                             Icon(
//                                               Icons.access_time,
//                                               size: 14.sp,
//                                               color: const Color(0xFF75985E),
//                                             ),
//                                             SizedBox(width: 4.w),
//                                             Text(
//                                               fromTime.format(context),
//                                               style: TextStyle(
//                                                 fontSize: 13.sp,
//                                                 fontWeight: FontWeight.w600,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                                 Expanded(
//                                   child: GestureDetector(
//                                     onTap: () async {
//                                       final pickedTime = await showTimePicker(
//                                         context: context,
//                                         initialTime: toTime,
//                                       );
//                                       if (pickedTime != null) {
//                                         setStateSB(() {
//                                           toTime = pickedTime;
//                                         });
//                                       }
//                                     },
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment
//                                           .center, // Center the content
//                                       children: [
//                                         Text(
//                                           selectedDates.length > 1 &&
//                                                   selectedDates[1] != null
//                                               ? 'To: ${DateFormat('dd MMM').format(selectedDates[1]!)}'
//                                               : 'To: -',
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             color: Colors.grey[700],
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.center,
//                                           children: [
//                                             Icon(
//                                               Icons.access_time,
//                                               size: 14.sp,
//                                               color: const Color(0xFF75985E),
//                                             ),
//                                             SizedBox(width: 4.w),
//                                             Text(
//                                               toTime.format(context),
//                                               style: TextStyle(
//                                                 fontSize: 13.sp,
//                                                 fontWeight: FontWeight.w600,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//
//                           const SizedBox(height: 12),
//
//                           // action buttons
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.end,
//                             children: [
//                               TextButton(
//                                 onPressed: () {
//                                   Navigator.of(ctx).pop(null);
//                                 },
//                                 child: Text(
//                                   'CANCEL',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w500,
//                                     color: Colors.grey[700],
//                                     fontSize: 13.sp,
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(width: 8.w),
//                               TextButton(
//                                 onPressed: () {
//                                   List<DateTime?> adjusted = List.from(
//                                     selectedDates,
//                                   );
//                                   if (adjusted.isEmpty) {
//                                     Navigator.of(ctx).pop(null);
//                                     return;
//                                   }
//
//                                   if (selectedDates.length == 1) {
//                                     ToastService.showError(
//                                       ctx,
//                                       'Please select both check-in and check-out dates.',
//                                     );
//                                     return;
//                                   }
//
//                                   DateTime? fromDate = adjusted.isNotEmpty
//                                       ? adjusted[0]
//                                       : null;
//                                   DateTime? toDate = adjusted.length > 1
//                                       ? adjusted[1]
//                                       : null;
//
//                                   if (fromDate != null) {
//                                     fromDate = DateTime(
//                                       fromDate.year,
//                                       fromDate.month,
//                                       fromDate.day,
//                                       fromTime.hour,
//                                       fromTime.minute,
//                                     );
//                                   }
//                                   if (toDate != null) {
//                                     toDate = DateTime(
//                                       toDate.year,
//                                       toDate.month,
//                                       toDate.day,
//                                       toTime.hour,
//                                       toTime.minute,
//                                     );
//                                   }
//
//                                   final finalAdjusted = <DateTime?>[
//                                     fromDate,
//                                     toDate,
//                                   ];
//
//                                   Navigator.of(ctx).pop(finalAdjusted);
//                                 },
//                                 child: Text(
//                                   'OK',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w700,
//                                     color: const Color(0xFF75985E),
//                                     fontSize: 13.sp,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//
//     if (result != null && result.isNotEmpty) {
//       setState(() {
//         List<DateTime?> adjustedDates = List.from(result);
//
//         checkInDate = adjustedDates.isNotEmpty ? adjustedDates[0] : null;
//         checkOutDate = adjustedDates.length > 1 ? adjustedDates[1] : null;
//
//         // clear room selections
//         for (var room in roomDetails) {
//           room["roomType"] = null;
//           room["roomNumber"] = null;
//           room["selectedItems"] = null;
//         }
//         _prefilled = false;
//       });
//
//       if (checkInDate != null && checkOutDate != null) {
//         final availabilityProvider =
//             Provider.of<CheckAvailablityBybranchProvider>(
//               context,
//               listen: false,
//             );
//         availabilityProvider.checkAvailabilityByBranch(
//           checkInDate!,
//           checkOutDate!,
//           context: context,
//         );
//       }
//     }
//   }
//
//   Widget _buildCounterRow({
//     required String img,
//     required Color iconColor,
//     required String label,
//     required int count,
//     required VoidCallback onIncrease,
//     required VoidCallback onDecrease,
//     bool roomTypeSelected = false,
//     int maxCount = 0,
//   }) {
//     final isDisabled = !roomTypeSelected;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
//       child: Row(
//         children: [
//           Image.asset(img, width: 16.w, height: 16.h),
//           SizedBox(width: 6.w),
//           Expanded(
//             child: Text(
//               label,
//               style: TextStyle(
//                 fontSize: 13.sp,
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF3E3E3E),
//               ),
//             ),
//           ),
//           _buildCounterButton("-", onDecrease, isDisabled),
//           SizedBox(width: 4.w),
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
//             decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xFF75985E)),
//               borderRadius: BorderRadius.circular(6.r),
//             ),
//             child: Text(
//               count.toString().padLeft(0, '0'),
//               style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
//             ),
//           ),
//           SizedBox(width: 4.w),
//           _buildCounterButton(
//             "+",
//             onIncrease,
//             isDisabled,
//             atMax: count >= maxCount,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCounterButton(
//     String symbol,
//     VoidCallback onTap,
//     bool isDisabled, {
//     bool atMax = false,
//   }) {
//     final effectiveDisabled = isDisabled || atMax;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 4.w),
//       child: GestureDetector(
//         onTap: effectiveDisabled ? null : onTap,
//         child: Container(
//           width: 35.w,
//           height: 24.h,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(6.r),
//             border: Border.all(
//               color: effectiveDisabled
//                   ? Colors.grey.shade300
//                   : const Color(0xFFE2E8F0),
//             ),
//             color: effectiveDisabled
//                 ? Colors.grey.shade100
//                 : const Color(0xFFFAFBFE),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             symbol,
//             style: TextStyle(
//               fontSize: 16.sp,
//               fontWeight: FontWeight.w500,
//               color: effectiveDisabled ? Colors.grey : Colors.black,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
