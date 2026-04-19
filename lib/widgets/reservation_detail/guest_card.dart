import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/booking/get_all_booking_model.dart';
import '../../models/booking/new_getall_booking_response_model.dart';

Widget guestCard({
  required Booking? booking,
  required String avatarLetter,
  required String guestName,
  required String summary,
  required bool isTablet,
  required BuildContext context,
  VoidCallback? onEdit,
}) {
  final double avatarRadius = isTablet ? 26.r : 24.r;
  final double iconSize = isTablet ? 18.sp : 16.sp;

  final TextStyle smallLabel = TextStyle(
    fontSize: isTablet ? 8.sp : 11.sp,
    color: const Color(0xFF4B5563),
    fontWeight: FontWeight.w600,
  );

  final TextStyle valueStyle = TextStyle(
    fontSize: isTablet ? 12.sp : 12.sp,
    color: Colors.black,
    fontWeight: FontWeight.w600,
  );

  final primaryGuest = booking?.primaryGuest;
  final phone = primaryGuest?.mobile?.toString() ?? '';
  final email = primaryGuest?.email?.toString() ?? '';

  final documents = primaryGuest?.documents ?? [];
  final hasDocuments = documents.isNotEmpty;
  final document = hasDocuments ? documents.first : null;
  final idLabel = document?.documentType ?? '';
  final idNumber = document?.idNumber ?? '';
  final hasValidId = hasDocuments && idLabel.isNotEmpty && idNumber.isNotEmpty;

  final address = _getFormattedAddress(primaryGuest);

  return Container(
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ==== Top Row (Avatar + Name) ====
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: avatarRadius * 1.5,
              height: avatarRadius * 1.5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFFE5E5),
              ),
              alignment: Alignment.center,
              child: Text(
                avatarLetter,
                style: TextStyle(
                  fontSize: isTablet ? 20.sp : 15.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFB13D3D),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guestName,
                    style: TextStyle(
                      fontSize: isTablet ? 17.sp : 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (summary.isNotEmpty) ...[
                    SizedBox(height: 3.h),
                    Text(
                      summary,
                      style: TextStyle(
                        fontSize: isTablet ? 13.sp : 10.sp,
                        color: const Color(0xFF4B5563),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),

        // ==== Phone Number ====
        if (phone.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.phone, size: iconSize, color: const Color(0xFF4B5563)),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Phone Number', style: smallLabel),
                    SizedBox(height: 4.h),
                    Text(phone, style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
        ],

        // ==== Email Address ====
        if (email.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.email, size: iconSize, color: const Color(0xFF4B5563)),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Email Address', style: smallLabel),
                    SizedBox(height: 4.h),
                    Text(email, style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
        ],

        // ==== ID Documents - Show all ====
        if (documents.isNotEmpty) ...[
          SizedBox(height: 12.h),
          ...documents.asMap().entries.map((entry) {
            final doc = entry.value;
            final index = entry.key;
            final idLabel = doc.documentType ?? '';
            final idNumber = doc.idNumber ?? '';
            final docUrl = doc.documentUrl ?? '';
            final hasValidId =
                idLabel.isNotEmpty && idNumber.isNotEmpty && docUrl.isNotEmpty;

            if (!hasValidId) return const SizedBox.shrink();

            // Determine the display label
            String displayLabel;
            if (index == 0 && idLabel.isNotEmpty) {
              // First document - use the actual document type (e.g., "Aadhar Card")
              displayLabel = idLabel;
            } else {
              // Subsequent documents - use "Document X" format
              displayLabel = 'Document ${index + 1}';
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (index > 0) SizedBox(height: 8.h), // spacing between docs
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/id.png',
                      width: iconSize,
                      height: iconSize,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayLabel,
                            style: smallLabel,
                          ), // Use dynamic label
                          SizedBox(height: 4.h),
                          Text(_maskIdNumber(idNumber), style: valueStyle),
                        ],
                      ),
                    ),
                    // View button - only show if document URL is available
                    if (docUrl.isNotEmpty) ...[
                      GestureDetector(
                        onTap: () {
                          _viewAllDocuments(context, documents, index);
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: 2.h,
                            horizontal: 6.w,
                          ),
                          child: Text(
                            'View',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w700,
                              fontSize: isTablet ? 13.sp : 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          }).toList(),
        ],
        // ==== Address ====
        if (address.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/pin_icon.png',
                width: iconSize,
                height: iconSize,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Home Address', style: smallLabel),
                    SizedBox(height: 4.h),
                    Text(address, style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

Color _getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'checkedin':
      return const Color(0xFFC0F5E6);
    case 'checkedout':
      return const Color(0xFFE1EBFF);
    case 'reserved':
      return const Color(0xFF97E7FF);
    case 'cancelled':
      return const Color(0xFFFFF4F4);
    case 'noshow':
      return const Color(0xFF737373);
    default:
      return const Color(0xFF737373);
  }
}

Color _getStatusTextColor(String status) {
  switch (status.toLowerCase()) {
    case 'checkedin':
      return const Color(0xFF222222);
    case 'checkedout':
      return const Color(0xFF1D68FF);
    case 'reserved':
      return Color(0xFF222222);
    case 'cancelled':
      return Color(0xFFE13535);
    default:
      return Colors.white;
  }
}

Widget newGuestCard({
  required NewBookingRoomMapItem? booking,
  required String avatarLetter,
  required String guestName,
  required String summary,
  required bool isTablet,
  required BuildContext context,
  VoidCallback? onEdit,
}) {
  final double avatarRadius = isTablet ? 18.r : 24.r;
  final double iconSize = isTablet ? 12.sp : 16.sp;

  final TextStyle smallLabel = TextStyle(
    fontSize: isTablet ? 8.sp : 11.sp,
    color: const Color(0xFF4B5563),
    fontWeight: FontWeight.w600,
  );

  final TextStyle valueStyle = TextStyle(
    fontSize: isTablet ? 12.sp : 12.sp,
    color: Colors.black,
    fontWeight: FontWeight.w600,
  );

  final primaryGuest = booking?.customerDetailDto;
  final phone = primaryGuest?.mobile?.toString() ?? '';
  final email = primaryGuest?.email?.toString() ?? '';

  final documents = primaryGuest?.documents ?? [];
  final hasDocuments = documents.isNotEmpty;
  final document = hasDocuments ? documents.first : null;
  final idLabel = document?.documentType ?? '';
  final idNumber = document?.idNumber ?? '';
  final hasValidId = hasDocuments && idLabel.isNotEmpty && idNumber.isNotEmpty;

  return Container(
    padding: EdgeInsets.fromLTRB(15.w, 10.h, 20.w, 6.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5.r),
      // boxShadow: [
      //   BoxShadow(
      //     color: Colors.black.withOpacity(0.06),
      //     blurRadius: 16,
      //     offset: const Offset(0, 6),
      //   ),
      // ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFFEEEFEF), width: 1.w),
              ),
              child: Container(
                width: avatarRadius * 2,
                height: avatarRadius * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFFE5E5),
                ),
                alignment: Alignment.center,
                child: Text(
                  avatarLetter,
                  style: TextStyle(
                    fontSize: isTablet ? 12.sp : 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB13D3D),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guestName,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        phone,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 10.sp,
                          color: const Color(0xFF4B5563),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 6.w),

                      if (booking?.bookingStatus != null &&
                          booking!.bookingStatus.isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(booking.bookingStatus),
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                          child: Text(
                            booking.bookingStatus,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 9.sp,
                              color: _getStatusTextColor(booking.bookingStatus),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

void _newViewAllDocuments(
  BuildContext context,
  List<NewBookingGuestDocument> documents,
  int index,
) {
  pushFast(
    context,
    NewMultiDocumentViewerScreen(documents: documents, initialIndex: index),
    ms: 100,
  );
}

void _viewAllDocuments(
  BuildContext context,
  List<BookingGuestDocument> documents,
  int index,
) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          MultiDocumentViewerScreen(documents: documents, initialIndex: index),
    ),
  );
}

String _newGetFormattedAddress(NewBookingCustomerDetail? guest) {
  if (guest == null) return '';

  final parts = <String>[];
  if (guest.address != null && guest.address.isNotEmpty)
    parts.add(guest.address);
  if (guest.city != null && guest.city!.isNotEmpty) parts.add(guest.city!);
  if (guest.state != null && guest.state!.isNotEmpty) parts.add(guest.state!);
  if (guest.country != null && guest.country!.isNotEmpty)
    parts.add(guest.country!);

  return parts.isNotEmpty ? parts.join(', ') : '';
}

String _maskIdNumber(String idNumber) {
  if (idNumber.length <= 4) return idNumber;
  final lastFour = idNumber.substring(idNumber.length - 4);
  return 'XXXX XXXX $lastFour';
}

String _getFormattedAddress(CustomerDetail? guest) {
  if (guest == null) return '';

  final parts = [
    guest.address,
    guest.city,
    guest.state,
    guest.country,
  ].where((part) => part != null && part.isNotEmpty).toList();

  return parts.isNotEmpty ? parts.join(', ') : '';
}

void _viewDocument(
  BuildContext context,
  String documentUrl,
  String documentType,
) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DocumentViewerScreen(
        documentUrl: documentUrl,
        documentType: documentType,
      ),
    ),
  );
}

