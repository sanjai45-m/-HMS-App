import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/views/laundry_request/laundry_request_detail_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:hms_backoffice/widgets/new_label_fields.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/booking/get_all_booking_model.dart';
import '../../models/laundry_request/laundry_request_create_model.dart';
import '../../providers/booking/getall_booking_provider.dart';
import '../../providers/laundry_request/create_laundry_request_provider.dart';
import 'add_laundry_items_screen.dart';
import 'laundry_request_model.dart';
import 'laundry_requests_screen.dart';

class UpdateLaundryRoomData {
  final String roomNo;
  final String roomId;
  final String bookRoomMapId;
  final String bookingId;
  final String guestName;
  final String status;
  final String bookingCode;
  final DateTime checkInDate;
  final DateTime checkOutDate;

  UpdateLaundryRoomData({
    required this.roomNo,
    required this.roomId,
    required this.bookRoomMapId,
    required this.bookingId,
    required this.guestName,
    required this.status,
    required this.bookingCode,
    required this.checkInDate,
    required this.checkOutDate,
  });

  factory UpdateLaundryRoomData.fromMap(Map<String, dynamic> map) {
    return UpdateLaundryRoomData(
      roomNo: map['roomNo'] ?? '',
      roomId: map['roomId']?.toString() ?? '',
      bookRoomMapId: map['bookRoomMapId']?.toString() ?? '',
      bookingId: map['bookingId']?.toString() ?? '',
      guestName: map['guestName'] ?? '',
      status: map['status'] ?? '',
      bookingCode: map['bookingCode'] ?? '',
      checkInDate: DateTime.parse(
        map['checkInDate']?.toString() ?? DateTime.now().toString(),
      ),
      checkOutDate: DateTime.parse(
        map['checkOutDate']?.toString() ?? DateTime.now().toString(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roomNo': roomNo,
      'roomId': roomId,
      'bookRoomMapId': bookRoomMapId,
      'bookingId': bookingId,
      'guestName': guestName,
      'status': status,
      'bookingCode': bookingCode,
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
    };
  }

  bool get isOccupied => status.toLowerCase() == 'checkedin';

  bool get isReserved => status.toLowerCase() == 'reserved';
}

class UpdateLaundryRequestScreen extends StatefulWidget {
  final LaundryRequestModel requestLaundry;

  const UpdateLaundryRequestScreen({super.key, required this.requestLaundry});

  @override
  State<UpdateLaundryRequestScreen> createState() =>
      _UpdateLaundryRequestScreenState();
}

class _UpdateLaundryRequestScreenState
    extends State<UpdateLaundryRequestScreen> {
  final TextEditingController _requestNoController = TextEditingController();
  final TextEditingController _guestController = TextEditingController();
  final TextEditingController _createdByController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  int? contactNo;
  DateTime? _requestDate;
  DateTime? _expectedDeliveryDate;
  UpdateLaundryRoomData? _selectedRoomData;
  bool _isRoomSelectorOpen = false;
  List<Booking> _filteredBookings = [];
  bool _isLoadingRooms = false;
  String? _roomError;

  List<LaundryItemModel> _selectedItems = [];
  List<int> productIdsToDelete = [];

  double get _subtotal =>
      _selectedItems.fold(0, (sum, e) => sum + (e.rate * e.quantity));

  double get _total => _subtotal;

  late CreateLaundryRequestProvider _laundryRequestProvider;

  @override
  void initState() {
    super.initState();

    _autoFillFromModel();

    if (_requestDate == null) {
      _requestDate = DateTime.now();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).unfocus();
      FocusManager.instance.primaryFocus?.unfocus();
      _fetchAvailableRooms();
    });
  }

