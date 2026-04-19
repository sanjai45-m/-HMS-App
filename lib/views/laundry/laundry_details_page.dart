import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';

import '../../core/utils/constant.dart';
import '../../models/laundary_product/laundary_product_model.dart';
import 'update_laundary_product.dart';

class LaundryDetailPage extends StatelessWidget {
  final LaundryProduct laundryProduct;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool canEditAndDelete;

  const LaundryDetailPage({
    super.key,
    required this.laundryProduct,
    this.onEdit,
    this.onDelete,
    required this.canEditAndDelete,
  });

  Widget _labelText(String text, bool isTablet) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 13.sp,
        color: const Color(0xFF38393D),
      ),
    );
  }

  Widget _valueText(String text, bool isTablet) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _statusChip(bool active, bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF4FFF1) : const Color(0xFFF8EAEA),
        border: active ? Border.all(color: const Color(0xFFD7F2CD)) : null,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        active ? "Active" : "Inactive",
        style: TextStyle(
          color: active ? const Color(0xFF1FA155) : const Color(0xFFD11A2A),
          fontSize: isTablet ? 8.sp : 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoBlock(String label, String value, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelText(label, isTablet),
        SizedBox(height: 6.h),
        _valueText(value, isTablet),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F3),
      appBar: GradientAppBar(title: "Laundry Product Details"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: isTablet ? 30.w : 50.w,
                    height: isTablet ? 30.w : 50.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F1F1),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: laundryProduct.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(5.r),
                            child: Image.network(
                              _getFullImageUrl(laundryProduct.imageUrl!),
                              width: isTablet ? 30.w : 50.w,
                              height: isTablet ? 30.w : 50.w,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.image,
                                  size: isTablet ? 21.sp : 26.sp,
                                  color: Colors.grey,
                                );
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value:
                                            loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                            : null,
                                      ),
                                    );
                                  },
                            ),
                          )
                        : Icon(
                            Icons.image,
                            size: isTablet ? 21.sp : 26.sp,
                            color: Colors.grey,
                          ),
                  ),

                  SizedBox(width: 12.w),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    laundryProduct.name,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (canEditAndDelete) ...[
                              GestureDetector(
                                onTap: () async {
                                  final result = await Navigator.of(context)
                                      .push<LaundryProduct>(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              UpdateLaundryProductScreen(
                                                laundryProduct: laundryProduct,
                                              ),
                                        ),
                                      );
                                  if (result != null) {
                                    if (onEdit != null) onEdit!();
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 8.w : 10.w,
                                    vertical: isTablet ? 4.h : 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECF0FF),
                                    borderRadius: BorderRadius.circular(5.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.edit,
                                        size: isTablet ? 10.sp : 14.sp,
                                        color: const Color(0xFF475CB2),
                                      ),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Edit",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          color: const Color(0xFF475CB2),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),

                        SizedBox(height: 2.h),

                        //
                        // /// Status Chip
                        // Align(
                        //   alignment: Alignment.centerLeft,
                        //   child: _statusChip(laundryProduct.status),
                        // ),
                        //
                        // SizedBox(height: 2.h),
                        if (laundryProduct.serviceMaps.isNotEmpty)
                          Wrap(
                            spacing: 6.w,
                            runSpacing: 4.h,
                            children: [
                              // Take only first 3 services
                              ...laundryProduct.serviceMaps
                                  .take(3)
                                  .map(
                                    (service) => _chip(
                                      _getServiceName(service.serviceId),
                                    ),
                                  )
                                  .toList(),

                              // Show "+X more" chip if there are more than 3 services
                              if (laundryProduct.serviceMaps.length > 3)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF75985E,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(5.r),
                                    border: Border.all(
                                      color: const Color(
                                        0xFF75985E,
                                      ).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    "+${laundryProduct.serviceMaps.length - 3} more",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 10.sp,
                                      color: const Color(0xFF75985E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          )
                        else
                          Text(
                            "No services configured",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // SizedBox(height: 16.h),
            //
            // /// Product Information Section
            // Container(
            //   width: double.infinity,
            //   padding: EdgeInsets.all(16.w),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: BorderRadius.circular(8.r),
            //   ),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Text(
            //         "Product Information",
            //         style: TextStyle(
            //           fontSize: isTablet ? 8.sp : 13.sp,
            //           fontWeight: FontWeight.w900,
            //           color: Colors.black87,
            //         ),
            //       ),
            //       SizedBox(height: 12.h),
            //
            //       _buildInfoRow(
            //         "Product ID",
            //         "#${laundryProduct.laundryProductId}",
            //       ),
            //       _buildInfoRow(
            //         "Created Date",
            //         _formatDate(laundryProduct.createdDate),
            //       ),
            //       if (laundryProduct.updateDate != null)
            //         _buildInfoRow(
            //           "Last Updated",
            //           _formatDate(laundryProduct.updateDate!),
            //         ),
            //       _buildInfoRow(
            //         "Total Services",
            //         "${laundryProduct.serviceMaps.length} services",
            //       ),
            //     ],
            //   ),
            // ),
            SizedBox(height: 20.h),

            /// Services and Rates Section
            if (laundryProduct.serviceMaps.isNotEmpty) ...[
              Text(
                "Services and Rates*",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 6.h),

              /// Description
              Text(
                "View all laundry services with respective rates, applicable types, and tax details.",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: Colors.black,
                  height: 1.4,
                ),
              ),

              SizedBox(height: 18.h),

              /// Services list container
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 12.w : 18.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  children: [
                    ...laundryProduct.serviceMaps.map(
                      (service) => ServiceRow(
                        title: _getServiceName(service.serviceId),
                        price: "₹ ${service.prices.toStringAsFixed(2)}",
                        serviceId: service.serviceId,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              /// No Services Available
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.local_laundry_service_outlined,
                      size: isTablet ? 35.sp : 40.sp,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      "No Services Configured",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "This laundry product doesn't have any services configured yet.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEAEA),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 10.sp,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Get full image URL
  String _getFullImageUrl(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }
    return "${BaseUrl.imageUrl}$imageUrl";
  }

  /// Format date for display
  String _formatDate(DateTime date) {
    return "${_getDayName(date.weekday)} ${date.day} ${_getMonthName(date.month)} ${date.year} at ${_formatTime(date)}";
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '${hour == 0 ? 12 : hour}:$minute $period';
  }

  /// Get service name from service ID
  String _getServiceName(int serviceId) {
    switch (serviceId) {
      case 1:
        return "Wash Only";
      case 2:
        return "Iron Only";
      case 3:
        return "Dry Clean";
      case 4:
        return "Wash & Iron";
      case 5:
        return "Express Service";
      case 6:
        return "Starching";
      case 7:
        return "Folding";
      default:
        return "Service $serviceId";
    }
  }
}

/// Service Row Widget
class ServiceRow extends StatelessWidget {
  final String title;
  final String price;
  final int serviceId;

  const ServiceRow({
    super.key,
    required this.title,
    required this.price,
    required this.serviceId,
  });

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 5.h : 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                _getServiceIcon(serviceId),
                SizedBox(width: 8.w),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getServiceIcon(int serviceId) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    IconData icon;
    Color color;

    switch (serviceId) {
      case 1: // Wash Only
        icon = Icons.local_laundry_service;
        color = Colors.blue;
        break;
      case 2: // Iron Only
        icon = Icons.iron;
        color = Colors.orange;
        break;
      case 3: // Dry Clean
        icon = Icons.cleaning_services;
        color = Colors.purple;
        break;
      case 4: // Wash & Iron
        icon = Icons.local_laundry_service;
        color = Colors.green;
        break;
      case 5: // Express Service
        icon = Icons.flash_on;
        color = Colors.red;
        break;
      default:
        icon = Icons.build;
        color = Colors.grey;
    }

    return Icon(icon, size: isTablet ? 13.sp : 16.sp, color: color);
  }
}