class DocumentViewerScreen extends StatefulWidget {
  final String documentUrl;
  final String documentType;

  const DocumentViewerScreen({
    super.key,
    required this.documentUrl,
    required this.documentType,
  });

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  late PhotoViewControllerBase controller;

  @override
  void initState() {
    super.initState();
    controller = PhotoViewController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.documentType,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: _buildDocumentViewer(),
    );
  }

  Widget _buildDocumentViewer() {
    final isImage =
        widget.documentUrl.toLowerCase().endsWith('.jpg') ||
        widget.documentUrl.toLowerCase().endsWith('.jpeg') ||
        widget.documentUrl.toLowerCase().endsWith('.png') ||
        widget.documentUrl.toLowerCase().endsWith('.gif') ||
        widget.documentUrl.toLowerCase().endsWith('.bmp');

    if (isImage) {
      return PhotoView(
        imageProvider: NetworkImage('${BaseUrl.imageUrl}${widget.documentUrl}'),
        controller: controller,
        backgroundDecoration: const BoxDecoration(color: Colors.black),
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 2,
        initialScale: PhotoViewComputedScale.contained,
        heroAttributes: PhotoViewHeroAttributes(tag: widget.documentUrl),
        loadingBuilder: (context, event) => Center(
          child: Container(
            width: 50.w,
            height: 50.h,
            child: CircularProgressIndicator(
              value: event == null
                  ? 0
                  : event.cumulativeBytesLoaded / event.expectedTotalBytes!,
            ),
          ),
        ),
        errorBuilder: (context, error, stackTrace) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 50.sp, color: Colors.white),
            SizedBox(height: 16.h),
            Text(
              'Failed to load image',
              style: TextStyle(fontSize: 16.sp, color: Colors.white),
            ),
          ],
        ),
      );
    } else {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.picture_as_pdf, size: 80.sp, color: Colors.white),
          SizedBox(height: 16.h),
          Text(
            'Document Preview Not Available',
            style: TextStyle(fontSize: 18.sp, color: Colors.white),
          ),
          SizedBox(height: 8.h),
          Text(
            'This document type cannot be previewed.',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
  }
}

