import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/views/laundry_service/update_laundry_service.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/laundry_service/laundry_service_model.dart';
import '../../providers/laundry_service/laundry_invoice_provider.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class LaundryInvoiceDetailsScreen extends StatefulWidget {
  final LaundryInvoiceItemModel invoice;
  final bool canEditAndDelete;

  const LaundryInvoiceDetailsScreen({
    super.key,
    required this.invoice,
    required this.canEditAndDelete,
  });

  @override
  State<LaundryInvoiceDetailsScreen> createState() => _LaundryInvoiceDetailsScreenState();
}

class _LaundryInvoiceDetailsScreenState extends State<LaundryInvoiceDetailsScreen> {
  bool _isSharing = false;
  bool _isPrinting = false;


  Future<void> _printInvoice(Uint8List bytes) async {
    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;
    final statusColor = _getStatusColor(widget.invoice.status);
    final provider = context.watch<LaundryInvoiceProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120.h),
        child: Container(
          color: const Color(0xFF75985E),
          padding: EdgeInsets.only(
            top: 45.h,
            left: 12.w,
            right: 12.w,
            bottom: 12.h
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  'assets/images/white_back_button.png',
                  height: isTablet ? 20.h : 28.h,
                ),
              ),

              Expanded(
                child: Text(
                  "Laundry Invoice Details",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (widget.canEditAndDelete)
              _assetButton(
                asset: 'assets/images/edit.png',
                label: 'Edit',
                color: Colors.white,
                onTap: () async {
                  final result = await pushFast(context, UpdateLaundryInvoiceScreen(invoice: widget.invoice), ms: 100,);
                  if (result == true) {
                    Navigator.of(context).pop(true);
                  }
                },
                isTablet: isTablet,
              ),
            ],
          )

        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: 18.w,
          vertical: 7.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 5.h),

            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8.w,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isSharing
                        ? null
                        : () async {
                      setState(() => _isSharing = true);

                      final provider = context.read<LaundryInvoiceProvider>();

                      final bytes = await provider
                          .fetchLaundryInvoicePdf(widget.invoice.laundryInvoiceId);

                      if (bytes != null) {
                        final tempDir = await getTemporaryDirectory();
                        final tempFile = File(
                          "${tempDir.path}/Laundry_Invoice_${widget.invoice.invoiceNumber}.pdf",
                        );

                        await tempFile.writeAsBytes(bytes);

                        await Share.shareXFiles(
                          [XFile(tempFile.path)],
                          text: 'Laundry Invoice ${widget.invoice.invoiceNumber}',
                        );
                      } else {
                        ToastService.showError(
                          context,
                          provider.errorMessage ?? "Failed to generate invoice PDF",
                        );
                      }
                      setState(() => _isSharing = false);
                    },
                    icon: Icon(
                      Icons.share,
                      size: isTablet ? 10.sp : 14.sp,
                      color: Colors.white,
                    ),
                    label: Text(
                      "Share",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff75985E),
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: isTablet ? 3.h : 5.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isPrinting
                        ? null
                        : () async {
                      setState(() => _isPrinting = true);

                      final provider = context.read<LaundryInvoiceProvider>();

                      final bytes = await provider
                          .fetchLaundryInvoicePdf(widget.invoice.laundryInvoiceId);

                      if (bytes != null) {
                        await _printInvoice(bytes);
                      } else {
                        ToastService.showError(
                          context,
                          provider.errorMessage ?? "Failed to generate invoice PDF",
                        );
                      }
                      setState(() => _isPrinting = false);
                    },
                    icon: Icon(
                      Icons.print,
                      size: isTablet ? 10.sp : 14.sp,
                      color: Colors.white,
                    ),
                    label: Text(
                      "Print",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff75985E),
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: isTablet ? 3.h : 5.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 8.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Invoice #${widget.invoice.invoiceNumber}",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4CAF50),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 8.w : 6.w,
                          vertical: isTablet ? 2.h : 1.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius:
                          BorderRadius.circular(5.r),
                          border: Border.all(
                            color: statusColor,
                          ),
                        ),
                        child: Text(
                          widget.invoice.status.toLowerCase() == 'open'
                              ? 'Not Paid'
                              : widget.invoice.status,
                          style: TextStyle(
                            fontSize:
                            isTablet ? 7.sp : 10.sp,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    _formatDate(widget.invoice.laundryDate),
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 10.sp,
                      color: const Color(0xFF8A8A8A),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  _amountColumn("Total", widget.invoice.totalAmount, Colors.black, isTablet),
                  _amountColumn("Paid", widget.invoice.paidAmount, Colors.green, isTablet),
                  _amountColumn("Balance", widget.invoice.balanceAmount, widget.invoice.balanceAmount > 0
                      ? Colors.red : Colors.green, isTablet),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _labelValue(
                    "Vendor",
                    widget.invoice.vendorName ?? "N/A",
                    isTablet,
                  ),

                  SizedBox(height: 5.h),

                  if (widget.invoice.accountName != null &&
                      widget.invoice.accountName!.trim().isNotEmpty) ...[
                    _labelValue(
                      "Account",
                      widget.invoice.accountName!,
                      isTablet,
                    ),
                    SizedBox(height: 5.h),
                  ],

                  if (widget.invoice.paymentMethod != null &&
                      widget.invoice.paymentMethod!.trim().isNotEmpty) ...[
                    _labelValue(
                      "Payment Method",
                      widget.invoice.paymentMethod!,
                      isTablet,
                    ),
                    SizedBox(height: 5.h),
                  ],

                  _labelValue(
                    "Created Date",
                    _formatDate(widget.invoice.createdDate),
                    isTablet,
                  ),

                  if (widget.invoice.dueDate != null ) ...[
                    SizedBox(height: 5.h),
                    _labelValue(
                      "Due Date",
                      _formatDate(widget.invoice.dueDate!),
                      isTablet,
                    ),
                  ],

                ],
              ),
            ),
            SizedBox(height: 8.h),
            if (widget.invoice.items.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Items",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3A3C43),
                      ),
                    ),

                    SizedBox(height: 8.h),
                    ...widget.invoice.items.map((item) {
                      return Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                          vertical: 8.h,
                          horizontal: 8.w,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF111827),
                                    ),
                                  ),

                                  SizedBox(height: 2.h),

                                  Text(
                                    "₹ ${item.rate.toStringAsFixed(2)} × ${item.quantity}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      color: const Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(width: 10.w),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "₹ ${item.amount.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),

                  ],
                ),
              ),
            ],
            SizedBox(height: 8.h),
            if (widget.invoice.raisedBySignature != null || widget.invoice.vendorSignature != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.invoice.raisedBySignature != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Raised By Signature",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xFF63687D),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            _viewSignature(
                              context,
                              widget.invoice.raisedBySignature!,
                            );
                          },
                          child: _signatureButton(isTablet),
                        ),
                      ],
                    ),

                  if (widget.invoice.vendorSignature != null) ...[
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Vendor Signature",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xFF63687D),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            _viewSignature(
                              context,
                              widget.invoice.vendorSignature!,
                            );
                          },
                          child: _signatureButton(isTablet),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _assetButton({
    required String asset,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool isTablet,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 8.w,
          vertical: isTablet ? 3.h : 6.h,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              asset,
              width: isTablet ? 10.w : 12.w,
              height: isTablet ? 10.h : 12.h,
              color: color,
            ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 10.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _signatureButton(bool isTablet) {
    return Container(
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

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;
    final value = status.trim().toLowerCase();
    if (value == 'open') return Colors.red;
    if (value == 'partialpaid') return Colors.orange;
    if (value == 'completed') return Colors.blueAccent;
    if (value == 'paid') return Colors.green;
    return Colors.grey;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  Widget _labelValue(
      String label,
      String value,
      bool isTablet) {
    return Row(
      mainAxisAlignment:
      MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xFF63687D),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF3A3C43),
          ),
        ),
      ],
    );
  }

  Widget _amountColumn(
      String title,
      double amount,
      Color color,
      bool isTablet) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 11.sp,
            color: const Color(0xFF63687D),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          "₹ ${amount.toStringAsFixed(2)}",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _infoCard(
      String title,
      String value,
      bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xFF63687D),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF3A3C43),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signatureView(
      String title,
      String url,
      bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xFF63687D),
            ),
          ),
          SizedBox(height: 6.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: Image.network(
              BaseUrl.imageUrl + url,
              height: isTablet ? 120.h : 150.h,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