  void _autoFillFromModel() {
    final request = widget.requestLaundry;

    _requestNoController.text = request.requestNo;
    _guestController.text = request.guestName;
    contactNo = request.contactNo;
    _createdByController.text = request.createdBy;
    _remarksController.text = request.remarks;

    _requestDate = _parseDateFromMultipleFormats(request.requestDate);
    _expectedDeliveryDate = request.rawExpectedDeliveryDate;

    if (_requestDate == null) {
      _requestDate = DateTime.now();
    }

    _selectedItems = List<LaundryItemModel>.from(
      request.items.map((item) {
        return LaundryItemModel(
          laundryRequestProductId: item.laundryRequestProductId,
          productId: item.productId,
          serviceId: item.serviceId,
          name: item.name,
          serviceType: item.serviceType,
          imageAsset: item.imageAsset,
          rate: item.rate,
          quantity: item.quantity,
        );
      }),
    );

    _selectedRoomData = UpdateLaundryRoomData(
      roomNo: request.roomNo,
      roomId: request.roomId.toString(),
      bookRoomMapId: request.bookingRoomMapId.toString(),
      bookingId: '',
      guestName: request.guestName,
      status: 'checkedin',
      bookingCode: '',
      checkInDate: DateTime.now(),
      checkOutDate: DateTime.now().add(const Duration(days: 1)),
    );
  }

  DateTime? _parseDateFromMultipleFormats(String dateString) {
    if (dateString.isEmpty) return null;

    try {
      if (dateString.contains('T')) {
        return DateTime.parse(dateString);
      }

      if (dateString.contains(' ')) {
        return _parseFormattedDate(dateString);
      }

      return DateTime.parse(dateString);
    } catch (e) {
      print('Failed to parse date: "$dateString" - $e');
      return null;
    }
  }