class NewMultiDocumentViewerScreen extends StatefulWidget {
  final List<NewBookingGuestDocument> documents;
  final int initialIndex;

  const NewMultiDocumentViewerScreen({
    Key? key,
    required this.documents,
    required this.initialIndex,
  }) : super(key: key);

  @override
  State<NewMultiDocumentViewerScreen> createState() =>
      _NewMultiDocumentViewerScreenState();
}

class _NewMultiDocumentViewerScreenState
    extends State<NewMultiDocumentViewerScreen> {
  late PageController _pageController;
  int _currentIndex = 0;
  PdfController? _pdfController;
  bool _isLoadingPdf = false;
  String? _pdfError;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _loadPdfIfNeeded();
  }

  Future<void> _loadPdfIfNeeded() async {
    final doc = widget.documents[_currentIndex];
    final url = '${BaseUrl.imageUrl}${doc.documentUrl}';

    if (_isPdfUrl(url)) {
      setState(() {
        _isLoadingPdf = true;
        _pdfError = null;
      });

      try {
        final pdfData = await _downloadPdfData(url);
        _pdfController = PdfController(document: PdfDocument.openData(pdfData));
      } catch (e) {
        print('PDF Load Error: $e');
        setState(() {
          _pdfError = 'Failed to load PDF: ${e.toString()}';
        });
      } finally {
        setState(() {
          _isLoadingPdf = false;
        });
      }
    }
  }

  Future<Uint8List> _downloadPdfData(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to download PDF: ${response.statusCode}');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pdfController?.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _pdfController = null;
      _pdfError = null;
    });
    _loadPdfIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.documents[_currentIndex].documentType ?? 'Document',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          Text(
            '${_currentIndex + 1}/${widget.documents.length}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          SizedBox(width: 16.w),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        itemCount: widget.documents.length,
        itemBuilder: (context, index) {
          final doc = widget.documents[index];
          final url = '${BaseUrl.imageUrl}${doc.documentUrl}';
          final isImage = _isImageUrl(url);
          final isPdf = _isPdfUrl(url);

          if (isImage) {
            return PhotoView(
              imageProvider: NetworkImage(url),
              backgroundDecoration: const BoxDecoration(color: Colors.black),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
              initialScale: PhotoViewComputedScale.contained,
              loadingBuilder: (context, event) => Center(
                child: CircularProgressIndicator(
                  value: event == null
                      ? 0
                      : event.cumulativeBytesLoaded /
                            (event.expectedTotalBytes ?? 1),
                ),
              ),
              errorBuilder: (context, error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 50, color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load image',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          } else if (isPdf && _currentIndex == index) {
            if (_isLoadingPdf) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Loading PDF...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              );
            } else if (_pdfError != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 50, color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      _pdfError!,
                      style: TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadPdfIfNeeded,
                      child: Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (_pdfController != null) {
              return PdfView(
                controller: _pdfController!,
                builders: PdfViewBuilders<DefaultBuilderOptions>(
                  options: const DefaultBuilderOptions(),
                  documentLoaderBuilder: (context) => Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  pageLoaderBuilder: (context) => Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorBuilder: (context, error) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 50,
                          color: Colors.white,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Failed to display PDF',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            } else {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.picture_as_pdf, size: 80, color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'PDF not loaded',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ],
                ),
              );
            }
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.insert_drive_file, size: 80, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    'Unsupported File',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  bool _isImageUrl(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.bmp');
  }

  bool _isPdfUrl(String url) {
    return url.toLowerCase().endsWith('.pdf');
  }
}

class MultiDocumentViewerScreen extends StatefulWidget {
  final List<BookingGuestDocument> documents;
  final int initialIndex;

  const MultiDocumentViewerScreen({
    Key? key,
    required this.documents,
    required this.initialIndex,
  }) : super(key: key);

  @override
  State<MultiDocumentViewerScreen> createState() =>
      _MultiDocumentViewerScreenState();
}

class _MultiDocumentViewerScreenState extends State<MultiDocumentViewerScreen> {
  late PageController _pageController;
  int _currentIndex = 0;
  PdfController? _pdfController;
  bool _isLoadingPdf = false;
  String? _pdfError;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _loadPdfIfNeeded();
  }

  Future<void> _loadPdfIfNeeded() async {
    final doc = widget.documents[_currentIndex];
    final url = '${BaseUrl.imageUrl}${doc.documentUrl}';

    if (_isPdfUrl(url)) {
      setState(() {
        _isLoadingPdf = true;
        _pdfError = null;
      });

      try {
        // Download PDF data from network
        final pdfData = await _downloadPdfData(url);
        _pdfController = PdfController(document: PdfDocument.openData(pdfData));
      } catch (e) {
        print('PDF Load Error: $e');
        setState(() {
          _pdfError = 'Failed to load PDF: ${e.toString()}';
        });
      } finally {
        setState(() {
          _isLoadingPdf = false;
        });
      }
    }
  }

  Future<Uint8List> _downloadPdfData(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to download PDF: ${response.statusCode}');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pdfController?.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _pdfController = null;
      _pdfError = null;
    });
    _loadPdfIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.documents[_currentIndex].documentType ?? 'Document',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          Text(
            '${_currentIndex + 1}/${widget.documents.length}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          SizedBox(width: 16.w),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        itemCount: widget.documents.length,
        itemBuilder: (context, index) {
          final doc = widget.documents[index];
          final url = '${BaseUrl.imageUrl}${doc.documentUrl}';
          final isImage = _isImageUrl(url);
          final isPdf = _isPdfUrl(url);

          if (isImage) {
            return PhotoView(
              imageProvider: NetworkImage(url),
              backgroundDecoration: const BoxDecoration(color: Colors.black),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
              initialScale: PhotoViewComputedScale.contained,
              loadingBuilder: (context, event) => Center(
                child: CircularProgressIndicator(
                  value: event == null
                      ? 0
                      : event.cumulativeBytesLoaded /
                            (event.expectedTotalBytes ?? 1),
                ),
              ),
              errorBuilder: (context, error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 50, color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load image',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          } else if (isPdf && _currentIndex == index) {
            if (_isLoadingPdf) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Loading PDF...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              );
            } else if (_pdfError != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 50, color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      _pdfError!,
                      style: TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadPdfIfNeeded,
                      child: Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (_pdfController != null) {
              return PdfView(
                controller: _pdfController!,
                builders: PdfViewBuilders<DefaultBuilderOptions>(
                  options: const DefaultBuilderOptions(),
                  documentLoaderBuilder: (context) => Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  pageLoaderBuilder: (context) => Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorBuilder: (context, error) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 50,
                          color: Colors.white,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Failed to display PDF',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            } else {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.picture_as_pdf, size: 80, color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'PDF not loaded',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ],
                ),
              );
            }
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.insert_drive_file,
                    size: 80.sp,
                    color: Colors.white,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Unsupported File',
                    style: TextStyle(fontSize: 18.sp, color: Colors.white),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  bool _isImageUrl(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.bmp');
  }

  bool _isPdfUrl(String url) {
    return url.toLowerCase().endsWith('.pdf');
  }
}

Widget newGuestDetailsCard({
  required NewBookingRoomMapItem? booking,
  required String avatarLetter,
  required String guestName,
  required String summary,
  required bool isTablet,
  required BuildContext context,
  required TextEditingController payableAtPropertyController,
  required TextEditingController pendingController,
  required bool isEditingPending,
  required VoidCallback onEditPending,
  required VoidCallback onCancelPending,
  required VoidCallback onApplyPending,
  double extraPaidAmount = 0,
  double checkoutDiscount = 0,
  VoidCallback? onEdit,
}) {
  final double avatarRadius = isTablet ? 26.r : 24.r;
  final double iconSize = isTablet ? 12.sp : 16.sp;

  final TextStyle smallLabel = TextStyle(
    fontSize: isTablet ? 8.sp : 11.sp,
    color: const Color(0xFF838C99),
    fontWeight: FontWeight.w600,
  );

  final TextStyle valueStyle = TextStyle(
    fontSize: isTablet ? 8.sp : 12.sp,
    color: Colors.black,
    fontWeight: FontWeight.w600,
  );
  final primaryGuest = booking?.customerDetailDto;
  final phone = primaryGuest?.mobile?.toString() ?? '';
  final email = primaryGuest?.email?.toString() ?? '';
  final signature = primaryGuest?.guestSignature.toString() ?? '';
  final specialRequest = booking!.overAllBookingDetails!.specialRequest ?? '';
  final documents = primaryGuest?.documents ?? [];
  final hasDocuments = documents.isNotEmpty;
  final document = hasDocuments ? documents.first : null;
  final idLabel = document?.documentType ?? '';
  final idNumber = document?.idNumber ?? '';
  final hasValidId = hasDocuments && idLabel.isNotEmpty && idNumber.isNotEmpty;

  debugPrint("BOOKING ▶ grandTotal=${booking?.grandTotal}");
  debugPrint("BOOKING ▶ totalPaid=${booking?.totalPaid}");
  debugPrint("BOOKING ▶ extraPaidAmount=$extraPaidAmount");

  final double advancePayment = (booking?.totalPaid ?? 0) + extraPaidAmount;
  debugPrint("CALC ▶ advancePayment=$advancePayment");
  final double baseGrandTotal = booking?.grandTotal ?? 0.0;

  double orderExtraTotal = 0.0;
  if (booking != null && booking.orderDetails.isNotEmpty) {
    debugPrint("ORDER ▶ START");

    for (final order in booking!.orderDetails) {
      for (final food in order.foodDetails) {
        final double unitBase = (food.discountedPrice > 0)
            ? food.discountedPrice
            : food.price;
        final int qty = food.quantity;
        final double lineBase = unitBase * qty;

        double lineTax = 0.0;
        for (final tax in food.taxes) {
          lineTax += lineBase * (tax.taxPercentage / 100);
        }

        final double lineTotal = lineBase + lineTax;
        orderExtraTotal += lineTotal;

        debugPrint(
          "FOOD ▶ ${food.foodName} qty=$qty base=$lineBase tax=$lineTax total=$lineTotal",
        );
      }
    }

    debugPrint("ORDER ▶ orderExtraTotal=$orderExtraTotal");
  }

  final double grandTotalWithOrders = (baseGrandTotal - checkoutDiscount) + orderExtraTotal;
  final double pendingAmount = (grandTotalWithOrders - advancePayment).clamp(
    0,
    double.infinity,
  );

  debugPrint("TOTAL ▶ baseGrandTotal=$baseGrandTotal");
  debugPrint("TOTAL ▶ grandTotalWithOrders=$grandTotalWithOrders");
  debugPrint("TOTAL ▶ pendingAmount=$pendingAmount");
  final address = _newGetFormattedAddress(primaryGuest);

  return Container(
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (phone.isNotEmpty) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.phone, size: iconSize, color: const Color(0xFF838C99)),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Phone Number', style: smallLabel),
                    SizedBox(height: 4.h),
                    Text(phone, style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (email.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.email, size: iconSize, color: const Color(0xFF838C99)),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Email Address', style: smallLabel),
                    SizedBox(height: 4.h),
                    Text(email, style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (documents.isNotEmpty) ...[
          SizedBox(height: 12.h),
          ...documents.asMap().entries.map((entry) {
            final doc = entry.value;
            final index = entry.key;
            final idLabel = doc.documentType ?? '';
            final idNumber = doc.idNumber ?? '';
            final docUrl = doc.documentUrl ?? '';
            // final hasValidId =
            //     idLabel.isNotEmpty && idNumber.isNotEmpty && docUrl.isNotEmpty;
            final hasValidId = docUrl.isNotEmpty;

            if (!hasValidId) return const SizedBox.shrink();
            String displayLabel;
            if (index == 0 && idLabel.isNotEmpty) {
              displayLabel = idLabel;
            } else {
              displayLabel = 'Document ${index + 1}';
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (index > 0) SizedBox(height: 8.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/id.png',
                      width: iconSize,
                      height: iconSize,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(displayLabel, style: smallLabel),
                          SizedBox(height: 4.h),
                          Text(_maskIdNumber(idNumber), style: valueStyle),
                        ],
                      ),
                    ),
                    if (docUrl.isNotEmpty) ...[
                      GestureDetector(
                        onTap: () {
                          _newViewAllDocuments(context, documents, index);
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: 2.h,
                            horizontal: 6.w,
                          ),
                          child: Text(
                            'View',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w700,
                              fontSize: isTablet ? 8.sp : 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          }).toList(),
        ],
        if (signature.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.gesture_rounded,
                size: iconSize,
                color: const Color(0xFF838C99),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Guest Signature', style: smallLabel),
                    SizedBox(height: 4.h),
                    GestureDetector(
                      onTap: () {
                        _viewSignature(context, signature);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 4.h,
                          horizontal: 8.w,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xffE8F2FF),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(color: const Color(0xff7AA6D8)),
                        ),
                        child: Text(
                          'View Signature',
                          style: TextStyle(
                            color: const Color(0xff1D5FA5),
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (address.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/pin_icon.png',
                width: iconSize,
                height: iconSize,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Home Address', style: smallLabel),

                    SizedBox(height: 4.h),
                    Text(address, style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (booking.overAllBookingDetails!.isOtaBooking == true && booking.bookingStatusId == 1)
          SizedBox(height: 28.h),
        Padding(
          padding: EdgeInsets.fromLTRB(10.w, 1.h, 10.w, 0),
          child: Column(
            children: [
              if (booking.overAllBookingDetails!.isOtaBooking == true &&
                  booking.bookingStatusId == 1)
                Column(
                  children: [
                    PendingAmountCard(
                      advanceAmount: advancePayment,
                      pendingAmount: pendingAmount,
                      isTablet: isTablet,
                      isEditingPending: isEditingPending,
                      onEditingChanged: (editing) {
                        if (editing) {
                          onEditPending();
                        }
                      },
                      onSave: (double newValue) {
                        pendingController.text = newValue.toStringAsFixed(0);
                        onApplyPending();
                      },
                      onCancel: onCancelPending,
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffF2F7F4),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: const Color(0xff75985E)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Payable to Property",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xff4B5563),
                                ),
                              ),
                              SizedBox(height: 5.h),
                              IntrinsicWidth(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "₹",
                                      style: TextStyle(
                                        fontSize: isTablet ? 9.sp : 13.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    IntrinsicWidth(
                                      child: TextField(
                                        controller: payableAtPropertyController,
                                        keyboardType: TextInputType.number,
                                        enabled: isEditingPending,
                                        style: TextStyle(
                                          fontSize: isTablet ? 9.sp : 13.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          hintText: "0",
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: 6.h,
                        horizontal: 12.w,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffF2F7F4),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: const Color(0xff75985E)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _paymentDisplay(
                            "Advance",
                            "₹${advancePayment.toStringAsFixed(0)}",
                            const Color(0xff1B8F43),
                            isTablet,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "Pending",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: const Color(0xff4B5563),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!isEditingPending ||
                                      booking.bookingStatusId != 1)
                                    Text(
                                      "₹${pendingAmount.toStringAsFixed(0)}",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xffE13535),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  else
                                    Row(
                                      children: [
                                        Text(
                                          "₹",
                                          style: TextStyle(
                                            fontSize: isTablet ? 9.sp : 13.sp,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xffE13535),
                                          ),
                                        ),
                                        SizedBox(width: 4.w),
                                        IntrinsicWidth(
                                          child: TextField(
                                            controller: pendingController,
                                            keyboardType: TextInputType.number,
                                            style: TextStyle(
                                              fontSize: isTablet ? 9.sp : 13.sp,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xffE13535),
                                            ),
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    if (booking.overAllBookingDetails!.isOtaBooking == true &&
                        booking.bookingStatusId == 1)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xffF2F7F4),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: const Color(0xff75985E)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Payable to Property",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xff4B5563),
                                  ),
                                ),
                                SizedBox(height: 5.h),
                                IntrinsicWidth(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "₹",
                                        style: TextStyle(
                                          fontSize: isTablet ? 9.sp : 13.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      IntrinsicWidth(
                                        child: TextField(
                                          controller: payableAtPropertyController,
                                          keyboardType: TextInputType.number,
                                          enabled: isEditingPending,
                                          style: TextStyle(
                                            fontSize: isTablet ? 9.sp : 13.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            hintText: "0",
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _paymentDisplay(String title, String value, Color color, bool isTablet) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 11.sp,
          color: const Color(0xff4B5563),
          fontWeight: FontWeight.w600,
        ),
      ),
      SizedBox(height: 2.h),
      Text(
        value,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 12.sp,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );
}

void _viewSignature(BuildContext context, String signatureUrl) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (context) {
      final isTablet = MediaQuery.of(context).size.width > 600;
      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 40.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Guest Signature",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 16.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D5FA5),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, size: isTablet ? 18.sp : 22.sp),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  color: const Color(0xffF8F9FA),
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Image.network(
                      BaseUrl.imageUrl + signatureUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 200.h,
                          alignment: Alignment.center,
                          child: CircularProgressIndicator(),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200.h,
                          alignment: Alignment.center,
                          child: Text(
                            "Failed to load signature",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: isTablet ? 8.sp : 14.sp,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class PendingAmountCard extends StatefulWidget {
  final double advanceAmount;
  final double pendingAmount;
  final bool isTablet;
  final Function(double)? onSave;
  final Function(bool)? onEditingChanged;
  final bool isEditingPending; // Add this prop
  final VoidCallback? onCancel; // Add this prop

  const PendingAmountCard({
    super.key,
    required this.advanceAmount,
    required this.pendingAmount,
    required this.isTablet,
    this.onSave,
    this.onEditingChanged,
    this.isEditingPending = false, // Default value
    this.onCancel, // New callback
  });

  @override
  State<PendingAmountCard> createState() => _PendingAmountCardState();
}

class _PendingAmountCardState extends State<PendingAmountCard> {
  bool isEditing = false;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    isEditing = widget.isEditingPending;
    _controller = TextEditingController(
      text: widget.pendingAmount.toStringAsFixed(0),
    );
  }

  @override
  void didUpdateWidget(covariant PendingAmountCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isEditingPending != widget.isEditingPending) {
      setState(() {
        isEditing = widget.isEditingPending;
      });
    }
  }

  void _setEditing(bool value) {
    setState(() => isEditing = value);
    widget.onEditingChanged?.call(value);
  }

  void _resetToOriginal() {
    _controller.text = widget.pendingAmount.toStringAsFixed(0);
    _setEditing(false);
    widget.onCancel?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -20.h,
          left: 1,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: widget.isTablet ? 18.w : 30.w,
              vertical: widget.isTablet ? 3.h : 5.h,
            ),

            decoration: const BoxDecoration(
              color: Color(0xFF337850),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Text(
              'Advance : ₹ ${widget.advanceAmount.toStringAsFixed(2)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.isTablet ? 7.5.sp : 10.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        CustomPaint(
          painter: DottedBorderPainter(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pending Amount',
                      style: TextStyle(
                        fontSize: widget.isTablet ? 9.sp : 12.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    _buildActionButtons(),
                  ],
                ),
                SizedBox(height: 2.h),
                _buildAmountField(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return Container(
      padding: widget.isTablet
          ? EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h)
          : EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),

      decoration: BoxDecoration(
        color: isEditing ? Colors.grey[100] : Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: isEditing
          ? TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: TextStyle(
                fontSize: widget.isTablet ? 10.sp : 12.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFD32F2F),
              ),
              decoration: const InputDecoration(
                prefixText: '₹',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            )
          : Text(
              '₹${widget.pendingAmount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: widget.isTablet ? 10.sp : 12.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFD32F2F),
              ),
            ),
    );
  }

  Widget _buildActionButtons() {
    if (!isEditing) {
      return GestureDetector(
        onTap: () => _setEditing(true),
        child: Image.asset(
          "assets/images/edit_details_page.png",
          width: widget.isTablet ? 15.w : 20.w,
        ),
      );
    }

    return Row(
      children: [
        GestureDetector(
          onTap: _resetToOriginal,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[200],
            ),
            child: Icon(Icons.close, size: widget.isTablet ? 8.5.sp : 20.sp, color: Colors.black),

          ),
        ),
        SizedBox(width: 8.w),
        GestureDetector(
          onTap: () {
            widget.onSave?.call(double.tryParse(_controller.text) ?? 0.0);
            _setEditing(false);
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF4CAF50),
            ),
            child: Icon(Icons.check, size: widget.isTablet ? 8.5.sp : 20, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class DottedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  DottedBorderPainter({
    this.color = const Color(0xFFEFEFEF),
    this.strokeWidth = 3,
    this.gap = 9,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(12),
        ),
      );

    final metrics = path.computeMetrics().first;
    double distance = 0;

    while (distance < metrics.length) {
      final next = distance + gap;
      canvas.drawPath(metrics.extractPath(distance, next), paint);
      distance += gap * 2;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
