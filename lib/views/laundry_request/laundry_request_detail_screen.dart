import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../providers/laundry_request/laundry_bill_provider.dart';
import '../../providers/laundry_request/laundry_delivery_provider.dart'; // Add this import
import '../../providers/laundry_request/laundry_request_list_provider.dart';
import 'edit_laundry_request_screen.dart';
import 'laundry_request_model.dart';
import 'laundry_requests_screen.dart';

class LaundryRequestDetailScreen extends StatefulWidget {
  final LaundryRequestModel request;

  const LaundryRequestDetailScreen({super.key, required this.request});

  @override
  State<LaundryRequestDetailScreen> createState() =>
      _LaundryRequestDetailScreenState();
}

class _LaundryRequestDetailScreenState
    extends State<LaundryRequestDetailScreen> {
  late LaundryRequestModel _currentRequest;
  late LaundryBillProvider _billProvider;
  late LaundryDeliveryProvider _deliveryProvider; // Add this

  @override
  void initState() {
    super.initState();
    _currentRequest = widget.request;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _billProvider = Provider.of<LaundryBillProvider>(context, listen: false);
      _deliveryProvider = Provider.of<LaundryDeliveryProvider>(
        context,
        listen: false,
      ); // Initialize
    });
  }

  bool get _isCompleted => _currentRequest.isCompleted;
  bool get _isDelivered => _currentRequest.isDelivered;
  String get _billingStatusText {
    if (_isCompleted) return 'Posted to Bill';
    return 'Pending';
  }

  String get _deliveryStatusText {
    if (_isDelivered) return 'Delivered';
    return 'Pending';
  }

  Future<void> _showConfirmPostToBillDialog(bool isTablet) async {
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxWidth: isTablet ? 500.w : 400.w),
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "Confirm Post to Room Bill",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Icons.close,
                        size: isTablet ? 18.sp : 24.sp,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Text(
                  "Review the details before posting laundry charges to the guest's bill.",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 20.h),
                _dialogInfoRow("Room No", _currentRequest.roomNo, isTablet),
                _dialogInfoRow(
                  "Guest Name",
                  _currentRequest.guestName,
                  isTablet,
                ),
                _dialogInfoRow(
                  "Total Amount",
                  "₹${_currentRequest.total.toStringAsFixed(2)}",
                  isTablet,
                ),
                SizedBox(height: 8.h),
                Text(
                  "(Prices are inclusive of applicable taxes)",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: const Color(0xFF6366F1),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  "Are you sure you want to post these charges to Room ${_currentRequest.roomNo} – ${_currentRequest.guestName}?",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 8.h,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                          fontSize: isTablet ? 8.sp : 14.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Consumer<LaundryBillProvider>(
                      builder: (context, provider, child) {
                        if (provider.isLoading) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 8.h,
                            ),
                            child: SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }

                        return ElevatedButton(
                          onPressed: () async {
                            final success = await _billProvider
                                .postLaundryToBill(
                                  laundryRequestId:
                                      _currentRequest.laundryRequestId,
                                  bookingRoomMapId:
                                      _currentRequest.bookingRoomMapId,
                                  totalAmount: _currentRequest.total,
                                );

                            if (success) {
                              ToastService.showSuccess(
                                context,
                                _billProvider.successMessage ??
                                    'Laundry charges posted to bill successfully',
                              );

                              setState(() {
                                _currentRequest = _currentRequest.copyWith(
                                  isCompleted: true,
                                );
                              });
                              final fetchLaundry =
                                  Provider.of<LaundryRequestListProvider>(
                                    context,
                                    listen: false,
                                  );
                              fetchLaundry.fetchLaundryRequests();
                              pushFast(context, LaundryRequestsScreen(),ms: 100);

                            } else {
                              ToastService.showError(
                                context,
                                _billProvider.errorMessage ??
                                    'Failed to post to bill',
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF75985E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 8.h,
                            ),
                            elevation: 0,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            "Confirm & Post to Bill",
                            style: TextStyle(
                              fontSize: isTablet ? 13.sp : 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showConfirmDeliveryDialog(bool isTablet) async {
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxWidth: isTablet ? 450.w : 380.w),
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Confirm Delivery",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => pushFast(context, LaundryRequestsScreen(),ms: 100),
                      child: Icon(
                        Icons.close,
                        size: isTablet ? 18.sp : 24.sp,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Text(
                  "Confirm laundry delivery for Room ${_currentRequest.roomNo} – ${_currentRequest.guestName}?",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 8.h,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                          fontSize: isTablet ? 8.sp : 14.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Consumer<LaundryDeliveryProvider>(
                      builder: (context, provider, child) {
                        if (provider.isLoading) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 8.h,
                            ),
                            child: SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }

                        return ElevatedButton(
                          onPressed: () async {
                            final success = await _deliveryProvider
                                .markAsDelivered(
                                  laundryRequestId:
                                      _currentRequest.laundryRequestId,
                                );

                            if (success) {
                              ToastService.showSuccess(
                                context,
                                _deliveryProvider.successMessage ??
                                    'Laundry marked as delivered successfully',
                              );

                              Navigator.pop(context);
                              setState(() {
                                _currentRequest = _currentRequest.copyWith(
                                  isDelivered: true,
                                );
                              });
                              // Pass updated data back
                              Navigator.pop(context, _currentRequest);
                            } else {
                              ToastService.showError(
                                context,
                                _deliveryProvider.errorMessage ??
                                    'Failed to mark as delivered',
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF75985E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 8.h,
                            ),
                            elevation: 0,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            "Confirm Delivery",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _dialogInfoRow(String title, String value, bool isTablet) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 14.sp,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    ),
  );

  Widget _infoRow(String title, String value, bool isTablet) => Padding(
    padding: EdgeInsets.only(bottom: 6.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    ),
  );

  Widget _buildStatusBadge(String status, bool isTablet) {
    Color bgColor;
    Color borderColor;
    Color textColor;

    if (status == 'Delivered') {
      bgColor = const Color(0xFFE8F6EF);
      borderColor = const Color(0xFFC0E8D1);
      textColor = const Color(0xFF1FA155);
    } else if (status == 'Posted to Bill') {
      bgColor = const Color(0xFFE5ECFF);
      borderColor = const Color(0xFFBAD2FF);
      textColor = const Color(0xFF004C99);
    } else {
      bgColor = const Color(0xFFFFF7E6);
      borderColor = const Color(0xFFFFE4B5);
      textColor = const Color(0xFFF59E0B);
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 6.w : 10.w,
        vertical: isTablet ? 2.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 11.sp,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isTablet) => PreferredSize(
    preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF75985E), Color(0xFF567A3F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: isTablet
          ? EdgeInsets.only(
              top: 45.h,
              left: 12.w,
              right: 12.w,
              bottom: 5.h,
            )
          : EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10.h,
              left: 16.w,
              right: 16.w,
              bottom: 10.h,
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LaundryRequestsScreen()),
            ),
            child: Image.asset(
              'assets/images/white_back_button.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Text(
              "Laundry Request Details",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: isTablet ? 8.sp : 13.sp,
              ),
            ),
          ),
          GestureDetector(
            onTap: !_isCompleted
                ? () {
                    pushFast(
                      context,
                      UpdateLaundryRequestScreen(
                        requestLaundry: _currentRequest,
                      ),
                    );
                  }
                : null,
            child: SizedBox(
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              child: !_isCompleted
                  ? Image.asset(
                      "assets/images/edit_laundry.png",
                      fit: BoxFit.contain,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LaundryBillProvider()),
        ChangeNotifierProvider(
          create: (_) => LaundryDeliveryProvider(),
        ), // Add this
      ],
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;
          final bottomPadding = MediaQuery.of(context).padding.bottom;

          return PopScope(
            canPop: false,
            onPopInvoked: (didPop) {
              if (didPop) return;
              Navigator.
              push(context, MaterialPageRoute(builder: (context)=>LaundryRequestsScreen()));
            },
            child: Scaffold(
              backgroundColor: const Color(0xFFF4F5F4),
              appBar: _buildAppBar(isTablet),

              body: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        16.w,
                        16.h,
                        16.w,
                        (!_isCompleted && !_isDelivered) ||
                                (_isCompleted && !_isDelivered)
                            ? 80.h
                            : 16.h + bottomPadding,
                      ),
                      child: Column(
                        children: [
                          _guestCard(isTablet),
                          SizedBox(height: 16.h),
                          _laundryTable(isTablet),
                          SizedBox(height: 16.h),
                          _deliveryCard(isTablet),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              bottomNavigationBar: _buildBottomButton(isTablet),
            ),
          );
        },
      ),
    );
  }

  Widget? _buildBottomButton(bool isTablet) {
    if (!_isCompleted && !_isDelivered) {
      return _buildBottomButtonContainer(
        "Post to Bill",
        () => _showConfirmPostToBillDialog(isTablet),
        isTablet,
      );
    }

    if (_isCompleted && !_isDelivered) {
      return _buildBottomButtonContainer(
        "Mark as Delivered",
        () => _showConfirmDeliveryDialog(isTablet),
        isTablet,
      );
    }

    return null;
  }

  Widget _buildBottomButtonContainer(
    String text,
    VoidCallback onPressed,
    bool isTablet,
  ) {
    final Color buttonColor = text == "Mark as Delivered"
        ? const Color(0xFF475CB2)
        : const Color(0xFF75985E);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
          child: GestureDetector(
            onTap: onPressed,
            child: Container(
              height: isTablet ? 35.h : 35.h,
              decoration: BoxDecoration(
                color: buttonColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              alignment: Alignment.center,
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 11.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _guestCard(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Guest Information",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              _buildStatusBadge(_billingStatusText, isTablet),
            ],
          ),
          SizedBox(height: 12.h),
          _infoRow("Room No", _currentRequest.roomNo, isTablet),
          _infoRow("Guest Name", _currentRequest.guestName, isTablet),
          _infoRow("Request Number", _currentRequest.requestNo, isTablet),
          _infoRow("Date", _currentRequest.requestDate, isTablet),
          _infoRow("Mobile Number", _currentRequest.guestMobile, isTablet),
          // _infoRow("Created By", _currentRequest.createdBy, isTablet),
          Divider(height: 20.h, color: const Color(0xFFF3F4F6)),
          Text(
            "Remarks",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              color: const Color(0xFF8E8E93),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            _currentRequest.remarks.isNotEmpty ? _currentRequest.remarks : "-",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1C1C1E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _laundryTable(bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 2.w, bottom: 12.h),
            child: Text(
              "Laundry Items & Services Table",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ..._currentRequest.items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final itemTotal = item.rate * item.quantity;

                  return Column(
                    children: [
                      if (index != 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: const Color(0xFFF0F0F0),
                        ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        child: Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade200),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6.r),
                                child: _buildItemImage(item, isTablet),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    "${item.rate.toStringAsFixed(2)} × ${item.quantity}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  if (item.serviceType.isNotEmpty)
                                    SizedBox(height: 2.h),
                                  if (item.serviceType.isNotEmpty)
                                    Text(
                                      item.serviceType,
                                      style: TextStyle(
                                        fontSize: isTablet ? 6.sp : 10.sp,
                                        color: const Color(0xFF75985E),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "₹ ${itemTotal.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: const Color(0xFFF0F0F0),
                ),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F9F9),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8.r),
                      bottomRight: Radius.circular(8.r),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Subtotal",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: isTablet ? 7.sp : 11.sp,
                            ),
                          ),
                          Text(
                            "₹ ${_currentRequest.subtotal.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 7.sp : 11.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final boxWidth = constraints.constrainWidth();
                          const dashWidth = 6.0;
                          final dashCount = (boxWidth / (2 * dashWidth))
                              .floor();
                          return Flex(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            direction: Axis.horizontal,
                            children: List.generate(dashCount, (_) {
                              return SizedBox(
                                width: dashWidth,
                                height: 1,
                                child: const DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Color.fromARGB(255, 188, 186, 186),
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: isTablet ? 8.sp : 11.sp,
                            ),
                          ),
                          Text(
                            "₹ ${_currentRequest.total.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: isTablet ? 8.sp : 11.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        "(Prices are inclusive of applicable taxes)",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          color: const Color(0xFFEF4444),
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

  Widget _buildItemImage(LaundryItemModel item, bool isTablet) {
    final imageUrl = BaseUrl.imageUrl + item.imageAsset;

    return Image.network(
      imageUrl,
      width: isTablet ? 24.w : 38.w,
      height: isTablet ? 24.h : 32.h,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Image.network(
          'https://placehold.co/300x200.png?text=No+Image',
          width: isTablet ? 24.w : 38.w,
          height: isTablet ? 24.h : 32.h,
          fit: BoxFit.cover,
          errorBuilder: (context, error2, stackTrace2) {
            return Container(
              width: isTablet ? 24.w : 32.w,
              height: isTablet ? 24.h : 32.h,
              color: Colors.grey[200],
              alignment: Alignment.center,
              child: Icon(
                Icons.local_laundry_service,
                size: isTablet ? 12.sp : 16.sp,
                color: Colors.grey[400],
              ),
            );
          },
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: isTablet ? 24.w : 32.w,
          height: isTablet ? 24.h : 32.h,
          color: Colors.grey[200],
          alignment: Alignment.center,
          child: SizedBox(
            width: isTablet ? 12.w : 16.w,
            height: isTablet ? 12.h : 16.h,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                const Color(0xFF75985E),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _deliveryCard(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Delivery Information",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 12.h),
          _infoRow(
            "Expected Delivery Date",
            _currentRequest.expectedDelivery,
            isTablet,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Delivery Status",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: const Color(0xFF8E8E93),
                  fontWeight: FontWeight.w500,
                ),
              ),
              _buildStatusBadge(_deliveryStatusText, isTablet),
            ],
          ),
        ],
      ),
    );
  }
}