  DateTime? _parseFormattedDate(String formattedDate) {
    try {
      final parts = formattedDate.split(' ');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]) ?? 1;
        final month = _getMonthNumber(parts[1]);
        final year = int.tryParse(parts[2]) ?? DateTime.now().year;
        return DateTime(year, month, day);
      }
    } catch (e) {
      print('Error parsing formatted date: $e');
    }
    return null;
  }

  int _getMonthNumber(String monthName) {
    const months = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };
    return months[monthName.toLowerCase()] ?? DateTime.now().month;
  }

  DateTime? _parseDate(String dateString) {
    if (dateString.isEmpty) return null;

    try {
      if (dateString.contains('-')) {
        final parts = dateString.split('-');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]) ?? 1;
          final month = _getMonthNumber(parts[1]);
          final year = int.tryParse(parts[2]) ?? DateTime.now().year;
          return DateTime(year, month, day);
        }
      }

      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _laundryRequestProvider = Provider.of<CreateLaundryRequestProvider>(
      context,
      listen: false,
    );
  }

  @override
  void dispose() {
    _requestNoController.dispose();
    _guestController.dispose();
    _createdByController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchAvailableRooms() async {
    try {
      setState(() {
        _isLoadingRooms = true;
        _roomError = null;
      });

      final bookingProvider = BookingProvider();
      final success = await bookingProvider.fetchAllBookingsWithoutFilter();

      if (success && mounted) {
        final allBookings = bookingProvider.bookings;
        final List<Booking> availableRooms = [];

        for (final booking in allBookings) {
          for (final roomDetail in booking.roomDetails) {
            final status = roomDetail.bookingStatus.toLowerCase();
            if ((status == 'checkedin') &&
                roomDetail.roomNo != null &&
                roomDetail.roomNo!.isNotEmpty) {
              availableRooms.add(booking);
              break;
            }
          }
        }

        setState(() {
          _filteredBookings = availableRooms;
        });
      } else if (mounted) {
        setState(() {
          _roomError = "Failed to load rooms";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _roomError = "Error loading rooms: ${e.toString()}";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRooms = false;
        });
      }
    }
  }

  List<UpdateLaundryRoomData> get _availableRooms {
    final List<UpdateLaundryRoomData> rooms = [];

    for (final booking in _filteredBookings) {
      for (final roomDetail in booking.roomDetails) {
        final status = roomDetail.bookingStatus.toLowerCase();
        if ((status == 'reserved' || status == 'checkedin') &&
            roomDetail.roomNo != null &&
            roomDetail.roomNo!.isNotEmpty) {
          final guestName =
              booking.primaryGuest?.name ??
              (booking.customerDetails.isNotEmpty
                  ? booking.customerDetails.first.name
                  : '');

          rooms.add(
            UpdateLaundryRoomData.fromMap({
              'roomNo': roomDetail.roomNo!,
              'roomId': roomDetail.roomId,
              'bookRoomMapId': roomDetail.bookRoomMapId,
              'bookingId': booking.bookingId,
              'guestName': guestName,
              'status': roomDetail.bookingStatus,
              'bookingCode': booking.bookingCode,
              'checkInDate': roomDetail.checkInDate,
              'checkOutDate': roomDetail.checkOutDate,
            }),
          );
        }
      }
    }

    rooms.sort((a, b) => a.roomNo.compareTo(b.roomNo));
    return rooms;
  }

  Future<void> _openItemsSelector() async {
    FocusScope.of(context).unfocus();

    final List<LaundryItemModel>? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddLaundryItemsScreen(initialSelection: _selectedItems),
      ),
    );

    if (result != null) {
      setState(() {
        final Map<String, LaundryItemModel> uniqueItems = {};

        for (var item in result) {
          final String key = "${item.productId}_${item.serviceId}";

          final existingItem = _selectedItems.firstWhere(
            (old) =>
                old.productId == item.productId &&
                old.serviceId == item.serviceId,
            orElse: () => item,
          );

          uniqueItems[key] = item.copyWith(
            laundryRequestProductId: existingItem.laundryRequestProductId,
          );
        }

        _selectedItems = uniqueItems.values.toList();
      });
    }
  }

  void _removeItem(int index) {
    setState(() {
      final itemToRemove = _selectedItems[index];

      if (itemToRemove.laundryRequestProductId != null) {
        productIdsToDelete.add(itemToRemove.laundryRequestProductId!);
      }

      _selectedItems.removeAt(index);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Item removed')));
  }

  void _updateQuantity(int index, int delta) {
    final item = _selectedItems[index];
    int newQuantity = item.quantity + delta;

    if (newQuantity <= 0) {
      _removeItem(index);
    } else {
      setState(() {
        _selectedItems[index] = item.copyWith(quantity: newQuantity);
      });
    }
  }

  Future<void> _selectRoomNumber() async {
    if (_isRoomSelectorOpen) return;

    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isRoomSelectorOpen = true;
    });
    await _fetchAvailableRooms();

    final result = await showModalBottomSheet<UpdateLaundryRoomData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
        final fixedHeight = 400.h;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Container(
                height: fixedHeight,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        "Select Room Number",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Expanded(
                        child: _isLoadingRooms
                            ? Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    const Color(0xFF75985E),
                                  ),
                                ),
                              )
                            : _roomError != null
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                      size: isTablet ? 24.sp : 32.sp,
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      _roomError!,
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: Colors.red,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 12.h),
                                    GestureDetector(
                                      onTap: () {
                                        setModalState(() {
                                          _roomError = null;
                                        });
                                        _fetchAvailableRooms();
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 8.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF75985E),
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                        child: Text(
                                          "Retry",
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 11.sp,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : _availableRooms.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.hotel_outlined,
                                      color: Colors.grey,
                                      size: isTablet ? 24.sp : 32.sp,
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      "No rooms available for laundry service",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      "Only Reserved or Occupied rooms can request laundry",
                                      style: TextStyle(
                                        fontSize: isTablet ? 6.sp : 10.sp,
                                        color: Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                itemCount: _availableRooms.length,
                                itemBuilder: (context, index) {
                                  final roomData = _availableRooms[index];
                                  return ListTile(
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    leading: Container(
                                      width: 40.w,
                                      height: 40.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF5F2),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.hotel,
                                        color: const Color(0xFF75985E),
                                        size: isTablet ? 16.sp : 20.sp,
                                      ),
                                    ),
                                    title: Text(
                                      roomData.roomNo,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Guest: ${roomData.guestName}',
                                          style: TextStyle(
                                            fontSize: isTablet ? 6.sp : 10.sp,
                                            color: Colors.grey[600],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 2.h),
                                        Row(
                                          children: [
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 6.w,
                                                vertical: 2.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: roomData.isOccupied
                                                    ? Colors.green[100]
                                                    : Colors.blue[100],
                                                borderRadius:
                                                    BorderRadius.circular(4.r),
                                              ),
                                              child: Text(
                                                roomData.status,
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 5.sp
                                                      : 9.sp,
                                                  color: roomData.isOccupied
                                                      ? Colors.green[800]
                                                      : Colors.blue[800],
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 6.w),
                                            Text(
                                              'Booking: ${roomData.bookingCode}',
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 5.sp
                                                    : 9.sp,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    onTap: () =>
                                        Navigator.pop(context, roomData),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (mounted) {
      setState(() {
        _isRoomSelectorOpen = false;
      });
    }

    if (result != null) {
      setState(() {
        _selectedRoomData = result;
        _guestController.text = result.guestName;
      });
    }
  }

  Future<void> _submitRequest() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    if (_requestDate == null) {
      ToastService.showError(context, "Please select a date");
      return;
    }
    if (_guestController.text.isEmpty) {
      ToastService.showError(context, "Please enter a guest name");
      return;
    }

    if (_selectedRoomData == null) {
      ToastService.showError(context, "Please select a room");
      return;
    }
    if (_expectedDeliveryDate == null) {
      ToastService.showError(context, "Please select a expected delivery date");
      return;
    }

    if (_selectedItems.isEmpty) {
      ToastService.showError(context, "Please add at least one laundry item");
      return;
    }
    for (final item in _selectedItems) {
      if (item.productId == 0 || item.serviceId == 0) {
        ToastService.showError(
          context,
          "Some items are missing required information. Please re-add items.",
        );
        return;
      }
    }

    final List<LaundryProductDetail> productDetails = _selectedItems.map((
      item,
    ) {
      return LaundryProductDetail(
        laundryRequestProductId: item.laundryRequestProductId ?? null,
        productId: item.productId,
        serviceId: item.serviceId,
        basePrice: item.rate,
        quantity: item.quantity,
      );
    }).toList();

    final List<LaundryTaxDetail> taxDetails = [];

    try {
      final roomId = int.tryParse(_selectedRoomData!.roomId) ?? 0;
      final bookRoomMapId = int.tryParse(_selectedRoomData!.bookRoomMapId) ?? 0;

      if (roomId == 0) {
        ToastService.showError(
          context,
          "Invalid room data. Please select a valid room.",
        );
        return;
      }
      if (bookRoomMapId == 0) {
        ToastService.showError(
          context,
          "Invalid book data. Please select a valid room.",
        );
        return;
      }

      final laundryRequestId = widget.requestLaundry.laundryRequestId;
      if (laundryRequestId == 0) {
        ToastService.showError(context, "Invalid laundry request ID");
        return;
      }

      final success = await _laundryRequestProvider.updateLaundryRequest(
        date: _requestDate ?? DateTime.now(),
        exceptedDeliveryDate: _expectedDeliveryDate,
        bookingRoomMapId: bookRoomMapId,
        roomId: roomId,
        roomNo: _selectedRoomData!.roomNo,
        remarks: _remarksController.text.isNotEmpty
            ? _remarksController.text
            : null,
        subTotal: _subtotal,
        laundryProductDetails: productDetails,
        laundryTaxDetails: taxDetails,
        grandTotal: _total,
        guestName: _guestController.text,
        contactNo: contactNo!,
        laundryRequestId: laundryRequestId,
        productIdsToDelete: productIdsToDelete.isNotEmpty
            ? productIdsToDelete
            : null,
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LaundryRequestsScreen()),
        (Route<dynamic> route) => route.isFirst,
      );
      if (success) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ToastService.showSuccess(
            context,
            _laundryRequestProvider.successMessage ??
                "Laundry request updated successfully",
          );
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ToastService.showError(
            context,
            _laundryRequestProvider.errorMessage ??
                "Failed to update laundry request",
          );
        });
      }
    } catch (e) {
      ToastService.showError(
        context,
        "Error updating request: ${e.toString()}",
      );
    }
  }

  Widget _buildSaveButton(bool isTablet) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 4,
          offset: const Offset(0, -2),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
        child: GestureDetector(
          onTap: _submitRequest,
          child: Container(
            height: isTablet ? 35.h : 40.h,
            decoration: BoxDecoration(
              color: const Color(0xFF75985E),
              borderRadius: BorderRadius.circular(8.r),
            ),
            alignment: Alignment.center,
            child: Consumer<CreateLaundryRequestProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return SizedBox(
                    width: isTablet ? 20.w : 24.w,
                    height: isTablet ? 20.h : 24.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  );
                }
                return Text(
                  "Update Laundry Request",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  PreferredSizeWidget _buildAppBar(bool isTablet) => GradientAppBar(
    title: "Edit Laundry Request",
    onBack: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            LaundryRequestDetailScreen(request: widget.requestLaundry),
      ),
    ),
  );

  Widget _buildDescriptionBox(bool isTablet) => Container(
    width: double.infinity,
    color: Colors.white,
    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
    child: Text(
      "Update laundry request and Update items & services for the guest.",
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        height: 1.4,
        color: const Color(0xFF303030),
      ),
    ),
  );

  BoxDecoration _whiteCard() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12.r),
  );

  Widget _buildInfoRow({
    required String label,
    required String value,
    required String iconPath,
    VoidCallback? onTap,
    required bool isTablet,
  }) {
    final double labelFontSize = isTablet ? 8.sp : 11.sp;
    final double valueFontSize = isTablet ? 8.sp : 11.sp;
    final double iconSize = isTablet ? 16.w : 20.w;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.network(
                iconPath,
                width: iconSize,
                height: isTablet ? 16.h : 20.h,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: labelFontSize,
                  color: const Color(0xff121319),
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (_selectedRoomData != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: _selectedRoomData!.isOccupied
                        ? Colors.green[50]
                        : Colors.blue[50],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    _selectedRoomData!.isOccupied ? "Occupied" : "Reserved",
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 10.sp,
                      color: _selectedRoomData!.isOccupied
                          ? Colors.green[700]
                          : Colors.blue[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              SizedBox(width: 8.w),
              Text(
                value,
                style: TextStyle(
                  fontSize: valueFontSize,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B7280),
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.chevron_right,
                size: isTablet ? 12.sp : 16.sp,
                color: Colors.grey[400],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuestInfoCard(bool isTablet) => Container(
    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 18.h),
    decoration: _whiteCard(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(
              "assets/images/laundry_calendar.png",
              width: isTablet ? 16.w : 20.w,
              height: isTablet ? 16.h : 20.h,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: buildDatePickerField(
                isRequired: true,
                context: context,
                label: "Date",
                value: _requestDate,
                isTablet: isTablet,
                onChanged: (newDate) {
                  setState(() => _requestDate = newDate);
                },
              ),
            ),
          ],
        ),

        SizedBox(height: 5.h),
        InkWell(
          onTap: _selectRoomNumber,
          borderRadius: BorderRadius.circular(8.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                    "assets/images/laundry_room.png",
                    width: isTablet ? 16.w : 20.w,
                    height: isTablet ? 16.h : 20.h,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Room Number",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: const Color(0xff121319),
                    ),
                  ),
                  Text(
                    ' *',
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: Color(0xffEF4444),
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (_selectedRoomData != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedRoomData!.isOccupied
                            ? Colors.green[50]
                            : Colors.blue[50],
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        _selectedRoomData!.isOccupied ? "Occupied" : "Reserved",
                        style: TextStyle(
                          fontSize: isTablet ? 6.sp : 10.sp,
                          color: _selectedRoomData!.isOccupied
                              ? Colors.green[700]
                              : Colors.blue[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  SizedBox(width: 8.w),
                  if (_isRoomSelectorOpen)
                    SizedBox(
                      width: isTablet ? 12.w : 16.w,
                      height: isTablet ? 12.h : 16.h,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          const Color(0xFF75985E),
                        ),
                      ),
                    )
                  else
                    Text(
                      _selectedRoomData?.roomNo ?? "Select",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  SizedBox(width: 4.w),
                  if (!_isRoomSelectorOpen)
                    Icon(
                      Icons.chevron_right,
                      size: isTablet ? 12.sp : 16.sp,
                      color: Colors.grey[400],
                    ),
                ],
              ),
            ],
          ),
        ),

        SizedBox(height: 16.h),

        Container(
          decoration: BoxDecoration(),
          child: Padding(
            padding: EdgeInsets.all(1.w),
            child: Row(
              children: [
                Image.asset(
                  "assets/images/laundry_profile.png",
                  width: isTablet ? 16.w : 20.w,
                  height: isTablet ? 16.h : 20.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "Guest Name",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            ' *',
                            style: AppTextStyles.baseTextStyle().copyWith(
                              color: Color(0xffEF4444),
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
                Text(
                  _guestController.text.isNotEmpty
                      ? _guestController.text
                      : "--Auto--",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 11.sp,
                    color: _guestController.text.isNotEmpty
                        ? Colors.black
                        : Colors.grey,
                    fontWeight: _guestController.text.isNotEmpty
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),

        Row(
          children: [
            Image.asset(
              "assets/images/laundry_calendar.png",
              width: isTablet ? 16.w : 20.w,
              height: isTablet ? 16.h : 20.h,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: buildDatePickerField(
                isRequired: true,
                context: context,
                label: "Expected Delivery",
                value: _expectedDeliveryDate,
                isTablet: isTablet,
                allowFutureDates: true,
                onChanged: (newDate) {
                  setState(() => _expectedDeliveryDate = newDate);
                },
              ),
            ),
          ],
        ),

        SizedBox(height: 12.h),

        buildCommonDescriptionField(
          controller: _remarksController,
          label: "Remarks",
          hint: "Eg: Handle with care – white shirts",
          isRequired: false,
        ),
      ],
    ),
  );

  Widget _buildQuantityStepper(
    int quantity,
    Function(int) onChanged,
    bool isTablet,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6.r),
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          InkWell(
            onTap: () => onChanged(-1),
            child: Container(
              width: isTablet ? 28.w : 32.w,
              alignment: Alignment.center,
              child: Text(
                "−",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          Container(
            width: 1,
            height: isTablet ? 18.h : 22.h,
            color: const Color(0xFFE5E7EB),
          ),
          Container(
            alignment: Alignment.center,
            width: isTablet ? 28.w : 32.w,
            child: Text(
              quantity.toString().padLeft(2, '0'),
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 11.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF75985E),
              ),
            ),
          ),
          Container(
            width: 1,
            height: isTablet ? 18.h : 22.h,
            color: const Color(0xFFE5E7EB),
          ),
          InkWell(
            onTap: () => onChanged(1),
            child: Container(
              width: isTablet ? 28.w : 32.w,
              alignment: Alignment.center,
              child: Text(
                "+",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(LaundryItemModel item, int index, bool isTablet) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        color: Colors.red[400],
        child: Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: isTablet ? 18.sp : 24.sp,
        ),
      ),
      onDismissed: (_) => _removeItem(index),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 14.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: isTablet ? 48.w : 35.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  BaseUrl.imageUrl + item.imageAsset,
                  width: isTablet ? 40.w : 20.w,
                  height: isTablet ? 40.h : 30.h,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: isTablet ? 40.w : 20.w,
                    height: isTablet ? 40.h : 30.h,
                    color: Colors.grey[200],
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.local_laundry_service,
                      size: isTablet ? 20.w : 20.w,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),

            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.4,
                    ),
                    child: Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    '${item.serviceType} •',
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    ' ${item.rate.toStringAsFixed(2)} × ${item.quantity}',
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 10.sp,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              width: isTablet ? 110.w : 100.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '₹ ${(item.rate * item.quantity).toStringAsFixed(2)}',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 15.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ),
                  SizedBox(height: 5.h),
                  _buildQuantityStepper(
                    item.quantity,
                    (val) => _updateQuantity(index, val),
                    isTablet,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDottedDivider() => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      const dashWidth = 6.0;
      const dashSpace = 6.0;
      final dashCount = (width / (dashWidth + dashSpace)).floor();
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          dashCount,
          (_) => Container(
            width: dashWidth,
            height: 1,
            color: const Color(0xFFD1D5DB),
          ),
        ),
      );
    },
  );

  Widget _buildItemsTableCard(bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 12.h, left: 2.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      "Laundry Items & Services",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      ' *',
                      style: AppTextStyles.baseTextStyle().copyWith(
                        color: Color(0xffEF4444),
                        fontSize: isTablet ? 8.sp : 13.sp,
                      ),
                    ),
                  ],
                ),
                if (_selectedItems.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: isTablet ? 10.sp : 12.sp,
                        color: Colors.grey[500],
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "Swipe to remove",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          if (_selectedItems.isEmpty)
            GestureDetector(
              onTap: _openItemsSelector,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5F2),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  "Add Laundry Items",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1B7243),
                  ),
                ),
              ),
            ),

          if (_selectedItems.isNotEmpty)
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  Column(
                    children: [
                      for (int i = 0; i < _selectedItems.length; i++) ...[
                        _buildItemRow(_selectedItems[i], i, isTablet),
                        if (i < _selectedItems.length - 1)
                          Divider(
                            color: const Color(0xFFF3F4F6),
                            thickness: 1.2,
                            height: 1,
                          ),
                      ],
                    ],
                  ),

                  Container(
                    color: Colors.white,
                    width: double.infinity,
                    padding: EdgeInsets.all(14.w),
                    child: GestureDetector(
                      onTap: _openItemsSelector,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: isTablet ? 5.h : 8.h,
                            horizontal: isTablet ? 12.w : 16.w,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF4E6),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_circle,
                                color: const Color(0xFF567A3F),
                                size: isTablet ? 12.sp : 18.sp,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                "Add Items",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF567A3F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  Divider(
                    height: 1,
                    thickness: 1,
                    color: const Color(0xFFE5E7EB),
                  ),

                  Container(
                    width: double.infinity,
                    color: const Color(0xFFF9FAFB),
                    padding: EdgeInsets.all(14.w),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Subtotal",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                            Text(
                              "₹ ${_subtotal.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        _buildDottedDivider(),
                        SizedBox(height: 12.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Total",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              "₹ ${_total.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 16.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "(Prices are inclusive of applicable taxes)",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              color: const Color(0xFFEF4444),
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
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvoked: (didPop) {
      if (didPop) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              LaundryRequestDetailScreen(request: widget.requestLaundry),
        ),
      );
    },
    child: ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: _buildAppBar(isTablet),
            body: Column(
              children: [
                _buildDescriptionBox(isTablet),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildGuestInfoCard(isTablet),
                        SizedBox(height: 14.h),
                        _buildItemsTableCard(isTablet),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: _buildSaveButton(isTablet),
          ),
        );
      },
    ),
  );
}
